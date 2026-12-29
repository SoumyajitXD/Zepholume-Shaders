# V1.1.1 rendering cost audit

Baseline production ZIP SHA-256: 07813e98d1d40861ee973656cabbc418ad3d01efde2a25407c5b8786c4c4c4f8. The figures below are static source inventories. Dynamic execution, driver optimization and actual timings must come from the GPU experiments.

## Active programs and specialization

Four namespaces (root fallback, world0, world-1, world1) each provide 14 vertex/fragment pairs, 112 stage files total. The same library sources serve each dimension; each wrapper defines the applicable dimension and material/program macros. There are five quality profiles; profile.glsl caps requested settings by tier. The program and dimension wrappers are stable throughout Dev.1.

| Root paired program | Vertex include | Fragment include | Root specialization macros |
|---|---|---|---|
| gbuffers_armor_glint | /lib/vertex.glsl | /lib/fragment.glsl | — |
| gbuffers_basic | /lib/vertex.glsl | /lib/fragment.glsl | ZEPH_NO_DIRECTIONAL_LIGHTING, ZEPH_UNTEXTURED_PROGRAM |
| gbuffers_block | /lib/vertex.glsl | /lib/fragment.glsl | ZEPH_LIGHTMAP_LIT_PROGRAM |
| gbuffers_clouds | /lib/cloud_vertex.glsl | /lib/cloud_fragment.glsl | — |
| gbuffers_damagedblock | /lib/vertex.glsl | /lib/fragment.glsl | ZEPH_LIGHTMAP_LIT_PROGRAM |
| gbuffers_entities | /lib/vertex.glsl | /lib/fragment.glsl | ZEPH_ENTITY_PROGRAM, ZEPH_LIGHTMAP_LIT_PROGRAM |
| gbuffers_hand | /lib/vertex.glsl | /lib/fragment.glsl | ZEPH_HAND_PROGRAM, ZEPH_LIGHTMAP_LIT_PROGRAM |
| gbuffers_skybasic | /lib/sky_vertex.glsl | /lib/sky_fragment.glsl | — |
| gbuffers_skytextured | /lib/sky_vertex.glsl | /lib/sky_fragment.glsl | ZEPH_SKY_TEXTURED |
| gbuffers_terrain | /lib/vertex.glsl | /lib/fragment.glsl | ZEPH_LIGHTMAP_LIT_PROGRAM, ZEPH_TERRAIN_PROGRAM |
| gbuffers_textured | /lib/vertex.glsl | /lib/fragment.glsl | ZEPH_NO_DIRECTIONAL_LIGHTING |
| gbuffers_textured_lit | /lib/vertex.glsl | /lib/fragment.glsl | ZEPH_LIGHTMAP_LIT_PROGRAM, ZEPH_NO_DIRECTIONAL_LIGHTING |
| gbuffers_water | /lib/vertex.glsl | /lib/fragment.glsl | ZEPH_LIGHTMAP_LIT_PROGRAM, ZEPH_WATER_PROGRAM |
| gbuffers_weather | /lib/weather_vertex.glsl | /lib/weather.glsl | — |

Each wrapper directly uses a shared vertex and fragment library. The dependency graph and direct declarations below include conditionally compiled paths, so counts represent source call sites across variants.

## Shared include, interface, and cost inventory

