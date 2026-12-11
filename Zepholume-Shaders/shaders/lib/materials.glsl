#ifndef ZEPHO_MATERIALS_GLSL
#define ZEPHO_MATERIALS_GLSL

#if defined(ZEPH_TERRAIN_PROGRAM) && ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0 && !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
vec3 zephTerrainMaterialResponse(vec3 lit, vec3 lightmapped, vec3 normal, vec3 viewRay, vec3 sunDir, float facingSun, float normalUp, float skyWeight, float solarWeight, float material) {
    float upper = max(normalUp, 0.0);
    if (material <= 10103.0 || material == 10111.0) {
        float wrap = zephSaturate(0.52 - 0.48 * facingSun);
        float thickness = material == 10103.0 ? 0.68 : (material == 10111.0 ? 0.85 : 1.0);
        vec3 leafTransmission = material == 10111.0 ? vec3(0.40, 0.42, 0.17) : vec3(0.36, 0.41, 0.19);
#if ZEPH_EFFECTIVE_MATERIAL_QUALITY >= 2
        float viewLenSq = dot(viewRay, viewRay);
        if (solarWeight > 0.0 && viewLenSq > 0.000001) {
            vec3 eyeDir = viewRay * inversesqrt(viewLenSq);
            float forwardScatter = max(dot(eyeDir, -sunDir), 0.0);
            wrap = mix(wrap, zephSaturate(wrap + 0.35 * forwardScatter * forwardScatter), 0.5);
        }
#endif
        // Preserve biome tint. Gate night underside tinting so leaves do not glow green at night.
        vec3 transmitted = leafTransmission * (solarWeight * wrap * thickness);
        vec3 skylit = vec3(0.017, 0.051, 0.024) * ((1.0 - upper) * mix(0.15, 1.0, zephSaturate(solarWeight * 2.0)));
        return lit + lightmapped * ((transmitted + skylit) * skyWeight);
    }
    if (material == 10104.0) return lit * (1.0 + 0.05 * upper * skyWeight);
    if (material == 10105.0) return lit * mix(vec3(1.0), vec3(1.11, 1.045, 0.95), solarWeight * skyWeight);
    if (material == 10106.0) {
        vec3 stone = lit * (1.0 - 0.045 * (1.0 - upper) * skyWeight);
#if ZEPH_EFFECTIVE_MATERIAL_QUALITY >= 2
        float viewLenSq = dot(viewRay, viewRay);
        if (solarWeight > 0.0 && viewLenSq > 0.000001 && viewLenSq < 4096.0) {
            vec3 eyeDir = viewRay * inversesqrt(viewLenSq);
            float rim = 1.0 - clamp(abs(dot(normal, eyeDir)), 0.0, 1.0);
            stone *= 1.0 + rim * rim * rim * (0.07 * solarWeight * skyWeight);
        }
#endif
        return stone;
    }
    if (material == 10107.0) return lit * mix(vec3(1.0), vec3(1.09, 1.062, 1.015), upper * skyWeight * mix(0.25, 1.0, zephSaturate(solarWeight * 2.0)));
    if (material == 10108.0) return lit * mix(vec3(0.93, 0.96, 1.04), vec3(1.0), max(facingSun, 0.0) * solarWeight * skyWeight);
#if ZEPH_EFFECTIVE_MATERIAL_QUALITY >= 2
    if (material == 10109.0 && facingSun > 0.0 && solarWeight > 0.0) {
        float viewDistanceSquared = dot(viewRay, viewRay);
        if (viewDistanceSquared < 4096.0 && viewDistanceSquared > 0.000001) {
            vec3 eyeDir = viewRay * inversesqrt(viewDistanceSquared);
            float lobe = max(dot(reflect(-sunDir, normal), eyeDir), 0.0);
            lobe *= lobe;
            lobe *= lobe;
            lobe *= lobe;
            lobe *= lobe;
            float detail = 1.0 - smoothstep(576.0, 4096.0, viewDistanceSquared);
            return lit + lightmapped * (0.45 * lobe * detail * facingSun * solarWeight * skyWeight);
        }
    }
#endif
    return lit;
}
#endif

#endif
