#ifndef ZEPHO_COMMON_GLSL
#define ZEPHO_COMMON_GLSL
// Loader celestial positions and transformed normals are in view space.
// Player-space up must follow the camera before taking an elevation dot.
uniform mat4 gbufferModelView;
float zephSaturate(float v) { return clamp(v, 0.0, 1.0); }
vec3 zephSaturate(vec3 v) { return clamp(v, vec3(0.0), vec3(1.0)); }

// GLSL normalize(0) is undefined. Modded geometry can carry an empty normal,
// so use a bounded denominator everywhere a direction is only approximate.
vec3 zephSafeNormalize(vec3 v) {
    return v * inversesqrt(max(dot(v, v), 0.00000001));
}

// Reuse an already-computed ray length. The same floor as SafeNormalize
// keeps a coincident camera/vertex finite and preserves the near-zero fade.
vec3 zephDirectionFromLength(vec3 ray, float rayLength) {
    return ray / max(rayLength, 0.0001);
}

vec3 zephWorldUpView() {
    return zephSafeNormalize(gbufferModelView[1].xyz);
}

float zephWorldElevation(vec3 viewDirection) {
    return dot(zephSafeNormalize(viewDirection), zephWorldUpView());
}

float zephDaylightFromElevation(float elevation) {
    return smoothstep(-0.16, 0.18, elevation);
}

float zephTwilightFromElevation(float elevation) {
    return 1.0 - smoothstep(0.06, 0.34, abs(elevation));
}

// Shared bounded controls for all open-air effects. Skylight is exposure,
// not energy: it gates celestial colour and never replaces the lightmap.
float zephClearTwilight(float elevation, float weather) {
#if defined(ZEPH_TWILIGHT_STRENGTH) && ZEPH_TWILIGHT_STRENGTH == 0
    return 0.0;
#elif defined(ZEPH_TWILIGHT_STRENGTH) && ZEPH_TWILIGHT_STRENGTH == 2
    float twilight = 1.0 - smoothstep(0.06, 0.42, abs(elevation));
    return twilight * (1.0 - zephSaturate(weather));
#else
    return zephTwilightFromElevation(elevation) * (1.0 - zephSaturate(weather));
#endif
}

float zephSkyExposure(float skyLight) {
    float t = zephSaturate((skyLight - 0.04) * 1.639344262295082);
    return t * t * (3.0 - 2.0 * t);
}

// Global celestial strengths are dimensionless [0,1]. Elevations are dot
// products with world-up in view space; weather is rainStrength [0,1]. They
// describe the atmosphere, not visibility at a particular surface. Consumers
// with a lightmap must separately apply zephSkyExposure to celestial effects.
// The sampled lightmap remains authoritative for ambient and block lighting.
// Precomputed-weight variants avoid redundant smoothstep/saturate work when
// the caller already has daylight and clamped storm for the current draw.
float zephSolarIlluminationFromState(float sunElevation, float daylight, float clampedWeather) {
#if defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END)
    return 0.0;
#else
    return daylight * zephSaturate(sunElevation * 6.0 + 0.1) * (1.0 - 0.85 * clampedWeather);
#endif
}

float zephSolarIllumination(float sunElevation, float weather) {
#if defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END)
    return 0.0;
#else
    return zephSolarIlluminationFromState(sunElevation, zephDaylightFromElevation(sunElevation), zephSaturate(weather));
#endif
}

float zephLunarIlluminationFromState(float daylight, float moonElevation, float clampedWeather) {
#if defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END)
    return 0.0;
#else
    return (1.0 - daylight) * zephSaturate(moonElevation * 6.0 + 0.1) * (1.0 - 0.85 * clampedWeather);
#endif
}

float zephLunarIllumination(float sunElevation, float moonElevation, float weather) {
#if defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END)
    return 0.0;
#else
    return zephLunarIlluminationFromState(zephDaylightFromElevation(sunElevation), moonElevation, zephSaturate(weather));
#endif
}

// Multiplicative twilight response: no additive illumination in dark places.
vec3 zephTwilightSurfaceTint(float sunFacing) {
    return mix(vec3(0.96, 0.96, 1.035), vec3(1.14, 0.98, 0.84), zephSaturate(sunFacing));
}

// Compare view-space light directions against world up in the same space.
// Camera pitch must not change the world's day/night or twilight weights.
float zephDaylightFromDirection(vec3 lightDirection) {
    return zephDaylightFromElevation(zephWorldElevation(lightDirection));
}

float zephTwilightFromDirection(vec3 lightDirection) {
    return zephTwilightFromElevation(zephWorldElevation(lightDirection));
}

const vec3 zephLumaWeights = vec3(0.2126, 0.7152, 0.0722);

#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
// Shared overcast endpoint for sky, clouds, weather, terrain, and water.
vec3 zephOvercastColour(float luminance) {
    return luminance * vec3(0.80, 0.87, 0.94);
}

// Analytical Overworld sky reflection colour for water and atmospheric consumers.
vec3 zephOverworldSkyReflection(vec3 baseSkyDisplay, float elevation, float sunDot,
                                float daylight, float twilight, float storm) {
    float altitude = max(elevation, 0.0);
    float airPath = 0.17 / (0.17 + altitude);
    vec3 dayCrown = mix(vec3(0.12, 0.32, 0.60), baseSkyDisplay * vec3(0.46, 0.66, 1.0), 0.40);
    vec3 daySkirt = mix(vec3(0.57, 0.75, 0.93), baseSkyDisplay, 0.35);
    vec3 nightCrown = mix(vec3(0.008, 0.016, 0.042), baseSkyDisplay * 0.65, 0.65);
    vec3 nightSkirt = mix(vec3(0.038, 0.061, 0.116), baseSkyDisplay * 0.78, 0.75);
    vec3 sky = mix(mix(nightCrown, dayCrown, daylight), mix(nightSkirt, daySkirt, daylight), airPath);
    if (twilight > 0.0) {
        float sunward = zephSaturate(0.5 + 0.5 * sunDot);
        float ember = 1.0 - smoothstep(0.015, 0.54, altitude);
        vec3 twilightColour = mix(vec3(0.30, 0.215, 0.35), vec3(0.91, 0.52, 0.31), sunward);
        sky = mix(sky, twilightColour, twilight * ember * mix(0.22, 0.76, sunward * sunward));
    }
    if (storm > 0.0) {
        vec3 overcast = zephOvercastColour(dot(sky, zephLumaWeights));
        sky = mix(sky, overcast, storm * (0.85 - 0.15 * storm));
    }
    return zephSaturate(sky);
}
#endif
#endif
