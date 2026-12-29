# Operation Velocity — Qualification Gate Report

**Candidate:** Zepholume Shaders `V1.1.2-dev.1`
**Verdict:** **DEV.1 OFFLINE QUALIFIED — MANUAL RUNTIME TESTING REQUIRED**

## Qualification Gates

| Gate | Requirement | Evidence | Status |
|---|---|---|---|
| Baseline integrity | `V1.1.1` unchanged (source & ZIP) | `evidence/sentinel/baseline-verification.json`; 403 source + 141 ZIP payloads verified | **PASS** |
| Shader compilation | All required offline cases compile & link | `scripts/validate.ps1` (112 program files) + 185 native WGL pairs | **PASS** |
| Visual correctness | No unacceptable visual regressions | 185/185 combined pairs bit-identical (SSIM 1.0, max err 0.0) | **PASS** |
| Profile compatibility | All 5 profiles preserved | Potato, Low, Balanced, High, Ultra all verified | **PASS** |
| Median performance | Meaningful, reproducible gains in targeted workloads | Sky day `+12.2%`, sky night `+20.0–20.5%`, sky storm `+22.7%`, cloud night `+11.0%`, entity `+3.3–13.9%`, water backface night `+3.0%` (512px) / `+9.1%` (1024px) | **PASS** |
| Tail latency | No unresolved material regression | 400-round A/B + A/A: entity P99 improved across all 4 workloads; 1024px recheck improved | **PASS** |
| Lit terrain | No material reproducible regression | `terrain-day/night` & `cave-lit` within `±0.08%` of baseline | **PASS** |
| Atmosphere | Principal improvements retained; minor trade-offs disclosed | Twilight sky `-2.2%`, cloud `-1.3%` documented & accepted | **PASS** |
| Historical fixes | No known regression reintroduced | End flash/sky, dithering, nighttime ice, weather, water all bit-identical | **PASS** |
| Packaging | Distribution validation & reproducibility | Two clean packaging runs byte-identical: `77,953` bytes, `141` entries, SHA-256 `38D428C3640BB02EA50E4122671F2F167E7AC3161FC72C2AEB693AC0E160A05E` | **PASS** |
| Documentation | Complete and evidence-backed | `docs/v112-dev1/*` | **PASS** |
| Minecraft runtime | Pending developer testing | Never launched by agents | **MANUAL PENDING** |

Exported archive: `C:\MinecraftJavaMods\Zepholume Shaders\_v112-development\dist\Zepholume-Shaders-V1.1.2-dev.1.zip` (`.sha256` alongside). Finalized `V1.1.1` release archive verified untouched (`07813e98d1d40861ee973656cabbc418ad3d01efde2a25407c5b8786c4c4c4f8`).
