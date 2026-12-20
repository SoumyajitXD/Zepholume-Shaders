# Intel UHD Graphics 730 GPU benchmarks

Driver 32.0.101.7085, measured OpenGL 4.6 compatibility. Each same-context workload uses RGBA8, fixed matched geometry/textures/uniforms across versions, six warm-up batches per version, 24 interleaved rounds with all three versions and 12 draws per timer query. All queries are submitted before the fixture polls the last query with GL_QUERY_RESULT_AVAILABLE. Results are GL_TIME_ELAPSED nanoseconds divided by 12. For a given resolution the same pattern and texture dimensions apply to all versions. The fine-pattern input scales with the framebuffer width between resolutions.

P95 and P99 use nearest rank within a session. P99 is the maximum of 24 samples. Variance is sample variance in µs². All timings are in µs per synthetic draw. The final 512 × 512 Potato median improves by 3.6–7.0% relative to dev.1, reversing the earlier synthetic regression. Ultra textured sky improves by 22.7–33.3% across the six matched session/resolution configurations. The Ultra basic median is approximately 23.7 µs at 512 × 512 in both sessions and near historical at larger resolutions. Ultra fogged terrain medians improve by roughly 0.3–1.8%, and P95 remains within +0.6% of baseline or improves in all measured configurations. The first final session had an unusually high 512 × 512 Ultra basic P95 of 223.4 µs against a 23.7 µs median; the second session identified a 0.4% P95 difference under the same configuration. Both runs and all outliers are retained.

