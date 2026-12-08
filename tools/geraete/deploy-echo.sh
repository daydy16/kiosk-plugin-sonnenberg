. "$(dirname "$0")/geraete.env" || { echo "tools/geraete/geraete.env fehlt (Vorlage: geraete.env.example)"; exit 1; }
S=$ECHO; cd "$(dirname "$0")/../.."
adb -s $S push wohnzimmer.dashboard.json /data/local/tmp/w.json >/dev/null
adb -s $S shell 'D=/data/data/me.jxl.kiosk_satellite/files/dashboards/wohnzimmer.dashboard.json; cp /data/local/tmp/w.json $D; chown u0_a125:u0_a125 $D; chmod 600 $D; restorecon $D; kill -9 $(pidof me.jxl.kiosk_satellite); sleep 1; am start -n me.jxl.kiosk_satellite/.HomeAlias >/dev/null 2>&1; md5sum $D'
