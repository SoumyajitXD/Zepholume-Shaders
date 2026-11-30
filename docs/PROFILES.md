# Quality Profiles

Zepholume has five quality profiles. They change the amount of rendering work, not the renderer itself.

## Recommended default: Balanced

Use **Balanced** first for normal gameplay. On weaker graphics hardware, start with Potato or Low.

The selected profile caps which capability tiers are allowed to compile. Lower overrides can reduce work, but they cannot silently enable features above the chosen baseline.

| Profile | Intended use | Feature baseline |
| --- | --- | --- |
| **Potato** | Weak/integrated GPUs and compatibility triage | Direct grade, loader sky and basic fog; no analytical water or cloud lighting |
| **Low** | Lower-end hardware | Basic face, cloud, water and weather response; stationary water vertices |
| **Balanced** | General gameplay | Default; material response, underwater tint and animated water with distance-faded ripple detail |
| **High** | Systems with more headroom | Higher face, cloud, water and weather tiers; more atmospheric detail |
| **Ultra** | Maximum current Zepholume quality | Highest cloud, water and weather tiers within the same rendering layout |

## V1.0.9 profile behaviour

Five profiles remain defined in source, with Balanced as default. Historical V1.0.7 profile switching does not qualify the V1.0.9 ZIP.

- **Outdoor night terrain** adjusts the night grade.
- **Cave darkness** controls attenuation on low-light Overworld terrain and hands. All five profiles default to **Vanilla lightmap**; Deep and Deeper fade as skylight, block light or Night Vision increases.
- **Water movement** controls vertex displacement from Balanced upward.
- **Vegetation wind** independently animates mapped Overworld vegetation from Low upward.

`Ultra Lite` is an older alias for Low, not another quality tier. See the [source profile guide](../Zepholume-Shaders/docs/PROFILE_GUIDE.md) and [changelog](../Zepholume-Shaders/CHANGELOG.md).

## What profiles do not do

Even High and Ultra omit:

- shadow maps
- screen-space reflections
- SSAO
- bloom pipelines
- TAA or temporal-history systems
- volumetric lighting
- ray tracing
- compute-shader passes
- geometry/tessellation stages
- SSBO/image pipelines
- heavyweight full-resolution post-processing buffers

## Choosing the right profile

### Potato

Use Potato when maintaining playability or isolating compatibility matters more than extra atmosphere. It is the first tier to try on weak integrated graphics or unusually demanding modpacks.

### Low

Use Low when Potato is comfortable and you want more directional, cloud, weather, water, and underwater response without the fuller Balanced feature baseline.

### Balanced

Use Balanced for normal play. This is the default profile and the best starting point for judging whether Zepholume suits your system.

### High

Use High when Balanced has comfortable GPU headroom and you want the retained ambient, water, and cloud refinements.

### Ultra

Use Ultra only when the extra refinement is worth the additional cost on your system. If Balanced looks similar and runs more smoothly, keep Balanced.

## Performance tuning order

If you are losing FPS or frame-time consistency:

1. Reduce the Zepholume profile by one tier.
2. Check render distance and simulation distance.
3. Check resolution/render scale and FPS/VSync settings.
4. Check whether another rendering/resource-pack mod is adding substantial work.
5. Check GPU utilisation, temperatures, power limits, and VRAM pressure.
6. Update or roll back the GPU driver if the problem began after a driver change.
7. Test the same scene in a minimal Iris/Oculus instance.

When comparing profiles, keep the world, position, camera direction, weather, time, render distance, resolution, and FPS/VSync settings fixed. Wait for shader compilation and chunk loading to settle before recording results. Repeat each run and note both average FPS and frame-time spikes. Reset custom shader overrides before comparing profile defaults. An FPS cap can hide a difference between profiles, so record the cap and whether either run reaches it.

Zepholume does not publish profile-specific FPS percentages without controlled runtime measurements. V1.0.9 has not completed a controlled real-loader A/B benchmark pass, so static source metrics and maths tests cannot establish a gameplay performance gain.
