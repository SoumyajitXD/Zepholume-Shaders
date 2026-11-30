# Testing

## Offline checks

Run from the `Zepholume-Shaders` directory with PowerShell 7 and Python 3:

```powershell
pwsh -NoLogo -NoProfile -File ./scripts/validate.ps1
pwsh -NoLogo -NoProfile -File ./scripts/tests/math-regression.ps1
python ./scripts/tests/test_water_ripple_contract.py
```

Run the package validator with `-Package ./dist/Zepholume-Shaders-1.0.9.zip` after building from a clean Git checkout. It checks that the ZIP contains the expected shader inventory and matching bytes.

To preprocess, compile, and link the standalone variants with an installed trusted `glslangValidator`, run the following in PowerShell. Use a fresh `./artifacts/compiled-variants` output directory for each generation, or specify matching alternate paths with `-OutputRoot` and `-VariantRoot`.

```powershell
$validator = (Get-Command glslangValidator -CommandType Application).Source
./scripts/generate-compiled-variants.ps1 -Validator $validator
./scripts/validate-glsl.ps1 -Validator $validator -WarningsAsErrors
```

The scripts also accept WSL and Linux CI backends through `-ValidatorMode`. Standalone checks cover the generated source under the declared loader macro models. See the [compatibility matrix](COMPATIBILITY_MATRIX.md) for runtime status.

The historical V1.0.7 cloud-material and V1.0.8 cloud-haze scripts assert earlier cloud implementations. Run them against the corresponding historical source. For V1.0.9, the camera-space and water-interpolation regressions are available as `scripts/tests/camera-space-tests.py` and `scripts/tests/water-interpolation-tests.py`.

## Manual runtime checklist

1. Record the ZIP SHA-256, Minecraft version, loader version, renderer, and GPU/driver. Install the pack in a dedicated test instance and try Balanced and Ultra. Check all five profiles when qualifying the settings menu.
2. Inspect Overworld terrain in daylight, twilight, and at night. Include exposed slopes, shelter, caves, and torchlight. Check classified emissive blocks and the Cave darkness settings with and without Night Vision.
3. Compare open and sheltered rivers, waterfall seams, underwater fog, and weather. Check cloud lighting and horizon continuity in clear and rainy conditions.
4. Check the Nether and End, including translucent materials, hands, entities, and loader program fallbacks. Retain `latest.log` and patched shader output when investigating a failure.

For matched performance comparisons, hold the world, camera, time, weather, resolution, render and simulation distances, loader, graphics settings, and warm-up constant. Record frame times as described in the [benchmark protocol](BENCHMARK_PROTOCOL.md).
