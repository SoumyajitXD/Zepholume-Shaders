#ifndef ZEPHO_FRAGMENT_GLSL
#define ZEPHO_FRAGMENT_GLSL
#include "/lib/profile.glsl"
#include "/lib/common.glsl"

#ifndef ZEPH_UNTEXTURED_PROGRAM
uniform sampler2D texture;
varying vec2 zephTexCoord;
#endif
#ifdef ZEPH_LIGHTMAP_LIT_PROGRAM
// The loader binds Minecraft's per-surface block/sky lighting here.  Keep it
// separate from the albedo atlas: zephLightCoord is not illumination by itself.
uniform sampler2D lightmap;
#endif
#ifdef ZEPH_ENTITY_PROGRAM
uniform vec4 entityColor;
#endif
uniform vec3 fogColor;
uniform float fogStart;
uniform float fogEnd;
// isEyeInWater and nightVision are legacy shader-pack uniforms supported by
// the Iris/OptiFine compatibility surface; neither is Iris-exclusive.
uniform int isEyeInWater;
uniform float nightVision;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
uniform float rainStrength;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
#endif
varying vec2 zephLightCoord;
varying vec4 zephVertexColour;
#if defined(ZEPH_TERRAIN_PROGRAM) && ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
flat varying float zephTerrainMaterial;
#endif
#if !defined(ZEPH_HAND_PROGRAM) && !defined(ZEPH_NO_DIRECTIONAL_LIGHTING) && (ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY > 0 || ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0 || (defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_WATER_TIER > 0 && ZEPH_EFFECTIVE_WATER_QUALITY > 0))
varying vec3 zephNormalView;
#endif
varying vec3 zephViewDirection;
#ifdef ZEPH_WATER_PROGRAM
#if ZEPH_EFFECTIVE_WATER_TIER > 0 && ZEPH_EFFECTIVE_WATER_QUALITY > 0
flat varying float zephIsWater;
#endif
#if ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
flat varying float zephTranslucentMaterial;
#endif
#endif

// These helpers reference the fog uniforms above, which GLSL 330 requires to
// be declared before the function bodies are parsed.
#if defined(ZEPH_DIM_END) && defined(ZEPH_TERRAIN_PROGRAM)
flat varying vec4 zephEndTerrainFog;
#elif defined(ZEPH_DIM_NETHER) && ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
flat varying vec4 zephNetherFogFloor;
flat varying vec3 zephNetherFogCeiling;
#define ZEPH_HAS_NETHER_FOG_BASE
#endif
flat varying vec3 zephWorldUp;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
flat varying vec3 zephSunDir;
flat varying vec4 zephCelestialState;
#endif
#if !defined(ZEPH_DIM_NETHER) && defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_WATER_TIER >= 2 && ZEPH_EFFECTIVE_WATER_WAVES == 1
varying vec2 zephWaterPhaseCoord;
#endif
#include "/lib/fog.glsl"
#undef ZEPH_HAS_NETHER_FOG_BASE
#if ZEPH_EFFECTIVE_UNDERWATER_QUALITY > 0
#include "/lib/underwater.glsl"
#endif
#define ZEPH_HAS_RAIN_STRENGTH
#define ZEPH_HAS_SUN_POSITION
#define ZEPH_HAS_MOON_POSITION
#include "/lib/water.glsl"
#include "/lib/color.glsl"
#include "/lib/materials.glsl"
#include "/lib/lighting.glsl"
#if defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
#include "/lib/translucent_material.glsl"
#endif
#undef ZEPH_HAS_RAIN_STRENGTH
#undef ZEPH_HAS_SUN_POSITION
#undef ZEPH_HAS_MOON_POSITION

