"""Contrast authored water irradiance and End sky guards under OpenGL 3.3."""
from contextlib import redirect_stdout
import importlib.util
import io
import json
from pathlib import Path
import sys


def main(source, work, report, renderer):
    spec = importlib.util.spec_from_file_location("prism_renderer", renderer)
    lab = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(lab)
    session = lab.RenderSession(request_33=True)
    results = {}
    try:
        for version in ("1.1.0", "1.1.1-dev.1", "candidate"):
            shaders = source / "shaders" if version == "candidate" else work / version / "shaders"
            for name, dimension, program, options in (
                ("water-unlit", "Overworld", "gbuffers_water", ["--block-coord", "0.1"]),
                ("water-lit", "Overworld", "gbuffers_water", ["--block-coord", "0.9"]),
                ("ice-exposed", "Overworld", "gbuffers_terrain", ["--material-id", "10003", "--sky-coord", "0.98", "--sun-y", "-1"]),
                ("ice-underwater-camera", "Overworld", "gbuffers_terrain", ["--material-id", "10003", "--sky-coord", "0.98", "--sun-y", "-1", "--eye-medium", "1"]),
                ("sky-custom", "End", "gbuffers_skytextured", ["--stage", "5"]),
                ("sky-stars", "End", "gbuffers_skytextured", ["--stage", "3"]),
                ("sky-sun", "End", "gbuffers_skytextured", ["--stage", "6"]),
                ("sky-moon", "End", "gbuffers_skytextured", ["--stage", "7"]),
                ("sky-medium", "End", "gbuffers_skytextured", ["--eye-medium", "1"]),
            ):
                target = work / "prism-light-fixtures" / f"{version}-{name}"
                defaults = ["--eye-medium", "1", "--light", "0.23", "--light-high", "0.90",
                            "--material-id", "10001", "--sky-coord", "0.06",
                            "--fog-start", "0.35", "--fog-end", "2.0"] if name.startswith("water-") else []
                cmd = ["--source-root", str(shaders), "--variant-root", str(work / f"{version}-variants"),
                       "--output-dir", str(target), "--dimension", dimension, "--program", program,
                       "--profile", "Ultra", "--albedo", "0.65", "--skip-png", "--request-33",
                       *defaults, *options]
                with redirect_stdout(io.StringIO()):
                    lab.main(cmd, session=session)
                results[f"{version}-{name}"] = json.loads((target / "result.json").read_text())
        for version in ("1.1.0","1.1.1-dev.1","candidate"):
            dark = results[f"{version}-water-unlit"]["center_rgba_float"]
            lit = results[f"{version}-water-lit"]["center_rgba_float"]
            assert min(l-b for l,b in zip(lit[:3],dark[:3])) > 0.1, (version,lit,dark)
        for name in ("sky-stars","sky-sun","sky-moon","sky-medium"):
            color = results[f"candidate-{name}"]["center_rgba_float"]
            assert max(abs(value - 166/255) for value in color[:3]) < 2e-6, (name,color)
        assert results["candidate-sky-custom"]["center_rgba_float"][0] < 166/255 - 0.2
        report.write_text(json.dumps({"cases":results,"checks":{"lightmap_cell_response":True,
             "guarded_sky_color_preserved":True,"custom_sky_uses_atmosphere":True}},indent=2))
    finally:
        session.close()


if __name__ == "__main__":
    main(*map(Path,sys.argv[1:]))
