"""Link actual installed-loader transformed GLSL with the native Windows driver."""
import hashlib
import importlib.util
import json
from pathlib import Path
import sys


def main():
    result = Path(sys.argv[1])
    folders = [Path(p) for p in sys.argv[2:]]
    spec = importlib.util.spec_from_file_location("native", Path(__file__).with_name("native-gl-compile.py"))
    native = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(native)
    context = native.WGL((3, 3))
    try:
        driver = context.strings()
        lanes = {}
        for path in folders:
            report = json.loads((path / "report.json").read_text())
            shaders = {}
            linked = {}
            versions = set()
            for row in report["rows"]:
                for suffix, stage, sha in zip(("vert", "frag"), ("vsh", "fsh"), row["output_sha256"]):
                    data = (path / f"{row['id']}.{suffix}").read_bytes()
                    if hashlib.sha256(data).hexdigest() != sha:
                        raise RuntimeError(f"Transformed hash mismatch for {row['id']}.{suffix}")
                    versions.add(data.splitlines()[0].decode())
                    if sha not in shaders:
                        obj, passed, log = context.compile(data, stage)
                        shaders[sha] = (obj, passed, log)
                key = tuple(row["output_sha256"])
                if key not in linked:
                    a,b = (shaders[sha] for sha in key)
                    linked[key] = (context.link(a[0],b[0]) if a[1] and b[1] else
                                   (False, "\n".join(log for _, ok, log in (a,b) if not ok)))
            failures = [{"stage_sha256":key,"log":value[1]} for key,value in linked.items() if not value[0]]
            lanes[path.name] = {"jar":report["jar"], "shader_versions":sorted(versions),
                                "logical_links":len(report["rows"]), "unique_links":len(linked),
                                "unique_stages":len(shaders), "failures":failures}
            for obj,_,_ in shaders.values():
                context.delete_shader(obj)
            print(path.name, len(linked), len(failures), flush=True)
        result.write_text(json.dumps({"driver":driver,"lanes":lanes},indent=2))
        return any(lane["failures"] for lane in lanes.values())
    finally:
        context.close()


if __name__ == "__main__":
    sys.exit(main())
