# Zepholume Shaders V1.1.2 ("Operation Velocity")

**CurseForge Release Type:** Release (not Beta)

This stable update reduces redundant per-fragment work across terrain, water, sky, clouds, Nether fog, and translucent materials while retaining the finalized V1.1.1 visuals and all five quality profiles. Promoted code-frozen from `1.1.2-dev.2`.

- Hoisted frame-uniform celestial/basis state (`zephWorldUp`, `zephSunDir`, `zephCelestialState`) into `flat varying` outputs across terrain, water, sky, clouds, entities, hand, and particles.
- Hoisted affine water wave phase coordinates, cloud noise/rotated sun coordinates, and Nether biome fog weights to vertex stages; added precomputed-weight solar/lunar helpers.
- Skipped mathematically inactive lighting, sky, clouds, and water computations (inherited from `1.1.2-dev.1`), guarded ice underwater checks before sampling lightmap/daylight, and reused precomputed ray length in weather.
- Retained all five quality profiles (`Potato`, `Low`, `Balanced`, `High`, `Ultra`) and V1.1.1 visual parity.

Verified manually on `1.1.2-dev.2` (Minecraft 26.1.2 / Fabric 0.20.1 / Java 25 / Iris 1.11.4+mc26.1.2 / Sodium 0.9.2 / Intel UHD Graphics 730, OpenGL 3.3) with `Balanced` and `Ultra` across Overworld (clear + rain, full day/night cycle), Nether, and The End (pre-/post-dragon + outer islands) with zero shader errors or warnings.

**Not runtime-tested in that session:** remaining 3 profiles (`Potato`, `Low`, `High`), MC 1.20.1 Forge / Oculus 1.8.0 (OpenGL 4.6), and live in-game V1.1.1 vs V1.1.2 FPS/frametime delta.

Copy `Zepholume-Shaders-1.1.2.zip` into `shaderpacks`, select it in your shader loader, and apply.
