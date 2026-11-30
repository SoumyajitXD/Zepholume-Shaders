# Zepholume Shaders V1.0.9

Zepholume is a Minecraft Java shader pack with analytical Overworld lighting, sky and fog, and water reflections. **Zepholume Shaders V1.0.9** uses the shader payload selected from the Dev 2 build.

## Install

1. Install a shader loader that matches your Minecraft version.
2. Copy `Zepholume-Shaders-1.0.9.zip` into the instance's `shaderpacks` directory. Keep the ZIP intact.
3. Select Zepholume in the shader menu. Balanced is the default. Potato, Low, High, and Ultra are also available.

The compatibility targets are Minecraft Java Edition 1.20–26.3, Iris on Fabric, Oculus on Forge where available, and Intel, AMD, and NVIDIA graphics hardware. The pack uses GLSL 330 compatibility and one colour output. See the [compatibility matrix](docs/COMPATIBILITY_MATRIX.md) for the scope of offline checks and remaining runtime coverage.

## Profiles and settings

Profiles set capability limits. The grouped options adjust or reduce effects within those limits. Balanced enables material response and animated water. High and Ultra raise selected atmosphere, cloud, and water tiers. The Lighting menu offers separate Outdoor night terrain and Cave darkness settings. Every profile defaults to Vanilla lightmap for Cave darkness. See the [profile guide](docs/PROFILE_GUIDE.md).

The Overworld and End gate analytical sky reflections on local skylight. Nether water retains transmission and omits sky reflections. It retains flat water classification and view-space interpolation for waterfalls. See [architecture](docs/ARCHITECTURE.md) for the program layout and effect boundaries.

## Build and validate

Run these commands from this directory in a Git checkout with PowerShell 7 and Git installed:

```powershell
pwsh -NoLogo -NoProfile -File ./scripts/validate.ps1
pwsh -NoLogo -NoProfile -File ./scripts/package.ps1 -RequireCleanSource
```

The packager writes `dist/Zepholume-Shaders-1.0.9.zip` from Git-tracked shader files, release documentation, and license notices. It refuses to overwrite an existing archive. The selected shader payload retains the Dev 2 provenance comment in `shaders.properties`.

See [testing](docs/TESTING.md) for regression and standalone GLSL commands, and the [changelog](CHANGELOG.md) for release changes.
