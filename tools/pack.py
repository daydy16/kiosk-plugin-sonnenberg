#!/usr/bin/env python3
"""Package this files-only plugin like tools/build.py from the Kiosk Satellite
plugin SDK (manifest, LICENSE, assets/), without Java or the Android SDK.

    python3 tools/pack.py [--version 1.2.3]

Writes dist/<id>-<version>.zip, its .sha256 and dist/kiosk-satellite-plugin.json:
the three files the release workflow attaches to a GitHub release."""
import argparse, hashlib, json, re, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAX = 4 * 1024 * 1024
ap = argparse.ArgumentParser()
ap.add_argument('--version', help='version from the release tag, without the v')
args = ap.parse_args()
manifest_bytes = (ROOT / 'kiosk-satellite-plugin.json').read_bytes()
m = json.loads(manifest_bytes)
if args.version:  # as plugin_manifest.build_manifest in the SDK
    m['version'] = args.version
    manifest_bytes = (json.dumps(m, indent=2, ensure_ascii=False) + '\n').encode('utf-8')
assert len(m['version']) <= 40 and re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+(?:-[a-zA-Z0-9.-]+)?', m['version']), m['version']
assert 'entryClass' not in m, 'files-only plugins only'
# Name limits as PluginManifest.kt in Kiosk Satellite (it refuses the update otherwise)
assert len(m['name']) <= 80, m['name']
for s in m.get('dashboard', {}).get('skins', []):
    assert len(s['name']) <= 40, s['name']
for c in m.get('dashboard', {}).get('cards', []):
    assert len(c['name']) <= 40, c['name']
    assert len(c.get('description', '')) <= 120, c['key'] + ': description over 120 characters'
    for s in c.get('settings', []):
        assert len(s['name']) <= 40, f"{c['key']}.{s['key']}: name over 40 characters"
        assert s['key'] not in {'type', 'grid_options', 'visibility', 'tap_action', 'hold_action', 'double_tap_action', 'view_layout', 'layout_options', 'background_color'}, s['key']
        assert len(s.get('placeholder', '')) <= 120, s['key']
assets = []
for f in sorted((ROOT / 'assets').rglob('*')):
    if not f.is_file():
        continue
    rel = f.relative_to(ROOT / 'assets').as_posix()
    assert all(re.fullmatch(r'[a-zA-Z0-9][a-zA-Z0-9_.-]{0,127}', p) for p in rel.split('/')), rel
    if f.suffix == '.json':
        json.loads(f.read_text())  # fail early on broken JSON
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
