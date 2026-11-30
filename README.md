# Zepholume Shaders

Zepholume is a lightweight shader pack for **Minecraft Java Edition** that focuses on lighting, fog, clouds and water. It uses a direct rendering path without shadow maps or expensive post-processing pipelines.

[![Vanilla and Zepholume V1.0.9 gallery comparison 01](Screenshots/01-vanilla-vs-zepholume.jpg)](Screenshots/01-vanilla-vs-zepholume.jpg)

[Explore all 16 vanilla vs. Zepholume comparisons](docs/SCREENSHOTS.md) · [CurseForge gallery](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/gallery)

## V1.0.9

Released November 30, 2026. The selected Dev 2 shader payload is preserved unchanged, and the archived ZIP is now available here.

**[Download V1.0.9](Releases/Zepholume-Shaders-1.0.9.zip)** · [CurseForge files](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files) · [Older archives](Releases/) · [Changelog](Zepholume-Shaders/CHANGELOG.md)

Release ZIP SHA-256: `581835eff195703e61293047ae05a0035a601cf356360365b89cadef7d272613`.

### What's new

- Reworked directional sun, ambient fill and higher-tier moon lighting; direct light attenuates sooner beneath cover.
- Refined sky gradients, twilight, terrain haze and cloud coverage/relief.
- Added distance-faded water ripples, revised glints and sky reflections, and a quieter exposed-water night palette on Balanced and above.
- Added Outdoor night terrain, Cloud coverage and optional Cave darkness controls. Cave darkness defaults to Vanilla lightmap in all five profiles.
- Retained the single-colour-target renderer, five profiles and local skylight reflection guards.

The source publication passed standalone GLSL compilation (402 stages, 420 links) and [all nine hosted CI jobs](https://github.com/SoumyajitXD/Zepholume-Shaders/actions/runs/46394474495). The two historical cloud scripts assert earlier implementations and are not current release checks. No exact-V1.0.9 gameplay qualification or controlled FPS comparison is recorded. See [compatibility](docs/COMPATIBILITY.md) and [CI qualification](docs/CI_AND_RELEASE_QUALIFICATION.md).

## Screenshot gallery

Two more comparisons from the V1.0.9 gallery. Open an image for the full-size JPG, or browse the [complete set of 16 comparisons](docs/SCREENSHOTS.md).

[![Vanilla and Zepholume comparison 08](Screenshots/08-vanilla-vs-zepholume.jpg)](Screenshots/08-vanilla-vs-zepholume.jpg)

[![Vanilla and Zepholume comparison 16](Screenshots/16-vanilla-vs-zepholume.jpg)](Screenshots/16-vanilla-vs-zepholume.jpg)

These are visual showcases, not controlled performance benchmarks or qualification of the exact release ZIP across loaders and GPUs.

## Features

- Atmospheric sky, lighting, fog, clouds and weather
- Controlled exposure, contrast, colour temperature and material response
- Restrained water shading and optional low-amplitude waves
- Five compile-time quality tiers
- Maintainable shared GLSL 330-compatible source

The renderer intentionally avoids shadow maps, SSR, SSAO, bloom pipelines, temporal history/TAA, volumetric pipelines, ray tracing, compute shaders and additional full-resolution colour passes.

## Quality profiles

| Profile | Intended use | Highlights |
| --- | --- | --- |
| **Potato** | Minimal work / compatibility triage | Scene grade, loader sky and fog; optional analytical work disabled |
| **Low** | Weaker hardware | Bounded face, cloud, weather and water treatment |
| **Balanced** | **Default / recommended** | Material response, atmospheric depth and subtle water waves |
| **High** | More GPU headroom | Refined water, ambient and cloud response |
| **Ultra** | Maximum analytical quality | Highest detail within the same direct-path renderer |

`Ultra Lite` remains a deprecated alias for Low, not a sixth selectable profile. The five profiles are defined in source; local Iris profile switching evidence belongs to V1.0.7, not the V1.0.9 ZIP. See [Profiles](docs/PROFILES.md).

## Installation

1. Prepare a Minecraft Java instance with a compatible **Iris** loader, or **Oculus** where available.
2. Choose an available ZIP from [CurseForge Files](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files) or [GitHub archives](Releases/). To build V1.0.9, follow the [source build instructions](Zepholume-Shaders/README.md#build-and-validate).
3. Copy the intact ZIP to **that instance's** `shaderpacks` directory. Do **not** extract it.
4. Select Zepholume in the shader menu and start with **Balanced**.
5. On errors or visual corruption, keep the full `latest.log` and retest in an isolated instance.

The development target is Minecraft Java 1.20–26.3 with Iris and an Oculus compatibility path. This is not a tested-version list. V1.0.7 has historical Iris/Intel runtime evidence; V1.0.9 has no recorded exact-ZIP gameplay qualification. OptiFine is unsupported.

See [Installation](docs/INSTALLATION.md), [Compatibility](docs/COMPATIBILITY.md) and [Troubleshooting](docs/TROUBLESHOOTING.md).

## Documentation

- [Screenshot gallery](docs/SCREENSHOTS.md)
- [Installation](docs/INSTALLATION.md)
- [Compatibility & evidence](docs/COMPATIBILITY.md)
- [Quality Profiles](docs/PROFILES.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Known issues and test gaps](Zepholume-Shaders/docs/KNOWN_ISSUES.md)
- [Development](docs/DEVELOPMENT.md)
- [CI and release qualification](docs/CI_AND_RELEASE_QUALIFICATION.md)
- [V1.0.9 build instructions](Zepholume-Shaders/README.md#build-and-validate)
- [Historical V1.0.8 release record](Zepholume-Shaders/docs/V1.0.8_RELEASE.md)
- [Historical V1.0.7 final release report](Zepholume-Shaders/docs/V1.0.7_FINAL_RELEASE.md)
- [Source and developer tooling](Zepholume-Shaders/)

## Repository layout

```text
Zepholume-Shaders/
├─ README.md                 Public overview
├─ docs/                     Guides and qualification status
├─ Screenshots/              V1.0.9 comparison images
├─ Releases/                 Versioned ZIP archives
├─ Zepholume-Shaders/        Shader source and developer tooling
├─ curseforge-description.html
├─ LICENSE
└─ NOTICE
```

## Reporting a bug

Include the shader version, Minecraft and loader versions, profile, GPU/driver, Java, rendering mods, reproduction steps and a sanitized `logs/latest.log`. For visual bugs, add a screenshot and describe what looks wrong. Include the ZIP SHA-256 if available; save the log before restarting Minecraft. Use [GitHub Issues](https://github.com/SoumyajitXD/Zepholume-Shaders/issues).

## License

Copyright © 2026 Soumyajit Biswas. Licensed under [Apache License 2.0](LICENSE).
