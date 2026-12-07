# Sonnenberg Kiosk – Kiosk-Satellite-Plugin (ohne Code)

Skin + Karten für die **nativen Dashboards** von Kiosk Satellite (ab 2026.12.3), nachgebaut nach den button-card-Entwürfen (`kiosk-entwuerfe`, Palette `ks_dark`). Läuft ohne WebView. Seit 07.12.2026 auf der Küche (T550).

- Skin `sonnenberg`: Poppins, Karten `rgba(255,255,255,.065)` ohne Rand, an = Bernstein-Tönung, Verlauf `#272b33 → #0f1013`. Hell-Variante = `ks_light`.
- Karten (`plugin:sonnenberg-kiosk/<key>`):
  - `uhr` (rahmenlos),
  - `temperaturen` (Draußen-Pille + Heizungs-Kapsel −/+, setzt `climate.set_temperature` direkt),
  - `vorhersage` (5 Tage),
  - `licht` (Knopf mit Glow per Radialverlauf; Blur ist auf dem T550 aus),
  - `musik`,
  - `abstand` (unsichtbarer Platzhalter, um Spalten auszurichten).
- `kueche.dashboard.json` = Dashboard der Küche (liegt auf Echo **und** Küche, die Fleet teilt native Dashboards; Leader = Echo).

## Bauen und installieren

```sh
python3 tools/pack.py            # → dist/sonnenberg-kiosk-<version>.zip
```

`tools/pack.py` packt wie `tools/build.py` aus dem SDK (Manifest, LICENSE, `assets/`), braucht aber kein Java/Android-SDK. Version im Manifest hochzählen.

Installieren (bis es ein GitHub-Repo mit Release-Workflow gibt): ZIP nach `/sdcard/Download`, dann am Kiosk **Einstellungen → Plugin-Manager → Aus ZIP installieren → Vertrauen und installieren**. Per adb: Hold-Modus an, Bildschirmschoner aus, dann
`python3 tools/tapui.py "swipe:3,384,500,384,250" "Einstellungen" "swipe:200,650,200,150,400" ×4 "Plugin-Manager" "Aus ZIP installieren" "<zip>" "Vertrauen und installieren"`.
Ein Update ersetzt das Plugin direkt, ohne App-Neustart.

Skin/Größe: `tools/set-skin-prefs.sh plugin:sonnenberg-kiosk/sonnenberg theme 100 100` auf dem Gerät (root). Erst editieren, dann force-stop, denn die App ist Home-Launcher und startet sofort neu.

## Später

- Eigenes GitHub-Repo mit dem Release-Workflow aus dem SDK (`.github/workflows/build.yml`). Dann Installation über „Plugin hinzufügen“ mit Updates, auch für Echo und Arbeitszimmer.
- Templates-Doku: SDK `docs/dashboard-skins.md`, `docs/dashboard-cards.md` (github.com/jxlarrea/kiosk-satellite-plugins).
