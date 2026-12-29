# Operation Atmosphere qualification

Three independent path-specific treatments were tested against the final V1.1.1 shader payload extracted from its production ZIP (SHA-256 `07813e98d1d40861ee973656cabbc418ad3d01efde2a25407c5b8786c4c4c4f8`). The trial tree changed only the three files below. Each affected program's include graph includes its own treatment; the sky and cloud variants do not include water.glsl. Water uses neither sky_fragment.glsl nor cloud_fragment.glsl. The isolated candidate changes were integrated after all 80 image comparisons passed. The combined candidate still requires a separate measurement and manual gameplay qualification.

## Optimization ledger

| ID | Location | Change and rationale | Trial result | Verdict |
|---|---|---|---|---|
| AT-01 | `shaders/lib/sky_fragment.glsl`, `zephSkyDome` | Evaluate twilight tint/arch only if exact twilight weight >0; evaluate solar shoulder/core/aureole only if solar or twilight term is positive; suppress lunar dot/glow when its illumination is zero. Retain the original expression and operation order inside active effects. | Ultra day −12.3%, night −20.0%, full overcast −22.8% median elapsed; dusk +2.2% time. 20 visual pairs exact. | ACCEPTED, offline improvement demonstrated with twilight cost disclosed |
| AT-02 | `shaders/lib/cloud_fragment.glsl`, `zephCloudRelief` | Evaluate solar direct relief, occlusion and rim only if direct weight >0; zero lunar weight bypasses solely the lunar phase. The baseline already bypasses direct/lunar relief when fully overcast. Density, opacity, coverage and noise remain identical. | Ultra night −10.9% median elapsed and repeated; day/storm −0.3/−1.3%, twilight +1.3%. 20 visual pairs exact. | ACCEPTED, offline improvement demonstrated with twilight cost disclosed |
| AT-03 | `shaders/lib/water.glsl`, `zephWaterSurfaceLinear` | Test `NdotV > 0` before evaluating local incidence and moon direction/weight. A zero or negative front-facing cosine already disabled both lobes. No reflection or transmission math, wave phase, interpolation or skylight changes. | Night underside −5.7% median elapsed in both repetitions; front controls within 0.4%, underside day −1.8%. 40 visual pairs exact. | ACCEPTED, subset-specific offline improvement |

Prior work already handles shader profile specialization, noise/detail fade, water exposure and ripple distance gates, weather alpha discard, required texture sampling and End sky geometry guards. No changes to weather, Nether or End were selected from this workstream. The cost audit records deferred ideas and the source/history rationale.

## Native GL timer-query trial

Intel UHD Graphics 730, OpenGL compatibility 3.3, GLSL 3.30, driver 32.0.101.7085. The existing `prism-render.py` / `prism-variants.py` fixture infrastructure was used with a scratch copy of the renderer selecting V1.1.1 as the comparison target. 512 × 512 RGBA8 synthetic draws, Ultra profile, perspective projection. Each GPU timer query encloses eight draws. Both possible draw orders were used, with two warm-up batches per version, 120 interleaved paired repetitions per workload. Raw results include driver state, per-draw variance, query order, timestamps in nanoseconds and source hashes; repeated day/night conditions were run later in the same context. The interval in the table is the descriptive paired median improvement bootstrap (4,000 resamples, percentile 2.5–97.5%). Correlation and scheduling prevent treating it as an independent-session confidence interval. Positive improvement denotes lower elapsed GPU time. No whole-game FPS or runtime tail inference follows from these draws.

| Workload | Baseline median µs | Trial median µs | Median improvement | Paired bootstrap range % | Baseline / trial P95 µs | Baseline / trial P99 µs | Variance µs² baseline / trial |
|---|---:|---:|---:|---:|---:|---:|---:|
| 00-sky-day | 240.214 | 210.691 | +12.29% | [+12.29, +12.29] | 267.735 / 244.673 | 288.860 / 257.140 | 109.00 / 104.26 |
| 01-sky-night | 247.734 | 198.133 | +20.02% | [+20.02, +20.03] | 276.113 / 232.018 | 298.772 / 244.933 | 136.92 / 127.34 |
| 02-sky-twilight | 293.007 | 299.494 | -2.21% | [-2.21, -2.21] | 326.469 / 333.404 | 344.103 / 395.337 | 194.48 / 286.58 |
| 03-sky-storm | 221.669 | 171.132 | +22.80% | [+22.80, +22.80] | 248.905 / 205.738 | 264.491 / 258.375 | 81.98 / 331.13 |
| 04-cloud-day | 427.720 | 426.478 | +0.29% | [+0.11, +0.45] | 596.875 / 573.807 | 1098.246 / 667.303 | 14098.95 / 3588.00 |
| 05-cloud-night | 460.434 | 410.192 | +10.91% | [+10.80, +11.01] | 518.850 / 463.528 | 547.859 / 478.179 | 468.54 / 331.12 |
| 06-cloud-twilight | 501.316 | 507.816 | -1.30% | [-1.38, -1.25] | 535.971 / 542.867 | 582.816 / 550.830 | 317.84 / 188.29 |
| 07-cloud-storm | 286.293 | 282.490 | +1.33% | [+1.25, +1.41] | 315.523 / 323.869 | 333.268 / 335.855 | 184.92 / 226.36 |
| 08-water-front-day | 297.778 | 296.731 | +0.35% | [+0.35, +0.35] | 366.574 / 380.562 | 466.063 / 407.069 | 1835.36 / 1343.63 |
| 09-water-front-night | 285.786 | 285.005 | +0.27% | [+0.27, +0.27] | 352.079 / 361.705 | 398.957 / 422.851 | 1610.97 / 1176.20 |
| 10-water-back-day | 296.796 | 291.408 | +1.82% | [+1.82, +1.82] | 336.589 / 327.125 | 365.118 / 371.280 | 1046.74 / 211.47 |
| 11-water-back-night | 284.784 | 268.603 | +5.68% | [+5.68, +5.68] | 313.963 / 303.361 | 350.551 / 341.361 | 151.71 / 257.24 |
| 12-sky-night | 247.734 | 198.133 | +20.02% | [+20.02, +20.03] | 336.141 / 275.678 | 365.644 / 323.193 | 1619.61 / 776.38 |
| 13-sky-day | 240.214 | 210.691 | +12.29% | [+12.29, +12.29] | 383.832 / 329.550 | 920.972 / 655.362 | 13788.24 / 9757.91 |
| 14-cloud-night | 460.148 | 409.945 | +10.91% | [+10.85, +10.97] | 501.469 / 468.435 | 576.238 / 496.392 | 448.53 / 464.89 |
| 15-water-back-night | 284.784 | 268.606 | +5.68% | [+5.68, +5.69] | 319.306 / 303.134 | 362.245 / 327.801 | 251.37 / 193.98 |

