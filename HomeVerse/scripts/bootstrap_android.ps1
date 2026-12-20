# Run from PowerShell, from the extracted HomeVerse folder.
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) { throw 'Flutter is not on PATH. Install Flutter stable, then reopen PowerShell.' }
function Run-Flutter { & flutter @args; if ($LASTEXITCODE -ne 0) { throw "Flutter command failed: $args" } }
if (-not (Test-Path 'android/gradlew.bat')) {
    $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('homeverse-' + [guid]::NewGuid().ToString('N'))
    try {
        Run-Flutter create --platforms=android --org com.homeverse --project-name homeverse --no-pub $temp
        if (Test-Path 'android') { throw 'An incomplete android directory exists. Back it up and remove it before running this script again.' }
        Copy-Item (Join-Path $temp 'android') 'android' -Recurse
    } finally { if (Test-Path $temp) { Remove-Item $temp -Recurse -Force } }
}
$manifest = 'android/app/src/main/AndroidManifest.xml'
$m = Get-Content $manifest -Raw
$m = $m.Replace('android:label="homeverse"','android:label="HomeVerse"')
if ($m -notmatch 'android.permission.POST_NOTIFICATIONS') {
    $m = $m.Replace('<application', '<uses-permission android:name="android.permission.POST_NOTIFICATIONS" /><uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" /><application')
}
if ($m -notmatch 'ScheduledNotificationReceiver') {
    $receivers = @'
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver"><intent-filter><action android:name="android.intent.action.BOOT_COMPLETED"/><action android:name="android.intent.action.MY_PACKAGE_REPLACED"/><action android:name="android.intent.action.QUICKBOOT_POWERON"/><action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/></intent-filter></receiver>
'@
    $m = $m.Replace('</application>', $receivers + '</application>')
}
Set-Content $manifest $m -Encoding UTF8
$gradle = 'android/app/build.gradle.kts'
if (Test-Path $gradle) {
    $g = Get-Content $gradle -Raw
    if ($g -notmatch 'isCoreLibraryDesugaringEnabled') { $g = $g.Replace('compileOptions {', "compileOptions {`n        isCoreLibraryDesugaringEnabled = true") }
    $g = $g.Replace('compileSdk = flutter.compileSdkVersion','compileSdk = maxOf(flutter.compileSdkVersion, 35)')
    $g = $g.Replace('minSdk = flutter.minSdkVersion','minSdk = maxOf(flutter.minSdkVersion, 23)')
    if ($g -notmatch 'desugar_jdk_libs') { $g += "`ndependencies {`n    coreLibraryDesugaring(`"com.android.tools:desugar_jdk_libs:2.1.4`")`n}`n" }
    Set-Content $gradle $g -Encoding UTF8
} else { throw 'This bootstrap expects the current Flutter Kotlin Gradle template. Upgrade Flutter stable and recreate Android.' }
Get-ChildItem 'scripts/android-res' -Directory | ForEach-Object { Copy-Item $_.FullName 'android/app/src/main/res' -Recurse -Force }
Run-Flutter pub get
Write-Host 'Android project ready. Run: flutter run' -ForegroundColor Green
