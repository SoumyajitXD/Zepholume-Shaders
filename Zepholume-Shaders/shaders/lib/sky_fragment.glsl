#ifndef ZEPHO_SKY_FRAGMENT_GLSL
#define ZEPHO_SKY_FRAGMENT_GLSL
#include "/lib/profile.glsl"
#include "/lib/common.glsl"

uniform sampler2D texture;
uniform vec3 fogColor;
uniform float fogStart;
uniform float fogEnd;
uniform vec3 skyColor;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
uniform vec3 moonPosition;
uniform float rainStrength;
#endif
uniform int isEyeInWater;
uniform int renderStage;
#include "/lib/atmosphere.glsl"
#ifdef ZEPH_DIM_END
#include "/lib/dimension_atmosphere.glsl"
flat varying vec4 zephEndSkyFog;
#ifndef ZEPH_SKY_TEXTURED
varying float zephHorizonHeight;
#endif
#if defined(ZEPH_SKY_TEXTURED) && ZEPH_EFFECTIVE_PROFILE_TIER > 0
varying vec3 zephEndSkyRay;
#endif

vec3 zephEndSkyColour(vec3 source) {
#ifndef ZEPH_SKY_TEXTURED
    // Boss fog can omit the textured cube. Meet the loader clear colour
    // before the fan rim at +16, keeping the shared fog anchor at y = 0.
    return mix(zephEndSkyFog.rgb, fogColor, smoothstep(0.0, 14.0, zephHorizonHeight));
#elif ZEPH_EFFECTIVE_PROFILE_TIER == 0
    return zephEndSkyFog.rgb;
#else
    vec3 ray = zephSafeNormalize(zephEndSkyRay);
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 3 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    float elevation = ray.y;
#else
    float elevation = dot(ray, zephWorldUpView());
#endif
    vec3 sky = zephEndFogColour(zephEndSkyFog, elevation);
    float visibility = zephEndSkyFog.a;

#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    float upperSky = smoothstep(0.07, 0.74, elevation);
    float glow = upperSky * (1.0 - 0.50 * upperSky);
    sky += visibility * glow * vec3(0.018, 0.019, 0.060);
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 3
    // A broad world-space violet lobe, with no periodic wave or trig.
    float violet = max(dot(ray, vec3(0.577, 0.650, 0.494)), 0.0);
    sky += visibility * upperSky * violet * violet * vec3(0.021, 0.012, 0.043);
#endif
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 4
    float indigo = max(dot(ray, vec3(-0.490, 0.620, 0.613)), 0.0);
    sky += visibility * upperSky * indigo * indigo * vec3(0.009, 0.022, 0.035);
#endif
#endif

    // Keep one vanilla sample for alpha and bounded luminance detail.
    float textureWeight = 0.012 * smoothstep(0.0, 0.55, abs(elevation));
    sky += visibility * dot(zephSaturate(source), zephLumaWeights) *
           textureWeight * vec3(0.80, 0.75, 1.0);

    // Static interleaved gradient dither spans one 8-bit step. Amplitude
    // falls with visibility so a black fog input remains black.
    float threshold = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
    sky += visibility * ((threshold - 0.5) / 255.0);
    return sky;
#endif
}
#endif

varying vec2 zephSkyTexCoord;
varying vec4 zephSkyVertexColour;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_PROFILE_TIER > 0
varying vec3 zephSkyViewPosition;
flat varying vec4 zephSkySun;
flat varying vec3 zephSkyWorldUp;
flat varying vec4 zephSkyLightState;
#if !defined(ZEPH_SKY_TEXTURED) && ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
flat varying vec4 zephSkyMoon;
flat varying float zephSkySunLight;
#endif

vec3 zephWeatherSky(vec3 colour, float storm) {
    float luma = dot(colour, zephLumaWeights);
    vec3 overcast = zephOvercastColour(luma);
    return mix(colour, overcast, storm * (0.88 - 0.13 * storm));
}

