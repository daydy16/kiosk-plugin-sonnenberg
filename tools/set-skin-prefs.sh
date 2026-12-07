# usage: sh setnd3.sh <theme> <background-mode> <ui%> <text%>  (Edit bei laufender App, dann sofort kill -9; HOME startet sie neu)
P=/data/data/me.jxl.kiosk_satellite/shared_prefs/FlutterSharedPreferences.xml
sed -i -e '/name="flutter.ks.dashboards.theme"/d' -e '/name="flutter.ks.dashboards.background"/d' -e '/name="flutter.ks.dashboards.ui_scale"/d' -e '/name="flutter.ks.dashboards.text_scale"/d' $P
sed -i "s#</map>#    <string name=\"flutter.ks.dashboards.theme\">$1</string>\n    <string name=\"flutter.ks.dashboards.background\">$2</string>\n    <long name=\"flutter.ks.dashboards.ui_scale\" value=\"$3\" />\n    <long name=\"flutter.ks.dashboards.text_scale\" value=\"$4\" />\n</map>#" $P
U=$(stat -c %U /data/data/me.jxl.kiosk_satellite); chown $U:$U $P; chmod 660 $P; restorecon $P
kill -9 $(pidof me.jxl.kiosk_satellite)  # force-stop greift am Echo nicht
sleep 1
grep -o 'flutter.ks.dashboards[^<]*' $P
am start -n me.jxl.kiosk_satellite/.HomeAlias >/dev/null 2>&1
