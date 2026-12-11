#ifndef ZEPHO_DIMENSION_ATMOSPHERE_GLSL
#define ZEPHO_DIMENSION_ATMOSPHERE_GLSL

vec3 zephDimensionFogColour(vec3 baseFog, float elevation) {
#ifdef ZEPH_DIM_NETHER
    // Keep the biome palette authoritative via portable fogColor anchors.
    // Multiplication preserves black fog inputs (e.g. Blindness).
    vec3 tint = vec3(1.025, 0.985, 0.965);
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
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

    vec3 nearFloor = wWastes * vec3(1.10, 0.96, 0.89)
                   + wCrimson * vec3(1.14, 0.93, 0.88)
                   + wWarped * vec3(0.90, 1.07, 1.06)
                   + wSoul * vec3(0.94, 1.05, 1.08)
                   + wBasalt * vec3(1.00, 0.99, 1.01);
    vec3 nearCeiling = wWastes * vec3(0.86, 0.79, 0.78)
                     + wCrimson * vec3(0.84, 0.74, 0.76)
                     + wWarped * vec3(0.76, 0.86, 0.96)
                     + wSoul * vec3(0.78, 0.85, 0.92)
                     + wBasalt * vec3(0.82, 0.82, 0.85);
    float ceiling = smoothstep(-0.36, 0.64, elevation);
    tint = mix(tint, mix(nearFloor, nearCeiling, ceiling), fogActive);
#endif
    return zephSaturate(baseFog * tint);
#else
    // Restrained violet-slate at the island horizon transitions to a colder upper void.
    // Multiplication preserves a black fog input (e.g. blindness).
    vec3 tint = vec3(0.80, 0.81, 0.94);
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    float height = smoothstep(0.0, 0.72, abs(elevation));
    tint = mix(tint, vec3(0.56, 0.66, 0.84), height);
#endif
    return zephSaturate(baseFog * tint);
#endif
}

float zephDimensionFogFactor(float progress) {
#if ZEPH_EFFECTIVE_FOG_QUALITY == 0
    return progress;
#elif defined(ZEPH_DIM_NETHER)
    // The range endpoints remain the loader's. Roll haze in earlier to
    // separate the Nether's mid-distance cliffs from the nearest terrain.
    return progress + 0.40 * progress * (1.0 - progress);
#else
    // Hold foreground island detail while converging on the void at fogEnd.
    return progress - 0.50 * progress * (1.0 - progress);
#endif
}

#if defined(ZEPH_DIM_END) && defined(ZEPH_SKY_TEXTURED)
vec3 zephEndSkyColour(vec3 source, vec3 baseFog, float elevation, vec3 worldDir) {
    // A continuous view-space gradient across Minecraft's existing skybox
    // keeps the texture and alpha. No high-frequency procedural stars.
    vec3 sky = source * vec3(0.75, 0.79, 0.99);
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 1
    float horizon = 0.34;
    float sourceLuma = dot(source, vec3(0.2126, 0.7152, 0.0722));
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    float height = abs(elevation);
    horizon *= 1.0 - smoothstep(0.0, 0.36, height);
    sky *= mix(vec3(1.04, 0.99, 1.03), vec3(0.74, 0.80, 0.96), smoothstep(0.08, 0.86, height));
    // Broad, direction-stable void glow retains the existing sky texture.
    float voidCrown = smoothstep(0.05, 0.78, height);
    sky += vec3(0.025, 0.012, 0.045) * voidCrown;
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 3
    float band = smoothstep(0.02, 0.27, elevation) * (1.0 - smoothstep(0.31, 0.70, elevation));
    sky *= 1.0 + vec3(0.05, 0.04, 0.09) * band;
    float upperDome = smoothstep(0.15, 0.85, elevation);
    float cosmicA = 1.0 - smoothstep(0.0, 0.55, abs(dot(worldDir, vec3(0.577, 0.650, 0.494))));
    float cosmicWave = 0.5 + 0.5 * cos(worldDir.x * 3.1 + worldDir.z * 2.3);
    float cosmic = cosmicA * (0.65 + 0.35 * cosmicWave) * upperDome * zephSaturate(sourceLuma * 2.0 + 0.25);
    sky += vec3(0.048, 0.025, 0.080) * cosmic;
#endif
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 4
    float lowerVoid = smoothstep(0.18, 0.83, -elevation);
    sky *= 1.0 - lowerVoid * vec3(0.28, 0.24, 0.16);
    float cosmicB = 1.0 - smoothstep(0.0, 0.48, abs(dot(worldDir, vec3(-0.490, 0.620, 0.613))));
    sky += vec3(0.012, 0.026, 0.046) * (cosmicB * upperDome * zephSaturate(sourceLuma * 2.0 + 0.25));
    // Subtle 8-bit-dither breaks up dark upper-dome banding without flicker.
    float dither = fract(sin(dot(gl_FragCoord.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
    sky += dither * (0.5 / 255.0);
#endif
#endif
    vec3 haze = zephDimensionFogColour(baseFog, 0.0);
    // Bound the horizon tint against the source luminance so bright vanilla
    // fog cannot wash out the dark End skybox or erase its texture.
    sky = mix(sky, min(haze, vec3(sourceLuma * 1.28)), horizon);
#endif
    return sky;
}
#endif
#endif
