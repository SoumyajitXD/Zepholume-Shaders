"""Regression fixtures for the native End flash through the Prism WGL renderer."""
import argparse
import importlib.util
import json
import math
from pathlib import Path
from struct import iter_unpack
import sys

from PIL import Image

sys.dont_write_bytecode = True
RENDERER = Path(__file__).with_name("prism-render.py")
spec = importlib.util.spec_from_file_location("prism_render", RENDERER)
render = importlib.util.module_from_spec(spec)
spec.loader.exec_module(render)
CLEAR = (0.03125, 0.0625, 0.125)
SIDE = 96
PARTIAL_ALPHA = 128 / 255


def compare(source, corpus, target, client_jar):
    target.mkdir(parents=True, exist_ok=True)
    session = render.RenderSession(True)
    evidence = []

    def run(label, intensity, *, profile="Ultra", version="candidate", extra=()):
        output = target / label
        shader_root = source / "shaders" if version == "candidate" else corpus / version / "shaders"
        render.main(["--dimension", "End", "--program", "gbuffers_skytextured",
                     "--profile", profile, "--source-root", str(shader_root),
                     "--variant-root", str(corpus / (version + "-variants")),
                     "--output-dir", str(output), "--size", str(SIDE),
                     "--fog-color", "0.094", "0.074", "0.094",
                     "--end-flash", str(intensity), *extra], session)
        pixels = list(iter_unpack("<4f", (output / "pixels.rgba32f").read_bytes()))
        assert all(math.isfinite(value) for pixel in pixels for value in pixel), label
        center = pixels[SIDE // 2 * SIDE + SIDE // 2][:3]
        edge = pixels[SIDE // 2 * SIDE + SIDE // 8][:3]
        evidence.append(dict(case=label, version=version, profile=profile, intensity=intensity,
                             center=center, edge=edge))
        return center, edge, max(abs(c - ref) for p in pixels for c, ref in zip(p, CLEAR))

    def close(a, b):
        return max(abs(x - y) for x, y in zip(a, b)) < 2e-6

    try:
        asset = ("--flash-client-jar", str(client_jar))
        before, dev3_edge, _ = run("dev3-native", 1, version="1.1.1-dev.3", extra=asset)
        assert not close(dev3_edge, CLEAR)
        for profile in ("Potato", "Low", "Balanced", "High", "Ultra"):
            center, edge, _ = run(f"{profile}-native", 1, profile=profile, extra=asset)
            assert close(edge, CLEAR), (profile, edge)
            assert close(center, tuple(bg + rgb / 255 for bg, rgb in zip(CLEAR, (123, 91, 147))))
        for intensity in (0, 1e-6, 0.5, 1):
            for alpha in (0, 1 / 255, 0.5, 1):
                center, _, delta = run(f"blend-{intensity}-{alpha}", intensity,
                                       extra=("--alpha", str(alpha), "--albedo", "1",
                                              *(("--expect-discard",) if not intensity or not alpha else ())))
                contribution = (round(255 * alpha) / 255) * intensity**2
                assert close(center, tuple(bg + contribution for bg in CLEAR))
                if contribution == 0:
                    assert delta == 0
        for pitch, yaw in ((35, 90), (-80, 178)):
            center, edge, _ = run(f"linear-{pitch}-{yaw}", 0.5,
                                  extra=(*asset, "--flash-linear", "--camera-pitch", str(pitch),
                                         "--camera-yaw", str(yaw)))
            assert close(edge, CLEAR) and all(c > bg for c, bg in zip(center, CLEAR))
        comparison = Image.new("RGB", (SIDE * 2, SIDE))
        for x, case in enumerate(("dev3-native", "Ultra-native")):
            with Image.open(target / case / "render.png") as image:
                comparison.paste(image.convert("RGB"), (x * SIDE, 0))
        comparison.resize((576, 288)).save(target / "Dev3-vs-Dev4.jpg", quality=95)
        (target / "summary.json").write_text(json.dumps({"passed": len(evidence), "cases": evidence},
                                                       indent=2))
    finally:
        session.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for argument in ("source", "corpus", "target", "client_jar"):
        parser.add_argument(argument, type=Path)
    compare(**vars(parser.parse_args()))
