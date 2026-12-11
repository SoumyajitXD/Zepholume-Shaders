#ifndef ZEPHO_WATER_GLSL
#define ZEPHO_WATER_GLSL

uniform vec3 skyColor;
uniform float frameTimeCounter;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
#ifndef ZEPH_HAS_SUN_POSITION
uniform vec3 sunPosition;
#endif
#ifndef ZEPH_HAS_MOON_POSITION
uniform vec3 moonPosition;
#endif
#ifndef ZEPH_HAS_RAIN_STRENGTH
uniform float rainStrength;
#endif
#endif
#if (defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_WATER_TIER >= 2 && ZEPH_EFFECTIVE_WATER_WAVES == 1)
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
#endif

// A 240-block domain divides the legacy cameraPosition 30,000-block
// rebase. Integer harmonics meet across both modulo and loader seams.
const float zephWaterPhaseScale = 0.02617993878; // 2 pi / 240
// Integer cycles over 3600 seconds keep the loader's time-counter wrap smooth.
#if defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_WATER_TIER >= 2 && ZEPH_EFFECTIVE_WATER_WAVES == 1
vec2 zephWaterPhasePosition(vec3 viewPosition) {
    return gbufferModelViewInverse[0].xz * viewPosition.x
         + gbufferModelViewInverse[1].xz * viewPosition.y
         + gbufferModelViewInverse[2].xz * viewPosition.z
         + gbufferModelViewInverse[3].xz
         + mod(cameraPosition.xz, 240.0);
}
#endif

vec4 zephMoveWater(vec4 p, vec2 world) {
#if ZEPH_EFFECTIVE_WATER_TIER >= 2 && ZEPH_EFFECTIVE_WATER_WAVES == 1
    // A broad swell moves every vertex, including sides, by the same field so
    // shared waterfall edges stay joined. Fine detail is shading-only.
    float phase = dot(world, vec2(3.0, 2.0)) * zephWaterPhaseScale + frameTimeCounter * 0.5235987756;
    p.y += sin(phase) * 0.025;
#endif
    return p;
}

#ifndef ZEPHO_VERTEX_GLSL
#if !defined(ZEPH_DIM_NETHER) && defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_WATER_TIER >= 2 && ZEPH_EFFECTIVE_WATER_WAVES == 1
// Fragment-space analytic ripples break up the reflection independently of
// the coarse block mesh. Facet normals gate the field off vertical waterfalls;
// distance and grazing angle fade fine scales before they alias into the horizon.
vec3 zephWaterRippleNormal(vec3 normal, vec3 worldUp, float facetNdotV, vec3 viewDirection, float distance, float exposure) {
    float top = smoothstep(0.82, 0.96, dot(normal, worldUp));
    float grazing = smoothstep(0.0, 0.14, max(facetNdotV, 0.0));
    float rippleMask = top * grazing;
    if (rippleMask <= 0.0) return normal;
    vec2 scaledWorld = zephWaterPhasePosition(-viewDirection) * zephWaterPhaseScale;
    float t = frameTimeCounter * 0.001745329252;
    const vec2 swellAxis = vec2(3.0, 2.0);
    float broad = dot(scaledWorld, swellAxis) + t * 300.0;
    float swellSlope = cos(broad);
    vec2 slope = swellAxis * (swellSlope * 0.018);
    if (distance < 110.0) {
        float swellBend = sin(broad);
        const vec2 rippleAxis = vec2(-19.0, 25.0);
        float ripple = dot(scaledWorld, rippleAxis) - t * 490.0 + 1.20 * swellBend;
        float rippleSlope = cos(ripple);
        float crestSlope = rippleSlope + 0.36 * (2.0 * rippleSlope * rippleSlope - 1.0);
        vec2 rippleGradient = rippleAxis + swellAxis * (1.20 * swellSlope);
        slope += rippleGradient * (crestSlope * 0.0031 * (1.0 - smoothstep(35.0, 110.0, distance)));
#if ZEPH_EFFECTIVE_WATER_TIER >= 3
        if (distance < 75.0) {
            const vec2 crossAxis = vec2(43.0, 17.0);
            float crossRipple = dot(scaledWorld, crossAxis) + t * 790.0 - 0.85 * swellBend;
            vec2 crossGradient = crossAxis - swellAxis * (0.85 * swellSlope);
            slope += crossGradient * (cos(crossRipple) * 0.0015 * (1.0 - smoothstep(22.0, 75.0, distance)));
        }
#endif
#if ZEPH_EFFECTIVE_WATER_TIER >= 4
        if (distance < 38.0) {
            const vec2 capillaryAxis = vec2(67.0, 71.0);
            float capillary = dot(scaledWorld, capillaryAxis) - t * 1370.0;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
            float capillaryStrength = mix(0.0006, 0.00082, zephSaturate(rainStrength));
#else
            const float capillaryStrength = 0.0006;
#endif
            slope += capillaryAxis * (cos(capillary) * capillaryStrength * (1.0 - smoothstep(10.0, 38.0, distance)));
        }
#endif
    }
    vec3 perturb = gbufferModelView[0].xyz * (-slope.x) + gbufferModelView[2].xyz * (-slope.y);
    return zephSafeNormalize(normal + perturb * (rippleMask * exposure
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
                        * (1.0 + 0.30 * zephSaturate(rainStrength))
#endif
                        ));
}
#endif

