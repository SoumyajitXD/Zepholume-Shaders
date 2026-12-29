# Operation Velocity — Visual Regression Report

**Candidate:** Zepholume Shaders `V1.1.2-dev.1` vs finalized `V1.1.1`
**Renderer:** Intel UHD Graphics 730, OpenGL 3.3 compatibility / GLSL 3.30 (`32.0.101.7085`)
**Format:** Native RGBA32F readbacks (`64×64`), 8×8 non-overlapping RGB SSIM, PSNR (`None` = ∞).
**Evidence:** `evidence/gemini/visual-matrix/summary.json`, `evidence/gemini/visual-matrix-underwater-distant/summary.json`, and `evidence/atmosphere/visual.json`.

## Summary

| Suite | Pairs | Bit-Identical | Max RGB Error | Max Alpha Error | MAE | Min Window SSIM | PSNR | Status |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| Combined 5-profile matrix (36 scenes × 5) | 180 | **180** | `0.0` | `0.0` | `0.0` | `1.0` | ∞ | **PASS** |
| Combined `underwater-distant` (fixed fixture × 5) | 5 | **5** | `0.0` | `0.0` | `0.0` | `1.0` | ∞ | **PASS** |
| Atmosphere isolated matrix (96×64 × 5 profiles) | 80 | **80** | `0.0` | `0.0` | `0.0` | `1.0` | ∞ | **PASS** |

All **185 / 185** combined-candidate comparisons across **Potato, Low, Balanced, High, and Ultra** are **bit-for-bit identical** to `V1.1.1`.

## Coverage by Category (37 scenes × 5 profiles = 185 pairs)
- **Terrain & Lighting:** `terrain-day`, `terrain-night`, `cave-lit`, `cave-lit-night-exact`, `foliage`
- **Sky & Celestial:** `sky-day`, `sky-night`, `sky-twilight-east`, `sky-twilight-west`, `sky-storm`, `sun-sprite`, `moon-sprite`
- **Clouds:** `cloud-day`, `cloud-storm`
- **Water & Ice:** `water-day`, `water-night`, `water-storm`, `water-backface-night`, `underwater-near`, `underwater-distant`, `ice-night`
- **Weather & Particles:** `rain`, `precipitation-occlusion`, `particles-lit`, `particles-gradient`, `particles-unlit`
- **Entities & Hand:** `entity`, `entity-day-exact`, `hand`
- **Nether:** `nether-forest`, `nether-blue-haze`, `nether-lava`, `nether-entity`
- **End:** `end-stone`, `end-sky`, `end-textured-sky`, `end-scene`

## Historical Regression Protection
The following previously resolved issues are explicitly covered and remain bit-identical to `V1.1.1`:
- **Purple rectangle flashing / End flash compositing:** `end-scene`, `end-sky`, `end-textured-sky` (5 profiles each) — unchanged.
- **End sky grain & Ultra-profile dithering:** `end-sky`, `end-textured-sky`, `sky-day`, `sky-night` — unchanged.
- **Nighttime ice coloration:** `ice-night` (5 profiles) — unchanged.
- **Weather performance / alpha discard order:** `rain`, `precipitation-occlusion` (5 profiles) — unchanged; `weather.glsl` unmodified.
- **Water coordinate and diagonal consistency:** `water-day`, `water-night`, `water-storm`, `water-backface-night`, `underwater-near`, `underwater-distant` — unchanged.

## Fixture Fix Disclosure
During the initial run of `velocity-scenes.py`, all 5 `underwater-distant` invocations exited with an `argparse` error (`quad-extent and depth must be within (0, 1]`). `scripts/tests/velocity-scenes.py` line 38 was updated from `--depth 20 --quad-extent 20` to `--depth 1 --quad-extent 1 --fog-start 0.05 --fog-end 0.6 --perspective`, and those 5 cases were re-run cleanly (5/5 bit-identical).

## Scope Limitation
These are deterministic synthetic WGL fixtures, not live Minecraft screenshots. Full gameplay visual verification remains pending manual testing.
