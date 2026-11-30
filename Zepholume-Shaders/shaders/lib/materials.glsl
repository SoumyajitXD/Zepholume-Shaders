#ifndef ZEPHO_MATERIALS_GLSL
#define ZEPHO_MATERIALS_GLSL

#if defined(ZEPH_TERRAIN_PROGRAM) && ZEPH_EFFECTIVE_MATERIAL_QUALITY > 0 && !defined(ZEPH_DIM_NETHER) && !defined(ZEPH_DIM_END)
vec3 zephTerrainMaterialResponse(vec3 lit, vec3 lightmapped, vec3 normal, vec3 viewRay, vec3 sunDir, float facingSun, float normalUp, float skyWeight, float solarWeight, float material) {
    float upper = max(normalUp, 0.0);
    if (material <= 10103.0 || material == 10111.0) {
        float wrap = zephSaturate(0.52 - 0.48 * facingSun);
        float thickness = material == 10103.0 ? 0.68 : 1.0;
        vec3 transmitted = vec3(0.34, 0.50, 0.14) * (solarWeight * wrap * thickness);
        vec3 skylit = vec3(0.012, 0.065, 0.014) * (1.0 - upper);
        return lit + lightmapped * ((transmitted + skylit) * skyWeight);
    }
    if (material == 10104.0) return lit * (1.0 + 0.08 * upper * skyWeight);
    if (material == 10105.0) return lit * mix(vec3(1.0), vec3(1.11, 1.045, 0.95), solarWeight * skyWeight);
    if (material == 10106.0) return lit * (1.0 - 0.045 * (1.0 - upper) * skyWeight);
    if (material == 10107.0) return lit * mix(vec3(1.0), vec3(1.09, 1.062, 1.015), upper * skyWeight);
    if (material == 10108.0) return mix(lit, max(lit, lightmapped), skyWeight * 0.60);
#if ZEPH_EFFECTIVE_MATERIAL_QUALITY >= 2
    if (material == 10109.0 && facingSun > 0.0 && solarWeight > 0.0) {
        float viewDistanceSquared = dot(viewRay, viewRay);
        if (viewDistanceSquared < 4096.0 && viewDistanceSquared > 0.000001) {
            vec3 eyeDir = viewRay * inversesqrt(viewDistanceSquared);
            float lobe = max(dot(reflect(-sunDir, normal), eyeDir), 0.0);
            lobe *= lobe;
            lobe *= lobe;
            lobe *= lobe;
            float detail = 1.0 - smoothstep(576.0, 4096.0, viewDistanceSquared);
            return lit + lightmapped * (0.42 * lobe * detail * facingSun * solarWeight * skyWeight);
        }
    }
#endif
    return lit;
}
#endif

#endif
