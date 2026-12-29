#ifndef ZEPHO_LIGHTING_GLSL
#define ZEPHO_LIGHTING_GLSL

#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
#ifndef ZEPH_HAS_SUN_POSITION
uniform vec3 sunPosition;
#endif
#ifndef ZEPH_HAS_MOON_POSITION
uniform vec3 moonPosition;
#endif

float zephDaylightFromSun() {
    return zephDaylightFromDirection(sunPosition);
}
#endif

// Lightmap UVs address the centers of sixteen texels. Use the full [0,1]
// light-level range for artistic controls while leaving texture sampling alone.
vec2 zephLightingLevels(vec2 lightCoord) {
    return clamp((lightCoord - vec2(1.0 / 32.0)) * (16.0 / 15.0), 0.0, 1.0);
}

// Bounded proxy for how strongly outdoor colour should affect a surface.
// The lightmap remains authoritative; this cannot resolve occlusion. Reducing
// the weight for block-lit surfaces avoids tinting local light as if it were
// entirely sky illumination. No additive light is introduced.
float zephSceneSkyWeightFromLevels(vec2 levels) {
    float sky = zephSkyExposure(levels.y);
    float blockProtection = 1.0 - 0.55 * levels.x * (1.0 - 0.5 * levels.y);
    return sky * blockProtection;
}

vec3 zephBlockLightWarmthFromLevels(vec3 linearColour, vec2 levels, float daylight, float storm) {
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY == 0 || (defined(ZEPH_BLOCK_LIGHT_WARMTH) && ZEPH_BLOCK_LIGHT_WARMTH == 0)
    return linearColour;
#else
    float blockLight = levels.x;
#ifndef ZEPH_TERRAIN_PROGRAM
    // The warmth ramp is exactly zero at and below the lower endpoint.
    if (blockLight <= 0.10) return linearColour;
#endif
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
    // Allow an outdoor torch more influence after sunset or under cloud.
    float skyLight = levels.y;
    float effectiveSky = skyLight * mix(0.25, 1.0, daylight) * (1.0 - zephSaturate(storm) * 0.25);
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY == 1
    // Low uses a bounded linear attenuation in place of a ratio.
    float dominance = 1.0 - 0.55 * effectiveSky;
#else
    float dominance = blockLight / (blockLight + effectiveSky * 0.75 + 0.001);
#endif
#else
    // Non-Overworld lightmap sky coordinates do not represent an outdoor
    // solar source. Keep the block-light palette independent of that axis.
    float dominance = 1.0;
#endif
    const float ZEPH_BLOCK_LIGHT_INV_RANGE = 1.25;
    float tWarmth = clamp((blockLight - 0.10) * ZEPH_BLOCK_LIGHT_INV_RANGE, 0.0, 1.0);
    float warmthFactor = (tWarmth * tWarmth * (3.0 - 2.0 * tWarmth)) * dominance;

#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY == 1
    float strength = 0.28;
#elif ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY == 2
    float strength = 0.42;
#else
    float strength = 0.55;
#endif

#if defined(ZEPH_BLOCK_LIGHT_WARMTH) && ZEPH_BLOCK_LIGHT_WARMTH == 2
    const vec3 warmTint = vec3(1.16, 0.978, 0.78);
#else
    const vec3 warmTint = vec3(1.09, 0.985, 0.87);
#endif
    return linearColour * mix(vec3(1.0), warmTint, warmthFactor * strength);
#endif
}

vec3 zephBlockLightWarmth(vec3 linearColour, vec2 lightCoord, float daylight, float storm) {
    return zephBlockLightWarmthFromLevels(linearColour, zephLightingLevels(lightCoord), daylight, storm);
}

