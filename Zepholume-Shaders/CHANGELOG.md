# Zepholume Shaders V1.1.1

## V1.1.1 – stable release (local finalization)

### Visual and dimension-specific improvements

- Refined End sky with a shared horizon/fog palette, feathered horizon rim and restrained magenta lighting on End stone.
- Preserved native additive End flashes on modern Iris and restored the background at fully transparent End sky quad borders.
- Rebalanced cloud faces, celestial halos, precipitation opacity, grazing water/transmission and exposed nighttime ice tint near block light.
- Reduced midrange Nether haze and warmed bright lava details.
- Specialised End sky paths and retained all five quality profiles and their approved defaults.

### Rendering corrections and stability

- Background restoration at transparent End flash quad borders retains the native sprite and blend behavior.
- Preserve procedural End cube and native lightmap contribution; no new passes or buffers.

### Performance and efficiency

- End sky specialisation and shared palette computation reduce work on selected paths. Prior isolated GPU timings found a lower flash draw median; whole-game performance is unverified.

### Compatibility and distribution

- Retains GLSL 330 compatibility and conservative legacy loader path. Modern Iris flash detection uses existing compile-time loader/game macros.
- Source, extracted ZIP and historical validation include CRC, path and source equivalence checks. Standalone GLSL, driver and pixel fixtures cover changed paths.
- Stable metadata and deterministic distribution preserve approved Dev.4 runtime behavior.

## Historical development records


## V1.1.1-dev.4

- Preserve native additive End flash shading independently of the procedural End cube.
- Match native zero-alpha masking on End textured sky draws.

## V1.1.1-dev.3

- Blend the End horizon rim into the background and temper magenta light on End stone.
- Reduce foreground storm opacity, rebalance cloud faces and soften celestial halos.
- Separate grazing water from transmission and taper nighttime ice tint near block light.
- Reduce midrange Nether haze and warm bright lava details.

## Zepholume Shaders V1.1.1-dev.2

- Shares the End horizon palette across the textured sky and terrain fog.
- Uses a flat horizon colour for the End basic sky and specialises Potato textured sky.
- Adds separate validation modes for source, extracted packs, ZIPs and the preserved baselines.

## V1.1.1-dev.1

- Refines existing ice material tint for exposed nighttime ice with no local block light and the camera outside water.
- Retains the existing five profiles and rendering architecture.

Historical candidate record. Dev.4 was subsequently approved by the developer. The camera-water guard does not detect submerged blocks viewed from above water.
