# Plugin-ZIP aus /sdcard/Download per UI am Panel installieren (Hold-Modus vorher an)
. "$(dirname "$0")/geraete.env" || { echo "tools/geraete/geraete.env fehlt (Vorlage: geraete.env.example)"; exit 1; }
S=$PANEL; Z=$1
cd "$(dirname "$0")/../.."; export KIOSK=$S
adb -s $S shell input swipe 2 466 300 466 250; sleep 2; adb -s $S shell input swipe 150 120 150 290 300; sleep 1; adb -s $S shell input swipe 150 120 150 290 300; sleep 1
python3 tools/tapui.py "Einstellungen" || exit 1
for i in 1 2 3 4 5 6; do adb -s $S shell input swipe 240 420 240 80 400; sleep 1; adb -s $S shell sh /data/local/tmp/ui.sh | grep -q Plugin-Manager && break; done
python3 tools/tapui.py "Plugin-Manager" || exit 1
adb -s $S shell input swipe 240 420 240 100 400; sleep 1
python3 tools/tapui.py "Aus ZIP installieren" || exit 1
sleep 3
adb -s $S shell "input tap 399 32; sleep 1.5; input text $Z; sleep 1; input keyevent 66; sleep 3; input keyevent 61; sleep 0.5; input keyevent 61; sleep 0.5; input keyevent 21; sleep 0.5; input keyevent 66"
sleep 4; adb -s $S exec-out screencap -p > ${TMPDIR:-/tmp}/az-k.png
