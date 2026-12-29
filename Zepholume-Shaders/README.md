# Zepholume Shaders V1.1.2

Zepholume is a lightweight, vanilla-oriented Minecraft Java shader pack focusing on atmospheric lighting, sky and horizon transitions, celestial rendering, clouds, water, weather, terrain/material response and dimension-specific atmosphere. V1.1.2 ("Operation Velocity") is a stable performance-focused update promoted code-frozen from `1.1.2-dev.2` on top of the finalized V1.1.1 visuals.

## V1.1.2 ("Operation Velocity") engineering changes

- Hoist frame-uniform celestial/basis state and affine water/cloud/Nether-fog coordinates to vertex shaders using `flat varying` and perspective-correct varyings.
- Skip mathematically inactive lighting, sky, clouds and water computations (inherited from V1.1.2-dev.1).
- Retain all V1.1.1 profiles, effects, shader interfaces and single-colour-target rendering architecture.
- Offline GPU timings are scene-specific WGL shader-stage measurements; no live in-game V1.1.1 vs V1.1.2 FPS/frametime delta has been measured.

## V1.1.1 inherited rendering changes

- Refined End sky with a shared horizon/fog palette, feathered horizon rim and restrained magenta lighting on End stone.
- Preserved native additive End flashes on modern Iris and restored the background at fully transparent End sky quad borders.
- Rebalanced cloud faces, celestial halos, precipitation opacity, grazing water/transmission and exposed nighttime ice tint near block light.
- Reduced midrange Nether haze and warmed bright lava details.
- Specialised End sky paths and retained all five quality profiles and their approved defaults.

## Quality profiles

| Profile | Starting point |
|---|---|
| Potato | Most constrained hardware, reduced effects |
| Low | Integrated graphics and modest hardware |
| Balanced | General starting point |
| High | Higher effect quality |
| Ultra | Highest available quality settings |

Performance depends on resolution, hardware, driver, render distance, world and loader. Prior synthetic timings measure selected draws and cannot establish game-wide FPS gains.

## Compatibility

GLSL 330 compatibility requires a compatible OpenGL driver and shader loader. Manual runtime verification on `1.1.2-dev.2` (promoted code-frozen to `1.1.2`) passed cleanly on Minecraft 26.1.2 / Fabric Loader 0.20.1 / Java 25 / Iris 1.11.4+mc26.1.2 / Sodium 0.9.2 / Intel UHD Graphics 730 (OpenGL 3.3) with `Balanced` (loaded cleanly) and `Ultra` (full visual pass across Overworld day/noon/night/midnight clear+rain, Nether, and The End pre/post-dragon + outer islands). The remaining 3 profiles (`Potato`, `Low`, `High`), MC 1.20.1 Forge / Oculus 1.8.0 (OpenGL 4.6), and live in-game V1.1.1 vs V1.1.2 FPS/frametime comparisons were **not** runtime-tested in that session. Modern End flash routing is guarded for Iris on Minecraft 1.21.9 and newer; legacy/no-macro paths remain conservative.

## Installation and troubleshooting

1. Install a compatible shader loader for your Minecraft Java Edition instance.
2. Copy `Zepholume-Shaders-1.1.2.zip` intact into the instance's `shaderpacks` folder.
3. Select Zepholume from the loader's shader menu. Start with Balanced; use Potato or Low on integrated graphics.
4. Adjust Lighting, Sky/Atmosphere, Clouds, Water, Weather and Performance options. Reset overrides to the selected profile when troubleshooting.
5. If loading fails, check the ZIP root contains `shaders/`, the loader/game versions and graphics driver. Disable conflicting modifications and retain relevant logs/screenshots. To roll back, select the preserved stable V1.1.1 ZIP.

## Known limitations

- New game/loader revisions may change the native sky mesh or draw route; OptiFine flash routing and third-party replacement meshes are unverified.
- Ice tint uses camera-water state and cannot identify every submerged block viewed from above water.
- Historical Dev.2 archive discovery failure was unreproduced with the preserved ZIP; rejected installed bytes were unavailable.
- One historical Dev.3 screenshot showed a faint living dragon; entity exposure was retained.
- Synthetic fixtures cannot establish game-wide FPS or universal runtime compatibility.

## License and developer

Developed by Soumyajit / SoumyajitXD. Apache-2.0. See LICENSE, NOTICE and THIRD_PARTY_NOTICES.md. [GitHub](https://github.com/SoumyajitXD/Zepholume-Shaders) · [CurseForge](https://www.curseforge.com/minecraft/shaders/zepholume-shaders).
