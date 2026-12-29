# Zepholume Shaders

<p align="center"><a href="https://www.curseforge.com/minecraft/shaders/zepholume-shaders"><img src="Assets/04-hero-banner.jpg" alt="Zepholume Shaders promotional hero banner" width="100%"></a></p>

<p align="center"><strong>Atmosphere without the excess.</strong><br>Cinematic skies, atmospheric lighting, expressive water and weather—without a heavyweight rendering pipeline.</p>

<p align="center"><a href="https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all">Download on CurseForge</a> · <a href="https://github.com/SoumyajitXD/Zepholume-Shaders/releases/tag/v1.1.2">V1.1.2 GitHub Release</a> · <a href="Zepholume-Shaders/CHANGELOG.md">Changelog</a> · <a href="docs/INSTALLATION.md">Installation</a> · <a href="LICENSE">Apache-2.0</a></p>

## What's new in V1.1.2 — Operation Velocity

V1.1.2 is a performance-focused, code-frozen promotion of `1.1.2-dev.2`. It preserves the finalized V1.1.1 visual baseline and all five quality profiles while reducing redundant shader work across terrain, water, sky, clouds, entities, weather and Nether fog.

- **Vertex-stage hoisting:** Moves frame-uniform basis vectors and celestial lighting state into `flat varying` outputs, avoiding repeated per-fragment calculations across several rendering paths.
- **Coordinate and helper hoisting:** Precomputes water-wave and cloud coordinates, Nether fog weights, and solar/lunar illumination state before fragment shading.
- **Exact early-outs:** Skips mathematically inactive lighting, sky, cloud and water calculations while retaining the active effect equations.
- **Targeted cleanups:** Reuses precomputed weather ray length, guards the ice-tint path before unnecessary lightmap sampling, and tightens cloud evaluation. An experimental terrain alpha-test discard was measured and reverted after it regressed performance on Intel UHD Graphics 730.
- **Visual and offline qualification:** Retains V1.1.1 visuals and all five profiles. Offline WGL fixtures and shader compile/link checks were run on Intel UHD Graphics 730 (OpenGL 3.3 / GLSL 3.30). Synthetic GPU timer-query results improved several selected sky, cloud, entity and water cases, with small trade-offs in some twilight and particle cases; these are shader-stage measurements, not whole-game FPS results.
- **Manual runtime scope:** `Balanced` loaded cleanly and `Ultra` passed a visual check on Minecraft 26.1.2 / Fabric Loader 0.20.1 / Java 25 / Iris 1.11.4 / Sodium 0.9.2 / Intel UHD Graphics 730. The other three profiles, Minecraft 1.20.1 Forge/Oculus, and a live V1.1.1-vs-V1.1.2 FPS comparison were not tested in that session.

See the [V1.1.2 release notes](Zepholume-Shaders/docs/RELEASE_NOTES.md) and [full changelog](Zepholume-Shaders/CHANGELOG.md) for the exact implementation and validation scope.

## Visual showcase

The following images are published promotional assets. They illustrate Zepholume's visual direction; they are not controlled benchmark captures or a guarantee of identical results on every configuration.

<p align="center"><img src="Assets/06-overworld-showcase.jpg" alt="Zepholume Overworld showcase artwork" width="100%"><br><em>Overworld atmosphere</em></p>

| Nether | Lighting and atmosphere |
| --- | --- |
| <img src="Assets/07-nether-showcase.jpg" alt="Zepholume Nether showcase artwork" width="100%"> | <img src="Assets/09-light-and-atmosphere.jpg" alt="Zepholume lighting and atmosphere showcase artwork" width="100%"> |

| Water and weather | Performance philosophy |
| --- | --- |
| <img src="Assets/10-water-and-weather.jpg" alt="Zepholume water and weather showcase artwork" width="100%"> | <img src="Assets/12-performance-philosophy.jpg" alt="Zepholume lightweight rendering philosophy artwork" width="100%"> |

[View the CurseForge gallery](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/gallery) · [Browse all JPG assets](Assets/) · [Historical screenshots](docs/SCREENSHOTS.md)

## Designed to stay lean

Zepholume's GLSL 330-compatible direct forward rendering path prioritizes atmosphere over costly modern effect stacks. It uses one colour target and compile-time profile limits, rather than adding shadow maps, screen-space reflections, SSAO, temporal history, ray tracing or compute passes. Its water reflections are analytical, not ray-traced. Hardware, drivers, resolution, render distance, profile and shader loader all affect performance.

