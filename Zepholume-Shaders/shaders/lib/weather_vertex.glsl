#ifndef ZEPHO_WEATHER_VERTEX_GLSL
#define ZEPHO_WEATHER_VERTEX_GLSL
#include "/lib/profile.glsl"
#if !defined(ZEPH_DIM_END) && !defined(ZEPH_DIM_NETHER) && ZEPH_EFFECTIVE_WEATHER_QUALITY > 0
#include "/lib/common.glsl"
uniform vec3 sunPosition;
uniform float rainStrength;
#endif

varying vec2 zephTexCoord;
varying vec2 zephLightCoord;
varying vec4 zephVertexColour;
varying vec3 zephViewDirection;

void main() {
    vec4 viewPosition = gl_ModelViewMatrix * gl_Vertex;
    zephViewDirection = -viewPosition.xyz;
    zephTexCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    zephLightCoord = clamp((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy, 0.0, 1.0);
    zephVertexColour = gl_Color;
#if !defined(ZEPH_DIM_END) && !defined(ZEPH_DIM_NETHER) && ZEPH_EFFECTIVE_WEATHER_QUALITY > 0
    // Camera depth is affine. Fade the nearest sheets more after dark.
    // Keep the incoming precipitation ramp and lightmap authoritative.
    float day = zephDaylightFromDirection(sunPosition);
    float distanceWeight = smoothstep(0.0, 6.0, -viewPosition.z);
    float attenuation = mix(0.46, 0.24, day) * (1.0 - 0.68 * distanceWeight);
    zephVertexColour.a *= 1.0 - attenuation * smoothstep(0.0, 1.0, rainStrength);
    zephVertexColour.b *= 1.0 - (1.0 - day) * 0.11 * zephSaturate(rainStrength);
#endif
    gl_Position = gl_ProjectionMatrix * viewPosition;
}
#endif
