import concurrent.futures, hashlib, json, subprocess, sys
from pathlib import Path
w, validator, out = map(Path, sys.argv[1:])
corpus = w / 'candidate-variants'
pack = json.loads((corpus / 'index.json').read_text())
jobs = {}
for variant in pack:
    case = tuple(variant[k] for k in ('Dimension', 'Profile', 'LoaderModel', 'Program'))
    file = corpus / variant['Artifact']
    assert hashlib.sha256(file.read_bytes()).hexdigest() == variant['ContentHash']
    raw = file.with_suffix('.vert' if variant['Stage'] == 'vsh' else '.frag')
    raw.write_bytes(file.read_bytes())
    jobs.setdefault(case, {})[variant['Stage']] = raw
unique = {tuple(p[stage] for stage in ('vsh','fsh')) for p in jobs.values()}
def run(pair):
    p = subprocess.run([validator, '-l', *pair], capture_output=True, text=True)
    msg = p.stdout + p.stderr
    passed = not p.returncode and 'WARNING:' not in msg.upper()
    return list(x.name for x in pair), passed, None if passed else msg
with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
    results = list(pool.map(run, sorted(unique)))
out.write_text(json.dumps({'version':subprocess.check_output([validator,'--version'],text=True),
    'logical_pairs':len(jobs),'unique_pairs':len(unique),'failures':sum(not r[1] for r in results),
    'source_manifest_sha256': hashlib.sha256((corpus/'source-manifest.json').read_bytes()).hexdigest(),
    'cases':[{'dimension':c[0],'profile':c[1],'loader_model':c[2],'program':c[3],
              'sources':[paths[s].name for s in ('vsh','fsh')]} for c,paths in jobs.items()],
    'results':results}, indent=2))
print(len(jobs), len(unique), sum(not r[1] for r in results))
