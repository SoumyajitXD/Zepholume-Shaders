#ifndef ZEPHO_CLOUD_FRAGMENT_GLSL
#define ZEPHO_CLOUD_FRAGMENT_GLSL
#include "/lib/profile.glsl"
#include "/lib/common.glsl"
uniform sampler2D texture;
uniform vec3 fogColor;
uniform float fogStart;
uniform float fogEnd;
uniform float rainStrength;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform int isEyeInWater;
uniform float nightVision;
#include "/lib/fog.glsl"

varying vec2 zephCloudTexCoord;
varying vec4 zephCloudVertexColour;
varying vec3 zephCloudViewPosition;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 1
varying float zephCloudNormalUp;
flat varying vec4 zephCloudSun;
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
varying float zephCloudSunFacing;
flat varying vec2 zephCloudPlanarSun;

float zephCloudCell(ivec2 cell) {
    uvec2 index = uvec2(cell);
    uint key = index.x * 1398272377u ^ index.y * 1891492393u ^ 326489u;
    key = (key ^ (key >> 15u)) * 2398637093u;
    return float((key ^ (key >> 16u)) & 1023u) * (1.0 / 1023.0);
}

vec3 zephCloudField(vec2 position) {
    ivec2 cell = ivec2(floor(position));
    vec2 part = fract(position);
    vec2 blend = part * part * (3.0 - 2.0 * part);
    vec2 slope = 6.0 * part * (1.0 - part);
    float corner = zephCloudCell(cell);
    float east = zephCloudCell(cell + ivec2(1, 0));
    float north = zephCloudCell(cell + ivec2(0, 1));
    float farCorner = zephCloudCell(cell + ivec2(1, 1));
    float nearRow = mix(corner, east, blend.x);
    float farRow = mix(north, farCorner, blend.x);
    return vec3(mix(nearRow, farRow, blend.y),
                mix(east - corner, farCorner - north, blend.y) * slope.x,
                (farRow - nearRow) * slope.y);
}

vec4 zephCloudRelief(vec4 cloud, vec3 source, vec3 ray, float daylight, float twilight, float weather) {
    const mat2 basis = mat2(0.86, -0.51, 0.51, 0.86);
    vec2 position = basis * zephCloudTexCoord * 12.0;
    vec2 footprint = fwidth(position);
    float pixel = max(footprint.x, footprint.y);
    float resolved = 1.0 - smoothstep(0.23, 0.81, pixel);
    float clear = 1.0 - weather;
    float sunward = max(dot(ray, zephCloudSun.xyz), 0.0);
    float density = 0.56;
    float facing = 0.0;
    if (resolved > 0.0) {
        vec3 field = zephCloudField(position);
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 3
        float detail = 1.0 - smoothstep(0.13, 0.34, pixel);
        if (detail > 0.0) {
            vec3 wisps = zephCloudField(position * 2.17 + vec2(17.3, -9.8));
            field = mix(field, vec3(wisps.x, wisps.yz * 2.17), 0.27 * detail);
        }
#endif
        float stormCover = weather * (2.0 - weather);
        float threshold = mix(0.46, 0.25, stormCover);
#if ZEPH_CLOUD_COVERAGE == 0
        threshold += 0.12 * (1.0 - 0.64 * stormCover);
#elif ZEPH_CLOUD_COVERAGE == 2
        threshold -= 0.11 * (1.0 - 0.68 * stormCover);
#endif
        float edge = clamp(dot(abs(field.yz), footprint) * 0.65, 0.045, 0.20);
        float coverage = smoothstep(threshold - edge, threshold + edge, field.x);
        cloud.a *= mix(1.0, mix(0.16, 1.0, coverage), resolved);
        density = mix(density, field.x, resolved);
        facing = dot(field.yz, basis * zephCloudPlanarSun) * resolved;
    }

    float body = smoothstep(0.41, 0.82, density);
    float underside = 1.0 - zephCloudNormalUp;
    float direct = (daylight * 0.70 + twilight * 0.30) * clear;
    float faceLight = (zephCloudSunFacing - 0.5) * 0.31;
    float relief = clamp(-facing, -0.65, 0.65) * 0.21;
    cloud.rgb *= (1.0 + (faceLight + relief) * direct)
                 * (1.0 - (0.08 + 0.32 * underside) * body * mix(1.0, 0.70, weather));

#if ZEPH_EFFECTIVE_CLOUD_TIER >= 4
    float sunwardDepth = density + clamp(facing, -0.6, 0.6) * 0.29;
    float blocked = smoothstep(0.48, 0.96, sunwardDepth);
    cloud.rgb *= 1.0 - blocked * (0.09 + 0.13 * underside) * direct;
#endif

    float thin = 1.0 - smoothstep(0.37, 0.75, density);
    float solarPhase = sunward * sunward;
    solarPhase *= solarPhase;
    vec3 rimColour = mix(vec3(0.91, 0.77, 0.55), vec3(1.0, 0.45, 0.22), twilight);
    float solarRim = solarPhase * (0.045 + 0.25 * thin) * direct;
    cloud.rgb += source * rimColour * solarRim;

#if ZEPH_EFFECTIVE_CLOUD_TIER >= 3
    if (daylight < 1.0 && clear > 0.0) {
        vec3 moonDir = zephSafeNormalize(moonPosition);
        vec3 worldUp = zephWorldUpView();
        float moonLight = zephLunarIllumination(zephCloudSun.w, dot(moonDir, worldUp), weather) * clear;
        float moonward = max(dot(ray, moonDir), 0.0);
        float lunarPhase = moonward * moonward;
        float lunarLight = moonLight * (0.08 + lunarPhase * lunarPhase * (0.15 + thin * 0.34));
        cloud.rgb += source * vec3(0.15, 0.24, 0.44) * lunarLight;
    }
#endif
    return cloud;
}
#endif

