#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v flutter >/dev/null || { echo 'Install Flutter stable and add it to PATH first.'; exit 1; }
if [ ! -f android/gradlew ]; then
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  flutter create --platforms=android --org com.homeverse --project-name homeverse --no-pub "$tmp/homeverse"
  [ ! -d android ] || { echo 'Back up and remove incomplete android directory first.'; exit 1; }
  cp -R "$tmp/homeverse/android" .
fi
python3 - <<'PY'
from pathlib import Path
import shutil
p=Path('android/app/src/main/AndroidManifest.xml');s=p.read_text().replace('android:label="homeverse"','android:label="HomeVerse"')
if 'android.permission.POST_NOTIFICATIONS' not in s:s=s.replace('<application','<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/><uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/><application')
if 'ScheduledNotificationReceiver' not in s:s=s.replace('</application>','<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/><receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver"><intent-filter><action android:name="android.intent.action.BOOT_COMPLETED"/><action android:name="android.intent.action.MY_PACKAGE_REPLACED"/><action android:name="android.intent.action.QUICKBOOT_POWERON"/><action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/></intent-filter></receiver></application>')
p.write_text(s)
p=Path('android/app/build.gradle.kts')
if not p.exists():raise SystemExit('Upgrade to the current Flutter Kotlin Gradle template.')
s=p.read_text().replace('compileSdk = flutter.compileSdkVersion','compileSdk = maxOf(flutter.compileSdkVersion, 35)').replace('minSdk = flutter.minSdkVersion','minSdk = maxOf(flutter.minSdkVersion, 23)')
if 'isCoreLibraryDesugaringEnabled' not in s:s=s.replace('compileOptions {','compileOptions {\n        isCoreLibraryDesugaringEnabled = true')
if 'desugar_jdk_libs' not in s:s+='\ndependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }\n'
p.write_text(s);shutil.copytree('scripts/android-res','android/app/src/main/res',dirs_exist_ok=True)
PY
flutter pub get
echo 'Android project ready. Run: flutter run'
