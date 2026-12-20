# Zepholume Shaders V1.1.1

Zepholume is a lightweight, vanilla-oriented Minecraft Java shader pack focusing on atmospheric lighting, sky and horizon transitions, celestial rendering, clouds, water, weather, terrain/material response and dimension-specific atmosphere. V1.1.1 is the local stable release target prepared for manual distribution. V1.1.0 is the latest publicly listed stable release.

## Changes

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

GLSL 330 compatibility requires a compatible OpenGL driver and shader loader. The Dev.4 offline matrix exercised Iris 1.11.4 / Minecraft 26.1.2, Iris 1.10.8 / 1.21.11 and Oculus 1.8.0 / 1.20.1. Modern End flash routing is guarded for Iris on Minecraft 1.21.9 and newer. Legacy/no-macro paths remain conservative. The developer approved Dev.4 gameplay without specifying a loader, game version or duration. Other combinations require independent runtime verification.

## Installation and troubleshooting

1. Install a compatible shader loader for your Minecraft Java Edition instance.
2. Copy `Zepholume-Shaders-1.1.1.zip` intact into the instance's `shaderpacks` folder.
3. Select Zepholume from the loader's shader menu. Start with Balanced; use Potato or Low on integrated graphics.
4. Adjust Lighting, Sky/Atmosphere, Clouds, Water, Weather and Performance options. Reset overrides to the selected profile when troubleshooting.
5. If loading fails, check the ZIP root contains `shaders/`, the loader/game versions and graphics driver. Disable conflicting modifications and retain relevant logs/screenshots. To roll back, select the preserved previous stable V1.1.0 ZIP.

## Known limitations

- New game/loader revisions may change the native sky mesh or draw route; OptiFine flash routing and third-party replacement meshes are unverified.
- Ice tint uses camera-water state and cannot identify every submerged block viewed from above water.
- Historical Dev.2 archive discovery failure was unreproduced with the preserved ZIP; rejected installed bytes were unavailable.
- One historical Dev.3 screenshot showed a faint living dragon; entity exposure was retained.
- Synthetic fixtures cannot establish game-wide FPS or universal runtime compatibility.

## License and developer

Developed by Soumyajit / SoumyajitXD. Apache-2.0. See LICENSE, NOTICE and THIRD_PARTY_NOTICES.md. [GitHub](https://github.com/SoumyajitXD/Zepholume-Shaders) · [CurseForge](https://www.curseforge.com/minecraft/shaders/zepholume-shaders).
