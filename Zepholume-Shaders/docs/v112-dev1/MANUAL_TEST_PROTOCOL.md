# Manual Minecraft qualification — V1.1.2-dev.1

The developer performs every Minecraft launch and gameplay action. Use the finalized V1.1.1 and the Dev.1 archive side by side. Keep the stable archive available for immediate rollback.

## Setup and reproducibility

1. Use the same primary instance, Minecraft 1.20.1 / Forge 47.4.32 / Oculus 1.8.0 / Compilium 1.1.0-dev.1 where verified. Record actual versions, Intel driver, resolution, GUI scale, Java version, allocation, JVM options and OS. Record both ZIP SHA-256 values from the artifact manifest.
2. Use a backed-up or disposable test world. Create a fixed scene list recording seed/world, dimension, `/tp` coordinates plus yaw and pitch, local weather/time, biome, render options and screenshots. Use the identical world or world-copy state for each archive. Record a scene before collecting its numbers.
3. Start with Balanced using preset defaults, and repeat for Ultra and Potato/Low/High. Reset each profile and compare the exact same options. Keep fullscreen/window mode, 1920×1080 (or the recorded resolution), graphics/particles/cloud and mipmap settings, entity distance, simulation distance and shader render quality constant. VSync off; unlimited or sufficiently high FPS cap. Do not change dynamic resolution or render scale.
4. Test 8 chunks with a fixed simulation distance first. Repeat the same scenes at 16 chunks with simulation distance fixed, or record the separately chosen stress simulation distance and keep it equal for A/B. Pre-generate/chunk-load the steady-state route and let compilation, autosave and loading settle. Exclude initial shader reload time from steady-state measurement; record it separately if desired.
5. Collect a neutral 30-second warm-up after each pack/profile switch and an additional 60-second measurement of fixed-view steady state. Repeat at least three paired A/B runs in AB, BA, AB order (increase to six pairs if intervals overlap). Alternate pack order between scenes to reduce thermal and drift bias. Keep background programs closed and power/temperature conditions similar. Restart the test route from identical coordinates and time; do not restart the game solely between pack switches unless equally for both.
6. Use Compilium Advanced HUD where available and record raw frame-time samples through its supported logging/export or an existing frame-capture tool. Save the raw samples and screenshots. If HUD offers only aggregates, record the available values with their definitions and mark the unsupported tail metric unavailable. Compute average FPS as total rendered frames divided by elapsed seconds, median and P95/P99/P99.9 frame times, 1% low as 1000 divided by the mean slowest 1% frame times (ms), and 0.1% low similarly when enough frames exist. Record sample standard deviation or variance. Do not substitute 1/P99 as the mean-tail low metric. For a robust 0.1% low collect enough frames; at low FPS use longer capture intervals.

## Scene matrix

| Scene | Fixed steady-state view and motion check |
|---|---|
| Overworld terrain | Day (6000), sunrise (0), sunset (12000), night (18000), open grass, trees/leaves, directional surfaces and far horizon. Use a fixed world position for each lighting condition. |
| Weather | Clear, rain, thunderstorm at identical time; snow in a snowy biome. Include close precipitation, sky and terrain, transition with camera fixed. |
| Clouds and sky | Frame horizon and zenith, sun and moon, sunrise/sunset, clouds across view; compare cloud shape, coverage, motion, edge transparency/light and overcast. |
| Water | Open ocean and river/shallow pool, high and low grazing angles, clear and rain, night, twilight, underwater, waterline, waterfall seam; compare through camera translation along shore. |
| Cave and artificial light | Zero-light cave, weak torch ramp, full torch/lava block light, torches near entrance and exposed ice at day/night; test Night Vision and submerged ice separately. |
| Entity and particles | Passive and hostile mobs, entity hurt flashes, held items/hands, block entities, particle splash and glow, glass and translucent ice. |
| Nether | Multiple biomes (wastes, crimson, warped, soul sand, basalt), open view and enclosed cave, lava, haze depth and bright lava edges. |
| End | Void sky, End stone, structures, native dragon flash during fight and post-fight, view edges while rotating. Preserve legitimate flash and reject rectangular purple overlay. |
| Transitions | Dimension travel, rain start/stop, sunrise/sunset and water entry/exit. Compare seamlessness and logs. |

For time/weather reproducibility in a disposable cheats-enabled world, use `/gamerule doDaylightCycle false`, `/gamerule doWeatherCycle false`, `/time set <ticks>`, `/weather clear|rain|thunder` and the recorded `/tp` positions, then restore gamerules after testing. Keep entities and other simulation conditions equivalent. Use natural time/weather cycling for transition tests and record the selected ranges.

## Separate 8- and 16-chunk movement/stutter runs

- Record an identical path over pre-generated terrain for each pack, 120 seconds per capture. Reload the same route origin and state, hold movement speed and yaw/pitch sequence constant, and include terrain/cloud/water/vegetation coverage. At 16 chunks check far fog and increased geometry.
- Separately capture an identical flight into ungenerated terrain from world copies. Keep route, seed, timing, entity state and simulation distance identical. Mark results as chunk-loading stress, and keep them out of steady-state results. Record JVM GC pauses, CPU load, GPU engine usage, shader reload events and chunk queues if available.
- Compare GPU-bound fixed scenes at resolution above, then optionally repeat both archives at 1280×720 to diagnose GPU limitation separately, with the same settings within each lower-resolution A/B pair. CPU-bound or loading-limited scenes may have little FPS response even when shader draws get cheaper.

## Acceptance and report template

| Run | ZIP/hash | Instance | Profile | Distance | Scene/coordinate | Order | Duration | Frames | Avg FPS | 1% low | 0.1% low | Median ms | P99 ms | Variance | Notes/screenshots |
|---|---|---|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| | | | | | | | | | | | | | | | |

Compare per-scene paired medians and tail values, then summarize ratios across equivalent workload types. Report improvement as `(candidate FPS / baseline FPS - 1) × 100` and frame-time reduction as `(1 - candidate ms / baseline ms) × 100`. Use matched screenshots and zoom sensitive regions; reject unexplained noticeable changes, artifact returns, shader errors or reproducible tail regressions. Do not infer overall runtime FPS from offline GPU timer measurements. Record logs, patched shader output where supported, and explicit developer approval before V1.1.2 finalization. Rollback by selecting the preserved stable V1.1.1 ZIP.
