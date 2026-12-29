#ifndef ZEPHO_SKY_VERTEX_GLSL
#define ZEPHO_SKY_VERTEX_GLSL
#include "/lib/profile.glsl"
#include "/lib/common.glsl"
#ifdef ZEPH_DIM_END
#include "/lib/dimension_atmosphere.glsl"
uniform vec3 fogColor;
uniform int isEyeInWater;
uniform int renderStage;
flat varying vec4 zephEndSkyFog;
#ifndef ZEPH_SKY_TEXTURED
varying float zephHorizonHeight;
#endif
#endif
varying vec2 zephSkyTexCoord;
varying vec4 zephSkyVertexColour;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_PROFILE_TIER > 0
varying vec3 zephSkyViewPosition;
flat varying vec4 zephSkySun;
flat varying vec3 zephSkyWorldUp;
flat varying vec4 zephSkyLightState;
uniform vec3 sunPosition;
uniform float rainStrength;
#if !defined(ZEPH_SKY_TEXTURED) && ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
uniform vec3 moonPosition;
flat varying vec4 zephSkyMoon;
flat varying float zephSkySunLight;
#endif
#elif defined(ZEPH_DIM_END) && defined(ZEPH_SKY_TEXTURED) && ZEPH_EFFECTIVE_PROFILE_TIER > 0
varying vec3 zephEndSkyRay;
#endif

void main() {
    vec4 viewPosition = gl_ModelViewMatrix * gl_Vertex;
#ifdef ZEPH_DIM_END
    // The fog input is frame-constant. Share its prepared palette over the primitive.
#ifndef ZEPH_SKY_TEXTURED
    // Iris builds the horizon fan in camera-relative world coordinates.
    zephHorizonHeight = gl_Vertex.y;
#endif
    zephEndSkyFog = zephEndFogBase(fogColor);
    bool atmosphere = isEyeInWater == 0;
#ifdef MC_RENDER_STAGE_STARS
    atmosphere = atmosphere && renderStage != MC_RENDER_STAGE_STARS;
#endif
#ifdef MC_RENDER_STAGE_SUN
    atmosphere = atmosphere && renderStage != MC_RENDER_STAGE_SUN;
#endif
#ifdef MC_RENDER_STAGE_MOON
    atmosphere = atmosphere && renderStage != MC_RENDER_STAGE_MOON;
#endif
#if defined(ZEPH_SKY_TEXTURED) && defined(IS_IRIS) && defined(MC_VERSION) && MC_VERSION >= 12109
    // Iris routes END_SKY and CELESTIAL to the same program. Neither the
    // stage nor an intensity uniform identifies the draw. Minecraft builds
    // the flash quad at (+/-1, 0, +/-1) before its model-view transform.
    // The End cube's object-space vertices are on the +/-100 cube.
    vec3 corner = abs(gl_Vertex.xyz);
    atmosphere = atmosphere && !all(equal(corner, vec3(1.0, 0.0, 1.0)));
#endif
    // Reserve negative visibility for medium or celestial-stage passthrough.
    zephEndSkyFog.a = atmosphere ? zephEndSkyFog.a : -1.0;
#endif
    // Perspective-correct interpolation reconstructs the view-space position
    // on the primitive; normalization is nonlinear and belongs per fragment.
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_PROFILE_TIER > 0
    zephSkyViewPosition = viewPosition.xyz;
    vec3 worldUp = zephWorldUpView();
    vec3 sunDir = zephSafeNormalize(sunPosition);
    float sunElevation = dot(sunDir, worldUp);
    float daylight = zephDaylightFromElevation(sunElevation);
    float storm = zephSaturate(rainStrength);
    float twilight = zephClearTwilight(sunElevation, storm);
    zephSkyWorldUp = worldUp;
    zephSkySun = vec4(sunDir, sunElevation);
    zephSkyLightState = vec4(daylight, storm, twilight, smoothstep(-0.08, 0.12, sunElevation));
#if !defined(ZEPH_SKY_TEXTURED) && ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    float clear = 1.0 - storm;
    zephSkySunLight = zephSolarIlluminationFromState(sunElevation, daylight, storm) * clear;
    if (daylight < 1.0 && clear > 0.0) {
        vec3 moonDir = zephSafeNormalize(moonPosition);
        float moonLight = zephLunarIlluminationFromState(daylight, dot(moonDir, worldUp), storm) * clear;
        zephSkyMoon = vec4(moonDir, moonLight);
    } else {
        zephSkyMoon = vec4(0.0);
    }
#endif
#elif defined(ZEPH_DIM_END) && defined(ZEPH_SKY_TEXTURED) && ZEPH_EFFECTIVE_PROFILE_TIER > 0
    // Project into the camera basis before interpolation. The fragment
    // needs only one normalisation for elevation and the directional glow.
#if ZEPH_EFFECTIVE_PROFILE_TIER >= 3 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    zephEndSkyRay = vec3(dot(viewPosition.xyz, gbufferModelView[0].xyz),
                         dot(viewPosition.xyz, gbufferModelView[1].xyz),
                         dot(viewPosition.xyz, gbufferModelView[2].xyz));
#else
    zephEndSkyRay = viewPosition.xyz;
#endif
#endif
    zephSkyTexCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    zephSkyVertexColour = gl_Color;
    gl_Position = gl_ProjectionMatrix * viewPosition;
}
#endif