The logs retain outliers, including unusually flat historical basic-sky measurements alongside much slower candidate batches. The timer query reports elapsed work on this GPU and can include interference and scheduling. The fixture did not sample reliable per-batch GPU clocks, and the data cannot attribute the variation to a specific clock or frequency transition. See the number of distinct raw timer values and most frequently repeated batch durations in the JSON companion. No Minecraft FPS inference is made. [Khronos ARB_timer_query and asynchronous retrieval](https://github.com/KhronosGroup/OpenGL-Registry/blob/main/extensions/ARB/ARB_timer_query.txt).

## 7-1280x720

| Workload and version | Median | P95 | P99 | Variance | Δ vs dev.1 | Δ vs V1.1.0 |
|---|---:|---:|---:|---:|---:|---:|
| Potato textured sky, 1.1.0 | 430.3 | 750.7 | 854.9 | 21531.82 | -93.1 (-17.8%) | +0.0 (+0.0%) |
| Potato textured sky, 1.1.1-dev.1 | 523.3 | 758.4 | 842.5 | 23508.00 | +0.0 (+0.0%) | +93.1 (+21.6%) |
| Potato textured sky, candidate | 430.5 | 750.6 | 812.0 | 17532.47 | -92.8 (-17.7%) | +0.3 (+0.1%) |
| Ultra textured sky, 1.1.0 | 1028.1 | 1202.8 | 1204.3 | 29932.14 | -33.1 (-3.1%) | +0.0 (+0.0%) |
| Ultra textured sky, 1.1.1-dev.1 | 1061.2 | 1267.2 | 1286.9 | 36280.26 | +0.0 (+0.0%) | +33.1 (+3.2%) |
| Ultra textured sky, candidate | 820.8 | 964.7 | 978.3 | 22461.76 | -240.4 (-22.7%) | -207.2 (-20.2%) |
| Ultra basic sky, 1.1.0 | 93.3 | 135.4 | 136.9 | 201.72 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra basic sky, 1.1.1-dev.1 | 93.3 | 149.7 | 160.4 | 306.46 | +0.0 (+0.0%) | -0.0 (-0.0%) |
| Ultra basic sky, candidate | 93.4 | 135.9 | 136.2 | 178.05 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra fogged terrain, 1.1.0 | 804.7 | 833.2 | 834.1 | 134.87 | -18.7 (-2.3%) | +0.0 (+0.0%) |
| Ultra fogged terrain, 1.1.1-dev.1 | 823.3 | 827.4 | 838.8 | 121.66 | +0.0 (+0.0%) | +18.7 (+2.3%) |
| Ultra fogged terrain, candidate | 808.1 | 812.5 | 814.9 | 108.76 | -15.2 (-1.8%) | +3.5 (+0.4%) |

## 7-1920x1080

| Workload and version | Median | P95 | P99 | Variance | Δ vs dev.1 | Δ vs V1.1.0 |
|---|---:|---:|---:|---:|---:|---:|
| Potato textured sky, 1.1.0 | 1020.1 | 1250.2 | 1269.2 | 13550.17 | -71.6 (-6.6%) | +0.0 (+0.0%) |
| Potato textured sky, 1.1.1-dev.1 | 1091.7 | 1209.7 | 1237.4 | 8974.74 | +0.0 (+0.0%) | +71.6 (+7.0%) |
| Potato textured sky, candidate | 947.1 | 1077.5 | 1101.5 | 4948.61 | -144.6 (-13.2%) | -73.0 (-7.2%) |
| Ultra textured sky, 1.1.0 | 1840.8 | 2084.0 | 2100.5 | 21905.86 | +3.1 (+0.2%) | +0.0 (+0.0%) |
| Ultra textured sky, 1.1.1-dev.1 | 1837.7 | 2037.1 | 2093.4 | 16153.48 | +0.0 (+0.0%) | -3.1 (-0.2%) |
| Ultra textured sky, candidate | 1419.2 | 1545.0 | 1601.9 | 14026.07 | -418.5 (-22.8%) | -421.6 (-22.9%) |
| Ultra basic sky, 1.1.0 | 208.2 | 232.5 | 236.5 | 55.42 | -0.2 (-0.1%) | +0.0 (+0.0%) |
| Ultra basic sky, 1.1.1-dev.1 | 208.4 | 276.7 | 292.3 | 557.82 | +0.0 (+0.0%) | +0.2 (+0.1%) |
| Ultra basic sky, candidate | 208.3 | 242.3 | 285.4 | 313.63 | -0.0 (-0.0%) | +0.2 (+0.1%) |
| Ultra fogged terrain, 1.1.0 | 1847.1 | 2146.2 | 2220.5 | 15126.63 | +0.8 (+0.0%) | +0.0 (+0.0%) |
| Ultra fogged terrain, 1.1.1-dev.1 | 1846.2 | 2094.9 | 2128.4 | 10692.10 | +0.0 (+0.0%) | -0.8 (-0.0%) |
| Ultra fogged terrain, candidate | 1833.3 | 2107.6 | 2109.3 | 10395.88 | -13.0 (-0.7%) | -13.8 (-0.7%) |

## 7-512x512

| Workload and version | Median | P95 | P99 | Variance | Δ vs dev.1 | Δ vs V1.1.0 |
|---|---:|---:|---:|---:|---:|---:|
| Potato textured sky, 1.1.0 | 86.2 | 95.7 | 137.1 | 134.45 | -0.4 (-0.5%) | +0.0 (+0.0%) |
| Potato textured sky, 1.1.1-dev.1 | 86.6 | 174.2 | 215.9 | 1097.08 | +0.0 (+0.0%) | +0.4 (+0.5%) |
| Potato textured sky, candidate | 80.6 | 91.4 | 135.7 | 138.24 | -6.0 (-7.0%) | -5.6 (-6.5%) |
| Ultra textured sky, 1.1.0 | 212.6 | 388.4 | 464.2 | 5416.67 | -1.9 (-0.9%) | +0.0 (+0.0%) |
| Ultra textured sky, 1.1.1-dev.1 | 214.5 | 373.1 | 461.9 | 4087.91 | +0.0 (+0.0%) | +1.9 (+0.9%) |
| Ultra textured sky, candidate | 150.8 | 243.5 | 528.3 | 6391.73 | -63.7 (-29.7%) | -61.8 (-29.1%) |
| Ultra basic sky, 1.1.0 | 23.7 | 23.8 | 352.8 | 4512.02 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra basic sky, 1.1.1-dev.1 | 23.7 | 23.8 | 23.8 | 0.00 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra basic sky, candidate | 23.7 | 223.4 | 344.2 | 6830.11 | +0.0 (+0.1%) | +0.0 (+0.1%) |
| Ultra fogged terrain, 1.1.0 | 229.2 | 229.8 | 261.4 | 42.88 | -0.0 (-0.0%) | +0.0 (+0.0%) |
| Ultra fogged terrain, 1.1.1-dev.1 | 229.2 | 229.8 | 285.6 | 132.08 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra fogged terrain, candidate | 225.2 | 225.9 | 268.1 | 76.38 | -4.0 (-1.7%) | -4.0 (-1.7%) |

## 8-1280x720

| Workload and version | Median | P95 | P99 | Variance | Δ vs dev.1 | Δ vs V1.1.0 |
|---|---:|---:|---:|---:|---:|---:|
| Potato textured sky, 1.1.0 | 377.9 | 409.6 | 417.3 | 337.45 | +0.9 (+0.2%) | +0.0 (+0.0%) |
| Potato textured sky, 1.1.1-dev.1 | 377.0 | 405.3 | 410.9 | 293.62 | +0.0 (+0.0%) | -0.9 (-0.2%) |
| Potato textured sky, candidate | 373.7 | 406.5 | 423.9 | 453.55 | -3.3 (-0.9%) | -4.1 (-1.1%) |
| Ultra textured sky, 1.1.0 | 724.3 | 819.0 | 849.0 | 1378.18 | +3.4 (+0.5%) | +0.0 (+0.0%) |
| Ultra textured sky, 1.1.1-dev.1 | 720.9 | 765.4 | 777.1 | 492.50 | +0.0 (+0.0%) | -3.4 (-0.5%) |
| Ultra textured sky, candidate | 521.2 | 729.4 | 785.5 | 6181.10 | -199.7 (-27.7%) | -203.1 (-28.0%) |
| Ultra basic sky, 1.1.0 | 93.3 | 117.9 | 121.7 | 70.79 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra basic sky, 1.1.1-dev.1 | 93.3 | 93.4 | 119.3 | 28.02 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra basic sky, candidate | 93.3 | 94.0 | 113.6 | 17.06 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra fogged terrain, 1.1.0 | 821.3 | 990.5 | 1062.2 | 6048.14 | -1.0 (-0.1%) | +0.0 (+0.0%) |
| Ultra fogged terrain, 1.1.1-dev.1 | 822.3 | 988.8 | 996.5 | 3430.49 | +0.0 (+0.0%) | +1.0 (+0.1%) |
| Ultra fogged terrain, candidate | 807.4 | 934.5 | 946.1 | 2273.87 | -14.9 (-1.8%) | -13.9 (-1.7%) |

## 8-1920x1080

| Workload and version | Median | P95 | P99 | Variance | Δ vs dev.1 | Δ vs V1.1.0 |
|---|---:|---:|---:|---:|---:|---:|
| Potato textured sky, 1.1.0 | 929.1 | 1057.6 | 1105.7 | 5983.40 | +10.9 (+1.2%) | +0.0 (+0.0%) |
| Potato textured sky, 1.1.1-dev.1 | 918.2 | 1059.6 | 1230.6 | 9183.78 | +0.0 (+0.0%) | -10.9 (-1.2%) |
| Potato textured sky, candidate | 872.6 | 961.7 | 980.6 | 3014.72 | -45.7 (-5.0%) | -56.5 (-6.1%) |
| Ultra textured sky, 1.1.0 | 1851.0 | 2015.3 | 2023.0 | 14129.07 | +37.4 (+2.1%) | +0.0 (+0.0%) |
| Ultra textured sky, 1.1.1-dev.1 | 1813.6 | 2052.0 | 2096.6 | 15693.50 | +0.0 (+0.0%) | -37.4 (-2.0%) |
| Ultra textured sky, candidate | 1360.2 | 1621.6 | 1633.5 | 16615.69 | -453.4 (-25.0%) | -490.8 (-26.5%) |
| Ultra basic sky, 1.1.0 | 208.1 | 233.4 | 240.5 | 109.67 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra basic sky, 1.1.1-dev.1 | 208.1 | 235.6 | 242.9 | 102.64 | +0.0 (+0.0%) | -0.0 (-0.0%) |
| Ultra basic sky, candidate | 208.3 | 209.2 | 226.8 | 14.26 | +0.1 (+0.1%) | +0.1 (+0.1%) |
| Ultra fogged terrain, 1.1.0 | 1843.0 | 2127.0 | 2158.5 | 13360.82 | +4.4 (+0.2%) | +0.0 (+0.0%) |
| Ultra fogged terrain, 1.1.1-dev.1 | 1838.6 | 2085.8 | 2206.9 | 12000.06 | +0.0 (+0.0%) | -4.4 (-0.2%) |
| Ultra fogged terrain, candidate | 1832.5 | 2067.7 | 2113.8 | 11736.75 | -6.1 (-0.3%) | -10.5 (-0.6%) |

## 8-512x512

| Workload and version | Median | P95 | P99 | Variance | Δ vs dev.1 | Δ vs V1.1.0 |
|---|---:|---:|---:|---:|---:|---:|
| Potato textured sky, 1.1.0 | 63.0 | 74.6 | 78.8 | 46.16 | -3.9 (-5.8%) | +0.0 (+0.0%) |
| Potato textured sky, 1.1.1-dev.1 | 66.8 | 75.5 | 93.5 | 60.27 | +0.0 (+0.0%) | +3.9 (+6.2%) |
| Potato textured sky, candidate | 64.4 | 80.2 | 80.6 | 47.37 | -2.4 (-3.6%) | +1.5 (+2.3%) |
| Ultra textured sky, 1.1.0 | 196.8 | 214.7 | 220.4 | 47.84 | -1.0 (-0.5%) | +0.0 (+0.0%) |
| Ultra textured sky, 1.1.1-dev.1 | 197.8 | 220.9 | 226.4 | 72.56 | +0.0 (+0.0%) | +1.0 (+0.5%) |
| Ultra textured sky, candidate | 131.9 | 161.4 | 164.4 | 109.33 | -65.9 (-33.3%) | -64.9 (-33.0%) |
| Ultra basic sky, 1.1.0 | 23.7 | 23.7 | 51.9 | 33.15 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra basic sky, 1.1.1-dev.1 | 23.7 | 23.7 | 23.7 | 0.00 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra basic sky, candidate | 23.7 | 23.8 | 24.1 | 0.01 | +0.0 (+0.1%) | +0.0 (+0.1%) |
| Ultra fogged terrain, 1.1.0 | 229.4 | 409.6 | 453.3 | 3804.30 | -0.0 (-0.0%) | +0.0 (+0.0%) |
| Ultra fogged terrain, 1.1.1-dev.1 | 229.4 | 443.4 | 493.5 | 7921.44 | +0.0 (+0.0%) | +0.0 (+0.0%) |
| Ultra fogged terrain, candidate | 225.4 | 441.1 | 542.2 | 7109.44 | -4.0 (-1.7%) | -4.0 (-1.7%) |

