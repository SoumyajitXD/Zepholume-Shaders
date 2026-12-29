# V1.1.2 quality profiles

V1.1.2 preserves the five V1.1.1 profiles and their defaults. Profile selection controls optional visual work; it does not guarantee a particular FPS.

| Profile | Starting point |
|---|---|
| Potato | Most constrained hardware, reduced effects |
| Low | Integrated graphics and modest hardware |
| Balanced | General starting point |
| High | Higher effect quality |
| Ultra | Highest available quality settings |

Performance depends on resolution, hardware, driver, render distance, world and loader. Prior synthetic timings measure selected draws and cannot establish game-wide FPS gains.

1. Install a compatible shader loader for your Minecraft Java Edition instance.
2. Copy `Zepholume-Shaders-1.1.2.zip` intact into the instance's `shaderpacks` folder.
3. Select Zepholume from the loader's shader menu. Start with Balanced; use Potato or Low on integrated graphics.
4. Adjust Lighting, Sky/Atmosphere, Clouds, Water, Weather and Performance options. Reset overrides to the selected profile when troubleshooting.
5. If loading fails, check the ZIP root contains `shaders/`, the loader/game versions and graphics driver. Disable conflicting modifications and retain relevant logs/screenshots. To roll back, select the preserved previous stable V1.1.1 ZIP.