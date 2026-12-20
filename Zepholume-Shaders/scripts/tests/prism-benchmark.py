"""Run matched End or cross-dimension timer queries on the local Intel WGL driver."""
import argparse
import json
from pathlib import Path
import subprocess
import sys

END_WORKLOADS = [
    ("Potato textured sky", "End", "Potato", "gbuffers_skytextured", ["--pattern", "fine", "--albedo", "0.65"]),
    ("Ultra textured sky", "End", "Ultra", "gbuffers_skytextured", ["--pattern", "fine", "--albedo", "0.65"]),
    ("Ultra basic sky", "End", "Ultra", "gbuffers_skybasic", ["--vertex-rgb", "0.06"]),
    ("Ultra fogged terrain", "End", "Ultra", "gbuffers_terrain",
        ["--albedo", "0.64", "--light", "0.48", "--material-id", "10113",
         "--normal", "0", "1", "0", "--fog-start", "0.3", "--fog-end", "1.4"]),
]
CONTROLS = [
    ("Overworld Ultra sky", "Overworld", "Ultra", "gbuffers_skybasic", ["--vertex-rgb", "0.6"]),
    ("Nether Ultra terrain", "Nether", "Ultra", "gbuffers_terrain",
        ["--albedo", "0.64", "--light", "0.48", "--fog-start", "0.3", "--fog-end", "1.4"]),
]


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("source", type=Path)
    cli.add_argument("work", type=Path)
    cli.add_argument("width")
    cli.add_argument("height")
    cli.add_argument("session")
    cli.add_argument("--report", type=Path)
    cli.add_argument("--controls", action="store_true")
    cli.add_argument("--potato-only", action="store_true")
    args = cli.parse_args()
    report = args.report or args.work.parent / "outputs" / f"gpu-timing-{args.session}-{args.width}x{args.height}.json"
    renderer = Path(__file__).with_name("prism-render.py")
    variants = {
        version: json.loads((args.work / f"{version}-variants/index.json").read_text())
        for version in ("1.1.0", "1.1.1-dev.1", "candidate")
    }
    workloads = CONTROLS if args.controls else END_WORKLOADS[:1] if args.potato_only else END_WORKLOADS
    results = {}
    for index, (label, dimension, profile, program, options) in enumerate(workloads, 1):
        target = args.work / f"benchmark-{args.session}-{args.width}x{args.height}-{index}"
        cmd = [sys.executable, str(renderer), "--dimension", dimension, "--program", program,
               "--profile", profile, "--source-root", str(args.source / "shaders"),
               "--variant-root", str(args.work / "candidate-variants"), "--output-dir", str(target),
               "--perspective", "--format", "unorm8", "--size", args.width, "--height", args.height,
               "--fog-color", "0.094", "0.074", "0.094", "--skip-png",
               "--benchmark", str(args.work), "--timing-draws", "12", *options]
        subprocess.run(cmd, check=True, capture_output=False, text=True, timeout=180)
        result = json.loads((target / "result.json").read_text())
        result["versions"] = {
            version: {row["Stage"]: row["ContentHash"] for row in rows if
                      (row["LoaderModel"], row["Dimension"], row["Profile"], row["Program"]) ==
                      ("Iris render-stage model", dimension, profile, program)}
            for version, rows in variants.items()
        }
        results[label] = result
        print(label, result["timing"]["per_draw"], flush=True)
    report.write_text(json.dumps({"scope": "Same-context interleaved GPU timer queries.", "results": results}, indent=2))


if __name__ == "__main__":
    main()
