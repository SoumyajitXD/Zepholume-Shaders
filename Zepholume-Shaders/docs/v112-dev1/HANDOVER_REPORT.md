# Operation Velocity — Engineering Handover Report

**Candidate:** Zepholume Shaders `V1.1.2-dev.1`
**Baseline:** Zepholume Shaders `V1.1.1` (tag `v1.1.1`, commit `c1c6ba4bce33bae49de03a253379aaadc2858c80`)
**Development Workspace:** `C:\MinecraftJavaMods\Zepholume Shaders\_v112-development` (branch `velocity-dev1`)
**Primary Qualification GPU:** Intel UHD Graphics 730 (OpenGL 3.3 compatibility, GLSL 3.30, driver `32.0.101.7085`)
**CPU:** Intel Core i3-12100

## 1. Handover Summary

OpenAI Codex was interrupted after integrating the Atmosphere and narrower Hotpath optimizations, completing the 38-workload `timing-final` native GPU benchmark matrix, and beginning Sentinel's final combined-candidate qualification.

Before modifying any files, a full recovery checkpoint of Codex's working-tree patch, `git status`, `docs/v112-dev1/`, and `velocity-scenes.py` was saved to the session scratch directory.

### What Codex Completed (Preserved)
- Isolated development clone `_v112-development` on branch `velocity-dev1` at tag `v1.1.1`.
- Baseline verification (`evidence/sentinel/baseline-verification.json`): 403/403 source archive payloads identical to Git archive; 141/141 release ZIP payloads identical; CRC and case-collision checks clean.
- **Atmosphere** (`shaders/lib/sky_fragment.glsl`, `shaders/lib/cloud_fragment.glsl`, `shaders/lib/water.glsl`): AT-01, AT-02, AT-03 integrated; documented in `ATMOSPHERE_REPORT.md` and `ATMOSPHERE_AUDIT.md`; 80/80 isolated visual pairs bit-identical; 16-row native timer-query trial in `evidence/atmosphere/timings.json`.
- **Hotpath** (`shaders/lib/lighting.glsl`): narrower variant guarding `blockLight <= 0.10` with `#ifndef ZEPH_TERRAIN_PROGRAM`, plus `skyWeight == 0.0` early return and `daylight < 1.0` lunar guard.
- Version bump and tooling updates for `1.1.2-dev.1` across `shaders/shaders.properties`, `CHANGELOG.md`, `README.md`, `scripts/package.ps1`, `scripts/validate.ps1`, and test scripts.
- Primary QA logs (`evidence/primary-qa/`): archive path regression (5 tests OK), math regression, metadata/version tests, package tests (21 checks), profile config tests.
- Sentinel corpus reconstruction and combined-candidate `timing-final` (38 fixtures, 120 balanced A/B batches × 8 draws, 0 failures).

### What Gemini Recovered, Investigated, Verified, and Completed
- **Entity P99 investigation** (`evidence/gemini/deep-timing/summary.json`, 400 rounds × 8 draws = 3,200 draws per version + A/A controls): proved the earlier isolated entity P99 regression was non-reproducible scheduling jitter. Both `Balanced-entity` and `Ultra-entity` (and `-day-exact`) improve median, P95, and P99 at 400 rounds.
- **Twilight regression investigation** (400 rounds × 8 draws + A/A control): confirmed small reproducible control-flow overhead on twilight sky (`-2.20%` east, `-2.28%` west) and twilight clouds (`-1.33%`), accepted because the same guards save 7×–8× more absolute GPU time in day, night, and storm workloads.
- **1024×1024 scaling verification** (`evidence/gemini/deep-timing/summary.json` and `recheck-1024.json`): confirmed major gains persist at 1024×1024 (`Ultra-sky-day +16.63%`, `Ultra-sky-night +20.03%` on recheck, `Ultra-cloud-night +16.96%`, `Ultra-water-backface-night +9.06%`, `Ultra-entity +5.31%` on recheck, `Ultra-entity-day-exact +13.88%`).
- **Full 185-pair visual regression matrix** across all 5 quality profiles (Potato, Low, Balanced, High, Ultra): fixed a fixture parameter bound typo in `scripts/tests/velocity-scenes.py` (`underwater-distant` `--depth 20 --quad-extent 20` → `--depth 1 --quad-extent 1 --fog-start 0.05 --fog-end 0.6 --perspective`). All **185 / 185** rendered pairs passed **bit-identically** (SSIM = 1.0, PSNR = ∞, MAE = 0.0, max RGB = 0.0, max alpha = 0.0).
- **Structural validation**: `scripts/validate.ps1 -Mode Source -ExpectedVersion 1.1.2-dev.1` passed (112 program files).
- **Documentation and deterministic packaging**: completed all Velocity reports and exported two clean deterministic runs of `Zepholume-Shaders-V1.1.2-dev.1.zip`.

### Unchanged & Prohibited Actions
- Finalized `V1.1.1` source and release ZIP untouched.
- Version retained at `1.1.2-dev.1` (not incremented to `dev.2` or finalized as public release).
- **Minecraft was NEVER launched.** No launcher, gameplay session, or publishing action was initiated.
