# Operation Prism development ledger

## Event Horizon continuation — V1.1.1-dev.2

The active checkout began at `66ccba0`, following `e2f3541`, `18a4729`, `5cd7221`, `6d2e45b`, `e449129` and the `d843225` dev.1 checkpoint. The preserved distribution inventory and the checkpoint explicitly identify dev.2 as unexported. The current target is dev.2. The previous continuation's path ending in “dev-3” describes its chat workspace and is not a distribution version.

`f331682` reuses the fog palette and specialises the End's basic, textured and terrain stages. `6bc3c9c` retargets the metadata and implements the four validator contracts. Evidence from this continuation is in the Operation Prism Event Horizon output directory. Qualification, timing and open gates are recorded in the reports alongside this ledger.

## Historical ledger entries

The following dated-by-commit entries describe the earlier checkpoints and use the version and status applicable at that point.

Status: UNQUALIFIED DEVELOPMENT CHECKPOINT — ADDITIONAL WORK REQUIRED.

## End atmosphere continuation

Resumed from `e2f3541`. The log places the End pipeline creation at 16:35:14, the first capture at 16:35:29, the dragon kill at 16:35:58 and the second capture at 16:36:02. Minecraft 26.1.2 bytecode shows that the dragon event sets `createWorldFog`, `GameRenderer` uses the boss overlay to gate the sky pass, and the kill handler hides the event and opens the exit portal. Installed Iris 1.11.4 maps `END_SKY` to `gbuffers_skytextured` and can submit it under `CUSTOM_SKY`. Oculus 1.8.0 also uses `CUSTOM_SKY` at sky entry. The log provides no draw or uniform capture for either frame. The skipped sky pass and the portal's local lighting are plausible explanations for different parts of the observed change.

Both End sky programs now use the display-space End fog palette. The textured path keeps one source sample and its alpha, with luminance detail capped at 0.012 and faded toward the horizon on Low and above. Directional tiers add broad glow and a one-code static dither. The sky vertex stage prepares the frame-constant fog palette and projects the High and Ultra rays into the camera basis before interpolation. Terrain ambient still follows its sampled lightmap, material tint and fixed exposure grade. Sky colors and distance fog are applied in the gbuffers, and the pack has no End composite or final program.

- Glslang 16.4.0 compiled and linked 140 End program pairs across five profiles and two standalone loader models with zero warnings. The existing structural validator passed 112 program files with `-ExpectedVersion 1.1.1-dev.1`, matching the source metadata.
- Installed Iris 1.11.4 (26.1.2), Iris 1.10.8 (1.21.11) and Oculus 1.8.0 (Forge 1.20.1) each transformed and linked 15 focused sky and terrain pairs with fixture attributes and installed render-stage ordinals. The Oculus Ultra textured fragment emitted GLSL 410 core for both archived dev.1 and the candidate. The older Fabric 1.20.1 Iris lane lacked a loader JAR.
- Forty-nine synthetic draws on Intel UHD Graphics 730, OpenGL 4.6.0 compatibility, driver 32.0.101.7085, covered both sky programs, terrain, camera rotation, black and bright fog, four source texture cases, and RGBA32F and RGBA8. Candidate alpha and finite-range checks passed. In the matched Ultra fixture the peak white-versus-black RGB swing went from 0.994 to 0.012, the maximum basic-sky/terrain fog difference at the horizon was 0.002, and dither shortened the sampled blue quantization plateau from 41 to 15 pixels.
- The 512×512 RGBA8 timer fixture used six warm-up batches per version, then 24 interleaved batches of 12 draws and deferred query retrieval. Median/P95 microseconds per draw for V1.1.0, dev.1 and candidate respectively were **63.4/76.8, 60.6/76.2, 74.5/87.1** for Potato textured sky, **194.5/236.7, 194.7/215.0, 137.6/154.5** for Ultra textured sky, **23.7/23.7, 23.7/23.7, 100.8/100.9** for Ultra basic sky, and **229.2/260.8, 229.2/229.5, 237.6/267.5** for Ultra fogged terrain.

The session's `outputs` directory contains the matched PNGs, per-draw readback summaries, compilation and loader reports, and raw timing queries. The session's `work` directory retains the source-bound corpora and extensions to the existing WGL and loader test fixtures for replay.