vec3 zephWaterDecode(vec3 colour) {
    return max(colour, vec3(0.0)) * max(colour, vec3(0.0));
}

// Bounded Blinn-Phong power 64 specular with dual-lobe intermediate
float zephWaterSpecularLobe(float nDotH, float shoulder) {
    // A normalized dot can round slightly above one; bound the power chain.
    nDotH = clamp(nDotH, 0.0, 1.0);
    float n2 = nDotH * nDotH;
    float n4 = n2 * n2;
    float n8 = n4 * n4;
    float n16 = n8 * n8;
    float n32 = n16 * n16;
    float n64 = n32 * n32;
#if ZEPH_EFFECTIVE_WATER_TIER >= 2
    return mix(n64, n16, shoulder);
#else
    return n64;
#endif
}

float zephSpecularLobe(float nDotH) {
    return zephWaterSpecularLobe(nDotH, 0.12);
}

// Returns working-space colour.  The ordinary scene route already grades in
// that space, so encoding here only for fragment.glsl to decode immediately
// afterward was redundant per-fragment work.
vec3 zephWaterSurfaceLinear(vec3 displayColour, vec3 normal, vec3 viewDirection, float distance, float skyExposure) {
#if ZEPH_EFFECTIVE_WATER_TIER == 0 || ZEPH_EFFECTIVE_WATER_QUALITY == 0
    return displayColour;
#else
    // Preserve biome/texture colour and the sampled lightmap. This path also
    // handles fully enclosed water, where no sky term can contribute.
    vec3 transmission = zephWaterDecode(displayColour) * vec3(0.90, 0.99, 0.94);
#if defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END) || (defined(ZEPH_WATER_REFLECTION) && ZEPH_WATER_REFLECTION == 0)
    // Non-Overworld dimensions and transmission-only mode have no sky/reflection work.
    return transmission;
#else
    if (skyExposure <= 0.0) return transmission;

    vec3 viewDir = zephDirectionFromLength(viewDirection, distance);
    vec3 worldUp = zephWorldUpView();
    float facetNdotV = dot(normal, viewDir);
#if defined(ZEPH_WATER_PROGRAM) && ZEPH_EFFECTIVE_WATER_TIER >= 2 && ZEPH_EFFECTIVE_WATER_WAVES == 1
    // Fade the shading-only ripple with exposure so the cutoff has no seam.
    normal = zephWaterRippleNormal(normal, worldUp, facetNdotV, viewDirection, distance, skyExposure);
    float signedNdotV = dot(normal, viewDir);
    float rippleShade = zephSaturate((facetNdotV - signedNdotV) * 4.0) * skyExposure;
    transmission *= mix(vec3(1.0), vec3(0.78, 0.92, 0.98), rippleShade);
#else
    float signedNdotV = facetNdotV;
#endif

    // Bounded fourth-power Fresnel-inspired approximation. Conventional
    // Fresnel-Schlick uses a fifth power; the 0.025 face-on response and
    // capped grazing strength are artistic, not physically accurate.
    float NdotV = clamp(signedNdotV, 0.0, 1.0);
    // Reflection is two-sided: a viewer below a surface sees the same
    // angular response. Keep signed NdotV for the front-face light lobes.
    float fBase = 1.0 - clamp(abs(signedNdotV), 0.0, 1.0);
    float f2 = fBase * fBase;
#if ZEPH_EFFECTIVE_WATER_TIER >= 3
    // High and Ultra use fifth-power Fresnel-Schlick for refined grazing reflectance
    float fresnel = f2 * f2 * fBase;
#else
    float fresnel = f2 * f2;
#endif

#if ZEPH_EFFECTIVE_WATER_TIER >= 2
    // Let the reflected sky drive the angular colour cue. Keep the change
    // continuous at zero exposure and preserve the transmitted light there.
    transmission *= mix(vec3(1.0), vec3(0.91, 0.98, 1.02), fresnel * skyExposure * 0.35);
#endif

    // The loader sky is the common colour anchor; avoid a strong fixed blue
    // cast that contradicts sunset, weather, or biome colours.
    vec3 reflectedSky = zephWaterDecode(skyColor) * vec3(0.94, 0.97, 1.0);
    float storm = zephSaturate(rainStrength);

    // A modest face-on response and stronger grazing response make the
    // transition legible while preserving transparency through the surface.
    // Skylight is a local exposure proxy, not a visibility test. Gate the
    // dimension sky before replacing transmitted colour.
    float reflectance = mix(0.024, 0.55, fresnel) * (1.0 - storm * 0.28);
    reflectance *= skyExposure;
#if defined(ZEPH_WATER_REFLECTION) && ZEPH_WATER_REFLECTION == 2
    reflectance *= 1.25;
#endif

    // Analytical celestial specular highlight. Day/night and world-horizon
    // weights depend only on per-draw uniforms. At their exact zero states,
    // skip the lobe-only half-vector, dot and power chain; its prior result
    // was multiplied by exactly zero.  Keep twilight continuous by testing
    // only the already-clamped, exact-zero uniform weights.
    // Interpolated lightmap skylight is a local proxy, not a visibility test.
    // Gate only sky-derived terms; transmitted block-lit water stays intact.
    vec3 sunDir = zephSafeNormalize(sunPosition);
    float sunElevation = dot(sunDir, worldUp);
    float daylight = zephDaylightFromElevation(sunElevation);
    float sunWeight = zephSolarIllumination(sunElevation, storm);
#if defined(ZEPH_WATER_REFLECTION) && ZEPH_WATER_REFLECTION == 2
    const float glintStrength = 1.15;
#else
    const float glintStrength = 1.0;
#endif
    // skyColor describes the upper sky. Attenuate the indirect reflection
    // across twilight, independently of direct moon light and block light.
    reflectedSky *= mix(0.48, 1.0, daylight);
    if (storm > 0.0) {
        float luminance = dot(reflectedSky, zephLumaWeights);
        reflectedSky = mix(reflectedSky, luminance * vec3(0.81, 0.89, 0.97), storm * 0.68);
    }
#if ZEPH_EFFECTIVE_WATER_TIER >= 2
    // Open water otherwise keeps a strong biome-blue wash after dark. Tame
    // that channel on visible upper faces while retaining the lightmap and
    // original alpha. Keep the adjustment out of enclosed water and undersides.
    float frontVisibility = zephSaturate(signedNdotV * 12.5);
    float openNight = (1.0 - daylight) * skyExposure * frontVisibility;
    transmission *= vec3(1.0, 1.0 - 0.10 * openNight, 1.0 - 0.35 * openNight);
    float sunset = zephClearTwilight(sunElevation, storm);
    float upperSkyWeight = daylight * (1.0 - storm);
    if (sunset > 0.0 || upperSkyWeight > 0.0) {
        vec3 reflectedDirection = 2.0 * signedNdotV * normal - viewDir;
        float reflectedElevation = dot(reflectedDirection, worldUp);
        if (sunset > 0.0) {
            float reflectedHorizon = 1.0 - smoothstep(0.0, 0.55, abs(reflectedElevation));
            float reflectedSunward = zephSaturate(dot(reflectedDirection, sunDir) * 0.5 + 0.5);
            reflectedSky *= mix(vec3(1.0), zephTwilightSurfaceTint(reflectedSunward), sunset * reflectedHorizon * 0.42);
        }
        float upperSky = smoothstep(0.02, 0.72, reflectedElevation);
        reflectedSky *= mix(vec3(1.0), vec3(0.64, 0.82, 1.00), upperSky * upperSkyWeight);
    }
#endif
#if ZEPH_EFFECTIVE_WATER_TIER == 1
    // Low keeps a broad, bounded daylight sheen without per-fragment
    // half-vector normalization or a second celestial direction. This is an
    // intentionally cheaper response, not the higher-tier specular lobe.
    float facing = max(dot(normal, sunDir), 0.0) * NdotV;
    float sheen = facing * facing * sunWeight * skyExposure;
    vec3 surface = mix(transmission, reflectedSky, reflectance * 0.55);
    return max(surface + vec3(0.10, 0.094, 0.080) * (sheen * glintStrength), vec3(0.0));
#else
    vec3 sunSpecular = vec3(0.0);
    if (sunWeight > 0.0) {
        // A light above the world horizon can still lie behind this facet.
        // Local incident cosine makes its contribution vanish continuously
        // at the facet horizon. The half-vector alone cannot enforce this.
        float sunIncidence = max(dot(normal, sunDir), 0.0);
        if (sunIncidence > 0.0 && NdotV > 0.0) {
            vec3 sunHalf = zephSafeNormalize(viewDir + sunDir);
            float sunNdotH = max(dot(normal, sunHalf), 0.0);
            float sunSpecFactor = zephWaterSpecularLobe(sunNdotH, mix(0.07, 0.36, storm)) * sunWeight;
            sunSpecular = vec3(1.15, 1.08, 0.92) * (sunSpecFactor * 0.60);
            // Use the same weather-suppressed twilight palette as the sky
            // reflection, rather than retaining a white noon-coloured glint.
            sunSpecular *= mix(vec3(1.0), zephTwilightSurfaceTint(1.0), sunset * 0.65);
            sunSpecular *= sunIncidence;
        }
    }

    vec3 moonSpecular = vec3(0.0);
    if (daylight < 1.0) {
        vec3 moonDir = zephSafeNormalize(moonPosition);
        float moonWeight = zephLunarIllumination(sunElevation, dot(moonDir, worldUp), storm);
        if (moonWeight > 0.0) {
            float moonIncidence = max(dot(normal, moonDir), 0.0);
            if (moonIncidence > 0.0 && NdotV > 0.0) {
                vec3 moonHalf = zephSafeNormalize(viewDir + moonDir);
                float moonNdotH = max(dot(normal, moonHalf), 0.0);
                float moonSpecFactor = zephSpecularLobe(moonNdotH) * moonWeight;
                moonSpecular = vec3(0.55, 0.68, 0.88) * (moonSpecFactor * 0.25);
                moonSpecular *= moonIncidence;
            }
        }
    }
    vec3 celestialSpecular = (sunSpecular + moonSpecular) * frontVisibility;

    celestialSpecular *= skyExposure * glintStrength;

    vec3 surface = mix(transmission, reflectedSky, reflectance) + celestialSpecular;
    return max(surface, vec3(0.0));
#endif // tier 1 approximation
#endif // celestial reflection enabled
#endif // water enabled
}
#endif // !ZEPHO_VERTEX_GLSL

#endif
