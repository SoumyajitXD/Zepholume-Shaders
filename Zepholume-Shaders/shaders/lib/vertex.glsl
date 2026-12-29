#ifndef ZEPHO_VERTEX_GLSL
#define ZEPHO_VERTEX_GLSL
#include "/lib/profile.glsl"
#include "/lib/common.glsl"
#include "/lib/water.glsl"
#if (defined(ZEPH_DIM_END) && defined(ZEPH_TERRAIN_PROGRAM)) || (defined(ZEPH_DIM_NETHER) && ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0)
#include "/lib/dimension_atmosphere.glsl"
uniform vec3 fogColor;
#endif
#if defined(ZEPH_DIM_END) && defined(ZEPH_TERRAIN_PROGRAM)
flat varying vec4 zephEndTerrainFog;
#elif defined(ZEPH_DIM_NETHER) && ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
flat varying vec4 zephNetherFogFloor;
flat varying vec3 zephNetherFogCeiling;
#endif
flat varying vec3 zephWorldUp;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
flat varying vec3 zephSunDir;
flat varying vec4 zephCelestialState;
#endif
#if !defined(ZEPH_DIM_NETHER) && defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_WATER_TIER >= 2 && ZEPH_EFFECTIVE_WATER_WAVES == 1
varying vec2 zephWaterPhaseCoord;
#endif
#if defined(ZEPH_TERRAIN_PROGRAM) && ZEPH_EFFECTIVE_PROFILE_TIER > 0 && ZEPH_WIND_STRENGTH > 0 && !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
#define ZEPH_VEGETATION_WIND
#endif
#if defined(ZEPH_TERRAIN_PROGRAM) && (defined(ZEPH_VEGETATION_WIND) || ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0)
attribute vec4 mc_Entity;
#endif
#if defined(ZEPH_TERRAIN_PROGRAM) && ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
flat varying float zephTerrainMaterial;
#endif
#ifdef ZEPH_VEGETATION_WIND
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
attribute vec2 mc_midTexCoord;

