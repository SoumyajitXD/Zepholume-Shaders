# Troubleshooting

**Current source: V1.0.9.** Choose an available [CurseForge file](https://www.curseforge.com/minecraft/shaders/zepholume-shaders/files) or the [official archived ZIP](../Releases/Zepholume-Shaders-1.0.9.zip). See [build instructions](../Zepholume-Shaders/README.md#build-and-validate) for source builds. Exact-release Minecraft gameplay and visual qualification remain unrecorded. See [Compatibility](COMPATIBILITY.md).

## Shader pack does not appear

Check that:

- a valid Zepholume shaderpack ZIP from a published file or a source build is inside the correct instance's `shaderpacks` folder
- `shaders/` is at the root of the ZIP, not inside an extra wrapper folder
- you are launching the same Minecraft instance whose folder you edited
- the intended shader loader is actually installed and loading

## Shader fails to load or compile

1. Confirm the exact Minecraft version and compare it with the documented compatibility lane.
2. Confirm the exact Iris/Oculus version.
3. Confirm required loader dependencies are present.
4. Confirm the exact Zepholume version and archive SHA-256; do not mix evidence from different builds.
5. Try the same release in a minimal clean instance.
6. Read the complete `latest.log` and search for shader compilation/preprocessor errors.
7. If the loader exposes patched shader output, preserve it for diagnosis.

Copy `logs/latest.log` from the affected instance before relaunching: the next launch can replace it. Include the first shader error and its surrounding lines. Before attaching the log, redact account tokens, server addresses and other private information.

## Minecraft 26.2-specific problems

The current 26.2 lanes do not have the same evidence level as the staged 1.20.1 baseline.

- Iris on Fabric/NeoForge 26.2 is currently a **static target**, not completed runtime qualification.
- Zepholume's current 26.2 qualification boundary is OpenGL; do not assume Vulkan behaviour is covered.
- The Oculus Community Port 0.3.0-beta.1 path is experimental and currently blocked for Zepholume's ordinary `gbuffers_*` world programs by the port's declared partial program support.

If a 26.2 configuration fails before Zepholume's world programs can activate, first determine whether the loader path itself supports the program family you are trying to run. Debugging shader arithmetic cannot fix a loader that never reaches the shader.

## Black screen, broken colours, missing sky, or visual corruption

Record:

- Minecraft version
- Zepholume version
- selected profile
- GPU model and driver
- Iris/Oculus version
- Sodium/Embeddium version where applicable
- Fabric/Forge/NeoForge version
- resource packs
- rendering-related mods
- screenshot or short video of the problem
- complete `latest.log`

Turn shaders off and back on once to see whether the problem survives a reload. Then reproduce in a minimal instance. If the problem disappears there, reintroduce rendering/resource-pack mods in small groups until the conflict returns.

## Cave/interior lighting looks wrong

V1.0.5 corrected generic lightmapping and V1.0.6 repaired hand lightmap routing and camera-space handling. V1.0.7 retains those corrections, protects Potato dark fog and gates celestial water glints by local skylight. The tested Ultra horizon scene does not establish all hand/lighting combinations.

If a cave or enclosed room still looks strongly sunlit, moonlit, uniformly orange, or strangely flat:

1. capture the exact scene and profile
2. record time, weather, dimension, and nearby light sources
3. test the same location with resource packs/rendering mods removed
4. compare Balanced against Potato; if relevant, also compare High/Ultra to isolate the extra ambient treatment
5. attach `latest.log` and a screenshot when reporting it

V1.0.9 revises directional sun and ambient response under cover. Check Lighting > Cave darkness (Vanilla lightmap is the default) and Outdoor night terrain before attributing a dark scene to a bug. Compare the same scene using defaults and report any profile-specific differences.

## Water or underwater rendering looks wrong

V1.0.7 retains water-only effects and prior interpolation fixes, adds flat water-material classification and gates celestial glints by local skylight exposure. These fixes need matched real-world scene retests on the exact final ZIP before claiming every artifact is gone.

Water behaviour is profile-dependent:

- V1.0.9 adds distance-faded ripple layers and revised analytical glints and reflections.
- Balanced and above use a quieter night palette for exposed water and offer vertex movement.
- Overworld and End analytical sky reflections are gated by local skylight; Nether water retains transmission without sky reflections.
- Potato leaves analytical water work disabled.

Check whether the issue:

- appears only on one profile
- appears only on High/Ultra
- appears only while the camera is underwater
- changes with rain/storm conditions
- changes after shader reload
- reproduces without resource packs or other rendering mods

That profile split matters. A High-only reflection issue is a much better report than “water weird”.

## First-person hand or held item is too bright

V1.0.7 retains the corrected hand lightmap route and offline irradiance checks. Real hand/item variants still need scene-specific Minecraft comparison.

- Compare an empty hand and ordinary held item in darkness, torchlight and daylight in the **same** scene.
- Check opaque, translucent and emissive held items separately if the defect depends on item type.
- Record the profile, shader loader, Minecraft version, screenshot, full `latest.log` and any loader-patched shader output.
- Distinguish a hand-only problem from globally bright terrain or caves; their rendering paths differ.

## Waterfall triangles or covered nighttime water

Two distinct problems require different comparisons:

1. **Triangle-diagonal seams:** V1.0.7 adds flat water-material classification on top of earlier interpolation corrections; retest with matched shader-on/off conditions.
2. **Overbright sky reflections under cover:** V1.0.7 gates celestial highlights by local skylight exposure but does not raytrace every blocking surface. Compare open-sky and covered water at the same time/profile; a global brightness slider is not a root-cause test.

For transparency errors, compare still and flowing water, camera angles and adjacent non-water translucent materials. Synthetic draws do not model Minecraft's complete fluid meshes, blending or sorting.

## Clouds look wrong

V1.0.9 changes procedural cloud coverage and relief. Record the Cloud coverage option, time of day, weather, camera direction and whether the issue disappears on Balanced or Potato.

## Low FPS

Start with **Balanced** and compare against **Low** and **Potato** in the same scene.

Also inspect:

- render distance
- simulation distance
- resolution/render scale
- VSync and FPS cap
- high-resolution resource packs
- entity-heavy scenes
- unusually expensive modded rendering
- GPU utilisation and thermal/power limits
- VRAM pressure

A profile comparison is only meaningful when the scene and settings stay fixed.

V1.0.9 has no completed controlled Minecraft A/B benchmark. Synthetic GPU timings are not a gameplay FPS target.

## Stutter or bad frame pacing

High average FPS does not rule out a performance problem. Watch for:

- chunk generation/loading
- Java garbage collection
- large resource reloads
- background shader compilation
- modded entity/block-entity spikes
- VRAM pressure
- driver shader-cache behaviour
- overlays or capture software

If lowering Zepholume from Ultra to Potato does not materially change the stutter, repeat the test with shaders disabled. This helps distinguish shader cost from other rendering or chunk-loading work.

## Problems after updating GPU drivers

If an issue started immediately after a driver update:

1. verify the problem in a minimal instance
2. perform a clean shader reload
3. compare with the previous known-good driver if practical
4. include both driver versions in the report

## Problems in a modpack only

Create a minimal control instance with the same Minecraft version and loader family. If Zepholume works there, the remaining task is compatibility isolation, not shader-pack installation.

Use a separate test instance and a disposable world. Disable roughly half the suspect rendering/resource mods at a time, keeping required dependencies together. Retest the same scene and narrow the failing group. Do not remove content or world-generation mods from your main save for this test.

## Useful bug report template

```text
Zepholume version:
Minecraft version:
Loader: Iris / Oculus
Loader version:
Fabric/Forge/NeoForge version:
Sodium/Embeddium version:
GPU:
GPU driver:
Java version:
Profile:
Custom shader options:
Dimension / time / weather:
ZIP SHA-256 (if available):
Resource packs:
Rendering-related mods:
Issue:
Steps to reproduce:
Minimal instance reproduction: yes/no
latest.log attached: yes/no
Screenshot/video attached: yes/no
```

## Support boundary

For V1.0.9, standalone shader compilation and mock-loader checks do not establish in-game compatibility or FPS. Earlier Minecraft and loader-patcher evidence does not qualify the new release. See the [current known issues](../Zepholume-Shaders/docs/KNOWN_ISSUES.md).

OptiFine is not a supported Zepholume target. Broad GPU, driver, loader, or performance claims require completed real runtime evidence rather than static validation alone.