## Five quality profiles

<p align="center"><img src="Assets/11-quality-profiles.jpg" alt="Zepholume quality-profile overview artwork" width="100%"></p>

| Profile | Intended starting point |
| --- | --- |
| **Potato** | Most constrained hardware; reduced effects. |
| **Low** | Modest or integrated GPUs. |
| **Balanced** | Recommended initial configuration. |
| **High** | Enhanced visual quality with more GPU headroom. |
| **Ultra** | Highest available quality settings. |

These are visual-quality choices, **not FPS guarantees**. Ultra Lite is a legacy alias for Low, not a sixth profile. [Profile guide](Zepholume-Shaders/docs/PROFILE_GUIDE.md).

## Compatibility

- **Game:** Minecraft Java Edition. The project lists a range of game versions on CurseForge; metadata does not mean every version was tested in gameplay.
- **Shader loaders:** Iris is the primary supported path; Oculus is a compatibility target on suitable Forge setups. Install versions appropriate for your Minecraft instance.
- **Graphics:** Compatible OpenGL and GLSL 330 driver required. Integrated GPUs can work depending on settings and driver.
- **OptiFine:** Not supported. Vulkan and third-party replacement sky meshes are not qualified.

V1.1.2 manual runtime verification used Minecraft 26.1.2 / Fabric Loader 0.20.1 / Java 25 / Iris 1.11.4+mc26.1.2 / Sodium 0.9.2 on Intel UHD Graphics 730 (OpenGL 3.3). Balanced loaded cleanly and Ultra passed the visual check across the Overworld, Nether and End. Potato, Low and High, plus Minecraft 1.20.1 Forge / Oculus 1.8.0, were not runtime-tested in that session. This is not universal compatibility qualification. See the [compatibility matrix](Zepholume-Shaders/docs/COMPATIBILITY_MATRIX.md), [known issues](Zepholume-Shaders/docs/KNOWN_ISSUES.md) and [release notes](Zepholume-Shaders/docs/RELEASE_NOTES.md).

## Installation

1. Install a compatible Iris or Oculus shader loader for your Minecraft instance.
2. Download the appropriate Zepholume ZIP from [CurseForge Files](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all).
3. Put the **intact ZIP**, without extracting it, inside that instance's `shaderpacks` folder.
4. Select Zepholume in the shader menu and start with **Balanced**; lower the profile if frame times suffer.
5. If updating, preserve your previous ZIP and configuration to make rollback straightforward.

**Archive availability:** The [V1.1.2 GitHub ZIP](Releases/Zepholume-Shaders-1.1.2.zip) is available alongside the [CurseForge Files](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all). You can also open the [V1.1.2 GitHub Release](https://github.com/SoumyajitXD/Zepholume-Shaders/releases/tag/v1.1.2). Choose a file appropriate to your loader and Minecraft version. [Full installation instructions](docs/INSTALLATION.md).

## Documentation and feedback

- [Shader changelog](Zepholume-Shaders/CHANGELOG.md) · [V1.1.2 release notes](Zepholume-Shaders/docs/RELEASE_NOTES.md)
- [Installation](docs/INSTALLATION.md) · [Profiles](Zepholume-Shaders/docs/PROFILE_GUIDE.md) · [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Architecture](Zepholume-Shaders/docs/ARCHITECTURE.md) · [Testing](Zepholume-Shaders/docs/TESTING.md) · [Known issues](Zepholume-Shaders/docs/KNOWN_ISSUES.md)

Report issues via [GitHub Issues](https://github.com/SoumyajitXD/Zepholume-Shaders/issues), including the shader ZIP/version, Minecraft and shader-loader versions, profile, GPU/driver, reproduction steps, log and a screenshot for visual errors. Historical documentation may refer to older releases; treat only explicitly identified V1.1.2 results as V1.1.2 qualification.

## License and credits

Developed by [SoumyajitXD](https://github.com/SoumyajitXD). Licensed under [Apache License 2.0](LICENSE). See [NOTICE](NOTICE) and [third-party notices](Zepholume-Shaders/THIRD_PARTY_NOTICES.md).

<p align="center"><strong>Give your world a different light.</strong></p>