Raw evidence: [timings.json](../../../evidence/atmosphere/timings.json), [visual.json](../../../evidence/atmosphere/visual.json). Reproduction scripts `prepare.py` and `measure.py` reproduce the local scratch procedure with the paths recorded in the scripts. Run against a fresh scratch directory with the archived release pack and original test infrastructure available. Compilation/linking occurred on the driver for each invoked program pair; full program/profile/loader/dimension matrices are covered separately. No Minecraft process ran.

The twilight sky median rises by 2.2%, P95 by 2.1%, P99 by 14.9% and variance by 47%; twilight cloud median rises by 1.3%, P95 by 1.3%, while P99 drops by 5.5% and variance drops by 41%. The added gates are active in those scenes and add control flow; lower day/night and storm sky medians and night cloud medians justify trial retention pending combined and manual profiling. Water front-facing controls have ≤0.4% median gains, but their P95 rises 3.8% (day) and 2.7% (night). Night front P99 rises 6.0%; its variance falls 27.0%. Water underside night is representative of submerged viewing from below but this fixture isolates orientation; it has repeated median improvement 5.7% with P95 improvements 3.4% and 5.1%, and P99 improvements 2.6% and 9.5%. Underside day P99 rises 1.7%. These tails are synthetic query batches in one native context and cannot be translated directly to in-game frametime. The isolated results indicate a bounded water benefit on the backside and an essentially neutral front median; combined controls should be checked before final acceptance.

## Full-frame visual comparisons

80 deterministic rendered fixture pairs (5 profiles × 4 program/normal routes × 4 time/weather settings), 96×64 RGBA32F. Each had identical complete pixel buffers including alpha. All finite, driver GL error 0; per fixture global SSIM 1.0, PSNR infinite, mean/P99/max absolute RGB difference 0.0, max absolute alpha difference 0.0. All boundaries and individual pixels in these fixtures hence pass the supplied screening thresholds. These are synthetic fixtures with sampled texture patterns, normals and a fixed camera-space moon vector; neither screenshots from running Minecraft nor proof of gameplay visual equivalence. In particular real water slopes, ripple behavior over time, fog/weather transitions and runtime render states remain manual testing targets.

The following strips show baseline, candidate, and ×32 absolute RGB difference left-to-right. The black difference images show exact equality on the tested pixels.


**Ultra-sky-day**

![Baseline, trial, amplified difference](../../../evidence/atmosphere/images/Ultra-sky-day/comparison.png)

**Ultra-sky-night**

![Baseline, trial, amplified difference](../../../evidence/atmosphere/images/Ultra-sky-night/comparison.png)

**Ultra-sky-twilight**

![Baseline, trial, amplified difference](../../../evidence/atmosphere/images/Ultra-sky-twilight/comparison.png)

**Ultra-sky-storm**

![Baseline, trial, amplified difference](../../../evidence/atmosphere/images/Ultra-sky-storm/comparison.png)

**Ultra-cloud-night**

![Baseline, trial, amplified difference](../../../evidence/atmosphere/images/Ultra-cloud-night/comparison.png)

**Ultra-cloud-twilight**

![Baseline, trial, amplified difference](../../../evidence/atmosphere/images/Ultra-cloud-twilight/comparison.png)

**Ultra-water-front-day**

![Baseline, trial, amplified difference](../../../evidence/atmosphere/images/Ultra-water-front-day/comparison.png)

**Ultra-water-back-night**

![Baseline, trial, amplified difference](../../../evidence/atmosphere/images/Ultra-water-back-night/comparison.png)
