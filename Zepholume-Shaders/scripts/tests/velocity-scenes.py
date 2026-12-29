"""Matched V1.1.1/dev.1 WGL readbacks and balanced timer queries; never starts Minecraft."""

import argparse
from array import array
from contextlib import redirect_stdout
import importlib.util
import io
import json
import math
from pathlib import Path
import random
import statistics
import sys
import traceback


PROFILES = ("Potato", "Low", "Balanced", "High", "Ultra")
CASES = {
    "terrain-day": ("Overworld", "terrain", "--material-id 10103 --normal 0 1 0"),
    "terrain-night": ("Overworld", "terrain", "--sun-y -1 --sky-coord 1 --block-coord 0"),
    "cave-lit": ("Overworld", "terrain", "--sky-coord 0 --block-coord .85 --fog-start .3 --fog-end 1.4"),
    "cave-lit-night-exact": ("Overworld", "terrain", "--block-coord .85 --sky-coord .03125 --sun-y -1 --perspective"),
    "foliage": ("Overworld", "terrain", "--material-id 10103 --light .7 --rain .5"),
    "sky-day": ("Overworld", "skybasic", "--sun-y 1"),
    "sky-night": ("Overworld", "skybasic", "--sun-y -1"),
    "sky-twilight-east": ("Overworld", "skybasic", "--sun-y .03 --sun-x 1"),
    "sky-twilight-west": ("Overworld", "skybasic", "--sun-y .03 --sun-x -1"),
    "sky-storm": ("Overworld", "skybasic", "--rain 1 --sun-y .1"),
    "sun-sprite": ("Overworld", "skytextured", "--stage 6"),
    "moon-sprite": ("Overworld", "skytextured", "--stage 7 --sun-y -1"),
    "cloud-day": ("Overworld", "clouds", "--blend"),
    "cloud-storm": ("Overworld", "clouds", "--blend --rain 1 --sun-y -.1"),
    "water-day": ("Overworld", "water", "--material-id 10001 --normal 0 1 0 --blend --sky-coord 1"),
    "water-night": ("Overworld", "water", "--material-id 10001 --normal 0 1 0 --blend --sky-coord 1 --sun-y -1"),
    "water-storm": ("Overworld", "water", "--material-id 10001 --normal 0 1 0 --blend --sky-coord 1 --rain 1 --sun-y .1"),
    "water-backface-night": ("Overworld", "water", "--material-id 10001 --normal 0 -1 0 --blend --sky-coord 1 --sun-y -1"),
    "underwater-near": ("Overworld", "water", "--material-id 10001 --eye-medium 1 --block-coord .9 --depth .5"),
    "underwater-distant": ("Overworld", "water", "--material-id 10001 --eye-medium 1 --block-coord 0 --depth 1 --quad-extent 1 --fog-start 0.05 --fog-end 0.6 --perspective"),
    "ice-night": ("Overworld", "water", "--material-id 10003 --sun-y -1 --block-coord 0 --sky-coord 1 --blend"),
    "rain": ("Overworld", "weather", "--rain 1 --alpha-pattern sparse --blend --sun-y -1"),
    "precipitation-occlusion": ("Overworld", "weather", "--rain 1 --alpha-pattern sparse --blend --weather-depth"),
    "particles-lit": ("Overworld", "textured_lit", "--blend --rain .8"),
    "particles-gradient": ("Overworld", "textured_lit", "--blend --light-gradient --perspective"),
    "particles-unlit": ("Overworld", "textured", "--blend --rain .8"),
    "entity": ("Overworld", "entities", "--entity-color .9 .1 .15 .35"),
    "entity-day-exact": ("Overworld", "entities", "--block-coord .03125 --sky-coord .96875 --perspective"),
    "hand": ("Overworld", "hand", "--sun-y -1 --block-coord .9"),
    "nether-forest": ("Nether", "terrain", "--fog-start .3 --fog-end 1.4 --fog-color .094 .074 .094"),
    "nether-blue-haze": ("Nether", "terrain", "--fog-start .3 --fog-end 1.4 --fog-color .05 .19 .24"),
    "nether-lava": ("Nether", "terrain", "--material-id 10112 --fog-start .3 --fog-end 1.4"),
    "nether-entity": ("Nether", "entities", "--entity-color .8 .15 .1 .2"),
    "end-stone": ("End", "terrain", "--material-id 10113 --light-rgb .85 .44 .76 --fog-start .3 --fog-end 1.4"),
    "end-sky": ("End", "skybasic", "--perspective --quad-offset-y .45"),
    "end-textured-sky": ("End", "skytextured", "--pattern fine --camera-yaw 38 --camera-pitch 15"),
    "end-scene": ("End", "skytextured", "--scene --stage 5"),
}
TIMING_CASES = ("terrain-day", "terrain-night", "cave-lit", "cave-lit-night-exact", "sky-day", "sky-night", "cloud-day", "cloud-storm", "water-day", "water-night", "water-backface-night", "rain", "particles-lit", "particles-gradient", "entity", "entity-day-exact", "nether-forest", "end-stone", "end-sky")


