#!/bin/sh
# Push a dashboard to kiosks and restart the app (dashboards are read at start).
#   tools/devices/deploy.sh <dashboard> [ECHO|KITCHEN|PANEL ...]
# Without devices it goes to all three. The Echo leads the fleet and hands
# dashboards to the others, so a change must always reach the Echo too.
# Needs adb root on the kiosks.
set -e
cd "$(dirname "$0")"
. ./devices.env
NAME=$1; shift || true
FILE=../../dashboards/$NAME.json
[ -f "$FILE" ] || { echo "usage: deploy.sh <dashboard> [ECHO|KITCHEN|PANEL ...]  (no $FILE)"; exit 1; }
python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$FILE"
TARGETS=${*:-ECHO KITCHEN PANEL}
case " $TARGETS " in *" ECHO "*) ;; *) TARGETS="ECHO $TARGETS" ;; esac
for T in $TARGETS; do
  eval S=\$$T
  U=$(adb -s "$S" shell stat -c %U /data/data/me.jxl.kiosk_satellite/files | tr -d '\r')
  adb -s "$S" push "$FILE" /data/local/tmp/dash.json >/dev/null
  # kill -9, not am force-stop: force-stop does not stop the app on the Echo
  adb -s "$S" shell "D=/data/data/me.jxl.kiosk_satellite/files/dashboards/$NAME.dashboard.json; cp /data/local/tmp/dash.json \$D; rm /data/local/tmp/dash.json; chown $U:$U \$D; chmod 600 \$D; restorecon \$D 2>/dev/null; kill -9 \$(pidof me.jxl.kiosk_satellite); sleep 1; am start -n me.jxl.kiosk_satellite/.HomeAlias >/dev/null 2>&1; echo $T \$(md5sum \$D | cut -c1-8)"
done
