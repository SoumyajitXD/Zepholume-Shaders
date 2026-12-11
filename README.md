<p align="center">
  <a href="https://www.curseforge.com/minecraft/shaders/zepholume-shaders">
    <img src="Branding/New/V1.1.0/01-Release-Branding/zepholume-v110-readme-hero.jpg" alt="Zepholume Shaders V1.1.0 — release artwork" width="100%">
  </a>
</p>

<h1 align="center">Zepholume Shaders</h1>
<p align="center"><strong>Atmosphere without the excess.</strong></p>
<p align="center">
  Cinematic skies, expressive water and atmospheric lighting for Minecraft Java Edition.<br>
  Built around a lightweight, direct rendering architecture.
</p>

<p align="center">
  <a href="https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all"><img src="https://img.shields.io/badge/CurseForge-Download-F16436?style=for-the-badge&logo=curseforge&logoColor=white" alt="Download on CurseForge"></a>
  <a href="Releases/Zepholume-Shaders-1.1.0.zip"><img src="https://img.shields.io/badge/Release-V1.1.0-536CC8?style=for-the-badge" alt="V1.1.0 release ZIP"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache%202.0-64748B?style=for-the-badge" alt="Apache 2.0 license"></a>
</p>

<p align="center">
  <a href="#whats-new-in-v110">What's new</a> ·
  <a href="#visual-showcase">Showcase</a> ·
  <a href="#quality-profiles">Profiles</a> ·
  <a href="#installation">Installation</a> ·
  <a href="#documentation">Documentation</a>
</p>

---

## What's new in V1.1.0

A more cohesive atmosphere across the Overworld, a distinct identity for every dimension, and specialized rendering paths that preserve Zepholume's performance-conscious philosophy.

