"""Validate Dev 1 profile and dimension specialization in hash-bound GLSL."""
import argparse
import json
from pathlib import Path
import runpy


PROFILE_TIERS = {"Potato": 0, "Low": 1, "Balanced": 2, "High": 3, "Ultra": 4}


def check_stage(profile, dimension, program, stage, source):
    tier = PROFILE_TIERS[profile]
    overworld = dimension == "Overworld"
    label = f"{profile}/{dimension}/{program}.{stage}"

    def require(token, expected=True):
        assert (token in source) == expected, f"{label}: unexpected specialization for {token!r}"

    if program == "gbuffers_weather":
        require("zephNormalView", False)
        require("zephApplySceneLighting(", False)
        require("zephMaterialResponse(", False)
        if stage == "fsh":
            require("texture2D(lightmap, zephLightCoord)")
            require("zephWeatherResponse(")
            require("weatherBlend", overworld and tier >= 1)
            require("near * near")
    elif program == "gbuffers_terrain" and stage == "vsh":
        require("zephMoveFoliage(", overworld and tier >= 1)
        require("float gust", overworld and tier >= 2)
        require("movement.y += cos(", overworld and tier >= 3)
        require("movement *= 0.83", overworld and tier >= 4)
    elif program == "gbuffers_water":
        require("zephIsWater", tier >= 1)
        require("zephWaterPhasePosition(", overworld and tier >= 2)
        if stage == "fsh":
            require("float sheen", overworld and tier == 1)
            require("zephWaterRippleNormal(", overworld and tier >= 2)
            require("vec3 sunSpecular", overworld and tier >= 2)
            require("const vec2 crossAxis", overworld and tier >= 3)
            require("const vec2 capillaryAxis", overworld and tier >= 4)
        else:
            require("p.y += sin(", overworld and tier >= 2)
    elif program == "gbuffers_clouds":
        require("zephCloudNormalUp", overworld and tier >= 1)
        require("zephCloudPlanarSun", overworld and tier >= 2)
        if stage == "fsh":
            require("vec3 field = zephCloudField(", overworld and tier >= 2)
            require("vec3 wisps = zephCloudField(", overworld and tier >= 3)
            require("float sunwardDepth", overworld and tier >= 4)
    elif program == "gbuffers_skybasic" and stage == "fsh":
        require("zephSkyDome(", overworld and tier >= 1)
        require("float solarCore", overworld and tier >= 2)
        require("float lunarPath", overworld and tier >= 3)
    elif program == "gbuffers_skytextured":
        require("zephEndSkyViewPosition", dimension == "End" and tier >= 2)
    else:
        return False
    return True


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("variant_root", type=Path)
    parser.add_argument("source_root", type=Path)
    args = parser.parse_args()
    load_variants = runpy.run_path(str(Path(__file__).with_name("native-gl-compile.py")))["load_variants"]
    index, files = load_variants(args.variant_root, args.source_root)
    seen = set()
    checked = {}
    for row in index:
        profile, dimension, program, stage, digest = (
            row[field] for field in ("Profile", "Dimension", "Program", "Stage", "ContentHash")
        )
        # Equivalent mocked GPU labels share their evaluated source.
        context = (profile, dimension, program, stage, row["LoaderModel"], digest)
        if context in seen:
            continue
        seen.add(context)
        source = files[digest.lower()][0].read_text(encoding="utf-8-sig")
        if check_stage(profile, dimension, program, stage, source):
            checked[profile] = checked.get(profile, 0) + 1
    expected_per_profile = 10 * 3 * 2  # targeted stages × dimensions × loader macro models
    assert checked == dict.fromkeys(PROFILE_TIERS, expected_per_profile), checked
    print(json.dumps({"status": "pass", "hashBoundContexts": sum(checked.values()), "byProfile": checked}))


if __name__ == "__main__":
    main()
