# Zepholume V1.1.0 — claims validation

Audit date: 2026-12-11. The release ZIP is the principal source for final-release claims; the root README and checked-in shader source still describe V1.0.9 and must not be substituted for the final payload.

## Identity and availability

- [Final archive on GitHub](https://github.com/SoumyajitXD/Zepholume-Shaders/blob/main/Releases/Zepholume-Shaders-1.1.0.zip): 73,283 bytes, Git blob `860286d59122966f989e4bc09c54f375e17b4904`, SHA-256 `61808b6c9295e3987b0b7540e81f719658a3d224b471073cc55525ec0d55f158`. Archive decoded and inspected. Archive `CHANGELOG.md` identifies it as V1.1.0 and says the rendering payload promotes developer-approved V1.1.0-dev.5.
- [CurseForge Files](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files/all), inspected 2026-12-11, displayed 14 results with V1.0.9 as main stable file and V1.1.0 Beta4 as the latest listed beta. A final V1.1.0 file and ID were not seen. Availability can change; recheck before publishing. Link to Files generally; never identify Beta4 as final.

## Final archive claims

| Claim | Evidence and limits |
| --- | --- |
| Minecraft Java shaderpack for lighting, fog, clouds and water, with dedicated Nether and End treatments | Embedded `README.md` and `CHANGELOG.md`; `shaders/lib/dimension_atmosphere.glsl`. Code presence does not establish visual quality on every configuration. |
| Sky, clouds, weather, lighting, water and material response refined; dedicated Nether and End atmosphere and material treatments added | Final archive `CHANGELOG.md`. Comparison with 1.0.9 archives confirms changed sky, atmosphere, cloud, fog, lighting, material, water, underwater and weather code and new dimension atmosphere module. These are implemented changes, not proof of runtime improvement on every system. |
| Five profiles; Balanced default | Final archive `README.md`, `shaders/shaders.properties` and `shaders/lib/profile.glsl`. Profile recognition depends on loader. |
| Profile trade-offs | `shaders.properties`: Potato disables optional fog/atmosphere/cloud/water/underwater/weather quality; Low enables basic fog/cloud/water/underwater/weather while atmosphere and water waves are off; Balanced enables atmosphere, water waves and material quality 1; High raises material to 2 and weather to 2; Ultra uses cloud and water tier 4 and weather quality 3. These are option settings, not measurements or hardware guarantees. |
| Direct rendering, compile-time quality choices and specialized weather handling | `CHANGELOG.md`, `shaders/lib/profile.glsl`, `shaders/gbuffers_weather.fsh`, `shaders/lib/weather.glsl`. The weather fragment path discards near-transparent pixels. Particle treatment exists in `shaders/lib/fragment.glsl`; do not claim a separate particle program merely from that. |
| Lightweight architecture | Archived V1.1.0 has no shadow, composite, deferred or compute program files; its README states direct path. Architecture and profile choices are design facts, not evidence of a universal FPS improvement. |
| Performance | No controlled in-game final-ZIP V1.1.0 versus V1.0.9 FPS comparison established by this audit. Do not turn offline fixture timings into gameplay FPS claims or promise speed on integrated GPUs. GPU, driver, loader, scene, resolution and settings all matter. |

## Compatibility and evidence boundaries

- Final archive `README.md` specifies Minecraft Java 1.20 through 26.3 as a *target* where compatible Iris or Oculus versions exist. Loader availability and exact-version testing vary; a project version tag is not proof of a runtime test. OptiFine is explicitly unsupported.
- Historical V1.1.0-dev.5 user testing (Overworld, Nether, End and dragon fight) is development-build evidence; the final archive identifies the rendering payload as promoted from dev.5, but this is not by itself an exact-final-ZIP test on every loader, version or GPU. No new game runtime or benchmarks were run for this audit.
- Fabric, Forge and NeoForge are mod-loader ecosystems; availability depends on the compatible shader loader and Minecraft version. Do not imply a complete cross-product of tested versions.
- License: [Apache License 2.0](https://github.com/SoumyajitXD/Zepholume-Shaders/blob/main/LICENSE), with [NOTICE](https://github.com/SoumyajitXD/Zepholume-Shaders/blob/main/NOTICE) and third-party notices in the archive. Redistribution/modification must comply with license and applicable notices; a modpack provider's rules can impose additional requirements.
