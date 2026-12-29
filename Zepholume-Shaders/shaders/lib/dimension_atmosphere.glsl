#ifndef ZEPHO_DIMENSION_ATMOSPHERE_GLSL
#define ZEPHO_DIMENSION_ATMOSPHERE_GLSL

#ifdef ZEPH_DIM_END
vec4 zephEndFogBase(vec3 baseFog) {
    // A black loader fog color suppresses the atmosphere. Bound bright
    // loader tints so a bright fog input still gives a dark violet horizon.
    float fogPeak = max(baseFog.r, max(baseFog.g, baseFog.b));
    float visibility = smoothstep(0.0, 0.035, fogPeak);
    vec3 loaderTint = min(baseFog, vec3(0.16)) * vec3(0.20, 0.16, 0.22);
    return vec4(vec3(0.074, 0.066, 0.133) * visibility + loaderTint, visibility);
}

vec3 zephEndFogColour(vec4 base, float elevation) {
#if ZEPH_EFFECTIVE_PROFILE_TIER > 0
    float awayFromHorizon = smoothstep(0.0, 0.75, abs(elevation));
    return base.rgb - vec3(0.057, 0.046, 0.076) * (base.a * awayFromHorizon);
#else
    return base.rgb;
#endif
}
#endif

#ifdef ZEPH_DIM_NETHER
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
void zephNetherFogBase(vec3 baseFog, out vec4 floorAndActive, out vec3 ceilingTint) {
    float maxC = max(baseFog.r, max(baseFog.g, baseFog.b));
    float minC = min(baseFog.r, min(baseFog.g, baseFog.b));
    float fogActive = smoothstep(0.015, 0.06, maxC);
    float chroma = (maxC - minC) / max(maxC, 0.001);
    float wBasalt = smoothstep(0.16, 0.32, minC) * (1.0 - smoothstep(0.22, 0.45, chroma));
    float wSoul = smoothstep(0.04, 0.14, min(baseFog.g, baseFog.b) - baseFog.r) * (1.0 - wBasalt);
    float wWarped = smoothstep(0.03, 0.075, min(baseFog.r, baseFog.b) - baseFog.g)
                  * (1.0 - smoothstep(0.03, 0.10, abs(baseFog.r - baseFog.b)))
                  * (1.0 - wBasalt) * (1.0 - wSoul);
    float wRedGroup = max(1.0 - zephSaturate(wBasalt + wSoul + wWarped), 0.0);
    // GLSL requires ordered smoothstep edges; invert the ascending curve.
    float redPurity = (1.0 - smoothstep(0.07, 0.12, max(baseFog.g, baseFog.b) / max(baseFog.r, 0.001)));
    float wCrimson = wRedGroup * redPurity;
    float wWastes = wRedGroup * (1.0 - redPurity);

    vec3 nearFloor = wWastes * vec3(1.045, 0.99, 0.93)
                   + wCrimson * vec3(1.07, 0.96, 0.92)
                   + wWarped * vec3(0.90, 1.07, 1.06)
                   + wSoul * vec3(0.94, 1.05, 1.08)
                   + wBasalt * vec3(1.00, 0.99, 1.01);
    ceilingTint = wWastes * vec3(0.86, 0.79, 0.78)
                + wCrimson * vec3(0.84, 0.74, 0.76)
                + wWarped * vec3(0.76, 0.86, 0.96)
                + wSoul * vec3(0.78, 0.85, 0.92)
                + wBasalt * vec3(0.79, 0.78, 0.84);
    floorAndActive = vec4(nearFloor, fogActive);
}

vec3 zephNetherFogColour(vec3 baseFog, vec4 floorAndActive, vec3 ceilingTint, float elevation) {
    vec3 tint = vec3(1.025, 0.985, 0.965);
    float ceiling = smoothstep(-0.36, 0.64, elevation);
    tint = mix(tint, mix(floorAndActive.rgb, ceilingTint, ceiling), floorAndActive.a);
    return zephSaturate(baseFog * tint);
}
#endif
#endif

vec3 zephDimensionFogColour(vec3 baseFog, float elevation) {
#ifdef ZEPH_DIM_NETHER
    // Keep the biome palette authoritative via portable fogColor anchors.
    // Multiplication preserves black fog inputs (e.g. Blindness).
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    vec4 floorAndActive;
    vec3 ceilingTint;
    zephNetherFogBase(baseFog, floorAndActive, ceilingTint);
    return zephNetherFogColour(baseFog, floorAndActive, ceilingTint, elevation);
#else
    return zephSaturate(baseFog * vec3(1.025, 0.985, 0.965));
#endif
#else
    return zephEndFogColour(zephEndFogBase(baseFog), elevation);
#endif
}

float zephDimensionFogFactor(float progress) {
#if ZEPH_EFFECTIVE_FOG_QUALITY == 0
    return progress;
#elif defined(ZEPH_DIM_NETHER)
    // The range endpoints remain the loader's. Roll haze in earlier to
    // separate the Nether's mid-distance cliffs from the nearest terrain.
    return progress + 0.27 * progress * (1.0 - progress);
#else
    // Hold foreground island detail while converging on the void at fogEnd.
    return progress - 0.50 * progress * (1.0 - progress);
#endif
}

#endif
