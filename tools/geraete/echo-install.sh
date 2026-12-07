# Plugin-ZIP am Echo per UI installieren (Hold-Modus an); danach Bestätigung bei (815,580)
S=<geraet>:5555; Z=$1
cd "$(dirname "$0")/../.."; export KIOSK=$S
adb -s $S shell input swipe 2 770 500 770 250; sleep 2
python3 tools/tapui.py "Einstellungen" || exit 1
for i in 1 2 3 4 5 6 7 8; do adb -s $S shell sh /data/local/tmp/ui.sh | grep -q 'content-desc="Plugin-Manager' && break; adb -s $S shell input swipe 250 700 250 150 400; sleep 1; done
python3 tools/tapui.py "Plugin-Manager" || exit 1
for i in 1 2 3 4; do adb -s $S shell sh /data/local/tmp/ui.sh | grep -q "Aus ZIP" && break; adb -s $S shell input swipe 880 700 880 150 400; sleep 1; done
python3 tools/tapui.py "Aus ZIP installieren" || exit 1
sleep 3
adb -s $S shell "input tap 1160 75; sleep 1.5; input text $Z; sleep 1; input keyevent 66; sleep 3; input keyevent 61; sleep 0.5; input keyevent 61; sleep 0.5; input keyevent 21; sleep 0.5; input keyevent 66"
sleep 4; adb -s $S exec-out screencap -p > ${TMPDIR:-/tmp}/echo-k.png
