#ifndef ZEPHO_SKY_FRAGMENT_GLSL
#define ZEPHO_SKY_FRAGMENT_GLSL
#include "/lib/profile.glsl"
#include "/lib/common.glsl"

uniform sampler2D texture;
uniform vec3 fogColor;
uniform float fogStart;
uniform float fogEnd;
uniform vec3 skyColor;
uniform vec3 moonPosition;
uniform float rainStrength;
uniform int isEyeInWater;
uniform int renderStage;
#include "/lib/atmosphere.glsl"

varying vec2 zephSkyTexCoord;
varying vec4 zephSkyVertexColour;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_PROFILE_TIER > 0
varying vec3 zephSkyViewPosition;
flat varying vec4 zephSkySun;

vec3 zephWeatherSky(vec3 colour, float storm) {
    float luma = dot(colour, zephLumaWeights);
    vec3 overcast = luma * mix(vec3(0.83, 0.90, 0.99), fogColor, 0.18);
    return mix(colour, overcast, storm * 0.66);
}

#ifndef ZEPH_SKY_TEXTURED
vec3 zephSkyDome(vec3 source, vec3 ray, vec3 worldUp, float elevation, float sunDot,
                  float sunElevation, float daylight, float twilight, float storm) {
    float altitude = max(elevation, 0.0);
    float airPath = 0.17 / (0.17 + altitude);
    vec3 dayCrown = mix(vec3(0.095, 0.285, 0.61), skyColor * vec3(0.46, 0.66, 1.0), 0.40);
    vec3 daySkirt = mix(vec3(0.53, 0.73, 0.94), skyColor, 0.35);
    vec3 nightCrown = vec3(0.006, 0.013, 0.036);
    vec3 nightSkirt = vec3(0.038, 0.061, 0.116);
    vec3 crown = mix(nightCrown, dayCrown, daylight);
    vec3 skirt = mix(nightSkirt, daySkirt, daylight);
    vec3 dome = mix(crown, skirt, airPath);
    dome = mix(dome, source, daylight * 0.15);

    float sunward = zephSaturate(0.5 + 0.5 * sunDot);
    float ember = 1.0 - smoothstep(0.015, 0.54, altitude);
    vec3 twilightColour = mix(vec3(0.30, 0.215, 0.35), vec3(0.93, 0.45, 0.22), sunward);
    dome = mix(dome, twilightColour, twilight * ember * mix(0.22, 0.76, sunward * sunward));

#if ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    float arch = smoothstep(0.045, 0.22, altitude) * (1.0 - smoothstep(0.27, 0.66, altitude));
    float antiSolar = 1.0 - sunward;
    dome = mix(dome, vec3(0.49, 0.31, 0.44), twilight * arch * antiSolar * antiSolar * 0.62);

    float clear = 1.0 - storm;
    float sunLight = zephSolarIllumination(sunElevation, storm);
    float solarShoulder = smoothstep(0.62, 1.0, sunDot);
    float solarCore = smoothstep(0.94, 0.999, sunDot);
    vec3 sunlight = mix(vec3(1.0, 0.40, 0.13), vec3(0.91, 0.82, 0.61), smoothstep(0.0, 0.46, sunElevation));
    vec3 glow = sunlight * (solarShoulder * (0.12 * sunLight + 0.13 * twilight) +
                            solarCore * solarCore * (0.38 * sunLight + 0.18 * twilight));

    if (daylight < 1.0 && clear > 0.0) {
        vec3 moonDir = zephSafeNormalize(moonPosition);
        float moonLight = zephLunarIllumination(sunElevation, dot(moonDir, worldUp), storm);
        float moonDot = dot(ray, moonDir);
        float moonCore = smoothstep(0.91, 0.998, moonDot);
        float moonWide = smoothstep(0.56, 0.97, moonDot);
        glow += vec3(0.12, 0.24, 0.43) * (moonLight * clear * (0.19 * moonCore * moonCore + 0.062 * moonWide));
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 3
        float lunarPath = airPath * smoothstep(0.0, 0.20, altitude);
        dome += vec3(0.035, 0.064, 0.13) * (moonLight * clear * smoothstep(0.15, 0.86, moonDot) * lunarPath);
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
    vec3 result = source.rgb;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_PROFILE_TIER > 0
    if (isEyeInWater == 0) {
        float storm = zephSaturate(rainStrength);
#ifdef ZEPH_SKY_TEXTURED
        result = zephWeatherSky(source.rgb, storm);
#else
        float sunElevation = zephSkySun.w;
        float daylight = zephDaylightFromElevation(sunElevation);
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
            vec3 worldUp = zephWorldUpView();
            vec3 skyDir = zephSafeNormalize(zephSkyViewPosition);
            float elevation = dot(skyDir, worldUp);
            float sunDot = clamp(dot(skyDir, zephSkySun.xyz), -1.0, 1.0);
            float twilight = zephClearTwilight(sunElevation, storm);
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
#endif
    gl_FragData[0] = vec4(zephSaturate(result), clamp(source.a, 0.0, 1.0));
}
#endif
