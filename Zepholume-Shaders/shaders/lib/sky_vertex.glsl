#ifndef ZEPHO_SKY_VERTEX_GLSL
#define ZEPHO_SKY_VERTEX_GLSL
#include "/lib/profile.glsl"
#include "/lib/common.glsl"
varying vec2 zephSkyTexCoord;
varying vec4 zephSkyVertexColour;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_PROFILE_TIER > 0
varying vec3 zephSkyViewPosition;
flat varying vec4 zephSkySun;
uniform vec3 sunPosition;
#elif defined(ZEPH_DIM_END) && defined(ZEPH_SKY_TEXTURED) && ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
varying vec3 zephEndSkyViewPosition;
#endif

void main() {
    vec4 viewPosition = gl_ModelViewMatrix * gl_Vertex;
    // Perspective-correct interpolation reconstructs the view-space position
    // on the primitive; normalization is nonlinear and belongs per fragment.
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_PROFILE_TIER > 0
    zephSkyViewPosition = viewPosition.xyz;
    vec3 sunDir = zephSafeNormalize(sunPosition);
    zephSkySun = vec4(sunDir, dot(sunDir, zephWorldUpView()));
#elif defined(ZEPH_DIM_END) && defined(ZEPH_SKY_TEXTURED) && ZEPH_EFFECTIVE_PROFILE_TIER >= 2 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
    zephEndSkyViewPosition = viewPosition.xyz;
#endif
    zephSkyTexCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    zephSkyVertexColour = gl_Color;
    gl_Position = gl_ProjectionMatrix * viewPosition;
}
#endif
