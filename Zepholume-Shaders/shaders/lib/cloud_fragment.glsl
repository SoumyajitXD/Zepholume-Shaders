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
flat varying vec3 zephCloudWorldUp;
flat varying vec3 zephCloudLightState;
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
varying float zephCloudSunFacing;
varying vec2 zephCloudNoisePos;
flat varying vec2 zephCloudPlanarSunRotated;
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 3
flat varying vec4 zephCloudMoon;
#endif

vec3 zephCloudField(vec2 position) {
    uvec2 cell = uvec2(ivec2(floor(position)));
    vec2 part = fract(position);
    vec2 blend = part * part * (3.0 - 2.0 * part);
    vec2 slope = 6.0 * part * (1.0 - part);
    uvec2 xk = uvec2(cell.x, cell.x + 1u) * 1398272377u;
    uvec2 yk = (uvec2(cell.y, cell.y + 1u) * 1891492393u) ^ 326489u;
    uvec4 key = xk.xyxy ^ yk.xxyy;
    key = (key ^ (key >> 15u)) * 2398637093u;
    vec4 h = vec4((key ^ (key >> 16u)) & 1023u) * (1.0 / 1023.0);
    float nearRow = mix(h.x, h.y, blend.x);
    float farRow = mix(h.z, h.w, blend.x);
    return vec3(mix(nearRow, farRow, blend.y),
                mix(h.y - h.x, h.w - h.z, blend.y) * slope.x,
                (farRow - nearRow) * slope.y);
}

vec4 zephCloudRelief(vec4 cloud, vec3 source, vec3 ray, float daylight, float twilight, float weather) {
    vec2 position = zephCloudNoisePos;
    vec2 footprint = fwidth(position);
    float pixel = max(footprint.x, footprint.y);
    float resolved = 1.0 - smoothstep(0.23, 0.81, pixel);
    float clear = 1.0 - weather;
    float density = 0.56;
    float facing = 0.0;
    if (resolved > 0.0) {
        vec3 field = zephCloudField(position);
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 3
        // Dense overcast washes out small-scale structure. Fade that layer
        // to an exact zero so heavy storms avoid four extra lattice hashes.
        float detail = (1.0 - smoothstep(0.13, 0.34, pixel))
                     * (1.0 - smoothstep(0.38, 0.88, weather));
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
        facing = dot(field.yz, zephCloudPlanarSunRotated) * resolved;
    }

    float body = smoothstep(0.41, 0.82, density);
    float underside = 1.0 - zephCloudNormalUp;
    float direct = (daylight * 0.70 + twilight * 0.30) * clear;
    cloud.rgb *= 1.0 - (0.08 + 0.32 * underside) * body * mix(1.0, 0.78, weather);
    // A fully overcast cloud has no direct rim, solar relief, or lunar lobe.
    // Finish only the density shading here. The shared overcast grade follows.
    if (clear <= 0.0) return cloud;
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 3
    float moonLight = zephCloudMoon.w;
    if (direct <= 0.0 && moonLight <= 0.0) return cloud;
    float thin = 1.0 - smoothstep(0.37, 0.75, density);
#else
    if (direct <= 0.0) return cloud;
    float thin = 1.0 - smoothstep(0.37, 0.75, density);
#endif
    // Deep night has no solar relief or rim contribution.
    if (direct > 0.0) {
        float faceLight = (zephCloudSunFacing - 0.5) * 0.31;
        float relief = clamp(-facing, -0.65, 0.65) * 0.21;
        cloud.rgb *= 1.0 + (faceLight + relief) * direct;

#if ZEPH_EFFECTIVE_CLOUD_TIER >= 4
        float sunwardDepth = density + clamp(facing, -0.6, 0.6) * 0.29;
        float blocked = smoothstep(0.48, 0.96, sunwardDepth);
        cloud.rgb *= 1.0 - blocked * (0.09 + 0.13 * underside) * direct;
#endif

        float sunward = max(dot(ray, zephCloudSun.xyz), 0.0);
        float solarPhase = sunward * sunward;
        solarPhase *= solarPhase;
        vec3 rimColour = mix(vec3(0.91, 0.77, 0.55), vec3(1.0, 0.45, 0.22), twilight);
        float solarRim = solarPhase * (0.045 + 0.25 * thin) * direct;
        cloud.rgb += source * rimColour * solarRim;
    }

#if ZEPH_EFFECTIVE_CLOUD_TIER >= 3
    if (moonLight > 0.0) {
        float moonward = max(dot(ray, zephCloudMoon.xyz), 0.0);
        float lunarPhase = moonward * moonward;
        float lunarLight = moonLight * (0.08 + lunarPhase * lunarPhase * (0.15 + thin * 0.34));
        cloud.rgb += source * vec3(0.15, 0.24, 0.44) * lunarLight;
    }
#endif
    return cloud;
}
#endif

