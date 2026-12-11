# Architecture

## Render route

The pack has 14 GLSL 330 compatibility vertex/fragment program pairs at the shader root, with a full set of wrappers in each of `world0` (Overworld), `world-1` (Nether), and `world1` (End). Each fragment program writes only `gl_FragData[0]`. The pack has no shadow maps, SSR, SSAO, bloom, temporal history, volumetrics, ray tracing, extra rendering buffers, compute, geometry or tessellation stages, image load/store, or SSBOs.

- Terrain, entities, blocks, hands, and water use `vertex.glsl` and `fragment.glsl`.
- Falling rain and snow use `weather_vertex.glsl` and `weather.glsl`. The dedicated pair keeps lightmap sampling, standard alpha, and shared fog across profiles. Splash particles remain on the loader's particle route.
- Sky and textured celestial geometry share dedicated sky libraries. Clouds use separate vertex and fragment libraries.
- Dimension wrappers define the dimension and share the same implementations.

## Lighting, materials, and water

The terrain route samples the vanilla lightmap, decodes to working colour space, applies bounded lighting and material responses, then grades, encodes and fogs the result. First-person hands use a separate grade. Overworld directional sunlight, higher-tier moon response, and hemispheric fill use skylight and surface orientation. Direct light attenuates under cover sooner than ambient fill. Classified emitters retain their lightmapped base colour. Optional cave darkening fades as skylight, block light, or Night Vision increases.

The water program identifies water using mapped material IDs and flat interpolation. Glass and ice retain translucent scene shading. Active water uses an independent analytical lighting route. The reflection combines local skylight exposure with a tuned fourth-power grazing response through Balanced and a fifth-power response on High and Ultra. Surface displacement begins with Balanced. The rippled normal, twilight reflection tint, and front-facing celestial glints fade according to profile and exposure. Nether water omits the sky-reflection contribution. For an underwater camera, Potato preserves loader fog colour and higher profiles add a bounded tint.

## Atmosphere and profiles

The Overworld sky uses continuous twilight, elevation and horizon gradients, and rain-adjusted colour. Procedural cloud coverage and relief receive profile-dependent directional lighting. Textured sky geometry preserves the loader's celestial textures. Atmosphere fog uses the loader's distance range.

`settings.glsl` declares the menu inputs. `profile.glsl` caps quality capabilities at the selected Potato, Low, Balanced, High, or Ultra baseline. Higher profiles increase analytical detail within the same direct rendering route. See the [profile guide](PROFILE_GUIDE.md) and [offline checks](TESTING.md).
