# Plugin-ZIP an der Küchen-T550 per UI installieren (Hold-Modus an). Picker zeigt Downloads als Raster,
# neueste Datei oben links. Danach Bestätigung bei (643,519), dann kill -9 + Start.
. "$(dirname "$0")/geraete.env" || { echo "tools/geraete/geraete.env fehlt (Vorlage: geraete.env.example)"; exit 1; }
S=$KUECHE
cd "$(dirname "$0")/../.."; export KIOSK=$S
adb -s $S shell input keyevent 224; sleep 2
adb -s $S shell input swipe 2 630 400 630 250; sleep 2
python3 tools/tapui.py "Einstellungen" || exit 1
for i in 1 2 3 4 5 6; do adb -s $S shell sh /data/local/tmp/ui.sh | grep -q 'Plugin-Manager' && break; adb -s $S shell input swipe 200 700 200 300 400; sleep 1.5; done
python3 tools/tapui.py "Plugin-Manager" || exit 1
adb -s $S shell 'sleep 2; for i in 1 2 3 4; do input swipe 700 700 700 150 400; sleep 1; done; input tap 600 550; sleep 8; input tap 100 330'
sleep 4; adb -s $S exec-out screencap -p > ${TMPDIR:-/tmp}/kueche-k.png
