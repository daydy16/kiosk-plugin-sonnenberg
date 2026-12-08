cd "$(dirname "$0")/../.."
. "$(dirname "$0")/geraete.env" || { echo "tools/geraete/geraete.env fehlt (Vorlage: geraete.env.example)"; exit 1; }
for S in $ECHO $KUECHE; do
  U=$(adb -s $S shell stat -c %U /data/data/me.jxl.kiosk_satellite/files | tr -d '\r')
  adb -s $S push kueche.dashboard.json /data/local/tmp/k.json >/dev/null
  adb -s $S shell "D=/data/data/me.jxl.kiosk_satellite/files/dashboards/kueche.dashboard.json; cp /data/local/tmp/k.json \$D; chown $U:$U \$D; chmod 600 \$D; restorecon \$D; rm /data/local/tmp/k.json; kill -9 \$(pidof me.jxl.kiosk_satellite); sleep 1; am start -n me.jxl.kiosk_satellite/.HomeAlias" >/dev/null 2>&1
  adb -s $S shell md5sum /data/data/me.jxl.kiosk_satellite/files/dashboards/kueche.dashboard.json
done
