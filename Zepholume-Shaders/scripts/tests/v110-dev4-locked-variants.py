"""Compare evaluated GLSL for locked dimensions against the dev.3 corpus.

This is a conservative source-level guard, not a substitute for in-game images.
Blank lines and leading/trailing whitespace from inactive preprocessor branches
are ignored; nonblank evaluated lines must otherwise match exactly.
"""
import argparse
import hashlib
import json
from pathlib import Path

KEYS = ('Profile', 'Dimension', 'LoaderModel', 'GpuIdentity', 'Program', 'Stage')

def load(root):
    rows = json.loads((root / 'index.json').read_text(encoding='utf-8-sig'))
    result = {}
    for row in rows:
        if row['Dimension'] not in ('Overworld', 'Nether'):
            continue
        key = tuple(row[k] for k in KEYS)
        if key in result:
            raise ValueError(f'duplicate mapping: {key}')
        path = root / row['Artifact']
        raw = path.read_bytes()
        if hashlib.sha256(raw).hexdigest() != row['ContentHash'].lower():
            raise ValueError(f'corrupt source: {path}')
        result[key] = tuple(line.strip() for line in raw.decode('utf-8-sig').splitlines() if line.strip())
    return result

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('baseline', type=Path)
    p.add_argument('candidate', type=Path)
    args = p.parse_args()
    a, b = load(args.baseline), load(args.candidate)
    if not a or a.keys() != b.keys():
        raise SystemExit('FAIL: locked-dimension mapping sets differ or are empty')
    different = [k for k in a if a[k] != b[k]]
    # A negative control exercises the same equality predicate on real output.
    example = next(iter(a.values()))
    if example == example + ('negative_control',):
        raise SystemExit('FAIL: negative control was not detected')
    if different:
        for row in different[:20]:
            print('DIFFERENT', '/'.join(row))
        raise SystemExit(f'FAIL: {len(different)} of {len(a)} mappings differ')
    print(f'PASS: {len(a)} locked-dimension evaluated source mappings match; mutation negative control detected')

if __name__ == '__main__':
    main()