vec4 zephMoveFoliage(vec4 p) {
    float id = mc_Entity.x;
    if ((id < 10100.0 || id > 10103.0) && id != 10111.0) return p;
    float distSq = dot(p.xyz, p.xyz);
    if (distSq > 9216.0) return p;
    // Texture midpoint distinguishes the upper vertices of upright crossed
    // plant quads; upper halves of double plants bend smoothly from 1.0 at
    // the middle seam to 1.45 at the tip. Crops (10111) sway gently.
    float weight = id > 10110.5 ? 0.65 * float(gl_MultiTexCoord0.t < mc_midTexCoord.t) :
                   (id > 10102.5 ? 0.32 :
                   (id > 10101.5 ? (gl_MultiTexCoord0.t < mc_midTexCoord.t ? 1.45 : 1.0) :
                   float(gl_MultiTexCoord0.t < mc_midTexCoord.t)));
    if (weight == 0.0) return p;
    weight *= 1.0 - smoothstep(4096.0, 9216.0, distSq);

    // Work from the existing view-space vertex. The wavelength divides Iris's
    // 30,000-block camera rebase stride, keeping either side in the same phase.
    const float spatialFrequency = 6.28318530718 / 240.0;
    vec2 world = (gbufferModelViewInverse * p).xz + mod(cameraPosition.xz, 240.0);
    float phase = (world.x + 2.0 * world.y) * spatialFrequency + frameTimeCounter * 0.900589893;
    float strength = 0.018;
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2
    strength = 0.031 * (1.0 + 0.50 * zephSaturate(rainStrength));
#endif
#if ZEPH_WIND_STRENGTH == 2
    strength *= 1.35;
#endif
    // A broad traveling gust varies bend across the landscape instead of
    // rocking all vegetation on a single axis in lockstep. Both harmonics
    // remain continuous at the camera and frame-time wrap boundaries.
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2
    float gust = sin((2.0 * world.x - world.y) * spatialFrequency + frameTimeCounter * 0.0977384381);
    float sway = (sin(phase) + 0.30 * gust) * strength * weight;
#else
    // Low retains anchored motion with one periodic field and no gust sine.
    float sway = sin(phase) * strength * weight;
#endif
    vec2 movement = vec2(sway, sway * 0.52);
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 3
    // A small quadrature component breaks the rigid single-axis motion at
    // higher tiers; cos(phase) pairs with sin(phase) for sincos hardware.
    movement.y += cos(phase) * strength * weight * 0.22;
#endif
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 4
    // The same slow gust controls bend amplitude as well as drift. This lets
    // stands briefly settle and pick up again without another sampled field.
    movement *= 0.83 + 0.17 * gust;
#endif
    // Leaf canopies and rooted plants lean in different directions without an
    // extra trigonometric evaluation or a per-block discontinuous hash.
    if (id > 10102.5 && id < 10110.5) movement.y = -movement.y;
    p.xyz += gbufferModelView[0].xyz * movement.x + gbufferModelView[2].xyz * movement.y;
    return p;
}
#endif
#ifdef ZEPH_WATER_PROGRAM
// block.properties assigns a stable pack-local ID only to Minecraft water.
// gbuffers_water also renders glass, ice, and other translucent terrain, so
// water displacement and shading must be explicitly material-gated.
#if (ZEPH_EFFECTIVE_WATER_TIER > 0 && ZEPH_EFFECTIVE_WATER_QUALITY > 0) || (ZEPH_EFFECTIVE_WATER_TIER >= 2 && ZEPH_EFFECTIVE_WATER_WAVES == 1) || ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
attribute vec4 mc_Entity;
#endif
#if (ZEPH_EFFECTIVE_WATER_TIER > 0 && ZEPH_EFFECTIVE_WATER_QUALITY > 0) || (ZEPH_EFFECTIVE_WATER_TIER >= 2 && ZEPH_EFFECTIVE_WATER_WAVES == 1)
flat varying float zephIsWater;
#endif
#if ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
flat varying float zephTranslucentMaterial;
#endif
#endif
#ifndef ZEPH_UNTEXTURED_PROGRAM
varying vec2 zephTexCoord;
#endif
varying vec2 zephLightCoord;
varying vec4 zephVertexColour;
#if !defined(ZEPH_HAND_PROGRAM) && !defined(ZEPH_NO_DIRECTIONAL_LIGHTING) && (ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY > 0 || ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0 || (defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_WATER_TIER > 0 && ZEPH_EFFECTIVE_WATER_QUALITY > 0))
varying vec3 zephNormalView;
#endif
varying vec3 zephViewDirection;
void main() {
#if defined(ZEPH_DIM_END) && defined(ZEPH_TERRAIN_PROGRAM)
    zephEndTerrainFog = zephEndFogBase(fogColor);
#elif defined(ZEPH_DIM_NETHER) && ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    zephNetherFogBase(fogColor, zephNetherFogFloor, zephNetherFogCeiling);
#endif
    vec3 worldUp = zephWorldUpView();
    zephWorldUp = worldUp;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
    vec3 sunDir = zephSafeNormalize(sunPosition);
    float sunElevation = dot(sunDir, worldUp);
    float daylight = zephDaylightFromElevation(sunElevation);
    float storm = zephSaturate(rainStrength);
    float twilight = zephClearTwilight(sunElevation, storm);
    zephSunDir = sunDir;
    zephCelestialState = vec4(sunElevation, daylight, storm, twilight);
#endif
    vec4 position = gl_Vertex;
    vec4 viewPosition = gl_ModelViewMatrix * position;
#ifdef ZEPH_WATER_PROGRAM
#if (ZEPH_EFFECTIVE_WATER_TIER > 0 && ZEPH_EFFECTIVE_WATER_QUALITY > 0) || (ZEPH_EFFECTIVE_WATER_TIER >= 2 && ZEPH_EFFECTIVE_WATER_WAVES == 1)
    zephIsWater = abs(mc_Entity.x - 10001.0) < 0.5 ? 1.0 : 0.0;
#endif
#if ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
    zephTranslucentMaterial = abs(mc_Entity.x - 10002.0) < 0.5 ? 1.0 :
                              (abs(mc_Entity.x - 10003.0) < 0.5 ? 2.0 : 0.0);
#endif
#if ZEPH_EFFECTIVE_WATER_TIER >= 2 && ZEPH_EFFECTIVE_WATER_WAVES == 1
    // Omit the material-dependent displacement branch entirely when waves
    // compile to an identity. Keep the material flag for fragment shading.
    if (zephIsWater > 0.5) {
        vec2 waterWorld = zephWaterPhasePosition(viewPosition.xyz);
        vec4 displaced = zephMoveWater(position, waterWorld);
        // The displacement is vertical and affine in view space. Reuse the
        // transformed undisplaced position instead of multiplying it twice.
        viewPosition += gl_ModelViewMatrix[1] * (displaced.y - position.y);
#if !defined(ZEPH_DIM_NETHER)
        zephWaterPhaseCoord = zephWaterPhasePosition(viewPosition.xyz) * zephWaterPhaseScale;
#endif
    }
#if !defined(ZEPH_DIM_NETHER)
    else {
        zephWaterPhaseCoord = vec2(0.0);
    }
#endif
#endif
#endif
#if defined(ZEPH_TERRAIN_PROGRAM) && ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
    zephTerrainMaterial = mc_Entity.x;
#endif
#ifdef ZEPH_VEGETATION_WIND
    viewPosition = zephMoveFoliage(viewPosition);
#endif
#if !defined(ZEPH_HAND_PROGRAM) && !defined(ZEPH_NO_DIRECTIONAL_LIGHTING) && (ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY > 0 || ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0 || (defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_WATER_TIER > 0 && ZEPH_EFFECTIVE_WATER_QUALITY > 0))
    vec3 surfaceNormal = gl_Normal;
    zephNormalView = gl_NormalMatrix * surfaceNormal;
#endif
    // Interpolate the affine view-space ray before normalizing in consumers.
    // Unit rays at unequal-distance corners do not interpolate to the true
    // fragment ray and introduce diagonal-dependent Fresnel on planar water.
    zephViewDirection = -viewPosition.xyz;
    zephLightCoord = clamp((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy, 0.0, 1.0);
#ifndef ZEPH_UNTEXTURED_PROGRAM
    zephTexCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
#endif
    zephVertexColour = gl_Color;
    gl_Position = gl_ProjectionMatrix * viewPosition;
}
#endif