**END REFINEMENT — ADDITIONAL WORK REQUIRED.** Gameplay confirmation of the visible sky transition and OpenGL 3.3 execution remain open. The sky shader can shade submitted geometry, while an omitted sky pass still leaves the loader's background. The fixture timings leave a Potato and basic-sky cost to review in gameplay. Distribution and historical artifact validation remain required before packaging.

## Milestone I partial continuation

The source validator now rejects case-insensitive ZIP component collisions, including implicit directories, and unsafe shader include traversal or backslashes. Exact duplicate ZIP entries remain a separate check. `scripts/tests/archive-path-regression.py` passes five negative fixtures (collision, duplicate, traversal, drive-qualified path, backslash); these deliberately incomplete ZIPs do not test valid package acceptance. `scripts/tests/metadata-version-tests.ps1` passes its three metadata cases and an include-traversal case. Source structural validation passed with 112 programs. A first backslash test failed because Python normalized the fixture path on Windows; the fixture was fixed and all five tests passed on rerun.

Visual inspection of `end.png` shows a nearly black sky over the island. `end_after_dragon_death.png` shows a bright, densely speckled violet sky and brighter terrain. The log records a dragon kill at 16:35:58 and a screenshot save at 16:36:02, consistent with the latter filename's modification time. This temporal association does not establish a causal rendering input or a controlled A/B comparison. Sky texture, screen-space noise, exposure/lighting and changing rendering state remain alternatives. The 14 other screenshots have not been visually reviewed in this continuation.

This continuation has not implemented the four explicit validation modes, historical validation, new End shader changes, complete image analysis, fresh shader compilation, synthetic comparisons, or benchmark. The existing e449129 shader remains unqualified. Resume by completing the archive/distribution contract and positive/negative fixtures, then investigate End texture and quantization with matched fixtures before changing sky paths. Do not package or label the milestone complete.

## Completed

- Verified the preserved V1.1.0 and V1.1.1-dev.1 release ZIP hashes against the requested values. They reside in `_v110-development/Releases` and were not modified.
- Confirmed the starting tree was clean at e449129af4dabe094d200b093a8a95cab56a04a0.
- Commit 6d2e45b makes the source validator's version expectation explicit, with dev.5's original metadata checks retained for that version. The default matches the current dev.1 source metadata; it must change only when metadata is deliberately updated.
- Structural source validation passed with 112 program files. `scripts/tests/metadata-version-tests.ps1` passed matching-source, wrong-version, and mismatched-README cases. The incorrect version check deliberately returns exit 1.

## Current state and remaining work

This is a partial validator repair, not the four-mode validator requested. Distribution directory and historical ZIP validation, independent archive checks, comprehensive negative regression tests, and pinning of glslang are outstanding. The legacy dev.5 package default and existing regression suite also need review. The new metadata test does not validate historical archives.

All screenshot-by-screenshot analysis, remaining shader implementation and optimization, actual Iris/Oculus transformation probes, full GLSL/driver/synthetic qualification, weather fixtures, controlled three-version GPU benchmarks, incident investigation, documentation, and packaging remain outstanding. The End changes in e449129 remain unqualified. Existing prior evidence is in the supplied `ge/outputs` and `ge/work` directories; the prior standalone GLSL results and OpenGL 4.6 fixtures do not prove Minecraft runtime or OpenGL 3.3 behavior.

No release ZIP has been produced. No Minecraft launch or active installation changes were performed.

## Commands and next action

Run from PowerShell 7 without profiles:

```powershell
& 'C:\Program Files\PowerShell\7\pwsh.exe' -NoLogo -NoProfile -File 'C:\MinecraftJavaMods\Zepholume Shaders\_v111-development\Zepholume-Shaders\scripts\tests\metadata-version-tests.ps1'
```

Next: design explicit source, distribution directory, ZIP, and historical version contracts, retaining all applicable legacy checks; adapt existing regression tests and add malformed ZIP/path/content-equivalence cases. Then complete all requested phases and gates before exporting any candidate.

The intentional negative invocation `validate.ps1 -ExpectedVersion 1.1.0` failed with `Shader properties must identify V1.1.0.` as expected. No other failed command has been recorded in this session.

The final sky guard hoist at `2c7a74e` removes repeated uniform-stage tests from the fragment path. `5ef5b15` records the expanded offline test infrastructure. The final qualification report records the test counts, limitations and manual gameplay handoff.
