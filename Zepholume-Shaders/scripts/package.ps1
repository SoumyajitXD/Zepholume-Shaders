[CmdletBinding()]
param(
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._-]*\.zip$')]
    [string]$OutputName = 'Zepholume-Shaders-1.1.1.zip',
    [string]$OutputDirectory,
    [switch]$RequireCleanSource
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'package-metadata.ps1')
$root = Split-Path -Parent $PSScriptRoot
$gitRoot = Split-Path -Parent $root
$shaderRoot = Join-Path $root 'shaders'
$git = Get-Command -Name git -CommandType Application -ErrorAction Stop | Select-Object -First 1 -ExpandProperty Source

function Assert-PackagePathIsUnlinked([string]$Path) {
    $cursor = $Path
    while ($cursor) {
        $item = Get-Item -LiteralPath $cursor -Force -ErrorAction SilentlyContinue
        if ($item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Package path traverses a link: $cursor"
        }
        $parent = [IO.Directory]::GetParent($cursor)
        $cursor = if ($parent) { $parent.FullName }
    }
}

if ($OutputName -match '^(?:CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])\.') {
    throw "Reserved package filename: $OutputName"
}
$dist = if ($OutputDirectory) {
    $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
} else { Join-Path $root 'dist' }
$dist = [IO.Path]::GetFullPath($dist)
$relativeOutput = [IO.Path]::GetRelativePath($shaderRoot, $dist)
if ((-not [IO.Path]::IsPathRooted($relativeOutput) -and $relativeOutput -notmatch '^\.\.([\\/]|$)') -or
    $dist -match '(^|[\\/])\.git([\\/]|$)') {
    throw "Package output overlaps shaders or Git metadata: $dist"
}
Assert-PackagePathIsUnlinked $dist
$zip = Join-Path $dist $OutputName
$hash = "$zip.sha256"
$manifest = "$zip.manifest.json"
foreach ($destination in @($zip, $hash, $manifest)) {
    if (Get-Item -LiteralPath $destination -Force -ErrorAction SilentlyContinue) {
        throw "Refusing to overwrite an existing package or sidecar: $destination"
    }
}

$topLevel = & $git -C $gitRoot rev-parse --show-toplevel
if ($LASTEXITCODE -ne 0 -or [IO.Path]::GetFullPath($topLevel) -ne $gitRoot) {
    throw "Packaging requires the Zepholume Git checkout root: $gitRoot"
}
$revision = & $git -C $gitRoot rev-parse HEAD
if ($LASTEXITCODE -ne 0) { throw 'Could not identify the package Git revision.' }
$sourceStatus = @(& $git --no-optional-locks -C $gitRoot status --porcelain=v1 --untracked-files=all)
if ($LASTEXITCODE -ne 0) { throw 'Could not identify the package source state.' }
$sourceState = if ($sourceStatus.Count) { 'dirty' } else { 'clean' }
if ($RequireCleanSource -and $sourceState -ne 'clean') {
    throw 'A clean Git checkout is required for this package.'
}

$packDirectory = Split-Path -Leaf $root
$tracked = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
$trackedFiles = & $git -C $gitRoot ls-files --cached -- LICENSE NOTICE "$packDirectory/README.md" "$packDirectory/CHANGELOG.md" "$packDirectory/THIRD_PARTY_NOTICES.md" "$packDirectory/shaders"
if ($LASTEXITCODE -ne 0) { throw 'Could not inventory Git-tracked package inputs.' }
foreach ($filePath in $trackedFiles) { [void]$tracked.Add($filePath) }

# Enumerate only known directories, and reject stray files before invoking the
# validator. Check Git tracking as well, since ignored files can use valid names.
$shaderDirectories = @('shaders', 'shaders/lib', 'shaders/lang', 'shaders/world-1', 'shaders/world0', 'shaders/world1')
$shaderPathPattern = '\Ashaders/(?:(?:world(?:-1|0|1)/)?gbuffers_[a-z0-9_]+\.(?:vsh|fsh)|lib/[a-z0-9_]+\.glsl|lang/[a-z]{2}_[A-Z]{2}\.lang|(?:block|shaders)\.properties)\z'
$byPath = [System.Collections.Generic.SortedDictionary[string,IO.FileInfo]]::new([StringComparer]::Ordinal)
Assert-PackagePathIsUnlinked $shaderRoot
foreach ($directory in $shaderDirectories) {
    $sourceDirectory = Join-Path $root $directory
    if (-not (Test-Path -LiteralPath $sourceDirectory -PathType Container)) { continue }
    foreach ($item in Get-ChildItem -LiteralPath $sourceDirectory -Force) {
        $archivePath = "$directory/$($item.Name)"
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Shader input is a link: $archivePath"
        }
        if ($item.PSIsContainer) {
            if ($archivePath -cnotin $shaderDirectories) { throw "Directory outside shader allowlist: $archivePath" }
            continue
        }
        if ($archivePath -cnotmatch $shaderPathPattern) { throw "File outside shader allowlist: $archivePath" }
        if (-not $tracked.Remove("$packDirectory/$archivePath")) { throw "Untracked shader input: $archivePath" }
        $byPath.Add($archivePath, $item)
    }
}
foreach ($name in @('README.md', 'CHANGELOG.md', 'THIRD_PARTY_NOTICES.md', 'LICENSE', 'NOTICE')) {
    $repositoryPath = if ($name -in @('LICENSE', 'NOTICE')) { $name } else { "$packDirectory/$name" }
    if (-not $tracked.Remove($repositoryPath)) { throw "Untracked package input: $repositoryPath" }
    $file = Get-Item -LiteralPath (Join-Path $gitRoot $repositoryPath) -Force
    if ($file.PSIsContainer -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Package input is not a regular file: $repositoryPath"
    }
    $byPath.Add($name, $file)
}
if ($tracked.Count) { throw 'Tracked package inputs are missing from the checked-out source tree.' }

