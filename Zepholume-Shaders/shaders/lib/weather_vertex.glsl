#ifndef ZEPHO_WEATHER_VERTEX_GLSL
#define ZEPHO_WEATHER_VERTEX_GLSL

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
    gl_Position = gl_ProjectionMatrix * viewPosition;
}
#endif
