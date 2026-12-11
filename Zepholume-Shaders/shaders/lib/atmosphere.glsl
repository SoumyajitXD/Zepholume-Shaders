#ifndef ZEPHO_ATMOSPHERE_GLSL
#define ZEPHO_ATMOSPHERE_GLSL

// Chroma changes preserve the loader fog's approximate luminance. In
// particular black remains black instead of becoming an artificial light.
vec3 zephHazeTint(vec3 colour, vec3 tint, float weight) {
    vec3 matchedTint = tint * (dot(colour, zephLumaWeights) / max(dot(tint, zephLumaWeights), 0.001));
    return mix(colour, matchedTint, zephSaturate(weight));
}

#if ZEPH_EFFECTIVE_PROFILE_TIER > 0 && !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
// Shared display-space endpoint for clouds, terrain, and the Overworld sky.
// Palette vectors have unit Rec. 709 luma, so one input dot serves every tint.
vec3 zephOpenAirHaze(vec3 baseFog, float daylight, float storm,
                    float clearTwilight, float elevation, float sunDot) {
    const vec3 dayTint = vec3(0.72, 0.84, 0.99) / dot(zephLumaWeights, vec3(0.72, 0.84, 0.99));
    const vec3 nightTint = vec3(0.47, 0.60, 0.88) / dot(zephLumaWeights, vec3(0.47, 0.60, 0.88));
    const vec3 warmTint = vec3(1.0, 0.63, 0.41) / dot(zephLumaWeights, vec3(1.0, 0.63, 0.41));
    const vec3 duskTint = vec3(0.73, 0.63, 0.93) / dot(zephLumaWeights, vec3(0.73, 0.63, 0.93));
    float luminance = dot(baseFog, zephLumaWeights);
    vec3 tint = mix(nightTint, dayTint, daylight);
    float tintWeight = mix(0.34, 0.20, daylight);
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    float sunward = zephSaturate(0.5 + 0.5 * sunDot);
    if (clearTwilight > 0.0) {
        float horizon = 1.0 - smoothstep(0.0, 0.43, abs(elevation));
        float warmth = sunward * sunward;
        tint = mix(tint, mix(duskTint, warmTint, warmth), clearTwilight * (0.24 + 0.76 * horizon));
        tintWeight = mix(tintWeight, 0.52, clearTwilight * horizon);
    }
    if (daylight > 0.0 && storm < 1.0) {
        // Subtle sunward aerial perspective warmth in clear daylight,
        // blending smoothly out of twilight without an else-if seam.
        float forwardScatter = sunward * sunward * daylight * (1.0 - storm) * (1.0 - clearTwilight);
        tint = mix(tint, vec3(0.92, 0.94, 0.98) / dot(zephLumaWeights, vec3(0.92, 0.94, 0.98)), forwardScatter * 0.22);
    }
#else
    tint = mix(tint, warmTint, clearTwilight * 0.30);
#endif
    vec3 haze = mix(baseFog, tint * luminance, tintWeight);
    // Anchor distant storm haze to loader luma so it never creates a bright
    // fog bank in dark conditions. Use the same endpoint in sky and geometry.
    vec3 overcast = zephOvercastColour(luminance);
    return zephSaturate(mix(haze, overcast, storm * (0.82 - 0.20 * storm)));
}
#endif

float zephFogProgress(float distance) {
    float range = fogEnd - fogStart;
    if (range <= 0.0) return distance >= fogStart ? 1.0 : 0.0;
    return zephSaturate((distance - fogStart) / range);
}

float zephAirExtinction(float progress, float elevation, float rain) {
#if ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY == 0 || defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END)
    return progress;
#else
    float horizontalPath = 1.0 - zephSaturate(abs(elevation));
    float clearDensity = 0.18 + 0.50 * horizontalPath * horizontalPath;
    float weather = zephSaturate(rain);
    float density = mix(clearDensity, 1.72, weather * (2.0 - weather));
    return progress * (progress + density * (1.0 - progress));
#endif
}

float zephAtmosphereFactor(float distance, float viewDirectionY, float rain) {
    return zephAirExtinction(zephFogProgress(distance), viewDirectionY, rain);
}

#endif
