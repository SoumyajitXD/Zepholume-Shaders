# Operation Hotpath — Engineering & P99 Investigation Report

## 1. Integrated Changes (`shaders/lib/lighting.glsl`)

Three mathematically exact early-out guards are integrated in the frozen `V1.1.2-dev.1` candidate:

| ID | Guard | Scope | Rationale |
|---|---|---|---|
| HP-01 | `if (blockLight <= 0.10) return linearColour;` | `#ifndef ZEPH_TERRAIN_PROGRAM` | The block-light warmth ramp is exactly zero at and below `0.10`. Terrain was excluded after initial benchmarks showed a repeatable lit-terrain/cave regression (`-2.18%` to `-5.17%`). |
| HP-02 | `if (skyWeight == 0.0) return zephBlockLightWarmthFromLevels(...);` | All programs | All celestial modulation in `zephApplySceneLighting` is identity when skylight exposure is zero. Moves `facing` dot product below the early return. |
| HP-03 | `if (daylight < 1.0) { ... }` | `ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY >= 2` | Lunar directional term contributes nothing at full daylight. |

All 65/65 matched lighting/entity/particle/terrain comparisons across Potato, Low, Balanced, High, and Ultra are **bit-identical** to `V1.1.1` (verified inside the 185-pair combined visual matrix).

## 2. Narrower Lighting Variant Verification (Lit Terrain / Caves)

After excluding terrain from HP-01 (`#ifndef ZEPH_TERRAIN_PROGRAM`), `timing-final` (120 rounds × 8 draws) and `deep-timing` (400 rounds × 8 draws) confirm **zero regression** on lit terrain and caves:

| Workload | Rounds | Baseline med (µs) | Candidate med (µs) | Reduction | Win % |
|---|---:|---:|---:|---:|---:|
| `Balanced-terrain-day` | 120 | 281.77 | 281.77 | +0.00% | — |
| `Ultra-terrain-day` | 120 | 296.46 | 296.48 | -0.00% | — |
| `Balanced-terrain-night` | 120 | 265.82 | 265.82 | +0.00% | — |
| `Ultra-terrain-night` | 120 | 265.23 | 265.24 | -0.00% | — |
| `Balanced-cave-lit` | 120 | 298.23 | 298.23 | +0.00% | — |
| `Ultra-cave-lit` | 400 | 296.66 | 296.91 | -0.08% | 43.5% |
| `Balanced-cave-lit-night-exact` | 120 | 147.65 | 147.65 | +0.00% | — |
| `Ultra-cave-lit-night-exact` | 120 | 147.16 | 147.17 | -0.00% | — |

## 3. Entity P99 Latency Investigation

### Background
An initial 120-round screening run (`evidence/sentinel/timing`) observed worse entity P99 (`Balanced-entity` `308.12 → 830.77 µs`, `Ultra-entity` `396.53 → 796.44 µs`) despite faster medians (`+3.22%`, `+5.38%`). However, the A/A noise control itself showed extreme isolated P99 swings (`Ultra-entity` A/A: `474.61 → 831.52 µs`).

### High-Sample-Count Investigation (`evidence/gemini/deep-timing/summary.json`)
To separate genuine shader behavior from GPU scheduling jitter, we ran **400 interleaved balanced rounds × 8 draws (3,200 draws per version)** with 12 warmup rounds, plus matched A/A controls and a 1024×1024 scaling recheck:

| Workload | Rounds | Base med | Cand med | Med red. | Base P95 | Cand P95 | Base P99 | Cand P99 | Spikes >1.25× (B/C) | Win % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `Balanced-entity` (A/B) | 400 | 235.47 | 227.71 | **+3.29%** | 266.76 | 259.35 | **488.51** | **279.65** | 7 / 4 | 90.2% |
| `Balanced-entity` (A/A) | 400 | 235.46 | 235.48 | -0.01% | 295.22 | 293.87 | 319.32 | 309.77 | 23 / 20 | 30.2% |
| `Ultra-entity` (A/B) | 400 | 266.38 | 252.41 | **+5.24%** | 313.57 | 300.84 | **339.98** | **312.57** | 7 / 3 | 83.2% |
| `Ultra-entity` (A/A) | 400 | 266.55 | 266.38 | +0.06% | 317.93 | 320.40 | 335.58 | 336.46 | 6 / 7 | 63.2% |
| `Balanced-entity-day-exact` | 400 | 235.47 | 205.99 | **+12.52%** | 283.38 | 253.09 | **299.45** | **271.34** | 7 / 18 | 86.5% |
| `Ultra-entity-day-exact` | 400 | 266.57 | 229.47 | **+13.92%** | 316.58 | 284.27 | **332.27** | **299.29** | 4 / 19 | 87.5% |
| `Ultra-entity-1024` (r2) | 240 | 1063.21 | 1006.74 | **+5.31%** | 1576.46 | 1518.12 | **1670.49** | **1609.63** | 36 / 38 | 80.8% |
| `Ultra-entity-1024` (A/A r2) | 240 | 1062.93 | 1062.94 | -0.00% | 1200.75 | 1171.63 | 1445.14 | 1428.49 | 9 / 4 | 38.8% |
| `Ultra-entity-day-exact-1024` | 240 | 1063.21 | 915.64 | **+13.88%** | 1339.99 | 1174.35 | **1538.94** | **1295.66** | 14 / 16 | 95.0% |

### Root-Cause Verdict
The initial 120-round entity P99 spike was **transient GPU scheduling/clock jitter**, not a shader regression. With 400 rounds at 512×512 and 240 rounds at 1024×1024 (recheck r2), median, P95, and P99 **all improved** on every entity workload. HP-01/HP-02/HP-03 are **retained**.

### Minor Particle Trade-Off
On uniformly lit particles (`blockLight > 0.10`), HP-01 is active and adds a small reproducible branch check:
- `Balanced-particles-lit` (400 rounds): `124.07 → 125.69 µs` (`-1.30%`, P99 improved `184.37 → 174.45 µs`).
- `Ultra-particles-lit` (400 rounds): `124.25 → 125.29 µs` (`-0.84%`, P99 improved `191.74 → 183.05 µs`).
- When block light varies across a gradient (`particles-gradient`, 120 rounds): `Balanced +1.28%`, `Ultra +1.66%`.

This ≤1.6 µs lit-particle cost is negligible relative to the `+3.3%` to `+13.9%` (`-7.8` to `-37.1 µs`) gains on entities and is accepted.