vec4 zephCloudBody(vec4 source, vec3 ray) {
    float day = zephDaylightFromElevation(zephCloudSun.w);
    float weather = zephSaturate(rainStrength);
    float twilight = zephClearTwilight(zephCloudSun.w, weather);
    vec3 clearTint = mix(vec3(0.20, 0.28, 0.43), vec3(1.06, 1.03, 0.99), day);
    float sunFacing = zephCloudNormalUp;
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
    sunFacing = zephCloudSunFacing;
#endif
    vec3 duskTint = mix(vec3(0.51, 0.44, 0.65), vec3(1.10, 0.64, 0.40), sunFacing);
    vec3 tint = mix(clearTint, duskTint, twilight * 0.69);
    float facet = mix(mix(0.64, 1.06, zephCloudNormalUp), 0.86, weather * 0.70);
    vec4 cloud = vec4(source.rgb * tint * facet, source.a);
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
    cloud = zephCloudRelief(cloud, source.rgb, ray, day, twilight, weather);
#endif
    vec3 overcast = dot(cloud.rgb, zephLumaWeights) * vec3(0.68, 0.76, 0.86);
    cloud.rgb = mix(cloud.rgb, overcast, weather * 0.64);
    return cloud;
}
#endif

void main() {
    vec4 source = texture2D(texture, zephCloudTexCoord) * zephCloudVertexColour;
    float distance = length(zephCloudViewPosition);
    float cloudFog = zephFogProgress(distance);
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ((ZEPH_EFFECTIVE_FOG_QUALITY > 0 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0) || (ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 2))
    vec3 ray = vec3(0.0);
    if (isEyeInWater == 0) {
#if ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 2
        ray = zephDirectionFromLength(zephCloudViewPosition, distance);
#else
        if (cloudFog > 0.0 && cloudFog < 1.0) ray = zephDirectionFromLength(zephCloudViewPosition, distance);
#endif
#if ZEPH_EFFECTIVE_FOG_QUALITY > 0 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
        if (cloudFog > 0.0 && cloudFog < 1.0) {
            cloudFog = zephAirExtinction(cloudFog, dot(ray, zephWorldUpView()), rainStrength);
        }
#endif
    }
#endif
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 1
    if (isEyeInWater == 0) {
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
        source = zephCloudBody(source, ray);
#else
        source = zephCloudBody(source, vec3(0.0));
#endif
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 3
        source.a *= 1.0 - 0.22 * cloudFog * cloudFog;
#endif
    }
#endif
    if (cloudFog > 0.0) {
        source.rgb = mix(source.rgb, zephFogColour(zephCloudViewPosition), cloudFog);
    }
    gl_FragData[0] = vec4(zephSaturate(source.rgb), clamp(source.a, 0.0, 1.0));
}
#endif
