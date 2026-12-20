# Zepholume Shaders

<p align="center"><a href="https://www.curseforge.com/minecraft/shaders/zepholume-shaders"><img src="Assets/04-hero-banner.jpg" alt="Zepholume Shaders promotional hero banner" width="100%"></a></p>

<p align="center"><strong>Atmosphere without the excess.</strong><br>Cinematic skies, atmospheric lighting, expressive water and weather—without a heavyweight rendering pipeline.</p>

<p align="center"><a href="https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all">Download on CurseForge</a> · <a href="Zepholume-Shaders/CHANGELOG.md">Changelog</a> · <a href="docs/INSTALLATION.md">Installation</a> · <a href="LICENSE">Apache-2.0</a></p>

## What's new in V1.1.1

V1.1.1 is a refinement release focused on atmosphere, rendering consistency and End sky corrections, consolidating the developer-approved Dev.4 rendering behavior.

- **The End:** A more consistent sky and fog palette, softer horizon rim and restrained magenta tint on End stone. A purple rectangular artifact associated with the End sky flash was corrected by restoring the background at transparent sky-quad borders while preserving the native additive flash.
- **Clouds and sky:** Rebalanced cloud-face lighting and softened celestial halos.
- **Weather and water:** Adjusted precipitation opacity and the balance between grazing-angle water response and transmission.
- **The Nether:** Reduced mid-distance haze and warmed bright lava details.
- **Materials:** Refined exposed nighttime ice tint near block light.
- **Compatibility and performance:** GLSL 330 architecture and the same five quality profiles are retained. Changes to selected shader paths do not establish a measured improvement in whole-game FPS.

For the source-backed details and Dev.1–Dev.4 history, see the [full changelog](Zepholume-Shaders/CHANGELOG.md).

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

Dev.4 offline checks exercised Iris 1.11.4 / Minecraft 26.1.2, Iris 1.10.8 / 1.21.11, and Oculus 1.8.0 / 1.20.1. These checks are not equivalent to full exact-release gameplay verification on all devices. See [compatibility evidence](Zepholume-Shaders/docs/COMPATIBILITY_MATRIX.md) and [known issues](Zepholume-Shaders/docs/KNOWN_ISSUES.md).

## Installation

1. Install a compatible Iris or Oculus shader loader for your Minecraft instance.
2. Download the appropriate Zepholume ZIP from [CurseForge Files](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all).
3. Put the **intact ZIP**, without extracting it, inside that instance's `shaderpacks` folder.
4. Select Zepholume in the shader menu and start with **Balanced**; lower the profile if frame times suffer.
5. If updating, preserve your previous ZIP and configuration to make rollback straightforward.

**Archive availability:** The [V1.1.1 GitHub ZIP](Releases/Zepholume-Shaders-1.1.1.zip) is now available alongside the [CurseForge Files](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all). Choose the file appropriate to your loader and Minecraft version. [Full installation instructions](docs/INSTALLATION.md).

## Documentation and feedback

- [Shader changelog](Zepholume-Shaders/CHANGELOG.md) · [V1.1.1 release notes](Zepholume-Shaders/docs/RELEASE_NOTES.md)
- [Installation](docs/INSTALLATION.md) · [Profiles](Zepholume-Shaders/docs/PROFILE_GUIDE.md) · [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Architecture](Zepholume-Shaders/docs/ARCHITECTURE.md) · [Testing](Zepholume-Shaders/docs/TESTING.md) · [Known issues](Zepholume-Shaders/docs/KNOWN_ISSUES.md)

Report issues via [GitHub Issues](https://github.com/SoumyajitXD/Zepholume-Shaders/issues), including the shader ZIP/version, Minecraft and shader-loader versions, profile, GPU/driver, reproduction steps, log and a screenshot for visual errors. Historical documentation may refer to older releases; do not treat old test results as V1.1.1 qualification.

## License and credits

Developed by [SoumyajitXD](https://github.com/SoumyajitXD). Licensed under [Apache License 2.0](LICENSE). See [NOTICE](NOTICE) and [third-party notices](Zepholume-Shaders/THIRD_PARTY_NOTICES.md).

<p align="center"><strong>Give your world a different light.</strong></p>
