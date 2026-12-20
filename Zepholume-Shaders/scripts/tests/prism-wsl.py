"""Batch the same glslang checks under the optional WSL backend."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import subprocess
import sys


def check(case):
    if sys.argv[1] == "preprocess":
        for suffix, stage in (("vsh", "vert"), ("fsh", "frag")):
            result = subprocess.run(["glslangValidator", "-E", "-S", stage,
                                     f"{case}-before-cpp.{suffix}"], check=True, capture_output=True)
            Path(f"{case}.{suffix}").write_bytes(result.stdout)
    else:
        result = subprocess.run(["glslangValidator", "-l", case+".vert", case+".frag"],
                                capture_output=True, text=True)
        if result.returncode or "WARNING:" in (result.stdout + result.stderr).upper():
            raise RuntimeError(result.stdout + result.stderr)


with ThreadPoolExecutor(max_workers=4) as pool:
    list(pool.map(check, [line.split()[0] for line in Path("cases.tsv").read_text().splitlines()]))
