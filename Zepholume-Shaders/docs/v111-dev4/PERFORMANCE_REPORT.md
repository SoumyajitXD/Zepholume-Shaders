# Comparative standalone GPU timing

Intel UHD Graphics 730, driver 32.0.101.7085, compatibility OpenGL 3.3, 512 × 512 RGBA8, Ultra. This comparison uses three independent contexts per workload with 120 repetitions per version and eight draws per query. All 24 order permutations were used for warmup and interleaved measurement. The flash covered 75% of the target width and height, used the original sprite with linear filtering and 0.5 modulation, and rendered with the native additive blend. The procedural cube fixture used a textured full-screen face. The control was opaque Nether terrain. The P95 and standard deviation values below pool 360 samples per version in each workload.

| Workload | Version | Median μs/draw | P95 μs/draw | SD μs/draw |
| --- | --- | ---: | ---: | ---: |
| Flash | 1.1.0 | 107.962 | 108.485 | 13.920 |
| Flash | Dev.2 | 67.737 | 68.386 | 12.550 |
| Flash | Dev.3 | 67.730 | 68.400 | 13.618 |
| Flash | Dev.4 | 17.985 | 18.674 | 10.569 |
| Cube face | 1.1.0 | 214.149 | 334.873 | 71.401 |
| Cube face | Dev.2 | 152.769 | 231.972 | 56.429 |
| Cube face | Dev.3 | 154.287 | 254.085 | 67.716 |
| Cube face | Dev.4 | 138.278 | 257.335 | 40.821 |
| Nether control | 1.1.0 | 159.698 | 234.585 | 56.526 |
| Nether control | Dev.2 | 159.692 | 215.053 | 21.565 |
| Nether control | Dev.3 | 159.166 | 224.776 | 27.192 |
| Nether control | Dev.4 | 159.169 | 209.814 | 31.960 |

Use a material regression decision rule of repeated increases over both 5% and 2 μs at the median, or 10% and 3 μs at P95. Flash median fell 73.4% and was reproduced in three runs (Dev.3 67.69–67.75, Dev.4 17.96–18.00 μs). Cube median changed −10.4% pooled, ranging −12.0% to +2.3% by run. Cube P95 +1.3% pooled included a +11.9% increase in one run and decreases in the other two. Shader-identical Nether control medians agreed to 0.007 μs or less in every run, with larger tail variation. The cube timings do not isolate the impact of the shader change from scheduling variance. There is no repeated material regression. These times exclude Minecraft, CPU simulation, traversal and multipass frame cost.

Raw queries and run metadata are in [evidence](evidence/). Reproduce using the corpus generated from versioned, verified archives with `prism-variants.py` and `prism-render.py --eclipse-matrix --all-orders --timing-draws 8 --request-33 --size 512 --format unorm8` with the corresponding case inputs.
