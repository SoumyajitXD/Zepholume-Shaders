#ifndef ZEPHO_WEATHER_GLSL
#define ZEPHO_WEATHER_GLSL
#include "/lib/profile.glsl"
#include "/lib/common.glsl"
#include "/lib/color.glsl"

uniform sampler2D texture;
uniform sampler2D lightmap;
uniform vec3 fogColor;
uniform float fogStart;
uniform float fogEnd;
uniform int isEyeInWater;
uniform float nightVision;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
uniform float rainStrength;
uniform vec3 sunPosition;
#endif

varying vec2 zephTexCoord;
varying vec2 zephLightCoord;
varying vec4 zephVertexColour;
varying vec3 zephViewDirection;

#include "/lib/fog.glsl"
#if ZEPH_EFFECTIVE_UNDERWATER_QUALITY > 0
#include "/lib/underwater.glsl"
#endif

vec3 zephWeatherResponse(vec3 linearColour) {
#if ZEPH_EFFECTIVE_WEATHER_QUALITY == 0 || defined(ZEPH_DIM_NETHER) || defined(ZEPH_DIM_END)
    return linearColour;
#else
    if (rainStrength <= 0.0) return linearColour;
    // Smooth S-curve transition avoids abrupt onset at low rainStrength.
    float rawRain = zephSaturate(rainStrength);
    float storm = rawRain * rawRain * (3.0 - 2.0 * rawRain);
    vec3 neutral = vec3(zephLuminance(linearColour));
#if ZEPH_EFFECTIVE_WEATHER_QUALITY == 1
    const float weatherBlend = 0.22;
#elif ZEPH_EFFECTIVE_WEATHER_QUALITY == 2
    const float weatherBlend = 0.28;
#else
    const float weatherBlend = 0.34;
#endif
    vec3 stormTint = neutral * vec3(0.91, 0.94, 0.96);
    // Preserve bright snow/rain highlight readability against overcast fog.
    stormTint *= 1.0 + 0.08 * storm * zephSaturate((neutral.r - 0.35) * 1.6666667);
    return mix(linearColour, stormTint, storm * weatherBlend);
#endif
}

vec3 zephWeatherFog(vec3 colour) {
    float distanceSquared = dot(zephViewDirection, zephViewDirection);
#if ZEPH_EFFECTIVE_UNDERWATER_QUALITY > 0
    if (isEyeInWater == 1) return zephUnderwater(colour, sqrt(distanceSquared), zephLightCoord);
#endif
    float near = max(fogStart, 0.0);
    if (distanceSquared < near * near) return colour;

    float distance = sqrt(distanceSquared);
    float elevation = 0.0;
#if ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0 && !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
    if (isEyeInWater == 0 && distance > fogStart && distance < fogEnd) {
        elevation = dot(zephDirectionFromLength(zephViewDirection, distance), zephWorldUpView());
    }
#endif
    float factor = zephFogFactor(distance, elevation);
    if (factor <= 0.0) return colour;
    return mix(colour, zephFogColour(zephDirectionFromLength(-zephViewDirection, distance)), factor);
}

void main() {
    // Camera-facing rain and snow quads have no meaningful surface normal.
    // Discard transparent texel padding early to skip lightmap sampling,
    // colour grading, and fog on empty overdraw layers.
    // Issue lightmap fetch in parallel with texture fetch before discard so
    // opaque pixels avoid sampler serialization on Intel Gen12.
    vec4 source = texture2D(texture, zephTexCoord) * zephVertexColour;
    vec3 lm = texture2D(lightmap, zephLightCoord).rgb;
    if (source.a <= 0.001) discard;
    source.rgb *= lm;
    vec3 graded = zephGradeLinearScene(zephWeatherResponse(zephDecodeDisplay(source.rgb)));
    gl_FragData[0] = vec4(zephWeatherFog(graded), clamp(source.a, 0.0, 1.0));
}
#endif
