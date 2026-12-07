# Sonnenberg Kiosk – Kiosk-Satellite-Plugin (ohne Code)

Skin + Karten für die **nativen Dashboards** von Kiosk Satellite (ab 2026.12.3), nachgebaut nach den button-card-Entwürfen (`kiosk-entwuerfe`, Palette `ks_dark`). Läuft ohne WebView. Seit 07.12.2026 auf der Küche (T550) und dem Arbeitszimmer-Panel (NSPanel Pro 2, 480×480).

- Skin `sonnenberg`: Poppins, Karten `rgba(255,255,255,.065)` ohne Rand, an = Bernstein-Tönung, Verlauf `#272b33 → #0f1013`. Hell-Variante = `ks_light`.
- Karten (`plugin:sonnenberg-kiosk/<key>`):
  - `uhr` (rahmenlos),
  - `temperaturen` (Draußen-Pille + Heizungs-Kapsel −/+, setzt `climate.set_temperature` direkt),
  - `vorhersage` (5 Tage),
  - `licht` (Knopf mit Glow per Radialverlauf; Blur ist auf dem T550 aus),
  - `musik` (Cover + Vor/Play/Weiter),
  - `musik-knopf` (runder Play/Pause-Knopf wie `licht`, zeigt den Titel),
  - `zurueck` (Pfeil zu einer anderen Ansicht, `ziel` = z. B. `ks://dashboard/arbeitszimmer/start`),
  - `abstand` (unsichtbarer Platzhalter, um Spalten auszurichten).
- Einstellungen: `uhr`/`temperaturen` haben `ausrichtung` (start|center), `uhr` hat `senkrecht` (start|center|end), `licht`/`musik-knopf` haben `knopf` (Durchmesser, Standard 64) und `schrift`. `temperaturen` hat optional `luefter` (runder Knopf für einen Heizlüfter, toggelt per `homeassistant.toggle`) und `draussen_text`. `musik-knopf` hat `halten_ziel`: Langes Drücken öffnet diese Ansicht statt des More-Info (im Leerlauf zeigt das More-Info nur „Leerlauf“, keine Steuerung).
- Ansichten wechseln: `ks://dashboard/<dashboard>/<view-path>`; Unteransichten mit `"subview": true`.
- Karten-Keys: nur Kleinbuchstaben, Ziffern, Bindestrich (kein `_`, sonst „Invalid or duplicate dashboard card key“). Setting-Keys dagegen mit `_`.
- `kueche.dashboard.json` = Dashboard der Küche (liegt auf Echo **und** Küche, die Fleet teilt native Dashboards; Leader = Echo).
- `arbeitszimmer.dashboard.json` = Panel (nur auf dem Panel, nicht in der Fleet-Liste). Start-URL `ks://dashboard/arbeitszimmer`; Rollback: `http://<home-assistant>:8123/kiosk-entwuerfe/panel`.

## Bauen und installieren

```sh
python3 tools/pack.py            # → dist/sonnenberg-kiosk-<version>.zip
```

`tools/pack.py` packt wie `tools/build.py` aus dem SDK (Manifest, LICENSE, `assets/`), braucht aber kein Java/Android-SDK. Version im Manifest hochzählen.

Installieren (bis es ein GitHub-Repo mit Release-Workflow gibt): ZIP nach `/sdcard/Download`, dann am Kiosk **Einstellungen → Plugin-Manager → Aus ZIP installieren → Vertrauen und installieren**. Per adb: Hold-Modus an, Bildschirmschoner aus, dann
`python3 tools/tapui.py "swipe:3,384,500,384,250" "Einstellungen" "swipe:200,650,200,150,400" ×4 "Plugin-Manager" "Aus ZIP installieren" "<zip>" "Vertrauen und installieren"`.
Ein Update ersetzt das Plugin direkt, ohne App-Neustart.
- Am Panel: Menü per Wisch vom linken Rand im **leeren Bereich** (y≈420; auf Karten schaltet der Wisch sonst womöglich etwas), `KIOSK=<geraet>:5555`. Im Plugin-Manager war „Plugins aktivieren“ ab Werk aus. Die Android-Dateiauswahl nimmt dort keine Tipper auf die Datei an → suchen, dann per Tab/Pfeil links/Enter wählen.
- Neue Plugins kommen deaktiviert an → Schalter am Eintrag einschalten.

Skin/Größe: `tools/set-skin-prefs.sh plugin:sonnenberg-kiosk/sonnenberg theme 100 100` auf dem Gerät (root). Erst editieren, dann force-stop, denn die App ist Home-Launcher und startet sofort neu.

## Repo

Privat (Dave, 07.12.): `daydy16/kiosk-plugin-sonnenberg`. Kiosk installiert aus GitHub nur **öffentliche** Repos mit Release aus GitHub Actions, deshalb bleibt die Installation per ZIP, solange das Repo privat ist.

## Später

- Eigenes GitHub-Repo mit dem Release-Workflow aus dem SDK (`.github/workflows/build.yml`). Dann Installation über „Plugin hinzufügen“ mit Updates, auch für Echo und Arbeitszimmer.
- Templates-Doku: SDK `docs/dashboard-skins.md`, `docs/dashboard-cards.md` (github.com/jxlarrea/kiosk-satellite-plugins).
