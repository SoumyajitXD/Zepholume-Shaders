# Zepholume Shaders V1.1.1

This stable update refines atmosphere and material response across the three dimensions and corrects the unwanted purple rectangle associated with the End sky flash.

- Refined End sky with a shared horizon/fog palette, feathered horizon rim and restrained magenta lighting on End stone.
- Preserved native additive End flashes on modern Iris and restored the background at fully transparent End sky quad borders.
- Rebalanced cloud faces, celestial halos, precipitation opacity, grazing water/transmission and exposed nighttime ice tint near block light.
- Reduced midrange Nether haze and warmed bright lava details.
- Specialised End sky paths and retained all five quality profiles and their approved defaults.

All five profiles remain available: Potato, Low, Balanced, High and Ultra. Start with Balanced, or Potato/Low for integrated graphics. Requires a compatible GLSL 330 shader loader and OpenGL driver. Compatibility and performance depend on your game, loader and hardware.

Copy the ZIP into `shaderpacks`, select it using your loader, and apply. See the project README for known limitations.
