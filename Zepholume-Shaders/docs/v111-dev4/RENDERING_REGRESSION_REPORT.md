# Standalone rendering regression

The Prism WGL harness uses the actual End sky program, original 26.1.2 sprite, the native quad's local corners, a controlled camera transform and audited additive blend. The regression mutates the program selection back to the original Dev.3 archive, which produces the unwanted geometric region on the same fixture. All five candidate profiles leave the black border's RGB equal to the clear background and retain the sprite center. The harness verifies a 4 × 4 intensity and alpha grid, near-zero contribution, fully transparent masking, partially transparent blending, maximum intensity, finite unclamped framebuffer values and two rotated linearly filtered fixtures. The synthetic images use a fixed gradient-free background for precise pixel tests. Their geometry and blend state are explicitly supplied by the harness.

[Pixel summary](evidence/flash-regression.json) · [Dev.3 left and Dev.4 right](evidence/Dev3-vs-Dev4.jpg)

The legacy macro model compiled and linked with no flash uniforms. Across seven configurations and two loader models, 784 logical Overworld and Nether stages have identical evaluated GLSL after whitespace normalization (672 generated sources already byte-identical). Weather, particles, local lighting, terrain, water and cloud shader code in those dimensions are therefore locked to Dev.3. Gameplay transitions and full-world atmosphere remain developer checks. [Preprocessed source comparison](evidence/dimension-lock.json)

All 72 matched Dev.3 and Dev.4 scene checks were bit-identical, including sky absence and depth stand-ins, profile cases, lights, water, weather, clouds, Nether fog and entities. The fan/terrain center mismatch remained below 0.000384. [Scene matrix](evidence/scenes.json)