| Library | Direct includes | Uniforms | Varyings (flat included) | Texture sites | Transcendental/length sites | Branches / loops |
|---|---|---|---|---:|---:|---:|
| atmosphere.glsl | — | — | — | 0 | 0 | 3 / 0 |
| cloud_fragment.glsl | /lib/common.glsl, /lib/fog.glsl, /lib/profile.glsl | fogColor, fogEnd, fogStart, isEyeInWater, moonPosition, nightVision, rainStrength, sunPosition, texture | zephCloudNormalUp, zephCloudPlanarSun, zephCloudSun, zephCloudSunFacing, zephCloudTexCoord, zephCloudVertexColour, zephCloudViewPosition | 1 | 1 | 12 / 0 |
| cloud_vertex.glsl | /lib/common.glsl, /lib/profile.glsl | sunPosition | zephCloudNormalUp, zephCloudPlanarSun, zephCloudSun, zephCloudSunFacing, zephCloudTexCoord, zephCloudVertexColour, zephCloudViewPosition | 0 | 0 | 0 / 0 |
| color.glsl | /lib/colour_space.glsl | — | — | 0 | 0 | 0 / 0 |
| colour_space.glsl | — | — | — | 0 | 1 | 1 / 0 |
| common.glsl | — | gbufferModelView | — | 0 | 1 | 2 / 0 |
| dimension_atmosphere.glsl | — | — | — | 0 | 0 | 0 / 0 |
| fog.glsl | /lib/atmosphere.glsl, /lib/dimension_atmosphere.glsl | — | — | 0 | 0 | 8 / 0 |
| fragment.glsl | /lib/color.glsl, /lib/common.glsl, /lib/fog.glsl, /lib/lighting.glsl, /lib/materials.glsl, /lib/profile.glsl, /lib/translucent_material.glsl, /lib/underwater.glsl, /lib/water.glsl | entityColor, fogColor, fogEnd, fogStart, isEyeInWater, lightmap, moonPosition, nightVision, rainStrength, sunPosition, texture | zephEndTerrainFog, zephIsWater, zephLightCoord, zephNormalView, zephTerrainMaterial, zephTexCoord, zephTranslucentMaterial, zephVertexColour, zephViewDirection | 2 | 3 | 7 / 0 |
| lighting.glsl | — | moonPosition, sunPosition | — | 0 | 0 | 11 / 0 |
| materials.glsl | — | — | — | 0 | 3 | 10 / 0 |
| profile.glsl | /lib/settings.glsl | — | — | 0 | 0 | 0 / 0 |
| settings.glsl | — | — | — | 0 | 0 | 0 / 0 |
| sky_fragment.glsl | /lib/atmosphere.glsl, /lib/common.glsl, /lib/dimension_atmosphere.glsl, /lib/profile.glsl | fogColor, fogEnd, fogStart, isEyeInWater, moonPosition, rainStrength, renderStage, skyColor, texture | zephEndSkyFog, zephEndSkyRay, zephHorizonHeight, zephSkySun, zephSkyTexCoord, zephSkyVertexColour, zephSkyViewPosition | 1 | 0 | 7 / 0 |
| sky_vertex.glsl | /lib/common.glsl, /lib/dimension_atmosphere.glsl, /lib/profile.glsl | fogColor, isEyeInWater, renderStage, sunPosition | zephEndSkyFog, zephEndSkyRay, zephHorizonHeight, zephSkySun, zephSkyTexCoord, zephSkyVertexColour, zephSkyViewPosition | 0 | 0 | 0 / 0 |
| translucent_material.glsl | — | — | — | 0 | 0 | 3 / 0 |
| underwater.glsl | — | — | — | 0 | 0 | 0 / 0 |
| vertex.glsl | /lib/common.glsl, /lib/dimension_atmosphere.glsl, /lib/profile.glsl, /lib/water.glsl | cameraPosition, fogColor, gbufferModelViewInverse | zephEndTerrainFog, zephIsWater, zephLightCoord, zephNormalView, zephTerrainMaterial, zephTexCoord, zephTranslucentMaterial, zephVertexColour, zephViewDirection | 0 | 4 | 8 / 0 |
| water.glsl | — | cameraPosition, frameTimeCounter, gbufferModelViewInverse, moonPosition, rainStrength, skyColor, sunPosition | — | 0 | 6 | 14 / 0 |
| weather.glsl | /lib/color.glsl, /lib/common.glsl, /lib/fog.glsl, /lib/profile.glsl, /lib/underwater.glsl | fogColor, fogEnd, fogStart, isEyeInWater, lightmap, nightVision, rainStrength, sunPosition, texture | zephLightCoord, zephTexCoord, zephVertexColour, zephViewDirection | 2 | 2 | 6 / 0 |
| weather_vertex.glsl | /lib/common.glsl, /lib/profile.glsl | rainStrength, sunPosition | zephLightCoord, zephTexCoord, zephVertexColour, zephViewDirection | 0 | 0 | 0 / 0 |

## Ranked hotspot investigations

