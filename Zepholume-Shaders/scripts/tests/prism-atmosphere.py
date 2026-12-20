"""Synthetic 3.3 readbacks for atmospheric transitions. Run from pack root."""
from contextlib import redirect_stdout
import importlib.util
import io
import json
from pathlib import Path
import sys

work = Path(sys.argv[1])
spec = importlib.util.spec_from_file_location("renderer", Path(__file__).with_name("prism-render.py"))
renderer = importlib.util.module_from_spec(spec)
spec.loader.exec_module(renderer)
session = renderer.RenderSession(True)
rows = {}


def draw(program, options="", dim="Overworld", version="candidate", profile="Ultra"):
    target = work/"atmosphere"/str(len(rows))
    source = Path("shaders") if version == "candidate" else work/version/"shaders"
    args = ["--source-root", str(source), "--variant-root", str(work/(version+"-variants")),
            "--output-dir", str(target), "--request-33", "--skip-png", "--perspective",
            "--program", "gbuffers_"+program, "--dimension", dim, "--profile", profile, *options.split()]
    with redirect_stdout(io.StringIO()):
        renderer.main(args, session=session)
    row = json.loads((target/"result.json").read_text())
    color = row["center_rgba_float"]
    assert row["finite"] and not row["gl_error"] and all(-.0001 <= x <= 1.0001 for x in color)
    rows[" ".join([version, profile, dim, program, options])] = color
    return color


def delta(a, b):
    return max(abs(x-y) for x, y in zip(a, b))


def test():
    clear = [19/255, 15/255, 19/255]
    for profile in ("Potato", "Low", "Balanced", "High", "Ultra"):
        def fan(y, extra="", version="candidate"):
            return draw("skybasic", f"--fog-color .07451 .05882 .07451 --quad-offset-y {y} "+extra,
                        "End", version, profile)[:3]
        samples = [fan(y) for y in range(17)]
        assert delta(fan(16, version="dev2"), clear) > .04
        assert delta(samples[-1], clear) < .0001
        assert max(delta(a, b) for a, b in zip(samples, samples[1:])) < .009
        assert delta(samples[7], fan(7, "--camera-pitch 23 --camera-yaw 63")) < .0001
        assert delta(samples[0], draw("terrain", "--fog-color .07451 .05882 .07451 --fog-start .01 --fog-end .1",
                                      "End", profile=profile)[:3]) < .003
    def stone(g, block=0, version="candidate"):
        return draw("terrain", f"--material-id 10113 --light-rgb .85 {g} .76 --block-coord {block}",
                    "End", version)
    old = stone(.4, version="dev2")
    flash = stone(.4)
    assert flash[0]-flash[1] < .45*(old[0]-old[1])
    assert delta(stone(.4, 1), stone(.4, 1, "dev2")) < .025
    ramp = [stone(i/100) for i in range(40, 86)]
    assert max(delta(a, b) for a, b in zip(ramp, ramp[1:])) < .02
    assert max(draw("terrain", "--material-id 10113 --light 0", "End")[:3]) < .01
    for sun in (-1, 1):
        opts = f"--sun-y {sun} --alpha .75 "
        rain = [draw("weather", opts+f"--rain {x}") for x in (0, .25, .5, .75, 1)]
        assert .38 < rain[-1][3] < rain[0][3] < .76
        assert all(a[3] >= b[3] for a, b in zip(rain, rain[1:]))
        blended = draw("weather", opts+"--rain 1 --blend --weather-depth")
        for c, bg, out in zip(rain[-1], [.03125,.0625,.125,.25], blended):
            assert abs(out-(c*rain[-1][3]+bg*(1-rain[-1][3]))) < .0001
        if sun < 0:
            night = rain[-1]
            assert night[2] < draw("weather", opts+"--rain 1", version="dev2")[2]
        else:
            assert night[3] < rain[-1][3]
    draw("weather", "--alpha 0 --expect-discard")
    for medium in range(3):
        for material in (10001, 10003):
            for normal in ("0 0 0", "0 1 0", "0 0 1"):
                opts = f"--material-id {material} --normal {normal} --eye-medium {medium} --sky-coord 1 --sun-y -1"
                dark, lit = [draw("water", opts+f" --light {v} --block-coord {v}") for v in (0, 1)]
                assert dark[3] == lit[3] and sum(lit[:3]) > sum(dark[:3])
    for sun in (-.16, 0, .18, 1):
        for rain in (0, 1):
            colors = [draw("clouds", f"--rain {rain} --sun-y {sun} --sun-x 1 --triangulation {t}")
                      for t in ("forward", "reverse")]
            assert delta(*colors) < .0001
    for color in (".5 .08 .02", ".02 .3 .4", "0 0 0"):
        ramp = [draw("terrain", f"--fog-color {color} --fog-start 0 --fog-end {end}", "Nether")
                for end in (.0001, .55, .7, 1, 2, 10000)]
        assert all(delta(a, ramp[-1]) >= delta(b, ramp[-1])-.001 for a,b in zip(ramp,ramp[1:]))


try:
    test()
    print(len(rows), "distinct atmosphere fixtures passed")
finally:
    session.close()
    (work/"atmosphere.json").write_text(json.dumps(rows, indent=2))
