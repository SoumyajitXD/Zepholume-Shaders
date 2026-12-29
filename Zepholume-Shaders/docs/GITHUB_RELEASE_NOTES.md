# Zepholume Shaders V1.1.2 ("Operation Velocity")

Stable release promoted code-frozen from `1.1.2-dev.2` (zero functional shader/rendering diff). **CurseForge Release Type:** Release (not Beta).

## Changes

- Hoisted frame-uniform basis vectors and celestial lighting state (`zephWorldUp`, `zephSunDir`, `zephCelestialState`) into `flat varying` outputs in `vertex.glsl`, `sky_vertex.glsl`, and `cloud_vertex.glsl`.
- Hoisted affine water wave phase coordinates, cloud noise/rotated sun coordinates, and Nether biome fog weights to vertex stages; added precomputed-weight `zephSolarIlluminationFromState` / `zephLunarIlluminationFromState` helpers.
- Skipped mathematically inactive lighting, sky, clouds, and water computations (from `1.1.2-dev.1`), guarded ice underwater checks, reused precomputed weather ray length, and tightened cloud `thin` placement.
- Tested and reverted an experimental `alphaTestRef` early `discard` in `gbuffers_terrain.fsh` after Intel UHD Graphics 730 OpenGL 3.3 `GL_TIME_ELAPSED` measurements showed regressions.
- Retained all five quality profiles (`Potato`, `Low`, `Balanced`, `High`, `Ultra`) and V1.1.1 visual parity.

## Runtime Verification & Scope

- **Verified manually on `1.1.2-dev.2` (promoted code-frozen to `1.1.2`):** Minecraft 26.1.2 / Fabric Loader 0.20.1 / Java 25 / Iris 1.11.4+mc26.1.2 / Sodium 0.9.2 / Intel UHD Graphics 730 (OpenGL 3.3). Zero shader compilation, link, preprocessor, or pipeline fallback errors/warnings in `latest.log`. `Balanced` loaded cleanly; `Ultra` passed full visual inspection across Overworld (day, noon, night, midnight; clear and rain), Nether (crimson forest, lava lake), and The End (pre-dragon, post-dragon, exit portal, outer End islands + End gateway).
- **Unverified in that session:**
  - Remaining 3 of 5 profiles (`Potato`, `Low`, `High`).
  - MC 1.20.1 Forge / Oculus 1.8.0 (OpenGL 4.6).
  - Live in-game V1.1.1 vs V1.1.2 FPS/frametime comparison numbers.

## Installation

1. Install a compatible shader loader for your Minecraft Java Edition instance.
2. Copy `Zepholume-Shaders-1.1.2.zip` intact into the instance's `shaderpacks` folder.
3. Select Zepholume from the loader's shader menu. Start with Balanced; use Potato or Low on integrated graphics.
4. To roll back, select the preserved stable V1.1.1 ZIP (`Zepholume-Shaders-1.1.1.zip`).

## Known issues

- New game/loader revisions may change the native sky mesh or draw route; OptiFine flash routing and third-party replacement meshes are unverified.
- Ice tint uses camera-water state and cannot identify every submerged block viewed from above water.
- Remaining 3 profiles (`Potato`, `Low`, `High`) and MC 1.20.1 Forge / Oculus 1.8.0 were not runtime-tested in the `1.1.2-dev.2` session.
- Synthetic/WGL timings cannot establish game-wide Minecraft FPS or universal runtime compatibility.

Developed by Soumyajit / SoumyajitXD. Apache-2.0. See LICENSE, NOTICE and THIRD_PARTY_NOTICES.md. [GitHub](https://github.com/SoumyajitXD/Zepholume-Shaders) · [CurseForge](https://www.curseforge.com/minecraft/shaders/zepholume-shaders).
