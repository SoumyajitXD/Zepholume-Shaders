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
flat varying vec4 zephCloudSun;
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
varying float zephCloudSunFacing;
flat varying vec2 zephCloudPlanarSun;
#endif
#endif

void main() {
    vec4 viewPosition = gl_ModelViewMatrix * gl_Vertex;
    zephCloudTexCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    zephCloudVertexColour = gl_Color;
    // Interpolate the affine position; corner lengths are not affine and
    // made the fog amount depend on the cloud mesh's triangle diagonal.
    zephCloudViewPosition = viewPosition.xyz;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 1
    vec3 cloudNormal = zephSafeNormalize(gl_NormalMatrix * gl_Normal);
    vec3 worldUp = zephWorldUpView();
    vec3 sunDir = zephSafeNormalize(sunPosition);
    zephCloudNormalUp = zephSaturate(dot(cloudNormal, worldUp) * 0.5 + 0.5);
    zephCloudSun = vec4(sunDir, dot(sunDir, worldUp));
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
    // Facet illumination is evaluated per vertex on the existing cloud mesh.
    zephCloudSunFacing = zephSaturate(dot(cloudNormal, sunDir) * 0.5 + 0.5);
    zephCloudPlanarSun = vec2(dot(sunDir, gbufferModelView[0].xyz), dot(sunDir, gbufferModelView[2].xyz));
#endif
#endif
    gl_Position = gl_ProjectionMatrix * viewPosition;
}
#endif
