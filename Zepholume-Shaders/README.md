# Zepholume Shaders V1.1.0

Zepholume is a Minecraft Java shader pack with analytical Overworld lighting, sky and fog, clouds, water, and dedicated Nether and End treatments. **Zepholume Shaders V1.1.0** promotes the developer-approved V1.1.0-dev.5 rendering payload. Performance varies by hardware, scene, and settings.

## Install

1. Install a shader loader that matches your Minecraft version.
2. Copy `Zepholume-Shaders-1.1.0.zip` into the instance's `shaderpacks` directory. Keep the ZIP intact.
3. Select Zepholume in the shader menu. Balanced is the default. Potato, Low, High, and Ultra are also available.

The compatibility targets are Minecraft Java Edition 1.20–26.3, Iris on Fabric or NeoForge, Oculus on compatible Forge versions, and Intel, AMD, and NVIDIA graphics hardware. The pack uses GLSL 330 compatibility and one colour output. See the [compatibility matrix](docs/COMPATIBILITY_MATRIX.md) for the scope of offline checks and remaining runtime coverage.

## Profiles and settings

Profiles set capability limits. The grouped options adjust or reduce effects within those limits. Balanced enables material response and animated water. High and Ultra raise selected atmosphere, cloud, and water tiers. The Lighting menu offers separate Outdoor night terrain and Cave darkness settings. Every profile defaults to Vanilla lightmap for Cave darkness. See the [profile guide](docs/PROFILE_GUIDE.md).

Overworld water gates analytical sky reflections on local skylight. Nether and End water use transmission. Flat water classification and view-space interpolation preserve the shared waterfall path. See [architecture](docs/ARCHITECTURE.md) for the program layout and effect boundaries.

## Build and validate

Run these commands from this directory in a Git checkout with PowerShell 7 and Git installed:

```powershell
pwsh -NoLogo -NoProfile -File ./scripts/validate.ps1
pwsh -NoLogo -NoProfile -File ./scripts/package.ps1 -RequireCleanSource
```

The packager writes `dist/Zepholume-Shaders-1.1.0.zip` from Git-tracked shader files, pack documentation, and license notices. It refuses to overwrite an existing archive and writes a SHA-256 sidecar and source manifest.

See [testing](docs/TESTING.md) for regression and standalone GLSL commands, and the [changelog](CHANGELOG.md) for release changes.
