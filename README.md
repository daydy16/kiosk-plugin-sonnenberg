# Sonnenberg Kiosk – Kiosk-Satellite-Plugin (ohne Code)

Skin + Karten für die **nativen Dashboards** von Kiosk Satellite (ab 2026.12.3), nachgebaut nach den button-card-Entwürfen (`kiosk-entwuerfe`, Palette `ks_dark`). Läuft ohne WebView, deutlich flüssiger und mit rund 100–300 MB weniger RAM pro Gerät.

## Geräte (Stand 07.12.2026, alle auf v0.1.8)

| Gerät | IP | Dashboard (Datei) | Start-URL | Rollback-Start-URL |
|---|---|---|---|---|
| Echo Show 8 Wohnzimmer (Fleet-Leader, 1280×800) | <geraet> | `wohnzimmer.dashboard.json` | `ks://dashboard/wohnzimmer` | `http://<home-assistant>:8123/kiosk-entwuerfe/echo` |
| Küche T550 (1024×768) | <geraet> | `kueche.dashboard.json` | `ks://dashboard/kueche` | Skin `default` + altes Dashboard aus git |
| NSPanel Pro 2 Arbeitszimmer (480×480) | <geraet> | `arbeitszimmer.dashboard.json` | `ks://dashboard/arbeitszimmer` | `http://<home-assistant>:8123/kiosk-entwuerfe/panel` |

Skin-Pref überall `plugin:sonnenberg-kiosk/sonnenberg`, Hintergrund `theme`, UI/Text 100 %.
Fleet: Seit den App-Neustarts am 07.12. ~20:35 liegen alle drei Dashboard-Dateien auf allen drei Geräten (der Leader Echo verteilt sie). Eine Dashboard-Änderung also immer auch auf den Echo schreiben, sonst überschreibt die Fleet sie womöglich wieder. Plugins und Design-Prefs teilt die Fleet nicht → pro Gerät installieren.
Kamera: Die Klingel öffnet native Kiosk-„Camera views“ (`camera.config`, `select.*_camera_view`, Script `kiosk_kamera`), nicht die Dashboards hier.

## Skin und Karten

- Skin `sonnenberg`: Poppins, Karten `rgba(255,255,255,.065)` ohne Rand, an = Bernstein-Tönung, Verlauf `#272b33 → #0f1013`. Hell-Variante = `ks_light`.
- Karten (`plugin:sonnenberg-kiosk/<key>`):
  - `uhr` (rahmenlos; `groesse`, `datum_groesse`, `ausrichtung` start|center, `senkrecht` start|center|end),
  - `temperaturen` (Draußen-Pille; optional Drinnen-Pille `innen` (Sensor), Heizungs-Kapsel −/+ `entity` (setzt `climate.set_temperature` direkt), Heizlüfter-Knopf `luefter`; `draussen_text`, `ausrichtung`),
  - `vorhersage` (5 Tage),
  - `licht` (Knopf mit Glow per Radialverlauf; `knopf`, `schrift`; Blur gibt es auf dem T550 nicht),
  - `musik-knopf` (runder Play/Pause-Knopf, zeigt den Titel; `halten_ziel`: langes Drücken öffnet diese Ansicht, denn das More-Info zeigt im Leerlauf nur „Leerlauf“),
  - `szene` (Pille mit Symbol, `homeassistant.turn_on` auf Szene/Skript; `schrift`, `symbol_groesse`),
  - `musik` (Cover + Vor/Play/Weiter; `cover`),
  - `zurueck` (Pfeil zu einer anderen Ansicht, `ziel`),
  - `abstand` (unsichtbarer Platzhalter).
- Ansichten wechseln: `ks://dashboard/<dashboard>/<view-path>`; Unteransichten mit `"subview": true` (Beispiel: Panel → Musik).
- Karten-Keys nur `a-z0-9-` (kein `_`, sonst „Invalid or duplicate dashboard card key“). Setting-Keys dagegen mit `_`. Zahlen-Settings ganzzahlig. Pro Skin eine Schrift.
- Template-Doku: SDK `docs/dashboard-skins.md`, `docs/dashboard-cards.md` (github.com/jxlarrea/kiosk-satellite-plugins).

## Bauen

```sh
python3 tools/pack.py            # → dist/sonnenberg-kiosk-<version>.zip
```

`tools/pack.py` packt wie `tools/build.py` aus dem SDK (Manifest, LICENSE, `assets/`), ohne Java/Android-SDK. Version im Manifest hochzählen.

## Installieren / aktualisieren (per ZIP, adb root)

Das Repo ist privat (Dave, 07.12.). Kiosk installiert aus GitHub nur **öffentliche** Repos mit Release aus GitHub Actions → solange privat: ZIP.

1. Hold-Modus des Geräts an (`switch.<gerät>_hold_mode`), Bildschirmschoner aus.
2. ZIP nach `/sdcard/Download/`, dann `tools/geraete/az-install.sh <zipname-ohne-.zip>` (Panel) bzw. `echo-install.sh` (Echo) → Bestätigen „Vertrauen und installieren“. Küche: Menü per Wisch bei y≈630, Dateiauswahl nimmt dort Tipper an.
3. Neue Plugins kommen deaktiviert an → Schalter am Eintrag einschalten. Updates behalten den Status.
4. Hold-Modus aus.

Fallen:
- Menü-Wisch vom linken Rand nur im **leeren Bereich** unter den Karten (Panel y≈466, Echo y≈770), sonst wischt man über Kacheln.
- Panel/Echo: Die Android-Dateiauswahl ignoriert Tipper auf die Datei → suchen, dann Tab, Tab, Pfeil links, Enter (steckt in den Skripten).
- Am Panel war „Plugins aktivieren“ ab Werk aus.

## Dashboard / Prefs ändern

- Dashboard: `tools/geraete/deploy-{az,echo,kueche}.sh` (Datei nach `files/dashboards/`, Owner = App-uid, `restorecon`, App neu starten). Dashboards werden nur beim App-Start gelesen.
- Neustart: **`kill -9 $(pidof me.jxl.kiosk_satellite)`**, nicht `am force-stop` – das greift am Echo nicht (App läuft weiter und schreibt ihre alten Prefs zurück).
- Prefs (`shared_prefs/FlutterSharedPreferences.xml`, root-sed): erst editieren, dann **sofort** kill -9. Die App schreibt die Datei bei jeder Einstellungsänderung komplett neu (z. B. Plugin-Schalter, Einstellungen schließen). `tools/set-skin-prefs.sh` macht das für die Design-Prefs; Start-URL per sed auf `flutter.ks.browser.start_url`.