def difference(a, b, size):
    # Native float readbacks are compared directly. SSIM uses the average
    # over non-overlapping 8×8 RGB channel windows and data_range=1.
    if len(a) != len(b) or len(a) != size*size*4:
        raise ValueError("Readback size mismatch")
    if a == b:
        return dict(bit_identical=True, ssim=1.0, psnr_db=None, mae=0.0, p99=0.0,
                    max_rgb=0.0, min_window_ssim=1.0, max_alpha=0.0, passed=True)
    errors = sorted(abs(x-y) for i, (x, y) in enumerate(zip(a, b)) if i % 4 != 3)
    mse = statistics.mean(e*e for e in errors)
    ssim = []
    for y in range(0, size, 8):
        for x in range(0, size, 8):
            for c in range(3):
                indices = [(row*size+col)*4+c for row in range(y, y+8) for col in range(x, x+8)]
                u, v = [a[i] for i in indices], [b[i] for i in indices]
                m, n = statistics.mean(u), statistics.mean(v)
                du, dv = [i-m for i in u], [i-n for i in v]
                cov = statistics.mean(i*j for i, j in zip(du, dv))
                var_u, var_v = statistics.mean(i*i for i in du), statistics.mean(j*j for j in dv)
                ssim.append(((2*m*n+.0001)*(2*cov+.0009))/((m*m+n*n+.0001)*(var_u+var_v+.0009)))
    metrics = dict(bit_identical=a==b, ssim=statistics.mean(ssim), psnr_db=-10*math.log10(mse) if mse else None,
                   mae=statistics.mean(errors), p99=errors[math.ceil(.99*len(errors))-1], max_rgb=errors[-1],
                   min_window_ssim=min(ssim), max_alpha=max(abs(x-y) for x,y in zip(a[3::4], b[3::4])))
    metrics["passed"] = (metrics["ssim"] >= .995 and (mse == 0 or metrics["psnr_db"] >= 40)
                         and metrics["mae"] <= .002 and metrics["p99"] <= .01
                         and metrics["max_alpha"] <= .01)
    return metrics


def images(renderer, output, a, b, size):
    def pixel(values):
        return bytes(round(min(1, max(0,value))*255) for value in values)
    left, right = pixel(a), pixel(b)
    gap = bytearray()
    for i in range(0, len(a), 4):
        error = min(1, 40*max(abs(a[i+c]-b[i+c]) for c in range(3)))
        gap.extend(pixel((error, error, error, 1)))
    renderer.png(output/"difference-x40.png", size, size, gap)
    renderer.png(output/"side-by-side.png", size*3, size, b"".join(
        image[y*size*4:(y+1)*size*4] for y in range(size) for image in (left, right, gap)))