#if ZEPH_CAVE_DARKNESS > 0 && !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && (defined(ZEPH_TERRAIN_PROGRAM) || defined(ZEPH_HAND_PROGRAM))
float zephCaveLightMultiplier(vec2 lightCoord) {
    vec2 levels = zephLightingLevels(lightCoord);
    float sheltered = 1.0 - smoothstep(1.0 / 15.0, 5.0 / 15.0, levels.y);
    float unlit = 1.0 - smoothstep(2.0 / 15.0, 9.0 / 15.0, levels.x);
#if ZEPH_CAVE_DARKNESS == 2
    const float reduction = 0.58;
#else
    const float reduction = 0.32;
#endif
    return 1.0 - reduction * sheltered * unlit * (1.0 - zephSaturate(nightVision));
}
#endif

#if defined(ZEPH_TERRAIN_PROGRAM) && !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && (ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY > 0 || ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0)
#define ZEPH_TERRAIN_SOLAR_LIGHTING

vec3 zephTerrainSolarLighting(vec3 linearColour, vec3 normal, vec2 lightCoord, float storm, float material, vec3 viewRay) {
#if ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
    // Known light-emitting blocks retain their base lightmapped appearance
    // even in enclosed rooms. The loader still determines their light level.
    if (material >= 10110.0) {
        if (material == 10110.0) {
            float luma = dot(max(linearColour, vec3(0.0)), vec3(0.2126, 0.7152, 0.0722));
            return linearColour * (1.0 + 0.10 * zephSaturate(luma));
        }
        if (material == 10112.0) {
            float heat = smoothstep(0.07, 0.66, linearColour.r);
            return linearColour * mix(vec3(0.97, 0.89, 0.94), vec3(1.0, 1.19, 1.08), heat);
        }
    }
#endif
    vec2 levels = zephLightingLevels(lightCoord);
    float skyWeight = zephSceneSkyWeightFromLevels(levels);
    vec3 worldUp = zephWorldUp;
    vec3 sunDir = zephSunDir;
    float sunElevation = zephCelestialState.x;
    float daylight = zephCelestialState.y;
    float weather = zephCelestialState.z;
    vec3 lit = zephBlockLightWarmthFromLevels(linearColour, levels, daylight, weather);
    if (skyWeight <= 0.0) return lit;

    float normalUp = clamp(dot(normal, worldUp), -1.0, 1.0);
    float facingSun = clamp(dot(normal, sunDir), -1.0, 1.0);
    // Diffuse sky reaches farther under eaves than direct sun or moon. Use
    // the upper skylight levels for the key and retain ambient below them.
    float keyExposure = smoothstep(10.0 / 15.0, 14.0 / 15.0, levels.y);
    float solarWeight = daylight * zephSaturate(sunElevation * 6.0 + 0.1) *
                        (1.0 - 0.90 * weather) * keyExposure;
    float directFace = max(facingSun, 0.0);
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY == 1
    lit *= mix(1.0, 0.96 + 0.05 * normalUp + solarWeight * (0.25 * directFace - 0.08), skyWeight);
#elif ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY >= 2
    float night = 1.0 - daylight;
    float upper = max(normalUp, 0.0);
    float lower = max(-normalUp, 0.0);
    float twilight = zephCelestialState.w;
    vec3 ambient = mix(vec3(0.84, 0.94, 1.12), vec3(0.82, 0.93, 1.06), daylight);
#if ZEPH_NIGHT_BRIGHTNESS == 0
    ambient *= 1.0 - 0.22 * night;
#elif ZEPH_NIGHT_BRIGHTNESS == 2
    ambient *= 1.0 + 0.30 * night;
#endif
    ambient *= 0.94 + 0.17 * upper - 0.15 * lower;
    vec3 sunshine = mix(vec3(0.55, 0.45, 0.33), vec3(0.91, 0.38, 0.15), twilight);
    // Subtle ground bounce and lunar key on Balanced (>=2), stronger on High/Ultra (>=3).
    float bounceScale = ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY >= 3 ? 1.0 : 0.65;
    ambient += mix(vec3(0.008, 0.011, 0.018), vec3(0.014, 0.010, 0.004), daylight) * (lower * bounceScale * (1.0 - weather * 0.55));
    if (night > 0.0 && keyExposure > 0.0) {
        vec3 moonDir = zephSafeNormalize(moonPosition);
        float moonVisibility = zephSaturate(dot(moonDir, worldUp) * 6.0 + 0.1) *
                               night * (1.0 - 0.85 * weather);
        float moonKey = max(dot(normal, moonDir), 0.0) * moonVisibility * keyExposure;
        ambient += vec3(0.06, 0.12, 0.22) * (moonKey * bounceScale);
    }
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY >= 3
    sunshine *= 1.15;
#endif
    vec3 outdoor = ambient + sunshine * (solarWeight * directFace);
    outdoor = mix(outdoor, vec3(0.84, 0.89, 0.96) * (0.90 + 0.07 * normalUp), 0.55 * weather);
    lit *= mix(vec3(1.0), outdoor, skyWeight);
#endif

#if ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0
    if (material >= 10100.0 && material <= 10111.0) {
        lit = zephTerrainMaterialResponse(lit, linearColour, normal, viewRay, sunDir, facingSun, normalUp, skyWeight, solarWeight, material);
    }
#endif
    return lit;
}
#endif

