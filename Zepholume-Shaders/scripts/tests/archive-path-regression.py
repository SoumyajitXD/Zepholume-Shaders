"""Exercise path rejection in the existing PowerShell ZIP validator.

Fixtures are deliberately incomplete and never extracted or distributed.
"""
import subprocess
import tempfile
import unittest
import warnings
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PWSH = r'C:\Program Files\PowerShell\7\pwsh.exe'


class ArchivePathTests(unittest.TestCase):
    def check_rejected(self, names, diagnostic):
        with tempfile.TemporaryDirectory(prefix='zeph-path-test-') as directory:
            path = Path(directory) / 'fixture.zip'
            with warnings.catch_warnings(), zipfile.ZipFile(path, 'w') as archive:
                warnings.simplefilter('ignore', UserWarning)
                for name in ['shaders/shaders.properties', *names]:
                    # ZipInfo normalizes os.sep on Windows at construction.
                    # Assign afterwards to model a genuinely malformed entry.
                    entry = zipfile.ZipInfo('fixture')
                    entry.filename = name
                    archive.writestr(entry, b'fixture')
            result = subprocess.run(
                [PWSH, '-NoLogo', '-NoProfile', '-File', str(ROOT / 'scripts/validate.ps1'),
                 '-Root', str(ROOT), '-Package', str(path)],
                capture_output=True, text=True, encoding='utf-8', errors='replace')
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(diagnostic, result.stdout + result.stderr)

    def test_implicit_directory_case_collision(self):
        self.check_rejected(['Shaders/extra.txt'], 'case-insensitive path collision')

    def test_duplicate_entry(self):
        self.check_rejected(['shaders/shaders.properties'], 'duplicate entry')

    def test_traversal(self):
        self.check_rejected(['../escape'], 'traversal or absolute')

    def test_windows_drive(self):
        self.check_rejected(['C:/escape'], 'traversal or absolute')

    def test_backslash(self):
        self.check_rejected(['shaders\\escape'], 'backslash path')


if __name__ == '__main__':
    unittest.main()
