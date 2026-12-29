#ifndef ZEPHO_CLOUD_VERTEX_GLSL
#define ZEPHO_CLOUD_VERTEX_GLSL
#include "/lib/profile.glsl"
#include "/lib/common.glsl"
varying vec2 zephCloudTexCoord;
varying vec4 zephCloudVertexColour;
varying vec3 zephCloudViewPosition;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 1
varying float zephCloudNormalUp;
uniform vec3 sunPosition;
uniform float rainStrength;
flat varying vec4 zephCloudSun;
flat varying vec3 zephCloudWorldUp;
flat varying vec3 zephCloudLightState;
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
varying float zephCloudSunFacing;
varying vec2 zephCloudNoisePos;
flat varying vec2 zephCloudPlanarSunRotated;
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 3
uniform vec3 moonPosition;
flat varying vec4 zephCloudMoon;
#endif
#endif
#endif

void main() {
    vec4 viewPosition = gl_ModelViewMatrix * gl_Vertex;
    vec2 cloudTexCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    zephCloudTexCoord = cloudTexCoord;
    zephCloudVertexColour = gl_Color;
    // Interpolate the affine position; corner lengths are not affine and
    // made the fog amount depend on the cloud mesh's triangle diagonal.
    zephCloudViewPosition = viewPosition.xyz;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 1
    vec3 cloudNormal = zephSafeNormalize(gl_NormalMatrix * gl_Normal);
    vec3 worldUp = zephWorldUpView();
    vec3 sunDir = zephSafeNormalize(sunPosition);
    float sunElevation = dot(sunDir, worldUp);
    float daylight = zephDaylightFromElevation(sunElevation);
    float weather = zephSaturate(rainStrength);
    float twilight = zephClearTwilight(sunElevation, weather);
    zephCloudNormalUp = zephSaturate(dot(cloudNormal, worldUp) * 0.5 + 0.5);
    zephCloudSun = vec4(sunDir, sunElevation);
    zephCloudWorldUp = worldUp;
    zephCloudLightState = vec3(daylight, weather, twilight);
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
    // Facet illumination is evaluated per vertex on the existing cloud mesh.
    const mat2 basis = mat2(0.86, -0.51, 0.51, 0.86);
    zephCloudSunFacing = zephSaturate(dot(cloudNormal, sunDir) * 0.5 + 0.5);
    zephCloudNoisePos = basis * cloudTexCoord * 12.0;
    vec2 planarSun = vec2(dot(sunDir, gbufferModelView[0].xyz), dot(sunDir, gbufferModelView[2].xyz));
    zephCloudPlanarSunRotated = basis * planarSun;
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 3
    if (daylight < 1.0 && weather < 1.0) {
        vec3 moonDir = zephSafeNormalize(moonPosition);
        float moonLight = zephLunarIlluminationFromState(daylight, dot(moonDir, worldUp), weather) * (1.0 - weather);
        zephCloudMoon = vec4(moonDir, moonLight);
    } else {
        zephCloudMoon = vec4(0.0);
    }
#endif
#endif
#endif
    gl_Position = gl_ProjectionMatrix * viewPosition;
}
#endif