vec3 zephApplySceneLighting(vec3 linearColour, vec3 normal, vec2 lightCoord, float storm) {
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY == 0
    return linearColour;
#elif defined(ZEPH_DIM_NETHER)
    float upward = zephSaturate(dot(normal, zephWorldUp) * 0.5 + 0.5);
    vec3 lit = linearColour * mix(0.95, 1.065, upward);
    vec2 levels = zephLightingLevels(lightCoord);
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY >= 2
    // Downward faces can catch warm reflected block light in lava caverns.
    // Leave dim terrain and cool biome colours controlled by their lightmap.
    float bounce = (1.0 - upward) * levels.x;
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY >= 3
    bounce *= smoothstep(0.16, 0.92, levels.x);
#endif
    lit *= 1.0 + bounce * vec3(0.095, 0.050, 0.012);
#endif
    return zephBlockLightWarmthFromLevels(lit, levels, 0.0, 0.0);
#elif defined(ZEPH_DIM_END)
    float upward = clamp(dot(normal, zephWorldUp), -1.0, 1.0);
    float top = max(upward, 0.0);
    vec3 lit = linearColour * (0.96 + 0.10 * top);
    vec2 levels = zephLightingLevels(lightCoord);
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY >= 2
    // A dim cool ambient response recedes near a real emissive source.
    float coolAmbient = (1.0 - levels.x) * (1.0 - 0.62 * top);
    lit *= 1.0 + coolAmbient * vec3(-0.024, -0.010, 0.053);
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY >= 3
    float overhang = max(-upward, 0.0);
    lit *= 1.0 - 0.07 * overhang * overhang;
#endif
#endif
    return zephBlockLightWarmthFromLevels(lit, levels, 0.0, 0.0);
#else
    vec3 worldUp = zephWorldUp;
    vec3 sunDir = zephSunDir;
    float sunElevation = zephCelestialState.x;
    float daylight = zephCelestialState.y;
    vec2 levels = zephLightingLevels(lightCoord);
    float skyWeight = zephSceneSkyWeightFromLevels(levels);
    float weather = zephCelestialState.z;
    // All celestial modulation is identity when skylight exposure is zero.
    if (skyWeight == 0.0) return zephBlockLightWarmthFromLevels(linearColour, levels, daylight, weather);
    float facing = zephSaturate(dot(normal, sunDir) * 0.5 + 0.5);

    // Only the upper tiers shape moonlight. Low keeps the midpoint response
    // at night, with no moon-direction normalization or normal dot product.
    float dayFace = mix(0.84, 1.06, facing);
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY == 1
    float nightFace = 0.955;
#else
    float nightFace = 0.955;
    // The lunar directional term contributes nothing at full daylight.
    if (daylight < 1.0) {
        vec3 moonDir = zephSafeNormalize(moonPosition);
        float moonFacing = clamp(dot(normal, moonDir), -1.0, 1.0);
        float moonAboveHorizon = zephSaturate(dot(moonDir, worldUp) * 6.0 + 0.1);
        nightFace += 0.045 * moonFacing * moonAboveHorizon;
    }
#endif
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY >= 3
    float smoothSun = facing * facing * (3.0 - 2.0 * facing);
    dayFace = mix(dayFace, mix(0.84, 1.06, smoothSun), 0.35);
#endif
    dayFace = mix(dayFace, 0.97, weather * 0.65);
    nightFace = mix(nightFace, 0.96, weather * 0.55);
    float rawCelestial = mix(nightFace, dayFace, daylight);
    vec3 lit = linearColour * mix(1.0, rawCelestial, skyWeight);

#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY >= 2
    float normalUp = clamp(dot(normal, worldUp), -1.0, 1.0);
    // Reduce the exposed-sky contribution to overhanging faces. Block-lit
    // interiors retain their lightmap colour and receive no celestial tint.
    float overhang = max(-normalUp, 0.0);
    lit *= 1.0 - 0.065 * skyWeight * overhang * overhang;
#if ZEPH_EFFECTIVE_FACE_LIGHTING_QUALITY >= 3
    vec3 skyHemisphere = vec3(0.96, 0.98, 1.04);
    vec3 groundBounce = vec3(1.02, 0.99, 0.96);
    vec3 domeFill = mix(groundBounce, skyHemisphere, normalUp * 0.5 + 0.5);
    lit *= mix(vec3(1.0), domeFill, skyWeight * 0.12);
#endif
    float duskTint = zephCelestialState.w;
    vec3 ambientTint = mix(vec3(0.94, 0.97, 1.06), vec3(1.015, 1.005, 0.985), daylight);
    vec3 duskColour = zephTwilightSurfaceTint(facing);
    ambientTint = mix(ambientTint, duskColour, duskTint * 0.65);
    lit *= mix(vec3(1.0), ambientTint, skyWeight * 0.55);
#endif
    return zephBlockLightWarmthFromLevels(lit, levels, daylight, weather);
#endif
}

