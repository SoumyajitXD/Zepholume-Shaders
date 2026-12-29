# Benchmark and visual methodology

## Level A — source audit

The architecture census is generated from the frozen V1.1.1 ZIP. Static source call sites and preprocessed inventories nominate experiments and check profile/interface preservation. A source operation count is not hardware timing. The reference compiler and loader transform/native linker check shader validity independently.

## Level B — Intel offline GPU execution

Use the existing Windows WGL harness, GLSL 330 compatibility context, native Intel UHD Graphics 730 driver and floating-point output attachments. Verify renderer/version in raw result metadata before interpreting results. Use the identical baseline/candidate inputs (profile, mesh, atlas and lightmap, camera, uniforms, viewport, blend state and draw invocation). Warm up both variants. Interleave order with equal repetitions, and use GL timer queries normalized to per-draw time. Report order, repeated runs, per-run draw count, median and tails, paired improvements, variation and confidence intervals where available. Baseline timing changes on a rerun are normal and should be reported, not combined across unrelated experiments. Individual trial timing and the final combined candidate have separate fixtures and sample distributions. Measurements are synthetic full draws on hardware, and cannot be interpreted as the total cost of a Minecraft frame or direct FPS improvement.

A deterministic native float readback matrix checks all five profiles in the same scenes. Preserve finite output and compare actual RGBA values. Report SSIM (8×8 RGB window evaluation at normalized data range), PSNR, mean absolute RGB channel error, P99 errors, maximum RGB and alpha error, plus minimum regional SSIM. A bit-for-bit identical pair has zero error, SSIM 1 and infinite PSNR. Failed or localized cases require inspection using the archived baseline/candidate and difference heatmaps. End flash, weather occlusion, ice, water/underwater and lightmap fixtures supplement the general scene matrix. These offline tests are screening and regression evidence; complete visual and runtime acceptance requires the manual protocol.

## Level C — developer gameplay venue

See [MANUAL_TEST_PROTOCOL.md](MANUAL_TEST_PROTOCOL.md). The developer alone launches Minecraft. Collect repeated matched steady-state and separately marked chunk-loading runs for 8 and 16 chunks under the installed primary environment. In-game averages and 1%/0.1% lows remain unmeasured until provided. Synthetic draw time is independent of CPU/chunk loading/GC limitations and cannot establish game frame-time stability.

Prior stable report (Zenith) and Dev.4 report (Eclipse) describe loader transforms, native flash controls, sampling-order findings and the approved stable visual state. Preserve those results and their exact archives as history. New evidence is linked by the Dev.1 engineering report and optimization ledger.