& (Join-Path $PSScriptRoot 'validate.ps1')
if (-not $?) { throw 'Validation failed; package was not created.' }

[void][IO.Directory]::CreateDirectory($dist)
$stagingZip = Join-Path $dist ('.' + [IO.Path]::GetFileNameWithoutExtension($OutputName) + '.staging-' + [guid]::NewGuid().ToString('N') + '.zip')
$stagingHash = "$stagingZip.sha256"
$stagingManifest = "$stagingZip.manifest.json"
$staged = [System.Collections.Generic.List[string]]::new()
$promoted = [System.Collections.Generic.List[string]]::new()
$entryHashes = [System.Collections.Generic.List[object]]::new()

try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archiveStream = [IO.File]::Open($stagingZip, [IO.FileMode]::CreateNew, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
    $staged.Add($stagingZip)
    try {
        $archive = [IO.Compression.ZipArchive]::new($archiveStream, [IO.Compression.ZipArchiveMode]::Create, $true)
        try {
            foreach ($file in $byPath.GetEnumerator()) {
                $bytes = if ($file.Key -cin @('LICENSE','NOTICE')) {
                    Get-ZephPackageMetadataBytes $file.Value.FullName
                } else { [IO.File]::ReadAllBytes($file.Value.FullName) }
                $entry = $archive.CreateEntry($file.Key, [IO.Compression.CompressionLevel]::Optimal)
                $entry.LastWriteTime = [DateTimeOffset]::new(1980, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
                $entryStream = $entry.Open()
                try { $entryStream.Write($bytes, 0, $bytes.Length) }
                finally { $entryStream.Dispose() }
                $entryHashes.Add([ordered]@{
                    path = $file.Key
                    sha256 = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
                })
            }
        } finally { $archive.Dispose() }
    } finally { $archiveStream.Dispose() }

    & (Join-Path $PSScriptRoot 'validate.ps1') -Mode Zip -Package $stagingZip -ReferenceSource $root
    if (-not $?) { throw 'Created ZIP did not pass package validation.' }
    $currentRevision = & $git -C $gitRoot rev-parse HEAD
    if ($LASTEXITCODE -ne 0 -or $revision -cne $currentRevision) {
        throw 'Git revision changed during packaging; retry from a stable checkout.'
    }
    if ($RequireCleanSource) {
        $currentStatus = @(& $git --no-optional-locks -C $gitRoot status --porcelain=v1 --untracked-files=all)
        if ($LASTEXITCODE -ne 0 -or $currentStatus.Count) {
            throw 'Git checkout changed during packaging or the output directory is unignored.'
        }
    }
    $sum = (Get-FileHash -LiteralPath $stagingZip -Algorithm SHA256).Hash
    $buildManifest = [ordered]@{
        schemaVersion = 1
        archive = $OutputName
        archiveSha256 = $sum
        commit = $revision
        sourceState = $sourceState
        validator = 'scripts/validate.ps1 and scripts/validate.ps1 -Package passed'
        buildConfiguration = [ordered]@{ compression = 'Optimal'; entryTimestampUtc = '1980-01-01T00:00:00Z'; ordering = 'ordinal source path'; rootLicenseAndNoticeLineEnding = 'CRLF' }
        entries = $entryHashes.ToArray()
    }

    $sidecars = [ordered]@{
        $stagingHash = "$sum  $OutputName"
        $stagingManifest = $buildManifest | ConvertTo-Json -Depth 6
    }
    foreach ($sidecar in $sidecars.GetEnumerator()) {
        $text = [Text.Encoding]::UTF8.GetBytes($sidecar.Value + [char]10)
        $stream = [IO.File]::Open($sidecar.Key, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
        $staged.Add($sidecar.Key)
        try { $stream.Write($text, 0, $text.Length) }
        finally { $stream.Dispose() }
    }
    # Keep non-overwriting promotion and the manifest completion marker.
    foreach ($file in @(@($stagingZip, $zip), @($stagingHash, $hash), @($stagingManifest, $manifest))) {
        [IO.File]::Move($file[0], $file[1])
        $promoted.Add($file[1])
    }
} catch {
    foreach ($owned in $promoted) { Remove-Item -LiteralPath $owned -Force -ErrorAction SilentlyContinue }
    throw
} finally {
    foreach ($owned in $staged) { Remove-Item -LiteralPath $owned -Force -ErrorAction SilentlyContinue }
}
Write-Host "Created: $zip"
Write-Host "SHA-256: $sum"
Write-Host "ZIP entries: $($byPath.Count)"
