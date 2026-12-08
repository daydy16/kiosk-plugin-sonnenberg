# Run ON the kiosk as root:  sh skin-prefs.sh <skin> <background> <ui%> <text%>
# e.g. sh skin-prefs.sh plugin:sonnenberg-kiosk/sonnenberg theme 100 100
# The app rewrites its prefs on every settings change, so edit, then kill -9
# right away (am force-stop does not stop it on the Echo); HOME restarts it.
P=/data/data/me.jxl.kiosk_satellite/shared_prefs/FlutterSharedPreferences.xml
sed -i -e '/name="flutter.ks.dashboards.theme"/d' -e '/name="flutter.ks.dashboards.background"/d' -e '/name="flutter.ks.dashboards.ui_scale"/d' -e '/name="flutter.ks.dashboards.text_scale"/d' $P
sed -i "s#</map>#    <string name=\"flutter.ks.dashboards.theme\">$1</string>\n    <string name=\"flutter.ks.dashboards.background\">$2</string>\n    <long name=\"flutter.ks.dashboards.ui_scale\" value=\"$3\" />\n    <long name=\"flutter.ks.dashboards.text_scale\" value=\"$4\" />\n</map>#" $P
U=$(stat -c %U /data/data/me.jxl.kiosk_satellite); chown $U:$U $P; chmod 660 $P; restorecon $P
kill -9 $(pidof me.jxl.kiosk_satellite)
sleep 1
grep -o 'flutter.ks.dashboards[^<]*' $P
am start -n me.jxl.kiosk_satellite/.HomeAlias >/dev/null 2>&1
