# Manual Runtime Test Guide — Zepholume Shaders V1.1.2-dev.1

Use **V1.1.1** (`Releases/V1.1.1/Zepholume-Shaders-1.1.1.zip`) as the baseline and compare against **V1.1.2-dev.1** (`Zepholume-Shaders-V1.1.2-dev.1.zip`) with identical Minecraft, Java, JVM, resolution, render-distance, and shader-profile settings.

## Recommended Primary Comparison
- **Profile:** `Ultra` at **8 chunks** render distance (repeat for `Balanced`, `High`, `Low`, `Potato`, and 16 chunks as practical).
- **Order:** Alternate `AB / BA / AB` between packs after a 30-second warmup to reduce thermal/clock bias.
- Keep VSync **off** and FPS cap unlimited (or well above actual FPS).

## Test Scenarios
1. **Overworld daytime** (`/time set 6000`, clear) — open terrain and dense forest.
2. **Overworld nighttime** (`/time set 18000`, clear) — sky, moon, clouds, distant terrain.
3. **Sunrise & sunset** (`/time set 0` and `/time set 12000`) — verify twilight transition smoothness and check for any noticeable overhead.
4. **Rain & thunderstorms** (`/weather rain` and `/weather thunder`) — sky, clouds, precipitation occlusion.
5. **Caves** — zero-light cave, torch ramp, full torch/lava lighting.
6. **Entity-heavy & particle-heavy areas** — mobs, hurt flashes, block entities, torches/particles.
7. **Water surfaces & underwater** — day, night, storm, shoreline translation, submerged looking upward (underside), nighttime ice.
8. **Nether** — wastes, crimson/warped forest, lava edges.
9. **End** — void sky, End stone, native dragon flash compositing (no purple rectangle artifacts).

## What to Record
- **Average FPS**, **1% lows**, **0.1% lows**, frame-time consistency, and any visible stuttering.
- **Shader compilation errors** or loader warnings in `latest.log`.
- **Visual artifacts** (compare screenshots side-by-side against V1.1.1 for identical `/tp` coordinates and yaw/pitch).

See [MANUAL_TEST_PROTOCOL.md](MANUAL_TEST_PROTOCOL.md) for the full capture table and statistical methodology.
