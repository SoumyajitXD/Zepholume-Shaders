"""Native synthetic pixel comparison against frozen dev.3, with A/A and mutation controls."""
import argparse
import json
import math
import struct
import subprocess
import sys
from pathlib import Path

RENDERER = Path(__file__).with_name('native-gl-render.py')
PROFILES = ('Potato', 'Low', 'Balanced', 'High', 'Ultra')
CASES = (
    ('Overworld', 'gbuffers_terrain', ('--sun-y', '1')),
    ('Overworld', 'gbuffers_terrain', ('--sun-y', '-0.2', '--sky-coord', '0.1')),
    ('Overworld', 'gbuffers_terrain', ('--sun-y', '0.05', '--rain', '0.7', '--material-id', '10111')),
    ('Overworld', 'gbuffers_water', ('--water', '--sun-y', '0.2')),
    ('Overworld', 'gbuffers_water', ('--water', '--underwater')),
    ('Overworld', 'gbuffers_skybasic', ('--sun-y', '0.1')),
    ('Overworld', 'gbuffers_clouds', ('--sun-y', '0.1')),
    ('Overworld', 'gbuffers_weather', ('--rain', '1', '--blend')),
    ('Overworld', 'gbuffers_hand', ()),
    ('Overworld', 'gbuffers_entities', ()),
    ('Nether', 'gbuffers_terrain', ()),
    ('Nether', 'gbuffers_water', ()),
)

def draw(args, base, out, profile, dimension, program, extra):
    variants = args.baseline_variants if base else args.candidate_variants
    source = args.baseline_source if base else args.candidate_source
    cmd = [sys.executable, '-B', str(RENDERER), '--variant-root', str(variants),
           '--source-root', str(source), '--output-dir', str(out), '--profile', profile,
           '--dimension', dimension, '--program', program, '--size', '32', '--skip-png', *extra]
    done = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
    if done.returncode:
        raise RuntimeError(f'{profile}/{dimension}/{program}: {done.stdout}\n{done.stderr}')
    raw = (out / 'pixels.rgba32f').read_bytes()
    return struct.unpack('<' + 'f' * (len(raw) // 4), raw)

def metrics(a, b):
    if len(a) != len(b) or len(a) % 4 or not all(map(math.isfinite, (*a, *b))):
        raise ValueError('Invalid readback')
    errors = [abs(x-y) for x, y in zip(a, b)]
    s = sorted(errors)
    return dict(max_abs=max(errors), mean_abs=sum(errors)/len(errors),
                rmse=math.sqrt(sum(x*x for x in errors)/len(errors)),
                p99_abs=s[math.ceil(.99*len(s))-1],
                changed_pixels=sum(any(errors[i+j] != 0 for j in range(4)) for i in range(0,len(errors),4)),
                alpha_max_abs=max(errors[3::4]))

def main():
    p = argparse.ArgumentParser(description=__doc__)
    for name in ('baseline-source', 'baseline-variants', 'candidate-source', 'candidate-variants', 'output'):
        p.add_argument('--'+name, type=Path, required=True)
    args = p.parse_args()
    args.output.mkdir(parents=True, exist_ok=False)
    results = []
    for profile in PROFILES:
        for i, (dim, program, extra) in enumerate(CASES):
            name = f'{profile}-{i:02d}-{dim}-{program}'
            ref = draw(args, True, args.output / name / 'baseline', profile, dim, program, extra)
            cand = draw(args, False, args.output / name / 'candidate', profile, dim, program, extra)
            result = dict(case=name, comparison=metrics(ref, cand))
            results.append(result)
            print(name, result['comparison']['max_abs'], flush=True)
    a = draw(args, True, args.output / 'aa-control', 'Ultra', 'Overworld', 'gbuffers_terrain', ('--sun-y','1'))
    original = struct.unpack('<' + 'f' * (len((args.output / 'Ultra-00-Overworld-gbuffers_terrain' / 'baseline' / 'pixels.rgba32f').read_bytes()) // 4), (args.output / 'Ultra-00-Overworld-gbuffers_terrain' / 'baseline' / 'pixels.rgba32f').read_bytes())
    aa = metrics(original, a)
    mutated = list(original); mutated[0] += 1/255
    negative = metrics(original, mutated)
    report = dict(scope='Synthetic fixed quad and RGBA32F readback; not Minecraft or full feature coverage', tolerance=0,
                  aa=aa, negative_control=negative, cases=results)
    (args.output / 'summary.json').write_text(json.dumps(report, indent=2)+'\n', encoding='utf-8')
    if aa['max_abs'] != 0 or negative['changed_pixels'] != 1 or any(x['comparison']['max_abs'] != 0 for x in results):
        raise SystemExit('FAIL: exact equivalence, A/A or negative control')
    print(f'PASS: {len(results)} exact pixel fixtures; A/A exact; one-channel 1/255 mutation detected')

if __name__ == '__main__':
    main()
