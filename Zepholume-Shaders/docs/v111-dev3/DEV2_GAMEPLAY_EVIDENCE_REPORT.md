# Dev.2 gameplay evidence · 16 December 2026

## Confirmed observations

All 669 lines of latest.log were scanned, including continuation lines. There were 275 INFO, 26 WARN and 13 ERROR headers. SHA-256 was 997541f3ac255e4263190f04ffa68e9f69b62215a135d662e337cabce799056e. No private log copy is distributed. The session used 26.1.2, Fabric 0.20.1, Iris 1.11.4, Sodium 0.9.2, Java 25, i3-12100, UHD 730, 32.0.101.7085, GL 3.3.0 and 8/8 chunks.

- 11:32:56–11:33:11. Six Iris reference-map warnings, AppleSkin integration and missing Cloth Config errors, DNS exceptions and failed authentication, update and Realms requests. The 11:33:05 invalid ZIP message names Dev.1. Fallback preceded the first Overworld pipeline. The exact installed file and failure cause remain unresolved.
- 11:33:42 and 11:33:46. Overworld rebuilt with Dev.2 Balanced then Ultra, both with zero overrides. No subsequent shader selection or shader compile/link failure appears. There were 20 worker starts and 20 stops including shutdown. The six server delays were 2650, 2576, 3313, 2524, 4424 and 3155 ms. These measure tick backlog. GPU delay cannot be inferred. Passenger, audio, icon and chat warnings do not identify pack faults.
- Ticks froze at 11:35:48 and resumed at 11:37:03. Manual time markers progressed through day, noon, night and midnight in each set. Frozen frames cannot establish animation continuity. Rain began 11:37:07 and cleared 11:37:44.
- Nether created 11:37:59, destroyed 11:38:06, Overworld briefly restored, Nether recreated 11:38:10. End created 11:38:57 and live fight detected 11:38:58. Kill logged 11:39:27. All dimensions saved 11:40:25 and shutdown at 11:40:32.

## Probable capture mapping

Times below use saved filenames, local 11 o’clock hour. The 18 renamed files agree with event order, scene content and modification times within one second. One of 19 saves has no supplied match.

| Group | Captures in sequence |
|---|---|
| Village | 36:18 day, 36:24 noon, 36:29 night, 36:34 midnight |
| River | 36:44 day, 36:48 noon, 36:51 night, 36:54 midnight |
| Rain | 37:15 day, 37:20 noon, 37:25 night, 37:30 midnight |
| Nether | 38:26 general, 38:38 unmatched, 38:40 fortress, 38:49 lava lake |
| End | 39:12 live fight, 39:29 kill +2 s, 40:17 outer islands |

## Confirmed image measurements

Each frame is 1920 × 1080. Pillow display luma (0.299 R + 0.587 G + 0.114 B), HSV saturation and RGB are 8-bit. Triples show percentiles 5/50/95 except mean RGB. Dark and bright fractions count Y ≤ 5 and ≥ 250. dx and dy are mean absolute adjacent luma steps. [Regional data](pixels.csv) adds any channel at 255, vertical steps ≥45 and maximum row-mean step for full, upper (12–88% x, 4–26% y) and lower (20–80% x, 68–94% y) crops. Row means can hide chromatic seams. Clipping proxies include intentional black and bright textures.

