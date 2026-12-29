#ifndef ZEPHO_FOG_GLSL
#define ZEPHO_FOG_GLSL
#include "/lib/atmosphere.glsl"
#if defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END)
#include "/lib/dimension_atmosphere.glsl"
#endif

#if ZEPH_EFFECTIVE_PROFILE_TIER > 0
vec3 zephUnderwaterFogColour() {
    // Bounded, distance-fog-driven absorption tint, not Beer-Lambert.
    // Keeps the loader's biome/water fog as anchor, gently reduces warm
    // transmission, and preserves readable caves under night vision.
    vec3 absorbed = fogColor * vec3(0.76, 0.96, 0.93);
#if ZEPH_EFFECTIVE_PROFILE_TIER == 1
    float absorption = 0.20;
#elif ZEPH_EFFECTIVE_PROFILE_TIER == 2
    float absorption = 0.30;
#elif ZEPH_EFFECTIVE_PROFILE_TIER == 3
    float absorption = 0.36;
#else
    float absorption = 0.42;
#endif
    return mix(absorbed, fogColor, zephSaturate(nightVision) * 0.45) * absorption + fogColor * (1.0 - absorption);
}
#endif

vec3 zephFogColour(vec3 viewDir) {
    // Iris/OptiFine define 2 as lava and 3 as powdered snow. These media own
    // their loader-provided fog colour; never recolour them as open air.
    if (isEyeInWater >= 2) return fogColor;
#if ZEPH_EFFECTIVE_PROFILE_TIER == 0
    // Potato deliberately retains the loader-provided water/biome fog exactly.
    if (isEyeInWater == 1) return fogColor;
#endif
#if defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END)
#if ZEPH_EFFECTIVE_PROFILE_TIER > 0
    if (isEyeInWater == 1) return zephUnderwaterFogColour();
#endif
    float elevation = 0.0;
#if (defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_PROFILE_TIER > 0) || (ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0)
    elevation = zephWorldElevation(viewDir);
#endif
#if defined(ZEPH_DIM_END) && defined(ZEPH_TERRAIN_PROGRAM)
    return zephEndFogColour(zephEndTerrainFog, elevation);
#elif defined(ZEPH_DIM_NETHER) && defined(ZEPH_HAS_NETHER_FOG_BASE) && ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    return zephNetherFogColour(fogColor, zephNetherFogFloor, zephNetherFogCeiling, elevation);
#else
    return zephDimensionFogColour(fogColor, elevation);
#endif
#elif ZEPH_EFFECTIVE_PROFILE_TIER == 0
    return fogColor;
#else
    if (isEyeInWater == 1) return zephUnderwaterFogColour();
    vec3 worldUp = zephWorldUpView();
    vec3 sunDir = zephSafeNormalize(sunPosition);
    float sunElevation = dot(sunDir, worldUp);
    float daylight = zephDaylightFromElevation(sunElevation);
    float storm = zephSaturate(rainStrength);
    float clearTwilight = zephClearTwilight(sunElevation, storm);
    float elevation = 0.0;
    float sunDot = 0.0;
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    if (clearTwilight > 0.0 || (daylight > 0.0 && storm < 1.0)) {
        vec3 direction = zephSafeNormalize(viewDir);
        elevation = dot(direction, worldUp);
        sunDot = dot(direction, sunDir);
    }
#endif
    return zephOpenAirHaze(fogColor, daylight, storm, clearTwilight, elevation, sunDot);
#endif
}

float zephFogFactor(float d, float viewDirectionY) {
    if (isEyeInWater >= 1) {
        float factor = zephFogProgress(d);
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 1
        if (isEyeInWater == 1) {
            // Keep underwater fog independent of open-air horizon and weather.
            // Reach the loader fog endpoint even in clear vertical views.
#if ZEPH_EFFECTIVE_PROFILE_TIER == 1
            factor *= 1.02;
#elif ZEPH_EFFECTIVE_PROFILE_TIER == 2
            factor *= 1.06;
#elif ZEPH_EFFECTIVE_PROFILE_TIER == 3
            factor *= 1.09;
#else
            factor *= 1.12;
#endif
        }
#endif
        return zephSaturate(factor);
    }
#if defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END)
    return zephDimensionFogFactor(zephFogProgress(d));
#else
    return zephAtmosphereFactor(d, viewDirectionY, rainStrength);
#endif
}
#endif
