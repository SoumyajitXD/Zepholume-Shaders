"""Check the dedicated precipitation pair on native OpenGL with synthetic inputs."""

import argparse
import json
from pathlib import Path
import statistics
import subprocess
import sys


PROFILES = ("Potato", "Low", "Balanced", "High", "Ultra")
RENDERER = Path(__file__).with_name("native-gl-render.py")


def draw(fixtures, name, shader_source, variants, profile, dimension="Overworld",
         program="gbuffers_weather", extra=()):
    output = fixtures / name
    command = [
        sys.executable, "-B", str(RENDERER), "--variant-root", str(variants),
        "--source-root", str(shader_source), "--output-dir", str(output),
        "--program", program, "--profile", profile, "--dimension", dimension,
        "--sun-y", "0.21", "--sun-z", "0.97", "--sky-coord", "0.88",
        "--block-coord", "0.15", "--skip-png", *extra,
    ]
    subprocess.run(command, check=True, capture_output=True, text=True, timeout=45)
    return json.loads((output / "result.json").read_text(encoding="utf-8"))


def same(a, b, error=0.001):
    return all(abs(x - y) <= error for x, y in zip(a, b, strict=True))


def review_fixtures(args):
    rows = {}

    def check(name, profile, **options):
        row = draw(args.output, name, args.source_root, args.variant_root, profile, **options)
        pixel = row["center_rgba_float"]
        if not row["finite"] or not all(0.0 <= channel <= 1.0 for channel in pixel):
            raise AssertionError(f"{name}: invalid weather RGBA {pixel}")
        rows[name] = pixel
        return pixel

    for profile in PROFILES:
        colors = [
            check(f"{profile}-rain-{step}", profile, extra=("--rain", rain))[:3]
            for step, rain in enumerate(("0", "0.5", "1"))
        ]
        if profile == "Potato":
            if not same(colors[0], colors[1]) or not same(colors[1], colors[2]):
                raise AssertionError(f"{profile}: weather palette should compile out")
        elif not all(clear > shower > storm for clear, shower, storm in zip(*colors, strict=True)):
            raise AssertionError(f"{profile}: rain-strength response should darken continuously")

    for index, alpha in enumerate((0.0, 0.375, 1.0)):
        extra = ("--alpha", str(alpha), "--rain", "1")
        if alpha == 0.0:
            extra = (*extra, "--expect-discard")
        pixel = check(f"Alpha-{index}", "Ultra", extra=extra)
        if alpha == 0.0:
            # dev.2 discards transparent precipitation texels early, leaving the
            # FBO clear colour (0.03125, 0.0625, 0.125, 0.25) untouched.
            if not same(pixel, (0.03125, 0.0625, 0.125, 0.25), error=1e-5):
                raise AssertionError(f"Transparent weather texel was not discarded: {pixel}")
        elif abs(pixel[3] - round(255 * alpha) / 255) > 1e-5:
            raise AssertionError(f"Weather alpha changed: {alpha} -> {pixel[3]}")

    pixel = check("No-light", "Ultra", extra=("--light", "0", "--rain", "1"))
    if pixel[:3] != [0.0, 0.0, 0.0]:
        raise AssertionError(f"Weather added light over a black lightmap: {pixel}")

    for dimension in ("Nether", "End"):
        clear = check(f"{dimension}-clear", "Ultra", dimension=dimension)
        storm = check(f"{dimension}-storm", "Ultra", dimension=dimension, extra=("--rain", "1"))
        if not same(clear, storm):
            raise AssertionError(f"{dimension}: retained Overworld precipitation tint")

    fog = ("--rain", "1", "--fog-start", "0.1", "--fog-end", "0.2")
    weather = check("Weather-fog-endpoint", "Ultra", extra=fog)
    terrain = check("Terrain-fog-endpoint", "Ultra", program="gbuffers_terrain", extra=fog)
    if not same(weather[:3], terrain[:3]):
        raise AssertionError(f"Weather and terrain diverge at the open-air fog endpoint: {weather}, {terrain}")
    for medium in ("2", "3"):
        pixel = check(f"Medium-{medium}", "Ultra", extra=(*fog, "--eye-medium", medium))
        if not same(pixel[:3], (0.2, 0.3, 0.4)):
            raise AssertionError(f"Weather modified loader fog in medium {medium}: {pixel}")

    return rows


def compare_timings(args):
    order = "CTTCCTTC"
    profiles = ("Ultra",)
    cases = []
    for profile in profiles:
        for series in ("aa", "ab"):
            runs = []
            for index, group in enumerate(order):
                candidate = series == "ab" and group == "T"
                source = args.source_root if candidate else args.baseline_source
                variants = args.variant_root if candidate else args.baseline_variants
                row = draw(
                    args.output, f"{profile}-{series}-{index}-{group}", source, variants, profile,
                    extra=("--rain", "1", "--size", "256", "--timing-draws", "32"),
                )
                runs.append({"group": group, "candidate": candidate, "timing": row["timing"],
                             "shader": row["variant"], "driver": row["driver"]})
            control, treatment = (
                [row["timing"]["median_ms"] for row in runs if row["group"] == label]
                for label in "CT"
            )
            result = {
                "profile": profile, "series": series, "order": order, "runs": runs,
                "control_median_ms": statistics.median(control),
                "treatment_median_ms": statistics.median(treatment),
                "change_percent": 100.0 * (statistics.median(treatment) / statistics.median(control) - 1.0),
                "group_ranges_overlap": max(min(control), min(treatment)) <= min(max(control), max(treatment)),
            }
            cases.append(result)
    return cases


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("source-root", "variant-root", "output"):
        parser.add_argument(f"--{name}", type=Path, required=True)
    parser.add_argument("--baseline-source", type=Path)
    parser.add_argument("--baseline-variants", type=Path)
    args = parser.parse_args()
    if bool(args.baseline_source) != bool(args.baseline_variants):
        parser.error("supply both baseline paths to enable matched GPU timer queries")
    args.output.mkdir()
    report = {
        "scope": "Synthetic precipitation pair, no loader or Minecraft. "
                 "Uniform one-texel textures, blending/depth disabled, draws timed together.",
        "readbacks": review_fixtures(args),
    }
    if args.baseline_source:
        report["timings"] = compare_timings(args)
    (args.output / "summary.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"Native weather pixel fixtures passed: {len(report['readbacks'])}")


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as error:
        raise SystemExit(f"{error.stdout}{error.stderr}") from error