| Frame | RGB | Y | S | Dark | Bright | dx | dy |
|---|---|---|---|---|---|---|---|
| end | 63.1/66.9/51.1 | 7/18/160 | 53/91/145 | 0.015462 | 1.7e-05 | 2.43 | 3.78 |
| end_after_dragon_death | 98.3/75.2/80.5 | 1/19/207 | 70/131/208 | 0.121073 | 8e-06 | 3.25 | 4.96 |
| end_islands | 66.3/66.1/59.1 | 15/27/164 | 66/127/153 | 0.000232 | 1e-06 | 4.24 | 5.15 |
| nether | 54.2/17.2/12.2 | 15/24/57 | 119/199/225 | 7e-06 | 0.0 | 2.47 | 2.73 |
| nether_fortress | 42.5/12.0/9.1 | 11/18/50 | 163/196/224 | 1.1e-05 | 0.0 | 1.25 | 1.39 |
| nether_lava_lake | 107.1/54.9/35.4 | 23/67/119 | 44/131/232 | 0.0 | 0.0 | 1.71 | 2.85 |
| rain_day | 71.1/81.6/100.5 | 51/82/97 | 42/87/122 | 0.0 | 0.0 | 2.41 | 2.04 |
| rain_midnight | 19.8/21.4/29.9 | 3/18/62 | 63/127/182 | 0.323168 | 0.0 | 4.03 | 2.02 |
| rain_night | 31.0/34.5/46.6 | 15/32/72 | 49/104/161 | 0.0 | 0.0 | 3.77 | 2.01 |
| rain_noon | 70.6/81.2/100.3 | 51/82/97 | 42/87/127 | 0.0 | 0.0 | 2.45 | 2.05 |
| river_day | 94.4/112.6/134.3 | 47/110/178 | 37/125/183 | 0.0 | 0.006574 | 2.03 | 2.78 |
| river_midnight | 40.7/40.3/41.3 | 6/29/112 | 81/162/210 | 0.041644 | 0.0 | 1.11 | 1.55 |
| river_night | 57.3/54.8/63.5 | 21/51/110 | 66/120/180 | 2.1e-05 | 4.2e-05 | 1.24 | 1.73 |
| river_noon | 84.0/105.3/131.3 | 47/107/155 | 80/139/185 | 0.0 | 0.0 | 2.05 | 2.86 |
| village_day | 89.7/108.7/124.9 | 30/108/200 | 68/100/182 | 0.0 | 0.0 | 4.95 | 6.26 |
| village_midnight | 26.2/27.7/32.6 | 6/20/81 | 56/135/210 | 0.011981 | 0.0 | 2.7 | 3.35 |
| village_night | 50.1/48.5/61.0 | 16/46/91 | 53/95/167 | 0.00136 | 0.001349 | 2.91 | 3.68 |
| village_noon | 86.7/106.8/124.7 | 31/109/198 | 67/102/183 | 0.0 | 0.0 | 5.09 | 6.54 |

- End. A dim dragon crosses a near-black field above pillars. At x=370, y=405 to 420, RGB changes from 19/15/19 to 20/15/32. The outer sky has upper Y percentiles 14/16/18. The lower right patch [1430,1720) × [780,960) averages 113/126/82 before, 211/150/162 after and 131/144/95 on the islands. This includes shadows, different framing and plants.
- Rain. Upper dx rises from 1.31/1.37 by day/noon to 4.36/4.60 at night/midnight. Wide blue streaks stand out on dark backgrounds. River water in the same lower right patch averages 70/95/137, 67/93/135, 31/45/87 and 29/41/76 respectively. Shore detail and torch warmth persist.
- Village. Day and noon have bright horizons and gray cloud undersides. Night shows the moon against a violet gradient, midnight retains pools of warm light. River day upper bright fraction is 3.92% including the solar disc. No isolated halo luminance inference follows.
- Nether. Red cliffs and very dark fortress spans contrast with a mauve lake horizon. Lower median Y is 32, 20 and 103 respectively. Lake texture is visible, with no lower Y ≥250.

## Probable causes, hypotheses and unresolved issues

The observed blue step fits the Dev.2 horizon palette against loader clear. A transient colored lightmap is a plausible source of the pink field. No lightmap dump, stage trace, sustained central-island post-kill shot, ice or underwater evidence exists. Local volcanic illumination, biome identity, exact dragon contrast, motion and FPS remain unresolved. The images cannot distinguish a loader change from a change in environmental input.
