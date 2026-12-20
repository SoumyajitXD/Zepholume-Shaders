[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$validator = Join-Path $root 'scripts/validate.ps1'
$pwsh = (Get-Process -Id $PID).Path
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('zeph-metadata-' + [guid]::NewGuid().ToString('N'))
try {
    New-Item -ItemType Directory -Path $fixture | Out-Null
    foreach ($item in @('shaders','docs','scripts','README.md','CHANGELOG.md','THIRD_PARTY_NOTICES.md')) {
        Copy-Item -LiteralPath (Join-Path $root $item) -Destination $fixture -Recurse
    }
    function Check([string]$Version, [bool]$Expected, [string]$Diagnostic) {
        $output = & $pwsh -NoLogo -NoProfile -File $validator -Root $fixture -ExpectedVersion $Version 2>&1 | Out-String
        $success = $LASTEXITCODE -eq 0
        if ($success -ne $Expected -or ($Diagnostic -and $output -notmatch [regex]::Escape($Diagnostic))) { throw "Unexpected validator result for $Version : $output" }
    }
    Check '1.1.1' $true ''
    Check '1.1.0' $false 'Shader properties must identify V1.1.0.'
    $readme = Join-Path $fixture 'README.md'
    $text = [IO.File]::ReadAllText($readme).Replace('Zepholume Shaders V1.1.1','Zepholume Shaders V1.1.1-dev.999')
    [IO.File]::WriteAllText($readme, $text, [Text.UTF8Encoding]::new($false))
    Check '1.1.1' $false 'README must identify V1.1.1'
    [IO.File]::WriteAllText($readme, $text.Replace('Zepholume Shaders V1.1.1-dev.999','Zepholume Shaders V1.1.1'), [Text.UTF8Encoding]::new($false))
    $common = Join-Path $fixture 'shaders/lib/common.glsl'
    [IO.File]::AppendAllText($common, "`n#include `"/../outside.glsl`"`n")
    Check '1.1.1' $false 'Unsafe include path:'
    Write-Host 'Metadata and include tests passed: matching source, wrong expectation, mismatched README, and traversal include.'
} finally {
    if (Test-Path -LiteralPath $fixture) { Remove-Item -LiteralPath $fixture -Recurse -Force }
}
