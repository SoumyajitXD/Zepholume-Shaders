[CmdletBinding()]
param([string]$Packager = (Join-Path (Split-Path -Parent $PSScriptRoot) 'package.ps1'))
$ErrorActionPreference = 'Stop'
$work = Join-Path ([IO.Path]::GetTempPath()) ('zepholume-package-tests-' + [guid]::NewGuid().ToString('N'))
$originalLocation = Get-Location
$originalDirectory = [Environment]::CurrentDirectory
$failures = [System.Collections.Generic.List[string]]::new()
$checks = 0
function Assert-Package([string]$Name, [bool]$Condition) {
    $script:checks++
    if (-not $Condition) { $failures.Add($Name) }
}
function Invoke-FixtureGit([string[]]$Arguments) {
    & git -C $work @Arguments | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Could not prepare package fixture checkout.' }
}
try {
    $fixture = Join-Path $work 'fixture'
    New-Item -ItemType Directory -Path (Join-Path $fixture 'scripts'),(Join-Path $fixture 'shaders/lib') | Out-Null
    Copy-Item -LiteralPath $Packager -Destination (Join-Path $fixture 'scripts/package.ps1')
    Copy-Item -LiteralPath (Join-Path (Split-Path -Parent $Packager) 'package-metadata.ps1') -Destination (Join-Path $fixture 'scripts')
    # This isolated validator deliberately accepts tiny payloads and injects
    # promotion conflicts. Real source/ZIP validation remains validate-tests' job.
    @'
param([string]$Package)
if ($Package -and $env:ZEPH_PACKAGE_FIXTURE_CONFLICT) {
    $destination = Join-Path (Split-Path -Parent $Package) ('fixture.zip' + $env:ZEPH_PACKAGE_FIXTURE_CONFLICT)
    [IO.File]::WriteAllText($destination, 'preserve-concurrent-output')
}
'@ | Set-Content -LiteralPath (Join-Path $fixture 'scripts/validate.ps1') -Encoding utf8NoBOM
    foreach ($name in @('README.md','CHANGELOG.md','THIRD_PARTY_NOTICES.md','shaders/lib/z.glsl','shaders/lib/a.glsl')) {
        [IO.File]::WriteAllText((Join-Path $fixture $name), $name)
    }
    [IO.File]::WriteAllText((Join-Path $work 'LICENSE'), "LICENSE`n")
    [IO.File]::WriteAllText((Join-Path $work 'NOTICE'), "NOTICE`r`n")
    @('/default-name/', '/ordered/', '/second/', '/fixture/shaders/lib/untracked.glsl') |
        Set-Content -LiteralPath (Join-Path $work '.gitignore') -Encoding utf8NoBOM
    Invoke-FixtureGit @('init', '--quiet')
    Invoke-FixtureGit @('config', '--local', 'core.autocrlf', 'false')
    Invoke-FixtureGit @('add', '--', '.gitignore', 'fixture', 'LICENSE', 'NOTICE')
    Invoke-FixtureGit @('-c', 'user.name=Package Fixture', '-c', 'user.email=fixture@example.invalid', 'commit', '--quiet', '-m', 'Package fixture')
    $builder = Join-Path $fixture 'scripts/package.ps1'
    $defaultOutput = Join-Path $work 'default-name'
    & $builder -OutputDirectory $defaultOutput -RequireCleanSource
    Assert-Package 'default name must identify the release archive' (Test-Path -LiteralPath (Join-Path $defaultOutput 'Zepholume-Shaders-1.1.2.zip'))
    $output = Join-Path $work 'ordered'
    & $builder -OutputDirectory $output -OutputName 'fixture.zip'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead((Join-Path $output 'fixture.zip'))
    try { $actual = @($archive.Entries | ForEach-Object FullName) } finally { $archive.Dispose() }
    Assert-Package 'ZIP must carry the repository license and notice' (($actual -ccontains 'LICENSE') -and ($actual -ccontains 'NOTICE'))
    [string[]]$expected = $actual.Clone()
    [Array]::Sort($expected, [StringComparer]::Ordinal)
    Assert-Package 'ZIP entries must use advertised ordinal path ordering' (($actual -join '|') -ceq ($expected -join '|'))
    $sum = (Get-FileHash -LiteralPath (Join-Path $output 'fixture.zip')).Hash
    $fixtureManifest = Get-Content -LiteralPath (Join-Path $output 'fixture.zip.manifest.json') -Raw | ConvertFrom-Json
    Assert-Package 'manifest records clean checkout and package hash' ($fixtureManifest.sourceState -ceq 'clean' -and $fixtureManifest.archiveSha256 -ceq $sum)
    $entryHash = (Get-FileHash -LiteralPath (Join-Path $fixture 'shaders/lib/z.glsl')).Hash
    Assert-Package 'manifest hashes archived source bytes' ($fixtureManifest.entries.Where({$_.path -ceq 'shaders/lib/z.glsl'})[0].sha256 -ceq $entryHash)
    [IO.File]::WriteAllText((Join-Path $work 'LICENSE'), "LICENSE`r`n")
    [IO.File]::WriteAllText((Join-Path $work 'NOTICE'), "NOTICE`n")
    $second = Join-Path $work 'second'
    & $builder -OutputDirectory $second -OutputName 'fixture.zip'
    Assert-Package 'license and notice checkout line endings must not affect ZIP bytes' ($sum -ceq (Get-FileHash -LiteralPath (Join-Path $second 'fixture.zip')).Hash)
    $rejected = $false
    try { & $builder -OutputDirectory $output -OutputName 'fixture.zip' } catch { $rejected = $true }
    Assert-Package 'existing package must be rejected and preserved' ($rejected -and $sum -ceq (Get-FileHash -LiteralPath (Join-Path $output 'fixture.zip')).Hash)

    [Environment]::CurrentDirectory = $work
    Set-Location -LiteralPath $fixture
    & $builder -OutputDirectory 'relative-output' -OutputName 'fixture.zip'
    Assert-Package 'relative output must follow PowerShell location' (Test-Path -LiteralPath (Join-Path $fixture 'relative-output/fixture.zip'))
    Set-Location -LiteralPath $originalLocation.Path
    [Environment]::CurrentDirectory = $originalDirectory

    foreach ($conflict in @('.sha256','.manifest.json')) {
        $target = Join-Path $work ('conflict-' + $conflict.Substring(1))
        $env:ZEPH_PACKAGE_FIXTURE_CONFLICT = $conflict
        $rejected = $false
        try { & $builder -OutputDirectory $target -OutputName 'fixture.zip' } catch { $rejected = $true }
        finally { Remove-Item Env:ZEPH_PACKAGE_FIXTURE_CONFLICT }
        $sentinel = Join-Path $target ('fixture.zip' + $conflict)
        Assert-Package "promotion conflict $conflict must fail" $rejected
        Assert-Package "promotion conflict $conflict must preserve competing output" ((Test-Path -LiteralPath $sentinel) -and [IO.File]::ReadAllText($sentinel) -ceq 'preserve-concurrent-output')
        $remaining = @(Get-ChildItem -LiteralPath $target -File)
        Assert-Package "promotion conflict $conflict must leave no owned partial output" ($remaining.Count -eq 1 -and $remaining[0].FullName -eq $sentinel)
    }
    $dirtyOutput = Join-Path $work 'dirty-checkout'
    $rejected = $false
    try { & $builder -OutputDirectory $dirtyOutput -OutputName 'fixture.zip' -RequireCleanSource }
    catch { $rejected = $_.Exception.Message -like '*clean Git checkout*' }
    Assert-Package 'clean packaging rejects an unclean checkout without writing' ($rejected -and -not (Test-Path -LiteralPath $dirtyOutput))

    $untrackedShader = Join-Path $fixture 'shaders/lib/untracked.glsl'
    [IO.File]::WriteAllText($untrackedShader, '// Accidental shader')
    $untrackedOutput = Join-Path $work 'untracked-shader'
    $rejected = $false
    try { & $builder -OutputDirectory $untrackedOutput -OutputName 'fixture.zip' }
    catch { $rejected = $_.Exception.Message -like '*Untracked shader input*' }
    finally { Remove-Item -LiteralPath $untrackedShader }
    Assert-Package 'an ignored allowed-format shader is rejected without writing' ($rejected -and -not (Test-Path -LiteralPath $untrackedOutput))

    $strayLog = Join-Path $fixture 'shaders/diagnostic.log'
    [IO.File]::WriteAllText($strayLog, 'placeholder')
    Invoke-FixtureGit @('add', '--', 'fixture/shaders/diagnostic.log')
    $strayOutput = Join-Path $work 'stray-shader-file'
    $rejected = $false
    try { & $builder -OutputDirectory $strayOutput -OutputName 'fixture.zip' }
    catch { $rejected = $_.Exception.Message -like '*outside shader allowlist*' }
    finally { Invoke-FixtureGit @('rm', '--cached', '--', 'fixture/shaders/diagnostic.log'); Remove-Item -LiteralPath $strayLog }
    Assert-Package 'a log tracked inside shaders is rejected without writing' ($rejected -and -not (Test-Path -LiteralPath $strayOutput))

    $rejected = $false
    $insideSource = Join-Path $fixture 'shaders/release-output'
    try { & $builder -OutputDirectory $insideSource -OutputName 'fixture.zip' }
    catch { $rejected = $_.Exception.Message -like '*output overlaps shaders*' }
    Assert-Package 'packaging refuses to create directories under shader source' ($rejected -and -not (Test-Path -LiteralPath $insideSource))

    $linkTarget = (New-Item -ItemType Directory -Path (Join-Path $work 'link-target')).FullName
    $linkPath = Join-Path $work 'link-directory'
    $linkType = if ($IsWindows) { 'Junction' } else { 'SymbolicLink' }
    New-Item -ItemType $linkType -Path $linkPath -Target $linkTarget | Out-Null
    $rejected = $false
    try { & $builder -OutputDirectory (Join-Path $linkPath 'blocked') -OutputName 'fixture.zip' }
    catch { $rejected = $_.Exception.Message -like '*path traverses a link*' }
    finally { [IO.Directory]::Delete($linkPath) }
    Assert-Package 'packaging refuses output redirected by a directory link' ($rejected -and -not (Test-Path -LiteralPath (Join-Path $linkTarget 'blocked')))

    $inputLink = Join-Path $fixture 'shaders/lib/foreign'
    New-Item -ItemType $linkType -Path $inputLink -Target $linkTarget | Out-Null
    $rejected = $false
    $linkInputOutput = Join-Path $work 'linked-shader-input'
    try { & $builder -OutputDirectory $linkInputOutput -OutputName 'fixture.zip' }
    catch { $rejected = $_.Exception.Message -like '*Shader input is a link*' }
    finally { [IO.Directory]::Delete($inputLink) }
    Assert-Package 'packaging refuses a directory link under shaders' ($rejected -and -not (Test-Path -LiteralPath $linkInputOutput))

    $rejected = $false
    $reservedOutput = Join-Path $work 'reserved-output'
    try { & $builder -OutputDirectory $reservedOutput -OutputName 'NUL.zip' }
    catch { $rejected = $_.Exception.Message -like '*Reserved package filename*' }
    Assert-Package 'a reserved Windows device name is rejected without writing' ($rejected -and -not (Test-Path -LiteralPath $reservedOutput))
    if ($failures.Count) { throw "Package regression failures ($($failures.Count)/$checks): $($failures -join '; ')" }
    Write-Host "Package regression tests passed: $checks checks; isolated payload/validator fixtures."
} finally {
    Set-Location -LiteralPath $originalLocation.Path
    [Environment]::CurrentDirectory = $originalDirectory
    Remove-Item Env:ZEPH_PACKAGE_FIXTURE_CONFLICT -ErrorAction SilentlyContinue
    $resolved = [IO.Path]::GetFullPath($work)
    $relative = [IO.Path]::GetRelativePath([IO.Path]::GetTempPath(), $resolved)
    if ([IO.Path]::IsPathRooted($relative) -or $relative -match '^\.\.([\\/]|$)' -or [IO.Path]::GetFileName($resolved) -notlike 'zepholume-package-tests-*') { throw 'Unsafe fixture cleanup target.' }
    if (Test-Path -LiteralPath $resolved) { Remove-Item -LiteralPath $resolved -Recurse -Force }
}
