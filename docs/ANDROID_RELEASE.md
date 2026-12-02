# Android release builds and on-device testing

## 1. Create a release signing key (once)

Do this once and **back the key up**. If the key is lost, you can never ship
an update to the same app on Google Play. Keep it outside the repository.

PowerShell (Windows). `keytool` ships with the JDK that Android Studio
bundles:

```powershell
mkdir E:\keys
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v `
  -keystore E:\keys\driver_nav_upload.jks `
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 `
  -alias upload
```

Then create `android/key.properties` (this file is git-ignored):

```properties
storePassword=<the store password you chose>
keyPassword=<the key password you chose>
keyAlias=upload
storeFile=E:/keys/driver_nav_upload.jks
```

Use forward slashes in `storeFile`. Never commit `key.properties` or the
`.jks` file.

Without `key.properties` the release build still works but is signed with
the debug key; Gradle prints a warning (visible with `flutter build apk --release -v`). A debug-signed APK is fine for
testing on your own phone, but cannot go to Google Play and cannot be
installed over a properly signed build (uninstall first).

## 2. Build

```powershell
flutter clean
flutter pub get
flutter build apk --release           # single APK for sideloading
flutter build apk --release --split-per-abi   # smaller APKs, one per CPU type
flutter build appbundle --release     # .aab for Google Play
```

Outputs:

- `build\app\outputs\flutter-apk\app-release.apk`
- `build\app\outputs\flutter-apk\app-arm64-v8a-release.apk` (most modern phones)
- `build\app\outputs\bundle\release\app-release.aab`

## 3. Test on a phone in real time

Debug mode is slow by design (no ahead-of-time compilation), so frame drops
there say nothing about real performance. Use:

| Goal | Command |
| --- | --- |
| Real speed, real behaviour | `flutter run --release` |
| Real speed plus performance tools | `flutter run --profile`, then press `v` for DevTools |
| Hot reload while developing | `flutter run` (debug) |
| Logs from our app only | `flutter logs` or `adb logcat -s flutter` |
| Install a built APK | `flutter install --release` or `adb install -r build\app\outputs\flutter-apk\app-release.apk` |

### Log lines you can ignore on Xiaomi / MIUI phones

These come from the phone's system and graphics drivers, not from this app,
and appear for every app:

- `E/gralloc4 ... Empty SMPTE 2094-40 data`
- `E/ion ... ioctl ... failed`
- `E/FileUtils ... err write to mi_exception_log`
- `D/hw-ProcessState ... Binder ioctl ...`
- `W/MirrorManager`, `MiuiProcessManager`, `HandWritingStubImpl`
- `I/Choreographer: Skipped N frames` and `Davey!` **in debug mode** during
  start-up

Real app errors look like `E/flutter` or `I/flutter` lines with a Dart stack
trace, or `E/AndroidRuntime: FATAL EXCEPTION`.

### Keep tracking alive with the screen off (Xiaomi / MIUI)

During a journey the app runs a location foreground service with an ongoing
"Journey active" notification, so GPS and stop alerts continue with the
screen off. MIUI can still kill it. On each driver's phone:

1. Settings → Apps → Driver Navigation → Battery saver → **No restrictions**.
2. Settings → Apps → Driver Navigation → **Autostart** on.
3. Open recent apps, long-press Driver Navigation and tap the **lock** icon.
4. Allow notifications when the app asks.

The navigation screen shows a "Battery saver may stop tracking" warning with
a **Fix** button while Android's battery optimisation is still on.

## 4. Before publishing (Phase 10 checklist)

- [ ] Release key created, backed up, `key.properties` set
- [ ] Final application ID confirmed (currently `com.axentrasoft.driver_navigation_app`; it cannot change after the first Play upload)
- [ ] App icon and name
- [ ] `version:` in `pubspec.yaml` bumped (`1.0.0+1` → name + build number)
- [ ] Play Console: foreground-service (location) declaration and privacy policy
- [ ] Full real-device test run (see the Phase 9 test list)
