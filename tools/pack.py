#!/usr/bin/env python3
"""Packt das Plugin ohne Code als ZIP, wie tools/build.py im Kiosk-Satellite-SDK
(Manifest, LICENSE, assets/), ohne Java/Android-SDK.
Aufruf: python3 tools/pack.py [--version 1.2.3]
Schreibt dist/<id>-<version>.zip, .zip.sha256 und dist/kiosk-satellite-plugin.json
(genau das, was der Release-Workflow an das GitHub-Release hängt)."""
import argparse, hashlib, json, re, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAX = 4 * 1024 * 1024
ap = argparse.ArgumentParser()
ap.add_argument('--version', help='Version aus dem Release-Tag (ohne v)')
args = ap.parse_args()
manifest_bytes = (ROOT / 'kiosk-satellite-plugin.json').read_bytes()
m = json.loads(manifest_bytes)
if args.version:  # wie plugin_manifest.build_manifest im SDK
    m['version'] = args.version
    manifest_bytes = (json.dumps(m, indent=2, ensure_ascii=False) + '\n').encode('utf-8')
assert len(m['version']) <= 40 and re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+(?:-[a-zA-Z0-9.-]+)?', m['version']), m['version']
assert 'entryClass' not in m, 'nur Plugins ohne Code'
assets = []
for f in sorted((ROOT / 'assets').rglob('*')):
    if not f.is_file():
        continue
    rel = f.relative_to(ROOT / 'assets').as_posix()
    assert all(re.fullmatch(r'[a-zA-Z0-9][a-zA-Z0-9_.-]{0,127}', p) for p in rel.split('/')), rel
    if f.suffix == '.json':
        json.loads(f.read_text())  # kaputtes JSON sofort merken
        assert f.stat().st_size <= 64 * 1024, rel
    assets.append(('assets/' + rel, f))
out = ROOT / 'dist'
out.mkdir(exist_ok=True)
pkg = out / f"{m['id']}-{m['version']}.zip"

def add(z, name, data):
    info = zipfile.ZipInfo(name, date_time=(2020, 1, 1, 0, 0, 0))
    info.compress_type = zipfile.ZIP_DEFLATED
    info.external_attr = 0o644 << 16
    z.writestr(info, data)

with zipfile.ZipFile(pkg, 'w', zipfile.ZIP_DEFLATED) as z:
    add(z, 'kiosk-satellite-plugin.json', manifest_bytes)
    add(z, 'LICENSE', (ROOT / 'LICENSE').read_bytes())
    for name, f in assets:
        add(z, name, f.read_bytes())
assert pkg.stat().st_size <= MAX
digest = hashlib.sha256(pkg.read_bytes()).hexdigest()
pkg.with_suffix('.zip.sha256').write_text(f'{digest}  {pkg.name}\n')
(out / 'kiosk-satellite-plugin.json').write_bytes(manifest_bytes)
print(f'{pkg}\n{pkg.stat().st_size} Bytes, SHA-256 {digest}')