**[Download on CurseForge](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all)** · **[GitHub ZIP](https://raw.githubusercontent.com/SoumyajitXD/Zepholume-Shaders/main/Releases/Zepholume-Shaders-1.1.0.zip)** · [Full changelog](Zepholume-Shaders/CHANGELOG.md) · [Previous versions](Releases/)

| Feature | V1.1.0 highlights |
| --- | --- |
| **Sky & lighting** | Rayleigh-inspired sky colours, smoother golden-to-blue-hour transitions and a unified overcast horizon. |
| **Clouds & weather** | Refined twilight cloud lighting, dedicated rain/snow rendering and specialized particle paths. |
| **Water & underwater** | Analytical sky reflections on Balanced and above, distance- and grazing-faded ripples, and refined underwater fog. |
| **Nether** | Biome-sensitive fog for all five vanilla Nether biomes and dedicated material treatment. |
| **The End** | Indigo-violet horizons, a restrained void glow and cosmic nebula bands on High and Ultra. |

V1.1.0 promotes the developer-approved dev.5 rendering payload with finalized release metadata. See the [release changelog](Zepholume-Shaders/CHANGELOG.md#110--released) for implementation details and evidence boundaries.

## Visual showcase

<p align="center">
  <a href="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-overworld-atmosphere.jpg">
    <img src="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-overworld-atmosphere.jpg" alt="Zepholume Overworld atmosphere" width="100%">
  </a>
  <br><em>Overworld — a familiar world in a different light.</em>
</p>

<table>
  <tr>
    <td width="50%" align="center">
      <a href="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-daylight-sky.jpg"><img src="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-daylight-sky.jpg" alt="Daylight sky and clouds" width="100%"></a><br>
      <strong>Skies &amp; clouds</strong>
    </td>
    <td width="50%" align="center">
      <a href="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-night-atmosphere.jpg"><img src="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-night-atmosphere.jpg" alt="Night atmosphere" width="100%"></a><br>
      <strong>Night atmosphere</strong>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <a href="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-water-showcase.jpg"><img src="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-water-showcase.jpg" alt="Water showcase" width="100%"></a><br>
      <strong>Water &amp; underwater</strong>
    </td>
    <td width="50%" align="center">
      <a href="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-rain-showcase.jpg"><img src="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-rain-showcase.jpg" alt="Rain showcase" width="100%"></a><br>
      <strong>Rain &amp; weather</strong>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <a href="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-nether-showcase.jpg"><img src="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-nether-showcase.jpg" alt="Nether showcase" width="100%"></a><br>
      <strong>The Nether</strong>
    </td>
    <td width="50%" align="center">
      <a href="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-end-showcase.jpg"><img src="Branding/New/V1.1.0/04-Visual-Features/zepholume-v110-end-showcase.jpg" alt="End showcase" width="100%"></a><br>
      <strong>The End</strong>
    </td>
  </tr>
</table>

*Release-era promotional compositions based on V1.1.0 development captures; not controlled benchmarks or exact-release screenshot qualification.*

[CurseForge gallery](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/gallery) · [V1.1.0 visual assets](Branding/New/V1.1.0/04-Visual-Features/) · [16 historical V1.0.9 vanilla comparisons](docs/SCREENSHOTS.md)

## Designed to stay lean

Zepholume prioritizes atmosphere over heavyweight effects. The renderer uses GLSL 330-compatible shared source, a direct forward rendering path, one colour target, dimension-specific wrappers and compile-time quality limits.

**No shadow maps, screen-space reflections, SSAO, bloom pipelines, temporal history, volumetric pipelines, ray tracing or compute passes.** Water reflections are analytical rather than screen-space or raytraced.

V1.1.0 specializes weather and particle rendering and reduces selected shader-pass costs in standalone fixtures. That is not a guarantee of higher in-game FPS: performance depends on the GPU, loader, profile, resolution, render distance and scene.

<details>
<summary><strong>Validation &amp; performance evidence</strong></summary>

- The release changelog reports offline GLSL, native Intel OpenGL and standalone Iris/Oculus transformation checks passing on the promoted dev.5 source.
- Synthetic microbenchmarks showed reduced cost in selected Water-Ultra, Clouds-Ultra and Weather passes. They do not establish overall gameplay FPS gains over V1.0.9.
- Full exact-release runtime coverage across loaders, game versions and physical AMD/NVIDIA hardware, and controlled gameplay frame-time comparisons, are not established.

See the [changelog](Zepholume-Shaders/CHANGELOG.md), [architecture](Zepholume-Shaders/docs/ARCHITECTURE.md) and [historical compatibility evidence](docs/COMPATIBILITY.md).

</details>

## Quality profiles

<p align="center">
  <a href="Branding/New/V1.1.0/05-Shader-Profiles/zepholume-v110-profile-configuration-overview.jpg"><img src="Branding/New/V1.1.0/05-Shader-Profiles/zepholume-v110-profile-configuration-overview.jpg" alt="Zepholume five-profile configuration overview" width="100%"></a>
</p>

| Profile | Recommended use | Visual baseline |
| --- | --- | --- |
| **Potato** | Limited GPU headroom | Direct scene grading, loader sky and basic fog. |
| **Low** | Lower-end systems | Lightweight lighting, clouds, water and weather. |
| **Balanced** | **Default / recommended** | Material response, atmospheric depth, underwater tint and animated water. |
| **High** | More GPU headroom | Enhanced atmosphere, clouds and water. |
| **Ultra** | Maximum available detail | Highest analytical quality within the same rendering architecture. |

Start with Balanced, move down if frame times suffer, and move up when you have spare GPU headroom. Cave darkness defaults to Vanilla lightmap in all five profiles; optional darker settings are available. Ultra Lite is a legacy alias for Low, not a sixth profile.

[Profile guide](Zepholume-Shaders/docs/PROFILE_GUIDE.md)

## Compatibility

| Platform | Target |
| --- | --- |
| Minecraft | Java Edition 1.20–26.3 |
| Iris | Fabric or NeoForge where compatible loader builds exist |
| Oculus | Compatible Forge setups |
| Graphics | Desktop OpenGL / GLSL 330 compatibility; Intel, AMD and NVIDIA targets |
| OptiFine | Not supported |

These are development targets, not a fully runtime-qualified support matrix. Vulkan is unverified. Use a loader version matching your Minecraft installation and consult the [historical compatibility matrix](Zepholume-Shaders/docs/COMPATIBILITY_MATRIX.md) for the scope of earlier checks.

## Installation

1. Install a compatible shader loader such as Iris or Oculus.
2. Download **Zepholume Shaders V1.1.0** from [CurseForge](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all) or the [GitHub archive](Releases/Zepholume-Shaders-1.1.0.zip).
3. Place the intact ZIP in your Minecraft instance's `shaderpacks` folder. **Do not extract it.**
4. Open the shader menu in Minecraft and select Zepholume.
5. Start with Balanced and tune the profile to your hardware.

For further help, see [Installation](docs/INSTALLATION.md) and [Troubleshooting](docs/TROUBLESHOOTING.md).

## Documentation

| For players | For developers |
| --- | --- |
| [Installation](docs/INSTALLATION.md) | [Shader source & build instructions](Zepholume-Shaders/README.md#build-and-validate) |
| [Quality profiles](Zepholume-Shaders/docs/PROFILE_GUIDE.md) | [Rendering architecture](Zepholume-Shaders/docs/ARCHITECTURE.md) |
| [Troubleshooting](docs/TROUBLESHOOTING.md) | [Development guide](docs/DEVELOPMENT.md) |
| [Changelog](Zepholume-Shaders/CHANGELOG.md) | [Testing guide](Zepholume-Shaders/docs/TESTING.md) |
| [Historical screenshot gallery](docs/SCREENSHOTS.md) | [Historical CI & release qualification](docs/CI_AND_RELEASE_QUALIFICATION.md) |
| [Historical compatibility evidence](docs/COMPATIBILITY.md) | [Historical known issues](Zepholume-Shaders/docs/KNOWN_ISSUES.md) |

Some technical guides retain older release-specific evidence and commands; use the V1.1.0 changelog and source README for current release identity and packaging.

<details>
<summary><strong>Repository structure</strong></summary>

```text
Zepholume-Shaders/
├── Branding/                  Release artwork and visual showcases
├── Releases/                  Versioned shaderpack ZIP archives
├── Screenshots/               Historical vanilla comparison gallery
├── Zepholume-Shaders/         Shader source, scripts and tests
├── docs/                      Public guides and qualification records
├── curseforge-description.html
├── LICENSE
└── NOTICE
```

</details>

## Feedback & contributions

Found a visual issue, shader compilation error or compatibility problem? Open a [GitHub issue](https://github.com/SoumyajitXD/Zepholume-Shaders/issues) with your shader version, Minecraft and loader versions, quality profile, GPU/driver, Java version, rendering mods, reproduction steps and sanitized `latest.log`. Include a screenshot for visual issues and the ZIP SHA-256 if available.

Contributions and reproducible reports are welcome. See the [development guide](docs/DEVELOPMENT.md) before changing shader source.

## License

Copyright © 2026 Soumyajit Biswas. Licensed under the [Apache License 2.0](LICENSE). See [NOTICE](NOTICE) and [third-party notices](Zepholume-Shaders/THIRD_PARTY_NOTICES.md).

---

<p align="center">
  <strong>Give your world a different light.</strong><br>
  Created by <a href="https://github.com/SoumyajitXD">SoumyajitXD</a><br>
  <a href="https://www.curseforge.com/minecraft/shaders/zepholume-shaders">CurseForge</a> ·
  <a href="https://github.com/SoumyajitXD/Zepholume-Shaders/issues">Report an issue</a> ·
  <a href="https://github.com/SoumyajitXD/Zepholume-Shaders">Star on GitHub</a>
</p>
