# Operation Velocity — Combined Performance Report

**Hardware:** Intel UHD Graphics 730 (driver `32.0.101.7085`), Intel Core i3-12100, OpenGL 3.3 compatibility / GLSL 3.30.
**Methodology:** Standalone WGL `GL_TIME_ELAPSED` timer queries enclosing 8 draws per sample, interleaved balanced A/B ordering, explicit warmup rounds, paired bootstrap 95% intervals. These are **synthetic shader-stage timings**, NOT Minecraft FPS claims.

## 1. Combined-Candidate 512×512 Matrix (`evidence/sentinel/timing-final/summary.json`)

120 balanced A/B rounds × 8 draws per workload (0 failures). Positive reduction means lower GPU execution time (faster candidate).

| Workload | Baseline med (µs) | Candidate med (µs) | Reduction | 95% Paired CI | Base / Cand P95 (µs) | Base / Cand P99 (µs) |
|---|---:|---:|---:|---:|---:|---:|
| `Balanced-terrain-day` | 281.77 | 281.77 | +0.00% | [-0.00, +0.00] | 319.86 / 315.70 | 329.24 / 323.97 |
| `Ultra-terrain-day` | 296.46 | 296.48 | -0.00% | [-0.01, +0.00] | 334.03 / 332.69 | 341.02 / 338.60 |
| `Balanced-terrain-night` | 265.82 | 265.82 | +0.00% | [-0.00, +0.01] | 375.03 / 347.85 | 423.93 / 441.60 |
| `Ultra-terrain-night` | 265.23 | 265.24 | -0.00% | [-0.02, +0.00] | 391.38 / 404.11 | 540.49 / 459.76 |
| `Balanced-cave-lit` | 298.23 | 298.23 | +0.00% | [-0.00, +0.00] | 339.91 / 329.40 | 379.80 / 349.67 |
| `Ultra-cave-lit` | 296.66 | 296.67 | -0.00% | [-0.01, +0.01] | 403.70 / 419.41 | 471.63 / 880.22 |
| `Balanced-cave-lit-night-exact` | 147.65 | 147.65 | +0.00% | [-0.00, +0.00] | 182.06 / 168.99 | 461.14 / 191.47 |
| `Ultra-cave-lit-night-exact` | 147.16 | 147.17 | -0.00% | [-0.00, +0.00] | 168.69 / 176.59 | 196.87 / 229.25 |
| `Balanced-sky-day` | 240.37 | 211.11 | **+12.17%** | [+12.17, +12.18] | 314.22 / 264.09 | 551.30 / 525.86 |
| `Ultra-sky-day` | 240.21 | 210.69 | **+12.29%** | [+12.29, +12.29] | 339.16 / 331.88 | 518.18 / 479.45 |
| `Balanced-sky-night` | 239.31 | 190.15 | **+20.54%** | [+20.54, +20.54] | 269.83 / 230.23 | 329.22 / 242.50 |
| `Ultra-sky-night` | 247.73 | 198.14 | **+20.02%** | [+20.02, +20.02] | 402.75 / 380.83 | 531.26 / 544.19 |
| `Balanced-cloud-day` | 297.56 | 300.62 | -1.03% | [-1.03, -1.03] | 334.09 / 329.96 | 372.98 / 360.33 |
| `Ultra-cloud-day` | 426.88 | 425.48 | +0.33% | [+0.24, +0.40] | 462.04 / 459.95 | 482.79 / 475.48 |
| `Balanced-cloud-storm` | 268.21 | 268.77 | -0.21% | [-0.21, -0.21] | 297.62 / 307.48 | 316.84 / 330.51 |
| `Ultra-cloud-storm` | 284.92 | 280.98 | **+1.38%** | [+1.38, +1.38] | 322.27 / 315.30 | 358.81 / 348.65 |
| `Balanced-water-day` | 342.45 | 348.42 | -1.75% | [-1.90, -1.58] | 468.79 / 442.79 | 655.60 / 487.88 |
| `Ultra-water-day` | 376.66 | 369.56 | **+1.89%** | [+1.88, +1.89] | 411.55 / 405.11 | 422.56 / 478.66 |
| `Balanced-water-night` | 327.96 | 328.00 | -0.01% | [-0.03, +0.00] | 451.31 / 433.27 | 820.98 / 749.02 |
| `Ultra-water-night` | 360.24 | 349.43 | **+3.00%** | [+3.00, +3.00] | 360.37 / 349.69 | 1134.41 / 759.12 |
| `Balanced-water-backface-night` | 276.80 | 276.65 | +0.05% | [+0.05, +0.06] | 276.82 / 276.67 | 276.83 / 276.70 |
| `Ultra-water-backface-night` | 285.28 | 276.87 | **+2.95%** | [+2.95, +2.95] | 285.32 / 276.88 | 285.97 / 277.41 |
| `Balanced-rain` | 66.66 | 66.66 | +0.00% | [-0.01, +0.01] | 66.71 / 66.71 | 66.73 / 66.81 |
| `Ultra-rain` | 66.79 | 66.66 | +0.19% | [+0.03, +0.33] | 66.92 / 66.69 | 66.95 / 66.95 |
| `Balanced-particles-lit` | 124.07 | 125.67 | -1.29% | [-1.30, -1.19] | 124.10 / 125.72 | 124.35 / 199.17 |
| `Ultra-particles-lit` | 124.24 | 125.29 | -0.84% | [-0.95, -0.84] | 124.27 / 125.31 | 124.33 / 125.33 |
| `Balanced-particles-gradient` | 124.07 | 122.48 | **+1.28%** | [+1.22, +1.35] | 124.08 / 122.58 | 124.09 / 122.67 |
| `Ultra-particles-gradient` | 124.24 | 122.17 | **+1.66%** | [+1.55, +1.67] | 124.29 / 122.19 | 124.31 / 122.21 |
| `Balanced-entity` | 235.46 | 227.81 | **+3.25%** | [+3.21, +3.29] | 235.53 / 227.94 | 235.70 / 280.96 |
| `Ultra-entity` | 266.55 | 252.22 | **+5.38%** | [+5.32, +5.38] | 266.60 / 252.24 | 266.77 / 253.29 |
| `Balanced-entity-day-exact` | 235.46 | 205.81 | **+12.59%** | [+12.59, +12.59] | 235.51 / 205.84 | 235.53 / 205.86 |
| `Ultra-entity-day-exact` | 266.38 | 229.63 | **+13.80%** | [+13.79, +13.86] | 266.40 / 229.70 | 321.80 / 230.70 |
| `Balanced-nether-forest` | 274.66 | 274.53 | +0.05% | [+0.00, +0.08] | 274.77 / 274.55 | 275.49 / 275.09 |
| `Ultra-nether-forest` | 279.83 | 280.04 | -0.07% | [-0.08, +0.00] | 279.84 / 280.08 | 279.86 / 280.11 |
| `Balanced-end-stone` | 222.02 | 221.90 | +0.06% | [+0.00, +0.10] | 222.14 / 221.92 | 222.50 / 221.92 |
| `Ultra-end-stone` | 242.77 | 242.97 | -0.08% | [-0.09, -0.01] | 242.79 / 243.02 | 242.82 / 243.24 |
| `Balanced-end-sky` | 28.33 | 28.20 | +0.46% | [+0.05, +0.55] | 28.37 / 28.22 | 28.43 / 28.26 |
| `Ultra-end-sky` | 28.20 | 28.35 | -0.53% | [-0.55, -0.05] | 28.22 / 28.39 | 28.24 / 28.83 |