#ifndef ZEPH_SKY_TEXTURED
vec3 zephSkyDome(vec3 source, vec3 ray, vec3 worldUp, float elevation, float sunDot,
                  float sunElevation, float daylight, float twilight, float storm) {
    float altitude = max(elevation, 0.0);
    float airPath = 0.17 / (0.17 + altitude);
    // Rayleigh-inspired per-channel path depth: red/green drop faster toward zenith than blue.
    vec3 rayleighPath = vec3(airPath * airPath, mix(airPath * airPath, airPath, 0.45), airPath);
    vec3 dayCrown = mix(vec3(0.11, 0.30, 0.60), skyColor * vec3(0.46, 0.66, 1.0), 0.40);
    vec3 daySkirt = mix(vec3(0.57, 0.75, 0.93), skyColor, 0.35);
    vec3 nightCrown = vec3(0.005, 0.011, 0.032) * mix(1.0, 0.78, smoothstep(0.15, 0.85, altitude));
    vec3 nightSkirt = vec3(0.038, 0.061, 0.116);
    vec3 crown = mix(nightCrown, dayCrown, daylight);
    vec3 skirt = mix(nightSkirt, daySkirt, daylight);
    vec3 dome = mix(crown, skirt, rayleighPath);
    dome = mix(dome, source, daylight * 0.15);

    // The twilight tint and arch have exactly zero weight outside twilight.
    if (twilight > 0.0) {
        float sunward = zephSaturate(0.5 + 0.5 * sunDot);
        float ember = 1.0 - smoothstep(0.015, 0.54, altitude);
        float golden = zephSkyLightState.w;
        vec3 twilightWarm = mix(vec3(0.68, 0.42, 0.44), vec3(0.93, 0.54, 0.31), golden);
        vec3 twilightCool = mix(vec3(0.22, 0.18, 0.34), vec3(0.32, 0.23, 0.36), golden);
        vec3 twilightColour = mix(twilightCool, twilightWarm, sunward);
        dome = mix(dome, twilightColour, twilight * ember * mix(0.22, 0.76, sunward * sunward));

#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
        float arch = smoothstep(0.045, 0.22, altitude) * (1.0 - smoothstep(0.27, 0.66, altitude));
        float antiSolar = 1.0 - sunward;
        dome = mix(dome, vec3(0.49, 0.31, 0.44), twilight * arch * antiSolar * antiSolar * 0.62);
#endif
    }

#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    // At full overcast the cloud deck diffuses the direct disc halo.
    float sunLight = zephSkySunLight;
    vec3 glow = vec3(0.0);
    if (sunLight > 0.0 || twilight > 0.0) {
        float solarShoulder = smoothstep(0.62, 1.0, sunDot);
        float solarCore = smoothstep(0.95, 1.0, sunDot);
        // Transcendental-free rational Mie-inspired forward scatter aureole.
        float oneMinusCos = max(1.0 - sunDot, 0.0);
        float mieAureole = (0.14 / (0.14 + oneMinusCos * oneMinusCos)) * airPath * 0.19;
        vec3 sunlight = mix(vec3(1.0, 0.40, 0.13), vec3(0.91, 0.82, 0.61), smoothstep(0.0, 0.46, sunElevation));
        glow = sunlight * (solarShoulder * (0.12 * sunLight + 0.13 * twilight) +
                                solarCore * solarCore * (0.31 * sunLight + 0.18 * twilight) +
                                mieAureole * (sunLight * 0.45 + twilight * 0.65));
    }

    float moonLight = zephSkyMoon.w;
    if (moonLight > 0.0) {
        float moonDot = dot(ray, zephSkyMoon.xyz);
        float moonCore = smoothstep(0.91, 0.998, moonDot);
        float moonWide = smoothstep(0.56, 0.97, moonDot);
        glow += vec3(0.12, 0.24, 0.43) * (moonLight * (0.16 * moonCore * moonCore + 0.050 * moonWide));
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 3
        float lunarPath = airPath * smoothstep(0.0, 0.20, altitude);
        dome += vec3(0.035, 0.064, 0.13) * (moonLight * smoothstep(0.15, 0.86, moonDot) * lunarPath);
#endif
    }
    dome += (vec3(1.0) - zephSaturate(dome)) * glow;
#endif
    return zephWeatherSky(dome, storm);
}
#endif
#endif

void main() {
#ifdef ZEPH_SKY_TEXTURED
    vec4 source = texture2D(texture, zephSkyTexCoord) * zephSkyVertexColour;
#else
    vec4 source = zephSkyVertexColour;
#endif
#if defined(ZEPH_DIM_END) && defined(ZEPH_SKY_TEXTURED)
    // Match native textured sky masking. Partial alpha still uses the draw's
    // blend state: source-over for the cube, additive for the flash.
    if (source.a <= 0.0) discard;
#endif
    vec3 result = source.rgb;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_PROFILE_TIER > 0
    if (isEyeInWater == 0) {
        float storm = zephSkyLightState.y;
#ifdef ZEPH_SKY_TEXTURED
        result = zephWeatherSky(source.rgb, storm);
#else
        float sunElevation = zephSkySun.w;
        float daylight = zephSkyLightState.x;
#if defined(MC_RENDER_STAGE_STARS)
        if (renderStage == MC_RENDER_STAGE_STARS) {
            float night = 1.0 - smoothstep(-0.30, 0.025, sunElevation);
            float clear = 1.0 - storm;
            result = source.rgb * (night * clear * clear);
        } else
#endif
#if defined(MC_RENDER_STAGE_VOID)
        if (renderStage == MC_RENDER_STAGE_VOID) {
            result = min(source.rgb, mix(source.rgb, fogColor * 0.28, 0.32));
        } else
#endif
        {
            vec3 worldUp = zephSkyWorldUp;
            vec3 skyDir = zephSafeNormalize(zephSkyViewPosition);
            float elevation = dot(skyDir, worldUp);
            float sunDot = clamp(dot(skyDir, zephSkySun.xyz), -1.0, 1.0);
            float twilight = zephSkyLightState.z;
            vec3 haze = zephOpenAirHaze(fogColor, daylight, storm, twilight, elevation, sunDot);
            if (elevation > 0.0) {
                vec3 dome = zephSkyDome(source.rgb, skyDir, worldUp, elevation, sunDot, sunElevation, daylight, twilight, storm);
                result = mix(haze, dome, smoothstep(0.0, 0.23, elevation));
            } else {
                result = mix(source.rgb, haze, smoothstep(-0.24, 0.0, elevation));
            }
        }
#endif
    }
#elif defined(ZEPH_DIM_END)
    if (zephEndSkyFog.a >= 0.0) result = zephEndSkyColour(source.rgb);
#endif
    gl_FragData[0] = vec4(zephSaturate(result), clamp(source.a, 0.0, 1.0));
}
#endif
