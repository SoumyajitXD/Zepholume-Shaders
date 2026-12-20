"""Exercise the distribution modes against positive and independently altered controls."""
import shutil
import struct
import subprocess
import sys
import tempfile
import warnings
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PWSH = r"C:\Program Files\PowerShell\7\pwsh.exe"
VERSION = "1.1.1"


def validate(*args, failure=None):
    run = subprocess.run(
        [PWSH, "-NoLogo", "-NoProfile", "-File", str(ROOT / "scripts/validate.ps1"), *map(str, args)],
        capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=120,
    )
    output = " ".join((run.stdout + run.stderr).replace("|", " ").split())
    if (failure is None and run.returncode != 0) or (
        failure is not None and (run.returncode == 0 or failure not in output)
    ):
        raise RuntimeError(f"{args}: exit {run.returncode}: {output}")


def archive(path, payload, transform=lambda name: name, omit=(), extras=()):
    with warnings.catch_warnings(), zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as output:
        warnings.simplefilter("ignore", UserWarning)
        for item in sorted(payload.rglob("*")):
            if item.is_file():
                name = item.relative_to(payload).as_posix()
                if name not in omit:
                    output.writestr(transform(name), item.read_bytes())
        for name in extras:
            info = zipfile.ZipInfo("fixture")
            info.filename = name
            output.writestr(info, b"fixture")


def main(releases):
    with tempfile.TemporaryDirectory(prefix="zeph-dist-tests-") as directory:
        temp = Path(directory)
        payload = temp / "package"
        payload.mkdir()
        for name in ("README.md", "CHANGELOG.md", "THIRD_PARTY_NOTICES.md"):
            shutil.copyfile(ROOT / name, payload / name)
        for name in ("LICENSE", "NOTICE"):
            text = (ROOT.parent / name).read_text(encoding="utf-8-sig")
            (payload / name).write_bytes(text.replace("\n", "\r\n").encode())
        shutil.copytree(ROOT / "shaders", payload / "shaders")
        package = temp / "fixture.zip"
        validate("-Mode", "Source", "-Root", ROOT)
        validate("-Mode", "Extracted", "-Root", payload)
        archive(package, payload)
        validate("-Mode", "Zip", "-Package", package)
        validate("-Mode", "Zip", "-Package", package, "-ReferenceSource", ROOT)
        for names, diagnostic in (
            (["shaders/shaders.properties"], "duplicate entry"),
            (["Shaders/fixture"], "case-insensitive path collision"),
            (["shaders/lib"], "conflicting file and directory"),
            (["../escape"], "traversal or absolute path"),
            (["/escape"], "traversal or absolute path"),
            (["C:/escape"], "traversal or absolute path"),
            (["shaders\\escape"], "backslash path"),
            (["docs/fixture.md"], "unexpected entry"),
        ):
            archive(package, payload, extras=names)
            validate("-Mode", "Zip", "-Package", package, failure=diagnostic)
        archive(package, payload)
        # Change the CRC in the central directory while leaving payload bytes
        # intact. Source equivalence alone cannot catch this corruption.
        damaged = bytearray(package.read_bytes())
        end = damaged.rindex(b"PK\x05\x06")
        central = struct.unpack_from("<I", damaged, end + 16)[0]
        assert damaged[central:central + 4] == b"PK\x01\x02"
        damaged[central + 16] ^= 1
        package.write_bytes(damaged)
        validate("-Mode", "Zip", "-Package", package, "-ReferenceSource", ROOT,
                 failure="ZIP entry CRC mismatch")
        archive(package, payload, transform=lambda name: "wrapper/" + name)
        validate("-Mode", "Zip", "-Package", package, failure="shaders/ at its root")
        archive(package, payload, omit=("shaders/lib/color.glsl",))
        validate("-Mode", "Zip", "-Package", package, failure="Missing required file")
        archive(package, payload, omit=("shaders/lib/dimension_atmosphere.glsl",))
        validate("-Mode", "Zip", "-Package", package, failure="Unresolved include")
        archive(package, payload)
        validate("-Mode", "Zip", "-Package", package, "-ExpectedVersion", "1.1.x", failure="ExpectedVersion")
        common = payload / "shaders/lib/common.glsl"
        original = common.read_bytes()
        for include in (b"/lib\\color.glsl", b"/../color.glsl"):
            common.write_bytes(original + b'\n#include "' + include + b'"\n')
            validate("-Mode", "Extracted", "-Root", payload, failure="Unsafe include path")
        common.write_bytes(original)
        readme = payload / "README.md"
        readme.write_text(readme.read_text().replace(VERSION, "1.1.1-dev.99"))
        validate("-Mode", "Extracted", "-Root", payload, failure="README must identify")
        archive(package, payload)
        validate("-Mode", "Zip", "-Package", package, "-ReferenceSource", ROOT, failure="differs from current source")
        for version in ("1.0.9", "1.1.0", "1.1.1-dev.1", "1.1.1-dev.2", "1.1.1-dev.3"):
            preserved = releases / f"Zepholume-Shaders-{version}.zip"
            validate("-Mode", "Historical", "-ExpectedVersion", version, "-Package", preserved)
            package.write_bytes(preserved.read_bytes() + b"mutation")
            validate("-Mode", "Historical", "-ExpectedVersion", version, "-Package", package,
                     failure="Historical SHA-256 mismatch")
    print("Source, extracted, ZIP, source equivalence and historical regression fixtures passed.")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
