# Rendering and qualification regressions

The existing source tests for fog direction/darkness, underwater controls, water ripple, ambient tint, hand routing, and vegetation were exercised. The previous atmospheric source-token check, cloud/material standalone fixture, and camera-space token check failed both here and in a fresh extraction of tracked `66ccba0`. Details are in `rendering-source-regressions.json` and `checkpoint-regression-control.json`. Those three older checks do not establish current behavior. New normal-entry-point compilation and draw fixtures provide separate evidence.

The older checkpoint includes the dev.1 dry-camera nighttime ice tint and the existing underwater local-light controls and water material routes. Ice rendered above-water, with the camera submerged, and through a translucent path needs separate inspection. The source's camera water guard cannot identify blocks submerged while viewed from above an air/water boundary. The requested water/ice work also needs the earlier Milestone I visual acceptance criterion reconciled against actual loader block/layer data. These requirements remain in the manual plan.

Foreground effects in the scene tests are representative depth, alpha and additive arrangements. They do not implement the game's portal, gateway, particle or dragon renderer. End terrain and the sky are authored Zepholume program draws. See END_RENDERING_ANALYSIS.md for the buffer implications and MANUAL_TEST_CHECKLIST.md for in-world coverage.

## Supplied gameplay captures

These observations are from the player's historical captures. Their time labels come from the filenames. The archive selected at capture time, world state, exposure and render-stage uniforms are not recoverable from the image pixels. The raw encoded-luma statistics are linked in the evidence index.

| Frame | Visible observation |
|---|---|
| end | Almost uniform near-black sky behind dark obsidian towers. The island is already readable. |
| end_after_dragon_death | Bright fine violet sky texture, with a warm light pool near the exit portal and brighter nearby terrain. |
| nether | Deep red haze and compressed mid-distance contrast. A small lava region stays distinguishable. |
| nether_lava_lake | Bright orange lava dominates the foreground. The far red ridges and shoreline remain discernible. |
| rain_day | Narrow rain streaks over the village, with grey-blue overcast and subdued hill contrast. |
| rain_noon | Similar rain density and overcast palette to rain_day. Village lighting and mist remain visible. |
| rain_night | Dark sky and storm streaks above readable rooftops and subdued paths. |
| rain_midnight | Darkest rain frame. Streaks remain conspicuous against the black sky, with isolated warm village lights. |
| river_day | Bright blue sky and disc halo. Water shows local surface detail and bright highlights near the banks. |
| river_noon | Similar daylight scene and blue water. The sky has a cloud layer and no bright disc in the visible framing. |
| river_night | Violet horizon band and dark cloud silhouettes. The water is still visibly blue in the middle distance. |
| river_midnight | Dark sky and terrain with a readable near water surface and isolated distant warm building lights. |
| village_day | Bright snow and sun-disc halo with distinct building shading and foreground blocks. |
| village_noon | Bright sky, clouds and snow with the village path and foreground readable. |
| village_night | Warm building details against a dim purple-blue horizon and cold snow. |
| village_midnight | Nearly black sky and blue snow, with foreground shadow and isolated lit buildings. |

The paired End images are consistent with the static suppression route and with a changing portal light contribution. The captures do not identify the draw route or establish attribution. The public CurseForge file listing returned an older archive listing. It does not independently authenticate either local baseline. [CurseForge files](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all)

## Final native results

The final source rendered 216 matched cases on OpenGL 3.3 across V1.1.0, dev.1 and dev.2, with zero fixture failures. All candidate samples were finite with the expected alpha. Under the layered controls, the sky-present and sky-absent backgrounds had identical clear depth while the same opaque terrain, portal and gateway probes passed. The sky/terrain horizon colour difference at the sampled probe was about 0.00023 or less. A repeated RGBA8 capture produced identical pixels, and disabling pack dither changed the quantized pixel distribution. The 16 unrelated Overworld/Nether controls, including sun and moon cases, were bit-identical to dev.1.

The two-cell lightmap exercised the underwater local-light response with independent dark and bright texels. The initial constant-lightmap fixture varied only a coordinate and therefore could not establish irradiance response. The original camera-water ice distinction and transparent ice routing were exercised separately. The representative fixture can vary the supplied lightmap, but a live world is still needed to validate actual light propagation, loader block IDs and mixed above/below-water boundaries. The standalone sky guards preserve source colour for modeled stars, sun, moon and camera-medium inputs.

The public GitHub `Releases/Zepholume-Shaders-1.1.0.zip` bytes independently matched the preserved V1.1.0 SHA-256. [Public repository archive](https://github.com/SoumyajitXD/Zepholume-Shaders/blob/main/Releases/Zepholume-Shaders-1.1.0.zip)
