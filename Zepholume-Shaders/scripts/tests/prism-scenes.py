"""Matched synthetic readbacks for Operation Prism, without starting Minecraft."""
from array import array
from contextlib import redirect_stdout
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import traceback
import sys

VERSIONS = ("1.1.0", "1.1.1-dev.1", "candidate")
PROFILES = ("Potato", "Low", "Balanced", "High", "Ultra")


def run(source, work, report, renderer):
    spec = importlib.util.spec_from_file_location("prism_render", renderer)
    probe = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(probe)
    session = probe.RenderSession(request_33=True)
    try:
        return draw_matrix(source, work, report, probe, session)
    finally:
        session.close()


def draw_matrix(source, work, report, renderer, session):
    root = work / "prism-scenes-batch"
    root.mkdir(exist_ok=True)
    rows = {}
    file_data = {}
    failures = []
    base = ["--fog-color", "0.094", "0.074", "0.094", "--size", "64", "--request-33"]

    def draw(version, name, profile="Ultra", dimension="End", program="gbuffers_skytextured", options=()):
        stem = f"{version}-{name}"
        target = root / stem
        shaders = source / "shaders" if version == "candidate" else work / version / "shaders"
        cmd = ["--source-root", str(shaders), "--variant-root",
               str(work / f"{version}-variants"), "--output-dir", str(target), "--skip-png",
               "--program", program, "--profile", profile, "--dimension", dimension, *base, *options]
        try:
            with redirect_stdout(io.StringIO()):
                renderer.main(cmd, session=session)
        except (Exception, SystemExit):
            failures.append({"name": stem, "error": traceback.format_exc()})
            return
        row = json.loads((target / "result.json").read_text())
        data = (target / "pixels.rgba32f").read_bytes()
        row["pixel_sha256"] = hashlib.sha256(data).hexdigest()
        rows[stem] = row
        file_data[stem] = array("f", data)

    dev3 = "1.1.1-dev.3"
    versions = (*VERSIONS, dev3) if (work / f"{dev3}-variants/index.json").is_file() else VERSIONS
    for version in versions:
        for profile in PROFILES:
            for name, opts in (
                ("black", ["--albedo", "0"]),
                ("gray", ["--albedo", "0.5"]),
                ("white", ["--albedo", "1"]),
                ("pattern", ["--pattern", "fine"]),
                ("rotated", ["--pattern", "fine", "--perspective", "--camera-pitch", "15", "--camera-yaw", "38"]),
                ("scene", ["--scene", "--stage", "5"]),
                ("absent-scene", ["--scene", "--skip-draw"]),
            ):
                draw(version, f"{profile}-{name}", profile, options=opts)
            draw(version, f"{profile}-basic-horizon", profile, program="gbuffers_skybasic", options=["--perspective"])
            draw(version, f"{profile}-terrain-horizon", profile, program="gbuffers_terrain",
                 options=["--perspective", "--fog-start", "0.1", "--fog-end", "0.2"])
        draw(version, "empty", options=["--skip-draw"])
        for name, options in (("quantized", ["--format", "unorm8"]),
                              ("quantized-repeat", ["--format", "unorm8"]),
                              ("quantized-no-dither", ["--format", "unorm8", "--no-pack-dither"])):
            draw(version, name, options=["--perspective", "--quad-offset-y", "0.45", *options])
        for dimension in ("Overworld", "Nether"):
            for program in ("gbuffers_terrain", "gbuffers_skybasic", "gbuffers_entities", "gbuffers_weather",
                            "gbuffers_clouds", "gbuffers_water", "gbuffers_textured_lit"):
                opts = {
                    "gbuffers_terrain": ["--fog-start", "0.3", "--fog-end", "1.4"],
                    "gbuffers_weather": ["--alpha-pattern", "sparse"],
                    "gbuffers_water": ["--material-id", "10001", "--eye-medium", "1", "--block-coord", "0.9"],
                }.get(program, [])
                draw(version, f"{dimension}-{program}", dimension=dimension, program=program,
                     options=opts)
        for name, material, medium, block, program in (
            ("ice", "10003", "0", "0", "gbuffers_terrain"),
            ("ice-wet", "10003", "1", "0", "gbuffers_terrain"),
            ("ice-translucent", "10003", "0", "0", "gbuffers_water"),
            ("local-dark", "10001", "1", "0", "gbuffers_water"),
            ("local-lit", "10001", "1", "0.9", "gbuffers_water"),
            ("emissive", "10110", "0", "0", "gbuffers_terrain"),
        ):
            draw(version, name, dimension="Overworld", program=program,
                 options=["--material-id", material, "--eye-medium", medium, "--block-coord", block])
        draw(version, "end-entity", program="gbuffers_entities",
             options=["--entity-color", "0.9", "0.1", "0.15", "0.35"])
        draw(version, "sun", dimension="Overworld", options=["--stage", "6"])
        draw(version, "moon", dimension="Overworld", options=["--stage", "7"])
        print("Rendered", version, len(rows), "cases so far", flush=True)

    def max_rgb(a, b):
        return max(abs(x-y) for index, (x,y) in enumerate(zip(file_data[a], file_data[b])) if index % 4 != 3)

    checks = {}
    if not failures:
        if dev3 in versions:
            candidate_pixels = {name.removeprefix("candidate-"): pixels
                                for name, pixels in file_data.items() if name.startswith("candidate-")}
            for name, pixels in candidate_pixels.items():
                assert pixels == file_data[f"{dev3}-{name}"], (dev3, name)
            checks["dev3_bit_identical_scenes"] = len(candidate_pixels)
        for profile in PROFILES:
            prefix = f"candidate-{profile}-"
            texture_delta = max_rgb(prefix+"black", prefix+"white")
            assert texture_delta <= 0.012001, (profile, texture_delta)
            alpha = rows[prefix+"gray"]["center_rgba_float"][3]
            assert abs(alpha - 191/255) < 2e-6, (profile, alpha)
            sky = rows[prefix+"basic-horizon"]["center_rgba_float"]
            terrain = rows[prefix+"terrain-horizon"]["center_rgba_float"]
            seam = max(abs(x-y) for x,y in zip(sky[:3], terrain[:3]))
            assert seam <= 0.003, (profile, seam)
            with_sky = rows[prefix+"scene"]["scene"]
            absent = rows[prefix+"absent-scene"]["scene"]
            assert with_sky["sky_depth"] == absent["sky_depth"] == [1.0]
            assert with_sky["terrain"] == absent["terrain"]
            for surface in ("portal", "gateway"):
                assert with_sky[surface]["after"] == absent[surface]["after"]
            checks[profile] = {"texture_rgb_peak_delta": texture_delta, "alpha": alpha,
                               "center_horizon_rgb_peak_delta": seam}
        assert file_data["candidate-quantized"] == file_data["candidate-quantized-repeat"]
        assert file_data["candidate-quantized"] != file_data["candidate-quantized-no-dither"]
        checks["quantized_repeat_bit_identical"] = True
        checks["quantized_dither_changes_pixels"] = True
        for stem in [s.removeprefix("candidate-") for s in rows if s.startswith(("candidate-Overworld", "candidate-Nether"))
                     or s in ("candidate-sun", "candidate-moon")]:
            # Dev.3 explicitly retunes these four controls. Lock sign, peak
            # magnitude and alpha separately, retaining exact other controls.
            bounds = {"Overworld-gbuffers_clouds": (.015, .040),
                      "Overworld-gbuffers_water": (-.004, .004),
                      "Nether-gbuffers_entities": (.005, .012),
                      "Nether-gbuffers_terrain": (-.010, .030)}
            new, prior = file_data["candidate-"+stem], file_data["1.1.1-dev.1-"+stem]
            if stem in bounds:
                low, high = bounds[stem]
                assert new[3::4] == prior[3::4] and new != prior, stem
                assert all(low <= a-b <= high for i, (a,b) in enumerate(zip(new, prior)) if i%4 != 3), stem
                checks[stem] = max_rgb("candidate-"+stem, "1.1.1-dev.1-"+stem)
            else:
                assert new == prior, stem
        checks["untouched_controls_pixel_identical"] = True
    payload = {"scope": "Synthetic WGL draws. Portal, gateway, particle and dragon-radiance primitives are compositing stand-ins.",
               "case_count": len(rows), "failures": failures, "checks": checks, "cases": rows}
    report.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    return bool(failures)


if __name__ == "__main__":
    sys.exit(run(*map(Path, sys.argv[1:])))