#if defined(ZEPH_TERRAIN_PROGRAM) && ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0 && (defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END))
vec3 zephDimensionTerrainLighting(vec3 lightmapped, vec3 normal, vec2 lightCoord, float material) {
    // Known emissives keep their lightmap and self colour instead of being
    // dimmed as ceiling faces or recoloured by the ambient response.
    if (material == 10110.0) return lightmapped;
#ifdef ZEPH_DIM_NETHER
    if (material == 10112.0) {
        // Preserve the source texture. Warmer core values gain gold relief
        // while the darker crust retains variation and red stays bounded.
        float heat = smoothstep(0.07, 0.66, lightmapped.r);
        vec3 tint = mix(vec3(0.97, 0.89, 0.94), vec3(1.0, 1.19, 1.08), heat);
#if ZEPH_EFFECTIVE_MATERIAL_QUALITY >= 2
        tint.g *= 1.0 + 0.10 * heat * heat;
#endif
        return lightmapped * tint;
    }
#endif
    vec3 lit = zephApplySceneLighting(lightmapped, normal, lightCoord, 0.0);
#ifdef ZEPH_DIM_NETHER
    if (material == 10114.0) {
        float top = max(dot(normal, zephWorldUp), 0.0);
        lit *= mix(vec3(0.96, 0.96, 0.99), vec3(1.05, 1.04, 1.08), top);
    }
#endif
#ifdef ZEPH_DIM_END
    if (material == 10113.0) {
        // Warm porous End stone stays distinct from the cool void even when
        // softly lit. The lighting remains multiplicative at black.
        lit *= vec3(1.035, 1.042, 1.005);
#if ZEPH_EFFECTIVE_MATERIAL_QUALITY >= 2
        float stoneTone = zephSaturate(dot(lightmapped, vec3(0.2126, 0.7152, 0.0722)) * 2.0);
        lit *= 1.0 + stoneTone * vec3(0.018, 0.022, -0.010);
#endif
    } else if (material == 10115.0) {
        float upward = clamp(dot(normal, zephWorldUp), -1.0, 1.0);
        lit *= 1.0 + 0.04 * max(upward, 0.0) - 0.04 * max(-upward, 0.0);
    }
#endif
    return lit;
}
#endif

#endif
