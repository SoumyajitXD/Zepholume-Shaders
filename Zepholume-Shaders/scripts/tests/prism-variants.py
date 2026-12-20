import argparse, hashlib, json, re, zipfile
from pathlib import Path
cli = argparse.ArgumentParser()
cli.add_argument('source', type=Path)
cli.add_argument('work', type=Path)
cli.add_argument('versions', nargs='+')
cli.add_argument('--features', action='store_true')
cli.add_argument('--archives', type=Path)
args = cli.parse_args()
root, work = args.source, args.work
def digest(b): return hashlib.sha256(b).hexdigest()
def variants(source, out):
    out.mkdir(parents=True, exist_ok=True)
    (out/'source-manifest.json').write_text(json.dumps({'files':[{'path':p.relative_to(source).as_posix(),'sha256':digest(p.read_bytes())} for p in sorted(source.rglob('*')) if p.suffix in ('.vsh','.fsh','.glsl','.properties','.lang')]}))
    index=[]
    profiles = re.findall(r'^profile\.(\w+)\s*=\s*(.*)', (source/'shaders.properties').read_text(),re.M)
    if args.features:
        profile_options = dict(profiles)
        profiles += [
            ('Ultra-features-off', profile_options['Ultra'] + ' ZEPH_FOG_QUALITY:0 ZEPH_ATMOSPHERE_QUALITY:0 ZEPH_MATERIAL_QUALITY:0 ZEPH_CLOUD_QUALITY:0 ZEPH_WATER_QUALITY:0 ZEPH_WATER_WAVES:0 ZEPH_WATER_REFLECTION:0 ZEPH_WIND_STRENGTH:0'),
            ('Balanced-effects-high', profile_options['Balanced'] + ' ZEPH_CLOUD_TIER:4 ZEPH_WATER_TIER:4 ZEPH_WATER_REFLECTION:2 ZEPH_WIND_STRENGTH:2'),
        ]
    for profile, opts in profiles:
        options = dict(v.split(':',1) for v in opts.split() if re.fullmatch('ZEPH_\\w+:\\d+',v))
        def expand(path):
            for line in path.read_text(encoding='utf-8-sig').splitlines():
                if m:=re.match(r'\s*#include\s+"/([^"]+)"',line):
                    yield from expand(source/m[1])
                elif m:=re.match(r'\s*#define\s+(ZEPH_\w+)\s+',line):
                    yield f'#define {m[1]} {options[m[1]]}' if m[1] in options else line
                elif not line.startswith('#version'):
                    yield line
        for loader, defines in [('Iris render-stage model', ['#define IS_IRIS', '#define MC_VERSION 260102', '#define MC_RENDER_STAGE_SKY 1','#define MC_RENDER_STAGE_STARS 3','#define MC_RENDER_STAGE_VOID 4','#define MC_RENDER_STAGE_CUSTOM_SKY 5','#define MC_RENDER_STAGE_SUN 6','#define MC_RENDER_STAGE_MOON 7']), ('Conservative Oculus model',[])]:
            for dimension, vertex in sorted((dimension, vertex) for dimension, folder in [('End','world1'),('Nether','world-1'),('Overworld','world0')] for vertex in (source/folder).glob('*.vsh')):
                for stage in ('vsh','fsh'):
                    path=vertex.with_suffix('.'+stage)
                    data=('\n'.join(['#version 330 compatibility',*defines,*expand(path)])+'\n').encode()
                    sha=digest(data)
                    name=sha+'.'+stage
                    (out/name).write_bytes(data)
                    index.append(dict(Profile=profile, Dimension=dimension, Program=vertex.stem, LoaderModel=loader, GpuIdentity='Intel', Stage=stage, Artifact=name, ContentHash=sha, OriginalSource=path.relative_to(source).as_posix()))
    (out/'index.json').write_text(json.dumps(index))
for v in args.versions:
    if v=='candidate' or v=='checkpoint':
        source=root/'shaders'
    else:
        source=work/v/'shaders'
        archive=(args.archives or root.parent.parent/'_v110-development'/'Releases')/f'Zepholume-Shaders-{v}.zip'
        with zipfile.ZipFile(archive) as pack:
            for name in pack.namelist():
                rel=Path(name)
                if rel.parts and rel.parts[0]=='shaders' and not name.endswith('/') and '..' not in rel.parts:
                    target=source.parent/rel
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes(pack.read(name))
    variants(source, work/(v+'-variants'))

