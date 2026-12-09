# Sonnenberg Kiosk

A files-only [Kiosk Satellite](https://github.com/jxlarrea/kiosk-satellite) plugin: a skin and a set of cards for the app's native dashboards (Kiosk Satellite 2026.12.3 or later). Made for my own kiosks; the texts the cards show are German.

## What's inside

- **Skin `sonnenberg`**: dark gradient, borderless cards, amber "on" tint, Poppins in four weights.
- **Cards** (`plugin:sonnenberg-kiosk/<key>`):

| Key | What it shows |
|---|---|
| `clock` | Big time and date, no card |
| `temperatures` | Outdoor pill, optional indoor pill, thermostat capsule with −/+, heater button |
| `forecast` | Five days with filled colour icons |
| `light` | Round button that glows when on; hold opens more info |
| `music-button` | Round play/pause button; hold opens a popup or view (`hold_target`, e.g. `#music`) |
| `scene` | Pill that runs a scene or script |
| `music` | Cover, title and previous/play/next, aligned to the cover |
| `queue` | Up next: the following tracks of the kiosk's own player; tap one to play it (2026.12.8+) |
| `spacer` | Invisible placeholder |

`dashboards/` holds the three dashboards I run (kitchen, living room, study) as examples.

## Install

Plugin Manager → **Add plugin** → `https://github.com/daydy16/kiosk-plugin-sonnenberg`, turn it on, then pick the **Sonnenberg** skin under Native Dashboards → User Interface.

## Release

Bump `version` in `kiosk-satellite-plugin.json`, commit, then publish a release tagged `v<version>`:

```sh
gh release create v0.2.0 --title v0.2.0 --notes "…"
```

`.github/workflows/release.yml` packs the plugin with `tools/pack.py` and attaches the ZIP, its checksum and the manifest. Kiosk only accepts files uploaded by `github-actions[bot]`, so never attach them by hand. Kiosk has no auto-update yet: use the update button on the plugin.

## Development

```sh
python3 tools/pack.py                       # dist/sonnenberg-kiosk-<version>.zip
tools/devices/deploy.sh kueche KITCHEN      # push a dashboard and restart the app
```

`deploy.sh` reads the kiosks' adb addresses from `tools/devices/devices.env` (copy `devices.env.example`) and needs adb root. The Echo leads the fleet and hands dashboards to the others, so the script always includes it. `tools/devices/skin-prefs.sh` sets the skin prefs on a kiosk.

Things worth knowing when editing templates:

- Card keys allow `a-z0-9-` only; number settings are integers.
- A skin names one font, but several weights work if the same `Poppins.ttf` sits in subfolders (`fonts/w300/`, …) and all are listed in `fonts`.
- `row` and `column` take no `width`/`height`; wrap them in a `box`.
- Grid rows have a fixed height and `fit` does not shrink them: size cards with `rows` and the view's `margins`.
- Kiosk draws mdi weather icons as outlines, hence the `path` icons in `forecast`.
- `music` and `music-button` follow the kiosk's own player (Settings > Media Player) while it plays (2026.12.8+), and fall back to their `entity` otherwise. A kiosk whose player is AirPlay still shows the room's speaker that way.
- A native `popup` card opens on any navigate action to `#<hash>`, plugin cards included. Leave out the popup's header `entity` if a tap on its icon should not toggle the device.

## License

Apache-2.0. Poppins is under the SIL Open Font License (`assets/fonts/OFL-Poppins.txt`).
