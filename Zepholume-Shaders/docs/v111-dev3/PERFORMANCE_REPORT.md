# Comparative GPU timings

UHD Graphics 730, Intel 32.0.101.7085, WGL compatibility 3.3/GLSL 3.30. Ultra, 512 × 512 RGBA8, equivalent per-case inputs. Source-over for translucent cases. No display, world simulation or chunk work. Each sample is eight draws under one GL_TIME_ELAPSED timer. Queries were batched and availability polled before collection. Four sessions used every permutation of all four versions, 120 repeats per version and session, with reversed workload orders and 480 samples per version and workload. Dev.2's original End suite was also replayed at 512 × 512, 1280 × 720, 1920 × 1080 plus dimension controls. Earlier five-session 56-round data includes weather tail excursions. All samples are preserved.

| Workload | 1.0.9 median µs | 1.1.0 | Dev.2 | Dev.3 | Median Δ | P95 Δ | P99 Δ |
|---|---:|---:|---:|---:|---:|---:|---:|
| Clouds | 434.83 | 425.91 | 425.91 | 426.89 | +0.23% | -5.22% | -6.43% |
| Dome | 196.25 | 240.21 | 240.21 | 240.21 | +0.00% | +11.51% | +14.90% |
| EndCube | 25.25 | 191.41 | 120.06 | 120.06 | +0.00% | +0.06% | +26.84% |
| EndFan | 23.72 | 23.72 | 23.74 | 28.23 | +18.89% | +18.69% | -68.80% |
| EndStone | 199.26 | 229.27 | 225.27 | 242.78 | +7.77% | +5.83% | +25.85% |
| Foliage | 250.73 | 296.48 | 296.48 | 296.48 | +0.00% | -1.56% | +3.10% |
| Glass | 316.31 | 305.82 | 308.75 | 308.26 | -0.16% | +9.76% | +12.21% |
| Ice | 320.54 | 309.99 | 332.21 | 335.17 | +0.89% | +3.51% | +76.17% |
| Lit | 264.36 | 124.09 | 124.09 | 124.09 | +0.00% | -9.77% | +5.63% |
| NetherFog | 198.70 | 280.40 | 280.40 | 279.84 | -0.20% | -7.58% | +5.44% |
| NetherLava | 198.70 | 236.48 | 236.48 | 236.57 | +0.04% | -2.89% | -11.69% |
| Terrain | 226.76 | 243.83 | 243.83 | 243.83 | +0.00% | -1.10% | -13.55% |
| Unlit | 262.47 | 80.73 | 80.73 | 80.73 | +0.00% | +0.01% | -3.43% |
| Water | 425.89 | 367.32 | 378.32 | 376.68 | -0.43% | -4.57% | -12.75% |
| Weather | 277.50 | 65.98 | 65.97 | 66.68 | +1.06% | -32.75% | -18.00% |

Median shifts reproduced across the four sessions. Weather moved +1.05% to +1.08%, water −0.44% to −0.42%, clouds +0.21% to +0.25%. The existing ripples, specular gating, early precipitation discard and cheaper cloud paths were retained. The earlier water flag failed to assign the material ID in the harness. Exclude trial m1 water. All comparative sessions above explicitly bind ID 10001. These results use a matched fixture, independent of the historical percentage series.

End fan costs +4.49 µs full coverage and stone +17.51 µs under deliberately magenta irradiance. The lightweight engineering budget for these corrective paths is a combined +25 µs across these two standalone 512² draws. Observed +22.00 µs. Textured sky showed flat median and Nether passed within the +3% median target. The fan cost reflects one affine varying plus a smoothstep, and the stone cost is restricted to the End material path. No extra draw or buffer is added.

Tail investigation. Ice's P99 aggregate rose 76% with individual sessions ranging −0.2% to +19.0%, illustrating how pooled quantiles depend on the shape of the sampled distribution. Ice P95 rose +0.9% to +15.2% in all four sessions, so a smaller tail cost remains plausible. End stone P95 rose in every session and is tracked alongside its median cost. Glass and unchanged lit particle shaders move in both directions by session, and shader-equivalent controls also show high-tail movement. Weather P95 ranged −62.2% to +17.6% across all-order runs. Keep the full distributions and report driver scheduling variability as a contributor, with exact responsibility unresolved. Gameplay frame-time tails require developer measurement.

To reproduce, generate the corpus with prism-variants.py using 1.0.9, 1.1.0, 1.1.1-dev.1 and candidate --features. Populate dev2/shaders from the verified Dev.2 ZIP and dev2-variants from a corpus generated before switching from Dev.2. Run python scripts/tests/prism-matrix.py WORK NEW_DIR --all-orders from the pack directory. Optional workload names specify order. JSON results store every query, variance, settings and shader identities. See the included evidence archive for the run commands and raw samples.
