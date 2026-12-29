# Zepholume Shaders V1.1.2

## V1.1.2 (Operation Velocity) – stable release (local finalization)

- Code-frozen promotion of `1.1.2-dev.2` (zero functional shader/rendering diff).
- CurseForge Release Type: **Release** (not Beta).
- Hoist frame-uniform basis vectors and celestial lighting state (`zephWorldUp`, `zephSunDir`, `zephCelestialState`) into `flat varying` outputs in `vertex.glsl`, `sky_vertex.glsl`, and `cloud_vertex.glsl`, eliminating redundant per-fragment `inversesqrt`, `dot`, `smoothstep`, and `clamp` chains across terrain, water, sky, clouds, entities, hand, and particles.
- Hoist affine water wave phase coordinates (`zephWaterPhaseCoord`) and cloud noise/rotated sun coordinates (`zephCloudNoisePos`, `zephCloudPlanarSunRotated`, `zephCloudMoon`) to vertex stages; add precomputed-weight `zephSolarIlluminationFromState` / `zephLunarIlluminationFromState` helpers in `common.glsl`.
- Hoist Nether biome fog weights (`zephNetherFogBase` / `zephNetherFogColour`) into `flat varying`s on Nether programs, matching the End sky/terrain pattern.
- Guard ice underwater check before sampling lightmap/daylight in `translucent_material.glsl`; reuse precomputed ray length in `weather.glsl`; hoist `zephDecodeDisplay` clamped temporary; tighten `thin` placement in `cloud_fragment.glsl`.
- Explicitly tested and **reverted** an experimental `alphaTestRef` early `discard` in `gbuffers_terrain.fsh` after Intel UHD Graphics 730 OpenGL 3.3 `GL_TIME_ELAPSED` measurements proved it regressed solid terrain by `+7.4%` to `+11.6%` and End stone by `+1.5%` to `+2.1%` (and disables Early-Z).
- Retains strict V1.1.1 visual parity (185/185 Intel UHD 730 OpenGL 3.3 pairs pass; 152 bit-identical, 33 within 1-ULP FP32 rounding, worst PSNR 129.69 dB) and all five quality profiles.
- Manual runtime test scope (on `Zepholume-Shaders-V1.1.2-dev.2.zip`): Minecraft 26.1.2 / Fabric Loader 0.20.1 / Java 25 / Iris 1.11.4+mc26.1.2 / Sodium 0.9.2 / Intel UHD Graphics 730 (OpenGL 3.3) — zero shader errors/warnings across `Balanced` (load) and `Ultra` (full visual pass) in Overworld (day, noon, night, midnight; clear and rain), Nether (crimson forest, lava lake), and The End (pre-dragon, post-dragon, exit portal, outer End islands + gateway).
- Unverified runtime scope: remaining 3 profiles (`Potato`, `Low`, `High`), MC 1.20.1 Forge / Oculus 1.8.0 (OpenGL 4.6), and live in-game V1.1.1 vs V1.1.2 FPS/frametime delta.

## V1.1.2-dev.1

- Development candidate for performance and frame-time stability with the V1.1.1 rendering baseline.
- Skip zero block-light warmth on non-terrain paths, zero sky exposure modulation, and full-daylight lunar response. Terrain retains the previous warmth execution path after measured lit-terrain regression.
- Skip zero-weight sky twilight and celestial lobes, cloud direct/lunar contributions, and back-facing water specular setup without changing the active effect equations.
- Manual Minecraft runtime qualification pending.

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
