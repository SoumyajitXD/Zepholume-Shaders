# Reproduce Operation Prism offline

Run from the tracked `Zepholume-Shaders` pack directory with PowerShell 7.7.0 and Python 3.14.6. The standalone Java patcher uses Temurin 25.0.4.1. Use the installed Windows Intel UHD Graphics 730 driver build 32.0.101.7085 for matched timing. Glslang 16.4.0 reports build 11 and the Windows executable hash is `EC413E219E2DFD1B37B50FAE16805E0C827DC77F74585E3A82E1DF23BE5E7235`. Keep the preserved Archives under the sibling `_v110-development/Releases` directory as in the local checkout. GPU replay takes independent contexts per workload and avoids running graphics applications during the measurements.

```powershell
$source = (Get-Location).Path
$work = '<fresh absolute scratch directory>'
$report = '<absolute report directory>'
$compiler = 'C:\MinecraftJavaMods\Zepholume Shaders\tools\glslang\main-tot\glslangValidator.exe'
$mc = Join-Path $env:APPDATA '.minecraft'

Get-FileHash -LiteralPath $compiler -Algorithm SHA256
python scripts/tests/prism-variants.py $source $work 1.1.0 1.1.1-dev.1 candidate --features
python scripts/tests/prism-standalone-link.py $work $compiler (Join-Path $report 'standalone-final-matrix.json')
foreach ($lane in 'Fabric26.1.2','Fabric1.21.11','Forge1.20.1') {
    python scripts/tests/loader-transform-probe.py --minecraft-root $mc --corpus (Join-Path $work 'candidate-variants') --validator $compiler --output (Join-Path $work "patch-$lane") --lane $lane
}
python scripts/tests/native-gl-compile.py --source-root (Join-Path $source 'shaders') --variant-root (Join-Path $work 'candidate-variants') --report (Join-Path $report 'opengl-33-final-matrix.json') --request-33
python scripts/tests/prism-scenes.py $source $work (Join-Path $report 'synthetic-scene-matrix.json') (Join-Path $source 'scripts/tests/prism-render.py')
python scripts/tests/prism-light-fixtures.py $source $work (Join-Path $report 'ice-underwater-and-sky-guards.json') (Join-Path $source 'scripts/tests/prism-render.py')
$patched = @(foreach ($lane in 'Fabric26.1.2','Fabric1.21.11','Forge1.20.1') { Join-Path $work "patch-$lane/$lane" })
python scripts/tests/prism-transformed-native.py (Join-Path $report 'transformed-native-final.json') @patched
foreach ($session in 1,2) {
    foreach ($size in '512,512','1280,720','1920,1080') {
        $width,$height = $size.Split(',')
        python scripts/tests/prism-benchmark.py $source $work $width $height $session --report (Join-Path $report "gpu-$session-$size.json")
    }
    python scripts/tests/prism-benchmark.py $source $work 512 512 "control-$session" --controls --report (Join-Path $report "gpu-controls-$session.json")
}

& ./scripts/validate.ps1 -Mode Source
python scripts/tests/distribution-tests.py '../../_v110-development/Releases'
python scripts/tests/archive-path-regression.py
& ./scripts/tests/metadata-version-tests.ps1
& ./scripts/tests/validate-tests.ps1
& ./scripts/tests/package-tests.ps1
```

Package a qualified, clean checkout with `./scripts/package.ps1 -RequireCleanSource -OutputDirectory <fresh staging directory>`. Then validate the staged ZIP with `./scripts/validate.ps1 -Mode Zip -ReferenceSource <pack source> -Package <zip>`, inspect an independently extracted copy with `-Mode Extracted -Root <path>`, and compare the hashes of two independent packages. Keep packaging and actual Minecraft gameplay as distinct steps.
