[CmdletBinding()]
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot),
    [string]$Package,
    [ValidateSet('Source','Extracted','Zip','Historical')][string]$Mode,
    [string]$ReferenceSource,
    [ValidatePattern('^\d+\.\d+\.\d+(?:-dev\.\d+)?$')]
    [string]$ExpectedVersion = '1.1.1'
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'distribution-layout.ps1')
. (Join-Path $PSScriptRoot 'package-metadata.ps1')
if (-not $Mode) {
    # Keep the legacy -Package invocation source-bound for existing callers.
    $Mode = if ($Package) { 'Zip' } else { 'Source' }
    if ($Package -and -not $ReferenceSource) { $ReferenceSource = $Root }
}
if (($Mode -in 'Zip','Historical') -ne [bool]$Package -or
    ($ReferenceSource -and $Mode -ne 'Zip')) {
    throw 'Use -Package for Zip or Historical and -ReferenceSource only for Zip.'
}
if ($Mode -eq 'Historical' -and -not $PSBoundParameters.ContainsKey('ExpectedVersion')) {
    throw 'Historical validation requires its own -ExpectedVersion.'
}
$errors = [System.Collections.Generic.List[string]]::new()
if ($Mode -eq 'Historical') {
    # Pin the preserved distributions to their original bytes. The hashes
    # bind legacy layout and metadata without applying current source rules.
    $historicalHashes = @{
        '1.0.9' = '581835EFF195703E61293047AE05A0035A601CF356360365B89CADEF7D272613'
        '1.1.0' = '61808B6C9295E3987B0B7540E81F719658A3D224B471073CC55525EC0D55F158'
        '1.1.1-dev.1' = '9E31FD4BE9D13C7A2EB9152AF09E72FF87D0E6FEC9656D731B0E5388C8E50510'
        '1.1.1-dev.2' = 'EC2F566A82100080471B3BE8EF97F0391FF662E142969A0BDFB2124AEBBF3ADA'
        '1.1.1-dev.3' = 'A831183DADA91AB65182624B28571943E98C2B8C09D7A9DF7E8115A8033CC4DE'
    }
    if (-not $historicalHashes.ContainsKey($ExpectedVersion)) { throw "No historical contract for $ExpectedVersion." }
    $actualHash = (Get-FileHash -LiteralPath $Package -Algorithm SHA256).Hash
    if ($actualHash -cne $historicalHashes[$ExpectedVersion]) { throw "Historical SHA-256 mismatch for $ExpectedVersion." }
    Write-Host "Historical V$ExpectedVersion passed: $actualHash"
    return
}
if ($Mode -eq 'Zip') {
    $Package = (Resolve-Path -LiteralPath $Package).Path
    if ([IO.Path]::GetExtension($Package) -ine '.zip') { throw 'Package must be a ZIP file.' }
    $archive = [IO.Compression.ZipFile]::OpenRead($Package)
    $temp = $null
    try {
        Assert-ZephZipLayout $archive $errors
        if ($errors.Count) { throw ($errors -join [Environment]::NewLine) }
        $temp = [IO.Directory]::CreateTempSubdirectory('zeph-validated-').FullName
        Expand-ZephDistribution $archive $temp
        if ($ReferenceSource) {
            $reference = (Resolve-Path -LiteralPath $ReferenceSource).Path
            $files = [Collections.Generic.Dictionary[string,string]]::new([StringComparer]::Ordinal)
            foreach ($item in Get-ChildItem -LiteralPath (Join-Path $reference 'shaders') -Recurse -File) {
                $files.Add([IO.Path]::GetRelativePath($reference,$item.FullName).Replace('\','/'), $item.FullName)
            }
            foreach ($name in 'README.md','CHANGELOG.md','THIRD_PARTY_NOTICES.md') { $files.Add($name,(Join-Path $reference $name)) }
            foreach ($name in 'LICENSE','NOTICE') { $files.Add($name,(Join-Path (Split-Path -Parent $reference) $name)) }
            foreach ($entry in $archive.Entries) {
                $name = $entry.FullName
                if ($name.EndsWith('/')) { continue }
                if (-not $files.ContainsKey($name)) { throw "ZIP contains unexpected entry: $name" }
                $expected = if ($name -cin 'LICENSE','NOTICE') {
                    [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData((Get-ZephPackageMetadataBytes $files[$name])))
                } else { (Get-FileHash -LiteralPath $files[$name] -Algorithm SHA256).Hash }
                $actual = (Get-FileHash -LiteralPath (Join-Path $temp $name) -Algorithm SHA256).Hash
                if ($expected -cne $actual) { throw "ZIP entry differs from current source: $name" }
                [void]$files.Remove($name)
            }
            if ($files.Count) { throw "ZIP missing expected entry: $($files.Keys -join ', ')" }
        }
        & $PSCommandPath -Mode Extracted -Root $temp -ExpectedVersion $ExpectedVersion
        Write-Host 'ZIP distribution validation passed.'
    } finally {
        $archive.Dispose()
        if ($temp -and [IO.Path]::GetDirectoryName($temp) -eq [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetTempPath())) {
            [IO.Directory]::Delete($temp, $true)
        }
    }
    return
}

$Root = (Resolve-Path -LiteralPath $Root).Path
if ($Mode -eq 'Extracted') { Assert-ZephDistributionTree $Root }
$required = @(
    'README.md','CHANGELOG.md','THIRD_PARTY_NOTICES.md',
    'docs/ARCHITECTURE.md','docs/BASELINE_PERFORMANCE.md','docs/COMPATIBILITY_MATRIX.md','docs/GPU_COMPATIBILITY_POLICY.md','docs/KNOWN_ISSUES.md','docs/PERFORMANCE_BUDGET.md','docs/PORTABILITY_AUDIT.md','docs/RESEARCH.md','docs/RUNTIME_RESULTS.md','docs/RUNTIME_TEST_CHANGES.md','docs/SHADER_COST_REPORT.md','docs/SHADER_VARIANT_MATRIX.md','docs/SOURCE_PROVENANCE.md','docs/TESTING.md','docs/UNRESOLVED_LOADER_ISSUES.md',
    'shaders/shaders.properties','shaders/block.properties','shaders/lang/en_US.lang','shaders/lib/settings.glsl','shaders/lib/profile.glsl','shaders/lib/common.glsl','shaders/lib/color.glsl','shaders/lib/fog.glsl','shaders/lib/water.glsl','shaders/lib/vertex.glsl','shaders/lib/fragment.glsl','shaders/lib/weather_vertex.glsl','shaders/lib/weather.glsl',
    'scripts/sync-dimension-wrappers.ps1'
)
if ($Mode -eq 'Extracted') {
    $required = @($required | Where-Object { $_ -notmatch '^(docs|scripts)/' }) + @('LICENSE','NOTICE')
}
foreach ($relative in $required) {
    if (-not (Test-Path -LiteralPath (Join-Path $Root $relative) -PathType Leaf)) { $errors.Add("Missing required file: $relative") }
}
if ($errors.Count) { throw ($errors -join [Environment]::NewLine) }
$shaderRoot = Join-Path $Root 'shaders'
$rootPrograms = @(Get-ChildItem -LiteralPath $shaderRoot -File | Where-Object { $_.Extension -in '.vsh','.fsh' } | Sort-Object Name)
$programs = @(Get-ChildItem -LiteralPath $shaderRoot -Recurse -File | Where-Object { $_.Extension -in '.vsh','.fsh' })
if ($programs.Count -eq 0) { $errors.Add('No program shaders found.') }
# Legacy worldN mode ignores the root program directory as soon as any worldN
# folder exists. Require complete, mechanically derived wrapper sets so no
# dimension silently loses programs or falls back to the wrong implementation.
$dimensionWrappers = @(
    [ordered]@{ Folder='world0'; Macro=$null },
    [ordered]@{ Folder='world-1'; Macro='ZEPH_DIM_NETHER' },
    [ordered]@{ Folder='world1'; Macro='ZEPH_DIM_END' }
)
foreach ($dimension in $dimensionWrappers) {
    $directory = Join-Path $shaderRoot $dimension.Folder
    $actualNames = if (Test-Path -LiteralPath $directory) { @(Get-ChildItem -LiteralPath $directory -File | Where-Object { $_.Extension -in '.vsh','.fsh' } | ForEach-Object Name | Sort-Object) } else { @() }
    $expectedNames = @($rootPrograms.Name | Sort-Object)
    if (Compare-Object $expectedNames $actualNames) { $errors.Add("Dimension wrapper topology differs from root programs: $($dimension.Folder)") }
    foreach ($rootProgram in $rootPrograms) {
        $target = Join-Path $directory $rootProgram.Name
        if (-not (Test-Path -LiteralPath $target -PathType Leaf)) { continue }
        $rootSource = [IO.File]::ReadAllText($rootProgram.FullName).Replace("`r`n", "`n")
        $expectedSource = if ($dimension.Macro) { [regex]::Replace($rootSource, '\A(#version[^\n]*\n)', "`$1#define $($dimension.Macro)`n", 1) } else { $rootSource }
        $actualSource = [IO.File]::ReadAllText($target).Replace("`r`n", "`n")
        if ($actualSource -cne $expectedSource) { $errors.Add("Dimension wrapper differs from generated source: $($dimension.Folder)/$($rootProgram.Name)") }
    }
}
foreach ($sourceFile in (Get-ChildItem -LiteralPath $shaderRoot -Recurse -File | Where-Object { $_.Extension -in '.vsh','.fsh','.glsl','.properties','.lang' })) {
    if ([System.IO.File]::ReadAllBytes($sourceFile.FullName) -contains 0) { $errors.Add("NUL byte in shader source: $($sourceFile.FullName)") }
}

function Resolve-ZephInclude {
    param([string]$Path, [System.Collections.Generic.List[string]]$Stack)
    $fullPath = (Resolve-Path -LiteralPath $Path -ErrorAction Stop).Path
    if ($Stack.Contains($fullPath)) { throw "Include cycle: $($Stack -join ' -> ') -> $fullPath" }
    if ($Stack.Count -ge 8) { throw "Excessive include depth (maximum 8): $($Stack -join ' -> ') -> $fullPath" }
    $Stack.Add($fullPath)
    $source = Get-Content -LiteralPath $fullPath -Raw
    $source = [regex]::Replace($source, '#include\s+"([^"]+)"', {
        param($match)
        $include = $match.Groups[1].Value
        if ($include -cnotmatch '\A/(?:[A-Za-z0-9_-]+/)*[A-Za-z0-9_-]+\.glsl\z') { throw "Unsafe include path: ${fullPath}: $include" }
        $candidate = Join-Path $shaderRoot $include.TrimStart('/')
        if (-not (Test-Path -LiteralPath $candidate)) { throw "Unresolved include: ${fullPath}: $include" }
        Resolve-ZephInclude -Path $candidate -Stack $Stack
    })
    $Stack.RemoveAt($Stack.Count - 1)
    return $source
}

$includeFiles = @(Get-ChildItem -LiteralPath (Join-Path $shaderRoot 'lib') -File -Filter '*.glsl')
foreach ($includeFile in $includeFiles) {
    $includeSource = Get-Content -LiteralPath $includeFile.FullName -Raw
    if ($includeSource -notmatch '(?ms)^\s*#ifndef\s+([A-Z_][A-Z0-9_]*)\s*\r?\n\s*#define\s+\1\b') {
        $errors.Add("Missing or malformed include guard: $($includeFile.FullName)")
    }
}

# GLSL has no forward declaration for global variables.  fog.glsl's helper
# bodies consume these uniforms, so expanding it before their declarations
# causes every ordinary fragment program to fail on strict GLSL 330 compilers.
$fragmentLibrary = Join-Path $shaderRoot 'lib/fragment.glsl'
if (Test-Path -LiteralPath $fragmentLibrary) {
    $fragmentSource = Get-Content -LiteralPath $fragmentLibrary -Raw
    $fogInclude = $fragmentSource.IndexOf('#include "/lib/fog.glsl"', [System.StringComparison]::Ordinal)
    $fogUniform = $fragmentSource.IndexOf('uniform vec3 fogColor;', [System.StringComparison]::Ordinal)
    if ($fogInclude -lt 0 -or $fogUniform -lt 0 -or $fogInclude -lt $fogUniform) {
        $errors.Add("Fog helper include must follow its fog uniform declarations: $fragmentLibrary")
    }
    if ($fragmentSource -notmatch '(?m)^\s*uniform\s+sampler2D\s+lightmap\s*;') {
        $errors.Add("Generic fragment path must declare the loader lightmap sampler: $fragmentLibrary")
    }
    if ($fragmentSource -notmatch 'vec3\s+irradiance\s*=\s*texture2D\s*\(\s*lightmap\s*,\s*zephLightCoord\s*\)\.rgb\s*;' -or $fragmentSource -notmatch 'source\.rgb\s*\*=\s*irradiance\s*;') {
        $errors.Add("Generic fragment path must apply per-surface lightmap irradiance before grading: $fragmentLibrary")
    }
    if ($fragmentSource -notmatch '#ifdef\s+ZEPH_LIGHTMAP_LIT_PROGRAM') {
        $errors.Add("Generic fragment path must gate the loader lightmap sampler to lit programs: $fragmentLibrary")
    }
    if ($fragmentSource -notmatch 'if\s*\(\s*zephIsWater\s*>\s*0\.5\s*\)\s*\{[^}]*\blinear\s*=\s*zephWaterSurfaceLinear') {
        $errors.Add("Translucent terrain must gate water shading by the classified water material: $fragmentLibrary")
    }
}

# Falling precipitation owns a small lit route and must preserve vanilla alpha.
$weatherLibrary = Join-Path $shaderRoot 'lib/weather.glsl'
if (Test-Path -LiteralPath $weatherLibrary) {
    $weatherSource = Get-Content -LiteralPath $weatherLibrary -Raw
    $appliesLightmap = ($weatherSource -match 'source\.rgb\s*\*=\s*texture2D\s*\(\s*lightmap\s*,\s*zephLightCoord\s*\)\.rgb\s*;') -or
        (($weatherSource -match 'vec3\s+lm\s*=\s*texture2D\s*\(\s*lightmap\s*,\s*zephLightCoord\s*\)\.rgb\s*;') -and
         ($weatherSource -match 'source\.rgb\s*\*=\s*lm\s*;'))
    if ($weatherSource -notmatch '(?m)^\s*uniform\s+sampler2D\s+lightmap\s*;' -or -not $appliesLightmap) {
        $errors.Add('Precipitation must apply the loader lightmap to RGB.')
    }
    if ($weatherSource -notmatch 'gl_FragData\s*\[\s*0\s*\]\s*=\s*vec4\([^;]*clamp\(source\.a,\s*0\.0,\s*1\.0\)\s*\)\s*;') {
        $errors.Add('Precipitation must preserve texture times vertex alpha.')
    }
}

# Minecraft's unlit gbuffers paths (world border, unlit particles, glint,
# and debug/leash) must not inherit the terrain lightmap multiplication.
# Hands, including the hand_water fallback, do receive per-surface lightmap.
# Keep this source-derived routing table explicit so a new shared-program use
# cannot silently change which geometry receives per-surface irradiance.
$expectedLightmapBasenames = @('gbuffers_block.fsh','gbuffers_damagedblock.fsh','gbuffers_entities.fsh','gbuffers_hand.fsh','gbuffers_terrain.fsh','gbuffers_textured_lit.fsh','gbuffers_water.fsh')
foreach ($fragmentProgram in (Get-ChildItem -LiteralPath $shaderRoot -Recurse -File -Filter '*.fsh')) {
    $relative = $fragmentProgram.FullName.Substring($shaderRoot.Length + 1).Replace('\','/')
    $wrapperSource = Get-Content -LiteralPath $fragmentProgram.FullName -Raw
    if ($fragmentProgram.Name -eq 'gbuffers_weather.fsh' -and $wrapperSource -notmatch '(?m)^\s*#include\s+"/lib/weather\.glsl"\s*$') {
        $errors.Add("Precipitation must use the dedicated weather fragment route: $relative")
    }
    $declaresLightmap = $wrapperSource -match '(?m)^\s*#define\s+ZEPH_LIGHTMAP_LIT_PROGRAM\s*$'
    $shouldDeclareLightmap = $expectedLightmapBasenames -contains $fragmentProgram.Name
    if ($declaresLightmap -ne $shouldDeclareLightmap) {
        $expectedDescription = if ($shouldDeclareLightmap) { 'must' } else { 'must not' }
        $errors.Add("Lightmap routing: $relative $expectedDescription declare ZEPH_LIGHTMAP_LIT_PROGRAM.")
    }
    if ($declaresLightmap -and $wrapperSource.IndexOf('#define ZEPH_LIGHTMAP_LIT_PROGRAM', [StringComparison]::Ordinal) -gt $wrapperSource.IndexOf('#include "/lib/fragment.glsl"', [StringComparison]::Ordinal)) {
        $errors.Add("Lightmap routing marker must precede the shared fragment include: $relative")
    }
}

$vertexLibrary = Get-Content -LiteralPath (Join-Path $shaderRoot 'lib/vertex.glsl') -Raw
$skyVertexLibrary = Get-Content -LiteralPath (Join-Path $shaderRoot 'lib/sky_vertex.glsl') -Raw
$cloudVertexLibrary = Get-Content -LiteralPath (Join-Path $shaderRoot 'lib/cloud_vertex.glsl') -Raw
foreach ($entry in @(@{Name='generic';Source=$vertexLibrary},@{Name='sky';Source=$skyVertexLibrary},@{Name='cloud';Source=$cloudVertexLibrary})) {
    if ($entry.Source -notmatch 'gl_TextureMatrix\s*\[\s*0\s*\]\s*\*\s*gl_MultiTexCoord0') { $errors.Add("$($entry.Name) texture coordinates must apply gl_TextureMatrix[0].") }
}
if ($vertexLibrary -notmatch '(?m)^\s*flat\s+varying\s+float\s+zephIsWater\s*;' -or $fragmentSource -notmatch '(?m)^\s*flat\s+varying\s+float\s+zephIsWater\s*;') {
    $errors.Add('Water material classification must use flat interpolation in both shader stages.')
}
$blockProperties = Get-Content -LiteralPath (Join-Path $shaderRoot 'block.properties') -Raw
if ($blockProperties -notmatch '(?m)^block\.10001\s*=\s*minecraft:water\s*$') { $errors.Add('block.properties must map pack-local material 10001 only to minecraft:water.') }
if ($vertexLibrary -notmatch 'mc_Entity\.x\s*-\s*10001\.0' -or $vertexLibrary -notmatch 'if\s*\(\s*zephIsWater\s*>\s*0\.5\s*\)') { $errors.Add('Water vertex displacement must be gated by the classified water material.') }
$fogLibrary = Get-Content -LiteralPath (Join-Path $shaderRoot 'lib/fog.glsl') -Raw
if ($fogLibrary -notmatch 'isEyeInWater\s*>=\s*2' -or $fogLibrary -notmatch 'isEyeInWater\s*>=\s*1') { $errors.Add('Immersed media must preserve the loader fog colour and distance route.') }
$skyFragmentLibrary = Get-Content -LiteralPath (Join-Path $shaderRoot 'lib/sky_fragment.glsl') -Raw
if ($skyFragmentLibrary -notmatch 'skyDir\s*=\s*zephSafeNormalize\s*\(\s*zephSkyViewPosition\s*\)') { $errors.Add('Interpolated sky direction must be normalized in the fragment stage.') }

$resolved = @{}
foreach ($shader in $programs) {
    $raw = Get-Content -LiteralPath $shader.FullName -Raw
    $first = (Get-Content -LiteralPath $shader.FullName -TotalCount 1)
    if ($first -notmatch '^#version 330 compatibility$') { $errors.Add("Invalid version declaration: $($shader.FullName)") }
    if ($raw.Trim().Length -eq 0) { $errors.Add("Empty shader: $($shader.FullName)") }
    if ($raw -match '(?m)^\s*#define\s+#') { $errors.Add("Malformed preprocessor definition: $($shader.FullName)") }
    if ($raw -match '(?m)^\s*#define\s+(?![A-Za-z_]\w*(?:\s|$))') { $errors.Add("Malformed preprocessor definition: $($shader.FullName)") }
    if ($raw -match '(?mi)^\s*#extension\b') { $errors.Add("Extensions are not permitted by the GLSL 330 portability floor: $($shader.FullName)") }
    if ($raw -match '\b(?:imageLoad|imageStore|imageAtomic|atomic\w*|textureGather|texelFetch|barrier|memoryBarrier|subgroup\w*)\s*\(') { $errors.Add("Post-GLSL-330 feature: $($shader.FullName)") }
    if ($raw -match '(?m)^\s*precision\s+(?:lowp|mediump|highp)\b') { $errors.Add("Desktop precision qualifier is not permitted: $($shader.FullName)") }
    if ($raw -match '(?i)\bsqrt\s*\(\s*-\s*\d') { $errors.Add("Constant negative sqrt input: $($shader.FullName)") }
    if ($raw -match '(?i)\bpow\s*\(\s*0(?:\.0*)?\s*,\s*0(?:\.0*)?\s*\)') { $errors.Add("Undefined pow(0,0): $($shader.FullName)") }
    if ($raw -match '/\s*0(?:\.0*)?\b') { $errors.Add("Literal division by zero: $($shader.FullName)") }
    if ($raw -match '\bMC_GL_(?:VENDOR|RENDERER)_[A-Z_]+\b' -and $raw -notmatch 'ZEPH_VENDOR_WORKAROUND') { $errors.Add("Vendor-specific code lacks ZEPH_VENDOR_WORKAROUND documentation marker: $($shader.FullName)") }
    $peerExtension = if ($shader.Extension -eq '.vsh') { '.fsh' } else { '.vsh' }
    $peer = [System.IO.Path]::ChangeExtension($shader.FullName, $peerExtension)
    if (-not (Test-Path -LiteralPath $peer)) { $errors.Add("Missing program pair: $($shader.FullName)") }
    try { $resolved[$shader.FullName] = Resolve-ZephInclude -Path $shader.FullName -Stack ([System.Collections.Generic.List[string]]::new()) } catch { $errors.Add($_.Exception.Message) }
}

foreach ($shaderPath in $resolved.Keys) {
    $macroNames = @([regex]::Matches($resolved[$shaderPath], '(?m)^\s*#define\s+([A-Za-z_]\w*)') | ForEach-Object { $_.Groups[1].Value })
    foreach ($macro in ($macroNames | Group-Object | Where-Object { $_.Count -gt 1 -and $_.Name -notmatch '^ZEPH_(?:PROFILE_BASE|EFFECTIVE)_' })) { $errors.Add("Duplicated preprocessor definition: ${shaderPath}: $($macro.Name)") }
}

foreach ($vertex in $programs | Where-Object Extension -eq '.vsh') {
    $fragmentPath = [System.IO.Path]::ChangeExtension($vertex.FullName, '.fsh')
    if (-not $resolved.ContainsKey($vertex.FullName) -or -not $resolved.ContainsKey($fragmentPath)) { continue }
    foreach ($stage in @($vertex.FullName, $fragmentPath)) {
        if ($resolved[$stage] -notmatch '(?m)\bvoid\s+main\s*\(') { $errors.Add("Missing main entry point: $stage") }
    }
    $vertexVaryings = @([regex]::Matches($resolved[$vertex.FullName], '(?m)^\s*((?:flat\s+)?varying)\s+([A-Za-z_][\w]*)\s+([A-Za-z_]\w*)\s*;') | ForEach-Object { "$($_.Groups[1].Value) $($_.Groups[2].Value) $($_.Groups[3].Value)" } | Sort-Object -Unique)
    $fragmentVaryings = @([regex]::Matches($resolved[$fragmentPath], '(?m)^\s*((?:flat\s+)?varying)\s+([A-Za-z_][\w]*)\s+([A-Za-z_]\w*)\s*;') | ForEach-Object { "$($_.Groups[1].Value) $($_.Groups[2].Value) $($_.Groups[3].Value)" } | Sort-Object -Unique)
    if ((Compare-Object $vertexVaryings $fragmentVaryings)) { $errors.Add("Vertex/fragment varying mismatch: $($vertex.FullName)") }
    if ($resolved[$fragmentPath] -match 'gl_FragData\s*\[\s*[1-9]') { $errors.Add("Unexpected extra colour attachment: $fragmentPath") }
    if ($resolved[$fragmentPath] -notmatch 'gl_FragData\s*\[\s*0\s*\]') { $errors.Add("No main colour output: $fragmentPath") }
    if ($resolved[$fragmentPath] -notmatch '(?s)gl_FragData\s*\[\s*0\s*\]\s*=\s*vec4\s*\(.*?,\s*clamp\s*\(\s*source\.a\s*,\s*0\.0\s*,\s*1\.0\s*\)\s*\)') { $errors.Add("Main colour output must preserve clamped source alpha: $fragmentPath") }
}

foreach ($pattern in @('*.csh','*.gsh','*.tcs','*.tes')) { foreach ($file in Get-ChildItem -LiteralPath $shaderRoot -Recurse -File -Filter $pattern) { $errors.Add("Forbidden high-cost stage: $($file.FullName)") } }
foreach ($file in $programs) { if ($file.BaseName -match '^(?:composite|deferred|shadow)(?:\d+)?$') { $errors.Add("Forbidden render-program family: $($file.FullName)") } }
$settings = Get-Content -LiteralPath (Join-Path $shaderRoot 'lib/settings.glsl') -Raw
$properties = Get-Content -LiteralPath (Join-Path $shaderRoot 'shaders.properties') -Raw
$lang = Get-Content -LiteralPath (Join-Path $shaderRoot 'lang/en_US.lang') -Raw
$readme = Get-Content -LiteralPath (Join-Path $Root 'README.md') -Raw
$changelog = Get-Content -LiteralPath (Join-Path $Root 'CHANGELOG.md') -Raw
foreach ($staleVersion in @('0.1.0-dev','0.2.0-dev')) {
    if ($properties -match [regex]::Escape($staleVersion) -or $readme -match [regex]::Escape($staleVersion) -or $changelog -match [regex]::Escape($staleVersion)) {
        $errors.Add("Stale development version remains in release-facing metadata: $staleVersion")
    }
}
if ($ExpectedVersion -eq '1.1.0-dev.5') {
if ($properties -cnotmatch '\A# Zepholume Shaders V1\.1\.0-dev\.5\. ') { $errors.Add('Shader properties must identify the V1.1.0-dev.5 payload.') }
if ($changelog -cnotmatch '(?m)\A# Changelog\s+## 1\.1\.0-dev\.5 â€” unreleased(?: \d{4}-\d{2}-\d{2})?\r?$') { $errors.Add('Changelog must lead with the unreleased V1.1.0-dev.5 heading.') }
if ($changelog -notmatch '(?m)^## 1\.1\.0-dev\.2 â€” unreleased(?: \d{4}-\d{2}-\d{2})?\r?$') { $errors.Add('Changelog must retain the V1.1.0-dev.2 heading.') }
if ($changelog -notmatch '(?m)^## 1\.1\.0-dev\.1 â€” unreleased(?: \d{4}-\d{2}-\d{2})?\r?$') { $errors.Add('Changelog must retain the V1.1.0-dev.1 heading.') }
if ($changelog -notmatch '(?m)^## 1\.0\.9 â€” released(?: \d{4}-\d{2}-\d{2})?\r?$') { $errors.Add('Changelog must contain the V1.0.9 released heading.') }
if ($changelog -notmatch '(?m)^## 1\.0\.7 .+released') { $errors.Add('Changelog must contain the V1.0.7 released heading.') }
if ($changelog -notmatch '(?m)^## 1\.0\.6 .+released') { $errors.Add('Changelog must contain the V1.0.6 released heading.') }
if ($changelog -notmatch '(?m)^## 1\.0\.4 .+released') { $errors.Add('Changelog must contain the V1.0.4 released heading.') }
if ($changelog -notmatch '(?m)^## 1\.0\.5-dev .+unreleased') { $errors.Add('Changelog must contain the V1.0.5 development heading.') }
if ($changelog -notmatch '(?m)^## 1\.0\.6-dev-phase3 .+unreleased') { $errors.Add('Changelog must contain the V1.0.6 Phase 3 development heading.') }
if ($readme -cnotmatch '\*\*Zepholume Shaders V1\.1\.0-dev\.5\*\*' -or $readme -cnotmatch '`Zepholume-Shaders-1\.1\.0-dev\.5\.zip`') { $errors.Add('README must identify Zepholume Shaders V1.1.0-dev.5 and its candidate ZIP.') }
} else {
$versionPattern = [regex]::Escape($ExpectedVersion)
if ($properties -cnotmatch "\A# Zepholume Shaders V$versionPattern\. ") { $errors.Add("Shader properties must identify V$ExpectedVersion.") }
if ($readme -cnotmatch "(?m)^# Zepholume Shaders V$versionPattern\s*$") { $errors.Add("README must identify V$ExpectedVersion in its heading.") }
if ($changelog -cnotmatch "(?m)^# Zepholume Shaders V$versionPattern\s*$") { $errors.Add("Changelog must identify V$ExpectedVersion in its heading.") }
}
$definitions = @{}
foreach ($m in [regex]::Matches($settings, '(?m)^#define\s+(ZEPH_[A-Z_]+)\s+(\d+)\s*//\s*\[([^\]]+)\]')) { $definitions[$m.Groups[1].Value] = @($m.Groups[3].Value -split '\s+' | ForEach-Object {[int]$_}) }
$options = @([regex]::Matches($properties, 'ZEPH_[A-Z_]+') | ForEach-Object Value | Sort-Object -Unique)
foreach ($option in $options) {
    if (-not $definitions.ContainsKey($option)) { $errors.Add("Property references undefined or unconstrained option: $option"); continue }
    if ($lang -notmatch "(?m)^option\.$option=") { $errors.Add("Missing language label: $option") }
    if ($lang -notmatch "(?m)^option\.$option\.comment=\S") { $errors.Add("Missing Iris-compatible language tooltip: $option") }
}
$profileMatches = [regex]::Matches($properties, '(?m)^profile\.([^\s=]+)\s*=\s*(.+)$')
$requiredProfiles = @('Potato','Low','Balanced','High','Ultra')
$actualProfiles = @($profileMatches | ForEach-Object { $_.Groups[1].Value })
if (($actualProfiles.Count -ne $requiredProfiles.Count) -or (Compare-Object $actualProfiles $requiredProfiles -CaseSensitive)) {
    $errors.Add("Expected exactly five profiles (Potato, Low, Balanced, High, Ultra); found: $($actualProfiles -join ', ')")
}
if ($properties -notmatch '(?m)^screen\s*=\s*[^\r\n]*<profile>(?:\s|$)') { $errors.Add('Main settings screen must expose <profile>.') }
foreach ($profile in $profileMatches) {
    $seenAssignments = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($assignment in $profile.Groups[2].Value.Trim() -split '\s+') {
        if ($assignment -notmatch '^(ZEPH_[A-Z_]+):(\d+)$') { $errors.Add("Invalid profile assignment in $($profile.Groups[1].Value): $assignment"); continue }
        $name,$value = $Matches[1],[int]$Matches[2]
        if (-not $seenAssignments.Add($name)) { $errors.Add("Duplicate profile assignment in $($profile.Groups[1].Value): $name") }
        if (-not $definitions.ContainsKey($name)) { $errors.Add("Profile references unknown option: $name"); continue }
        if ($definitions[$name] -notcontains $value) { $errors.Add("Profile value outside declared range: ${name}:$value") }
    }
}
foreach ($profileName in $requiredProfiles) {
    if ($properties -notmatch "(?m)^profile\.$profileName\s*=") { $errors.Add("Missing required profile: $profileName") }
    if ($lang -notmatch "(?m)^profile\.$profileName=") { $errors.Add("Missing language label for required profile: $profileName") }
}
$profileConfig = Get-Content -LiteralPath (Join-Path $shaderRoot 'lib/profile.glsl') -Raw
$matrix = @{}
foreach ($entry in [regex]::Matches($profileConfig, '(?m)^#define\s+ZEPH_PROFILE_(POTATO|LOW|BALANCED|HIGH|ULTRA)_(TIER|[A-Z_]+)\s+(\d+)\s*$')) {
    $profileName = (Get-Culture).TextInfo.ToTitleCase($entry.Groups[1].Value.ToLowerInvariant())
    $option = if ($entry.Groups[2].Value -eq 'TIER') { 'ZEPH_PROFILE_TIER' } else { 'ZEPH_' + $entry.Groups[2].Value }
    if (-not $matrix.ContainsKey($profileName)) { $matrix[$profileName] = @{} }
    $matrix[$profileName][$option] = [int]$entry.Groups[3].Value
}
foreach ($profileName in $requiredProfiles) {
    if (-not $matrix.ContainsKey($profileName)) { $errors.Add("Profile matrix is missing: $profileName"); continue }
    $propertyMatch = [regex]::Match($properties, "(?m)^profile\.$profileName\s*=\s*(.+)$")
    if (-not $propertyMatch.Success) { continue }
    $actual = @{}
    foreach ($assignment in $propertyMatch.Groups[1].Value.Trim() -split '\s+') { if ($assignment -match '^(ZEPH_[A-Z_]+):(\d+)$') { $actual[$Matches[1]] = [int]$Matches[2] } }
    if (($actual.Count -ne $matrix[$profileName].Count) -or (Compare-Object ($actual.GetEnumerator() | ForEach-Object { "$($_.Key):$($_.Value)" } | Sort-Object) ($matrix[$profileName].GetEnumerator() | ForEach-Object { "$($_.Key):$($_.Value)" } | Sort-Object))) { $errors.Add("Profile does not match authoritative matrix: $profileName") }
}
$balanced = $matrix['Balanced']
foreach ($option in $definitions.Keys) {
    $defaultMatch = [regex]::Match($settings, "(?m)^#define\s+$option\s+(\d+)\s*//")
    if (-not $defaultMatch.Success) { $errors.Add("Missing numeric source default for profile option: $option"); continue }
    if ($balanced[$option] -ne [int]$defaultMatch.Groups[1].Value) { $errors.Add("Source default must match Balanced profile: $option") }
}
if ($properties -match '(?m)^(?:RENDERTARGETS|DRAWBUFFERS)\s*=.*[1-9]') { $errors.Add('Properties request an extra colour attachment.') }
$invalid = Get-ChildItem -LiteralPath $Root -Recurse -File | Where-Object { $_.Name -match '\.(tmp|bak|log)$' -and $_.FullName -notmatch '[\\/](?:dist|artifacts|runtime|tools)[\\/]' }
foreach ($file in $invalid) { $errors.Add("Temporary file would be packaged: $($file.FullName)") }
if ($errors.Count -gt 0) { throw ($errors -join [Environment]::NewLine) }
Write-Host "Structural validation passed: $($programs.Count) program files checked; includes, entry points, pair interfaces, profiles, and colour-target policy checked."
