"""Run from the pack directory with a generated corpus and archived Dev.2."""
import json
from pathlib import Path
import importlib.util
import sys

CASES = {
    "Terrain": "terrain",
    "Foliage": "terrain --material-id 10103",
    "Water": "water --material-id 10001 --blend --sky-coord 1 --normal 0 1 0",
    "Ice": "water --material-id 10003 --blend --sky-coord 1 --block-coord 0 --sun-y -1",
    "Clouds": "clouds --blend",
    "Weather": "weather --alpha-pattern sparse --rain 1 --blend --sun-y -1",
    "Lit": "textured_lit --rain 1 --blend",
    "Unlit": "textured --rain 1 --blend",
    "EndCube": "skytextured --pattern broad",
    "EndFan": "skybasic --quad-offset-y 8",
    "EndStone": "terrain --material-id 10113 --light-rgb .85 .44 .76 --fog-start .3 --fog-end 1.4",
    "NetherFog": "terrain --fog-start .3 --fog-end 1.4",
    "NetherLava": "terrain --material-id 10112 --fog-start .3 --fog-end 1.4",
    "Glass": "water --material-id 10002 --blend",
    "Dome": "skybasic",
}


def main():
    root, output = map(Path, sys.argv[1:3])
    use_all_orders = "--all-orders" in sys.argv[3:]
    cases = [name for name in sys.argv[3:] if name != "--all-orders"] or CASES
    script = Path(__file__).with_name("prism-render.py")
    spec = importlib.util.spec_from_file_location("renderer", script)
    renderer = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(renderer)
    session = renderer.RenderSession(True)
    try:
        run(root, output, renderer, session, cases, use_all_orders)
    finally:
        session.close()


def run(root, output, renderer, session, cases, use_all_orders):
    output.mkdir()
    for name in cases:
        dimension = next((d for d in ("End", "Nether") if name.startswith(d)), "Overworld")
        args = ["--dimension", dimension, "--profile", "Ultra", "--program",
                *("gbuffers_" + CASES[name]).split(), "--source-root", "shaders",
                "--variant-root", root/"candidate-variants", "--output-dir", output/name,
                "--request-33", "--perspective", "--format", "unorm8", "--size", "512", "--height", "512",
                "--fog-color", ".0745", ".0588", ".0745", "--skip-png", "--benchmark", root,
                "--prism-matrix", "--timing-draws", "8"]
        if use_all_orders:
            args.append("--all-orders")
        renderer.main(list(map(str, args)), session=session)
        data = json.loads((output/name/"result.json").read_text())
        print(name, data["timing"]["per_draw"], flush=True)


if __name__ == "__main__":
    main()
