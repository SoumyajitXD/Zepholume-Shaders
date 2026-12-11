"""Check portable Nether fog purity transition against dev.4 native reference pixels.

Uses the source-bound generated variants and existing native OpenGL fixture. This
covers a flat synthetic full-fog quad, not Minecraft or other GPU drivers.
"""
import argparse
import json
import subprocess
import sys
from pathlib import Path

EXPECTED = {
    0.05: (0.5123511553, 0.0214244723, 0.0208470225, 0.7490196228),
    0.07: (0.5123511553, 0.0299942493, 0.0291858315, 0.7490196228),
    0.09: (0.5093696117, 0.0391609669, 0.0377439260, 0.7490196228),
    0.12: (0.5038809180, 0.0536798835, 0.0508634448, 0.7490196228),
    0.14: (0.5038809180, 0.0626265407, 0.0593407154, 0.7490196228),
}
TOLERANCE = 2e-5


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('variant-root', 'source-root', 'output-dir'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    args.output_dir.mkdir(parents=True, exist_ok=False)
    renderer = Path(__file__).with_name('native-gl-render.py')
    for ratio, expected in EXPECTED.items():
        output = args.output_dir / str(ratio)
        command = [sys.executable, '-B', str(renderer), '--variant-root', str(args.variant_root),
                   '--source-root', str(args.source_root), '--output-dir', str(output),
                   '--profile', 'Ultra', '--dimension', 'Nether', '--program', 'gbuffers_terrain',
                   '--size', '32', '--skip-png', '--fog-start', '0', '--fog-end', '0.1',
                   '--fog-color', '0.5', str(0.5 * ratio), str(0.5 * ratio)]
        subprocess.run(command, check=True, capture_output=True, text=True, timeout=60)
        result = json.loads((output / 'result.json').read_text(encoding='utf8'))
        actual = result['center_rgba_float']
        error = max(abs(a - b) for a, b in zip(actual, expected))
        if not result['finite'] or error > TOLERANCE:
            raise AssertionError(f'ratio={ratio}: expected {expected}, got {actual}; max error={error}')
        print(f'ratio={ratio}: max error={error:.9g}')
    print('PASS: Nether fog purity transition; synthetic native OpenGL, not in-game evidence')


if __name__ == '__main__':
    main()
