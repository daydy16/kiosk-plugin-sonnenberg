# Dashboard + optional Prefs aufs Panel; App neu starten
. "$(dirname "$0")/geraete.env" || { echo "tools/geraete/geraete.env fehlt (Vorlage: geraete.env.example)"; exit 1; }
S=$PANEL; cd "$(dirname "$0")/../.."
adb -s $S push arbeitszimmer.dashboard.json /data/local/tmp/a.json >/dev/null
adb -s $S shell 'D=/data/data/me.jxl.kiosk_satellite/files/dashboards/arbeitszimmer.dashboard.json; cp /data/local/tmp/a.json $D; chown u0_a121:u0_a121 $D; chmod 600 $D; restorecon $D; kill -9 $(pidof me.jxl.kiosk_satellite); sleep 1; am start -n me.jxl.kiosk_satellite/.HomeAlias >/dev/null 2>&1; md5sum $D'