vec4 zephCloudBody(vec4 source, vec3 ray, float day, float weather, float twilight) {
    vec3 clearTint = mix(vec3(0.18, 0.245, 0.36), vec3(1.08, 1.065, 1.025), day);
    vec3 tint = clearTint;
    if (twilight > 0.0) {
        float sunFacing = zephCloudNormalUp;
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
        sunFacing = zephCloudSunFacing;
#endif
        float golden = smoothstep(-0.08, 0.12, zephCloudSun.w);
        vec3 duskWarm = mix(vec3(0.84, 0.56, 0.48), vec3(1.06, 0.70, 0.49), golden);
        vec3 duskTint = mix(vec3(0.49, 0.45, 0.61), duskWarm, sunFacing);
        // Subtle anti-solar dusk arch tint on cloud undersides at twilight.
        duskTint = mix(duskTint, vec3(0.54, 0.36, 0.50), (1.0 - zephCloudNormalUp) * (1.0 - sunFacing) * 0.35);
        tint = mix(clearTint, duskTint, twilight * 0.63);
    }
    float facet = mix(mix(0.71, 1.035, zephCloudNormalUp), 0.83, weather * 0.58);
    vec4 cloud = vec4(source.rgb * tint * facet, source.a);
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
    cloud = zephCloudRelief(cloud, source.rgb, ray, day, twilight, weather);
#endif
    if (weather > 0.0) {
        float luminance = dot(cloud.rgb, zephLumaWeights);
        vec3 overcast = zephOvercastColour(luminance * mix(0.81, 0.97, zephCloudNormalUp));
        cloud.rgb = mix(cloud.rgb, overcast, weather * (0.92 - 0.16 * weather));
    }
    return cloud;
}
#endif

void main() {
    vec4 source = texture2D(texture, zephCloudTexCoord) * zephCloudVertexColour;
    float distance = length(zephCloudViewPosition);
    float cloudFog = zephFogProgress(distance);
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ((ZEPH_EFFECTIVE_FOG_QUALITY > 0 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0) || (ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 2))
    vec3 ray = vec3(0.0);
    float rayElevation = 0.0;
    if (isEyeInWater == 0) {
#if ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 2
        ray = zephDirectionFromLength(zephCloudViewPosition, distance);
#else
        if (cloudFog > 0.0 && cloudFog < 1.0) ray = zephDirectionFromLength(zephCloudViewPosition, distance);
#endif
#if ZEPH_EFFECTIVE_FOG_QUALITY > 0 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
        if (cloudFog > 0.0 && cloudFog < 1.0) {
#if ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 1
            rayElevation = dot(ray, zephCloudWorldUp);
#else
            rayElevation = dot(ray, zephWorldUpView());
#endif
            cloudFog = zephAirExtinction(cloudFog, rayElevation, rainStrength);
        }
#endif
    }
#endif
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 1
    float cloudDay = zephCloudLightState.x;
    float cloudWeather = zephCloudLightState.y;
    float cloudTwilight = zephCloudLightState.z;
    if (isEyeInWater == 0) {
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 2
        source = zephCloudBody(source, ray, cloudDay, cloudWeather, cloudTwilight);
#else
        source = zephCloudBody(source, vec3(0.0), cloudDay, cloudWeather, cloudTwilight);
#endif
#if ZEPH_EFFECTIVE_CLOUD_TIER >= 3
        source.a *= 1.0 - 0.22 * cloudFog * cloudFog;
#endif
    }
#endif
    if (cloudFog > 0.0) {
        vec3 fogCol;
#if !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END) && ZEPH_EFFECTIVE_PROFILE_TIER > 0 && ZEPH_EFFECTIVE_FOG_QUALITY > 0 && ZEPH_EFFECTIVE_ATMOSPHERE_QUALITY > 0
        if (isEyeInWater == 0) {
#if ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 1
            float day = cloudDay;
            float w = cloudWeather;
            float tw = cloudTwilight;
            vec3 worldUp = zephCloudWorldUp;
            vec3 sunDir = zephCloudSun.xyz;
#else
            vec3 worldUp = zephWorldUpView();
            vec3 sunDir = zephSafeNormalize(sunPosition);
            float sunElev = dot(sunDir, worldUp);
            float day = zephDaylightFromElevation(sunElev);
            float w = zephSaturate(rainStrength);
            float tw = zephClearTwilight(sunElev, w);
#endif
#if ZEPH_EFFECTIVE_CLOUD_QUALITY > 0 && ZEPH_EFFECTIVE_CLOUD_TIER >= 2
            float elev = (cloudFog < 1.0) ? rayElevation : dot(ray, worldUp);
            float sDot = dot(ray, sunDir);
#else
            vec3 fRay = (cloudFog < 1.0) ? ray : zephDirectionFromLength(zephCloudViewPosition, distance);
            float elev = (cloudFog < 1.0) ? rayElevation : dot(fRay, worldUp);
            float sDot = dot(fRay, sunDir);
#endif
            fogCol = zephOpenAirHaze(fogColor, day, w, tw, elev, sDot);
        } else {
            fogCol = zephFogColour(zephCloudViewPosition);
        }
#else
        fogCol = zephFogColour(zephCloudViewPosition);
#endif
        source.rgb = mix(source.rgb, fogCol, cloudFog);
    }
    gl_FragData[0] = vec4(zephSaturate(source.rgb), clamp(source.a, 0.0, 1.0));
}
#endif