| Priority | Location and function | Affected route and estimated frequency | Hardware cost / evidence | Opportunity | Visual risk |
|---|---|---|---|---|---|
| P0 | lighting.glsl / zephBlockLightWarmthFromLevels | terrain, entity, hand, particle, cave; per covered fragment on enabled profiles | ALU and colour operations; block-light smoothstep saturates to zero | Return unchanged inputs where warmth factor is exactly zero; measure lit and unlit controls | Low |
| P0 | lighting.glsl / zephApplySceneLighting, zephTerrainSolarLighting | nonterrain lit objects and terrain; per covered fragment | direction normalization, daylight, moonlight, exposure and material math | Evaluate sky and moon exact-zero branches against coherent cave/night/day and mixed scenes | Low–medium |
| P0 | cloud_fragment.glsl / zephCloudRelief, zephCloudBody | large translucent sky coverage; per sampled cloud fragment | analytical field and celestial directional lighting | Keep field and blending; test only exact-zero directional contributions | Low–medium |
| P0 | sky_fragment.glsl / zephSkyDome | fullscreen sky at weather/day/night transitions | direction projections, twilight, celestial gradients | Gate zero contributions without moving nonlinear interpolation | Medium |
| P1 | water.glsl / zephWaterSurfaceLinear, zephWaterRippleNormal | water pixels including shorelines and high profiles | wave trigonometry, normal and glint math | Test front-facing celestial glint gate; maintain phases, distance, exposure, all wave behavior | Medium |
| P1 | fragment.glsl / main; fog.glsl / zephFogColour, zephFogFactor | most geometry, fog-distant fragments | distance, normal, angular haze; existing squared-distance gate and endpoints | Investigate normalized-ray reuse, retain direction sign and near-zero behavior; defer without isolated GPU/visual data | Medium |
| P1 | fragment.glsl / main; colour_space.glsl / zephDecodeDisplay, zephEncodeDisplay; color.glsl / zephGradeLinearScene | most geometry pixels | atlas and lightmap reads, transfer curve and grading | Preserve authoritative lightmap, avoid approximating colour | High |
| P1 | weather.glsl / main, zephWeatherFog; weather_vertex.glsl / main | many overlapping rain/snow sheets | texture + lightmap; alpha discard, fog | Keep historical parallel sampler scheduling and vertex attenuation; branch changes require depth/alpha tests | Medium |
| P2 | materials.glsl / zephTerrainMaterialResponse; translucent_material.glsl / zephTranslucentResponse | classified terrain, ice/glass | material-specific orientation, lighting and rim; flat material identity | Consider proven zero gates; preserve exposed-night ice and submerged behavior | Medium |
| P2 | dimension_atmosphere.glsl / zephDimensionFogColour, zephEndFogColour and zephDimensionFogFactor | Nether/End fog and sky; frequent at distance | dimension tint and elevation, with compile-time separation already | Keep dedicated branches, lava and End palette/haze; avoid cross-dimension custom uniforms | Medium |
| P2 | vertex.glsl / zephMoveFoliage; water.glsl / zephMoveWater | enabled vegetation/water vertices | world coordinate transforms and trigonometry | Preserve motion and interpolation; no stage redistribution absent evidence | High |
| P3 | sky_fragment.glsl / zephEndSkyColour | native End sky, flash route | alpha and blend semantics critical; prior fix verified | Freeze native flash branch and keep regression control | High |

## Architecture and safeguards

- No new samplers, passes, uniform contracts, varying interfaces, profile option changes or quality reductions are required for the scoped experiments. Inputs and profiles stay fixed.
- Textured gbuffer paths fetch albedo and lit paths fetch the lightmap. Weather deliberately issues its two fetches before its alpha discard; sky texture discard keeps its existing dimension-specific guard. General fragment alpha and blend semantics remain loader-governed.
- Vertex-to-fragment ray interpolation is affine; distances, norms, celestial lobes and fades are nonlinear. Do not substitute interpolated per-vertex distances or normals without visual proof.
- Rasterized fragments, overdraw and shared-memory demand dominate representative integrated-GPU investigations. The text inventory cannot estimate register count or bandwidth transactions; hardware counter data is unavailable here. No static arithmetic count is reported as GPU time.
- References: [GLSL 3.30 specification](https://registry.khronos.org/OpenGL/specs/gl/GLSLangSpec.3.30.pdf), [Iris gbuffers contracts](https://shaders.properties/current/reference/programs/gbuffers/), [Iris uniforms](https://shaders.properties/current/reference/uniforms/overview/). Custom CPU-side uniforms were investigated at the contract level but no such change is proposed without matching loader implementation and transform evidence.