void main() {
#if defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_WATER_TIER > 0 && ZEPH_EFFECTIVE_WATER_QUALITY > 0
#define ZEPH_FRAGMENT_WATER_DISTANCE
    // Length is nonlinear: derive distance from the interpolated position,
    // rather than interpolating corner lengths across a triangle diagonal.
    float zephDistance = length(zephViewDirection);
#endif
#ifdef ZEPH_UNTEXTURED_PROGRAM
    vec4 source = zephVertexColour;
#else
    vec4 source = texture2D(texture, zephTexCoord) * zephVertexColour;
#endif
#ifdef ZEPH_ENTITY_PROGRAM
    // Apply the loader's hurt and flash overlay to albedo before sampling light.
    source.rgb = mix(source.rgb, entityColor.rgb, entityColor.a);
#endif
#ifdef ZEPH_LIGHTMAP_LIT_PROGRAM
    // The lightmap is the authoritative per-surface irradiance.  Earlier
    // versions transported zephLightCoord only for artistic modifiers and
    // never applied this texture, which made zero-light cave surfaces retain
    // nearly full albedo.  Apply it before display-to-working-space decoding
    // so the existing colour pipeline receives the game's lit colour.
    vec3 irradiance = texture2D(lightmap, zephLightCoord).rgb;
#if defined(ZEPH_DIM_END) && defined(ZEPH_TERRAIN_PROGRAM) && ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
    // Correct common red/blue excess in incident light, never the albedo.
    // Restore the original sample continuously towards full block light.
    if (zephTerrainMaterial == 10113.0) {
        float excess = max(min(irradiance.r, irradiance.b) - irradiance.g, 0.0);
        float ambient = 1.0 - zephLightingLevels(zephLightCoord).x;
        irradiance += vec3(-0.42, 0.48, -0.42) * (ambient * excess);
    }
#endif
    source.rgb *= irradiance;
#endif
#if !defined(ZEPH_HAND_PROGRAM) && !defined(ZEPH_NO_DIRECTIONAL_LIGHTING) && (ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY > 0 || ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0 || (defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_WATER_TIER > 0 && ZEPH_EFFECTIVE_WATER_QUALITY > 0))
    // Do not normalize a normal on profiles/programs that have no consumer.
    // This makes Potato's direct scene path genuinely omit that source-level
    // analytical work instead of relying on later compiler elimination.
    vec3 normal = zephSafeNormalize(zephNormalView);
#endif
    vec3 graded;
#ifdef ZEPH_HAND_PROGRAM
    // Hands have no reliable world normal here, but share the same sampled
    // lightmap, block-light warmth and display grade as the surrounding scene.
    // Avoid inventing a sun-facing response from a first-person normal.
    vec3 handLinear = zephDecodeDisplay(source.rgb);
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY > 0
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
    vec2 handLevels = zephLightingLevels(zephLightCoord);
    float handDaylight = zephCelestialState.y;
    float handSky = zephSceneSkyWeightFromLevels(handLevels);
    // Keep outdoor night hands aligned with terrain ambient instead of glowing at 1.0x.
    handLinear *= mix(1.0, mix(0.84, 1.0, handDaylight), handSky);
#if ZEPH_BLOCK_LIGHT_WARMTH > 0
    handLinear = zephBlockLightWarmthFromLevels(handLinear, handLevels, handDaylight, zephCelestialState.z);
#endif
#elif ZEPH_BLOCK_LIGHT_WARMTH > 0
    handLinear = zephBlockLightWarmth(handLinear, zephLightCoord, 0.0, 0.0);
#endif
#endif
#if ZEPH_CAVE_DARKNESS > 0 && !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
    handLinear *= zephCaveLightMultiplier(zephLightCoord);
#endif
    graded = zephGradeLinearScene(handLinear);
#elif defined(ZEPH_NO_DIRECTIONAL_LIGHTING)
    vec3 linear = zephDecodeDisplay(source.rgb);
#if defined(ZEPH_LIGHTMAP_LIT_PROGRAM) && ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY > 0 && ZEPH_BLOCK_LIGHT_WARMTH > 0
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
    linear = zephBlockLightWarmth(linear, zephLightCoord, zephCelestialState.y, zephCelestialState.z);
#else
    linear = zephBlockLightWarmth(linear, zephLightCoord, 0.0, 0.0);
#endif
#endif
    graded = zephGradeLinearScene(linear);
#else
    vec3 linear;
#ifdef ZEPH_FRAGMENT_WATER_DISTANCE
    // Water already combines its lightmapped transmission with celestial
    // reflection. Glass and ice use the ordinary scene and material lighting.
    if (zephIsWater > 0.5) {
        float skyExposure = zephSkyExposure(zephLightingLevels(zephLightCoord).y);
        linear = zephWaterSurfaceLinear(source.rgb, normal, zephViewDirection, zephDistance, skyExposure);
    } else {
#endif
    linear = zephDecodeDisplay(source.rgb);
#ifdef ZEPH_TERRAIN_SOLAR_LIGHTING
#if ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
    float terrainMaterial = zephTerrainMaterial;
#else
    const float terrainMaterial = 0.0;
#endif
    linear = zephTerrainSolarLighting(linear, normal, zephLightCoord, rainStrength, terrainMaterial, zephViewDirection);
#elif defined(ZEPH_TERRAIN_PROGRAM) && ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0 && (defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END))
    linear = zephDimensionTerrainLighting(linear, normal, zephLightCoord, zephTerrainMaterial);
#elif ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY > 0
#if defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END)
    linear = zephApplySceneLighting(linear, normal, zephLightCoord, 0.0);
#else
    linear = zephApplySceneLighting(linear, normal, zephLightCoord, rainStrength);
#endif
#endif
#if defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
    linear = zephTranslucentResponse(linear, normal, zephViewDirection, zephTranslucentMaterial);
#endif
#if ZEPH_CAVE_DARKNESS > 0 && defined(ZEPH_TERRAIN_PROGRAM) && !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
    linear *= zephCaveLightMultiplier(zephLightCoord);
#endif
#ifdef ZEPH_FRAGMENT_WATER_DISTANCE
    }
#endif
    graded = zephGradeLinearScene(linear);
#endif
#ifndef ZEPH_NO_FOG
#ifndef ZEPH_FRAGMENT_WATER_DISTANCE
    float fogDistanceSquared = dot(zephViewDirection, zephViewDirection);
    float positiveFogStart = max(fogStart, 0.0);
#endif
#if ZEPH_EFFECTIVE_UNDERWATER_QUALITY > 0
    if (isEyeInWater == 1) {
#ifndef ZEPH_FRAGMENT_WATER_DISTANCE
        float zephDistance = sqrt(fogDistanceSquared);
#endif
        graded = zephUnderwater(graded, zephDistance, zephLightCoord);
    } else
#endif
#ifdef ZEPH_FRAGMENT_WATER_DISTANCE
    if (zephDistance >= fogStart) {
#else
    if (fogDistanceSquared >= positiveFogStart * positiveFogStart) {
        float zephDistance = sqrt(fogDistanceSquared);
#endif
        // Before fogStart every positive range and the degenerate step give
        // zero fog. Delay the world elevation projection until it can matter.
#if ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY == 0 || defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END)
        float fogFactor = zephFogFactor(zephDistance, 0.0);
#else
        // Direction changes interior open-air density only. Medium fog
        // and exact endpoints have no angular term.
        float fogElevation = 0.0;
        if (isEyeInWater == 0 && zephDistance > fogStart && zephDistance < fogEnd) {
            fogElevation = dot(zephDirectionFromLength(zephViewDirection, zephDistance), zephWorldUp);
        }
        float fogFactor = zephFogFactor(zephDistance, fogElevation);
#endif
        if (fogFactor > 0.0) {
            // Fog consumes a camera-to-scene ray. Water consumes its inverse.
            graded = mix(graded, zephFogColour(-zephViewDirection), fogFactor);
        }
    }
#endif
    gl_FragData[0] = vec4(graded, clamp(source.a, 0.0, 1.0));
}
#undef ZEPH_FRAGMENT_WATER_DISTANCE
#endif