## 2. Twilight Investigation & 400-Round Atmosphere Check (`evidence/gemini/deep-timing/summary.json`)

| Workload | Rounds | Base med (µs) | Cand med (µs) | Reduction | Base / Cand P99 (µs) | Win % |
|---|---:|---:|---:|---:|---:|---:|
| `Ultra-sky-twilight-east` | 400 | 293.03 | 299.49 | -2.20% | 378.11 / 346.61 | 12.8% |
| `Ultra-sky-twilight-west` | 400 | 293.00 | 299.70 | -2.28% | 293.43 / 345.67 | 1.0% |
| `Ultra-sky-twilight-aa` (control) | 400 | 293.18 | 293.00 | +0.06% | 293.42 / 352.54 | 63.8% |
| `Ultra-cloud-twilight` | 400 | 499.56 | 506.19 | -1.33% | 548.01 / 569.40 | 3.0% |
| `Ultra-cloud-night` | 400 | 458.80 | 408.25 | **+11.02%** | 927.52 / 803.33 | 92.2% |
| `Ultra-sky-storm` | 400 | 221.68 | 171.31 | **+22.72%** | 596.74 / 542.18 | 88.2% |

Twilight overhead (`+6.5 µs` sky, `+6.6 µs` clouds) is reproducible and caused by active zero-weight guards. It is intentionally accepted because the same guards save **−29.5 to −50.6 µs** across day, night, and storm phases, which dominate gameplay duration.

## 3. Higher-Resolution (1024×1024) Scaling Check

| Workload | Rounds | Base med (µs) | Cand med (µs) | Reduction | Win % | Note |
|---|---:|---:|---:|---:|---:|---|
| `Ultra-sky-day-1024` | 160 | 1008.65 | 840.87 | **+16.63%** | 86.2% | `deep-timing` |
| `Ultra-sky-night-1024` | 240 | 988.89 | 790.81 | **+20.03%** | 100.0% | `recheck-1024` |
| `Ultra-cloud-night-1024` | 160 | 2136.17 | 1773.89 | **+16.96%** | 83.8% | `deep-timing` |
| `Ultra-water-backface-night-1024` | 160 | 1219.49 | 1109.03 | **+9.06%** | 78.1% | `deep-timing` |
| `Ultra-entity-1024` | 240 | 1063.21 | 1006.74 | **+5.31%** | 80.8% | `recheck-1024` (r1 had clock jitter) |
| `Ultra-entity-day-exact-1024` | 240 | 1063.21 | 915.64 | **+13.88%** | 95.0% | `recheck-1024` |
| `Ultra-terrain-day-1024` | 160 | 1182.77 | 1183.02 | -0.02% | 17.5% | neutral as intended |

**Important caveat:** None of these isolated GPU-stage percentages should be converted into a claimed Minecraft FPS improvement. Real-world FPS depends on CPU/chunk/GC load, draw-call count, and scene composition.
