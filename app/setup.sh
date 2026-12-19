#!/usr/bin/env bash
# Generates the android/ios/web folders and patches permissions for networking + photo picking.
set -e
cd "$(dirname "$0")"
flutter create --org com.example --project-name birthday_gift . 
flutter pub get

MANIFEST=android/app/src/main/AndroidManifest.xml
if ! grep -q "android.permission.INTERNET" "$MANIFEST"; then
  sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application#' "$MANIFEST"
fi
if ! grep -q usesCleartextTraffic "$MANIFEST"; then
  sed -i 's#<application#<application android:usesCleartextTraffic="true"#' "$MANIFEST"
fi

PLIST=ios/Runner/Info.plist
if [ -f "$PLIST" ] && ! grep -q NSPhotoLibraryUsageDescription "$PLIST"; then
  python3 - <<'PY'
p = "ios/Runner/Info.plist"
s = open(p).read()
extra = ("\t<key>NSPhotoLibraryUsageDescription</key>\n\t<string>Pick photos for the birthday gift.</string>\n"
         "\t<key>NSAppTransportSecurity</key>\n\t<dict><key>NSAllowsLocalNetworking</key><true/></dict>\n")
i = s.rindex("</dict>")
open(p, "w").write(s[:i] + extra + s[i:])
PY
fi
echo "Done. Run:  flutter run   (emulator)   or   flutter run --dart-define=API_BASE=http://YOUR_PC_IP:8000"