def paired_bootstrap(timing):
    per_round = {}
    for sample in timing["samples"]:
        per_round.setdefault(sample["round"],{})[sample["version"]] = sample["batch_ns"]
    pairs = [(row["1.1.1"], row["candidate"]) for row in per_round.values()]
    def improvement(rows):
        base, candidate = zip(*rows)
        return 100 * (1 - statistics.median(candidate)/statistics.median(base))
    rng = random.Random(11201)
    estimates = sorted(improvement(rng.choices(pairs,k=len(pairs))) for _ in range(2000))
    return {"median_gpu_time_reduction_percent": improvement(pairs),
            "paired_bootstrap_95_percent_interval": [estimates[49], estimates[1949]],
            "resamples": 2000, "seed": 11201}


def run(args):
    spec = importlib.util.spec_from_file_location("renderer", Path(__file__).with_name("prism-render.py"))
    renderer = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(renderer)
    session = renderer.RenderSession(True)
    args.output.mkdir(parents=True, exist_ok=True)
    cases, failures, timings = {}, [], {}
    try:
        for name in (args.cases or (TIMING_CASES if args.timing else CASES)):
            dim, prog, opts = CASES[name]
            for profile in (args.profiles or (("Balanced", "Ultra") if args.timing else PROFILES)):
                key = f"{profile}-{name}"
                target = args.output / key
                target.mkdir(exist_ok=True)
                base = ["--request-33", "--dimension", dim, "--program", "gbuffers_"+prog, "--profile", profile, *opts.split()]
                try:
                    if args.timing:
                        source = args.corpus/"1.1.1" if args.control else args.source
                        variant = "1.1.1-variants" if args.control else "candidate-variants"
                        command = ["--source-root", source/"shaders", "--variant-root", args.corpus/variant, "--output-dir", target,
                                   "--format", "unorm8", "--size", str(args.size), "--timing-draws", "8", "--skip-png", "--benchmark", args.corpus,
                                   "--benchmark-version", "1.1.1", "--all-orders", "--benchmark-warmup-rounds", "10", *base]
                        with redirect_stdout(io.StringIO()):
                            renderer.main(list(map(str, command)), session=session)
                        result = json.loads((target/"result.json").read_text())
                        result["timing"]["paired_comparison"] = paired_bootstrap(result["timing"])
                        timings[key] = result
                        print(key, result["timing"]["per_draw"], flush=True)
                    else:
                        for version, shaders in (("1.1.1", args.corpus/"1.1.1/shaders"), ("candidate", args.source/"shaders")):
                            command = ["--source-root", shaders, "--variant-root", args.corpus/(version+"-variants"), "--output-dir", target/version,
                                       "--size", str(args.size), *base]
                            with redirect_stdout(io.StringIO()):
                                renderer.main(list(map(str, command)), session=session)
                        a, b = (array("f", (target/v/"pixels.rgba32f").read_bytes()) for v in ("1.1.1", "candidate"))
                        metrics = difference(a, b, args.size)
                        images(renderer, target, a, b, args.size)
                        cases[key] = metrics
                        print(key, metrics, flush=True)
                except (Exception, SystemExit):
                    failures.append({"case": key, "error": traceback.format_exc()})
                    print(failures[-1], flush=True)
    finally:
        session.close()
    summary = dict(scope="Synthetic standalone WGL fixtures; RGB float reference, 8x8 SSIM, null PSNR denotes infinity", size=args.size, baseline_only_control=args.control,
                   cases=cases, timings=timings, failures=failures)
    (args.output/"summary.json").write_text(json.dumps(summary, indent=2))
    return bool(failures) or any(not m["passed"] for m in cases.values())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("corpus", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--timing", action="store_true")
    parser.add_argument("--control", action="store_true", help="Time baseline against the identical baseline as a noise control")
    parser.add_argument("--size", type=int, default=64)
    parser.add_argument("--profiles", nargs="+", choices=PROFILES)
    parser.add_argument("--cases", nargs="+", choices=CASES)
    args = parser.parse_args()
    if args.size % 8 or args.size < 32:
        parser.error("size must be at least 32 and a multiple of 8")
    sys.exit(run(args))
