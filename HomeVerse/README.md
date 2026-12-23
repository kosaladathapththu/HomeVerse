# HomeVerse

**Play the game. Improve your life.**

HomeVerse is an offline-first Flutter game. Complete a small task in your real home, tap its counterpart in a virtual room, and watch the room change. Spend earned coins on furniture and unlock playable collectibles.

## First day

1. Try the optional bedroom scene before signing in. Choose **Play offline as a guest** or use a local account. The demo transfers the bed reward only to a new home that includes a bedroom on the same day. Choosing **Remind me later** selects the bed reminder for a new bedroom. Review or disable it in routine setup.
2. Choose rooms and enable only relevant activities. On first setup, starter furniture is placed in each chosen room. Move pieces or return them to stock in Build. Existing homes keep their layouts. Tap the next task on **Home** to enter its room. Walk by tapping the floor, pinch to zoom, or tap a glowing object. **Today** provides the same actions without walking.
3. Confirm only what you actually did. HomeVerse records your observation and time. It cannot sense a real appliance, door or window. Use **Unknown** when unsure, or **Not applicable** to exclude an irrelevant activity from the chest goal.
4. In **Collection**, set a goal of one, three, five or all applicable scheduled activities. The goal caps at the number available. A day with zero applicable tasks pays no chest. Tap the ready chest to earn 40 XP, 30 coins and one gem once that local day.
5. Seven activities in a Monday-to-Sunday week earn 75 XP, 50 coins and a rotating garden item. Past prizes remain yours. Try the plant, lighting, pattern, pet and orchard games in the album. Plant turns advance only when you play.
6. Win the cat maze to name your companion, play together, add a charm and toggle following. Furniture gifts unlock at levels 5, 15, 20, 30 and 50, then every ten levels through 100. The level 50 trophy appears in Collection. Tap your coins for the shop and use Build to place items.

7. Open **Profile > Road to level 100** to preview rewards. At 9,900 XP choose **Enter Dream House** from Home. Pairs of rooms share a floor in saved order. Tap a room, then use door and stair shortcuts to visit its neighbors. Renamed rooms, extra rooms and decorations are included automatically. Lifetime XP continues after the final rank.

## Save compatibility and testing

Android uses local SQLite and Chrome uses SQLite WASM. Keep the browser origin and profile unchanged. The existing account save now includes dailyTarget, mutedRoutines, petName and petBow with defaults for older saves. The existing habit bonuses ledger stores one-time milestones and daily and weekly claims. The game controller serializes changes and the existing database transaction checks for conflicting saves. No table reset or schema upgrade is required.

The generated transparent sprites in assets/art/play_*.png are individual objects and movement poses. Room backgrounds, furniture and tappable objects are separate layers. The controller honors sound and haptic settings. Android reminders use the existing notification permission and quiet hours. Browser reminders run while the app is open.

Run flutter test for the guest tutorial, object interactions, saved rewards, next-day scheduling, collectible puzzles, collision and failure recovery. Widget tests use an in-memory save double. Device testing should use a test account before changing real responsibilities.

## Quick start (Windows / Android)

1. Install the current Flutter stable SDK and Android Studio; make sure `flutter` is on PATH. In Android Studio install Android SDK 35 or newer, platform tools and an emulator (or use a physical phone with USB debugging enabled). Accept Android licenses using `flutter doctor --android-licenses`.
2. Extract the ZIP into a normal folder, for example `C:\Projects\HomeVerse`. Avoid editing inside the ZIP.
3. Open PowerShell in the extracted **HomeVerse** folder (the folder with `pubspec.yaml`). Run:

   ```powershell
   flutter doctor
   powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap_android.ps1
   flutter analyze
   flutter test
   flutter devices
   flutter run
   ```

   Alternatively double-click `setup_android.bat` for the bootstrap. The script creates the native Android wrapper from your installed Flutter SDK in a temporary directory, copies only the Android folder, configures the notification receivers, SDK minimums, desugaring and launcher icons, and installs dependencies. It does **not** overwrite the supplied Dart source. The first setup requires internet. It is designed for the current Kotlin Gradle Flutter template.

4. On the welcome screen choose **Play offline as a guest** to start immediately, or create a local account. Create a home, select rooms, then use the five navigation tabs.

For macOS/Linux with an Android toolchain installed, run `bash scripts/bootstrap_android.sh`, followed by `flutter run`. Python 3 is required by that script.

## Chrome preview (Windows / web)

From the nested `HomeVerse` project directory containing `pubspec.yaml`, stop any running Flutter session and run:

```powershell
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d chrome --web-port=8080
```

The SQLite setup generates `web/sqlite3.wasm` and `web/sqflite_sw.js`. Keep the same browser profile, hostname and port to retain browser-local game saves. This is a separate local database from Android, with no cloud synchronization. Browser storage can be cleared by the browser or user. In Chrome press F12, then Ctrl+Shift+M, and select a mobile viewport (390 × 844 is the design size). Web photos are saved in the local game state; native scheduled notifications are disabled on the web, but in-app alerts remain available. Use Android for testing native device functions.

### Build an Android APK

After a successful local run:

```shell
flutter build apk --debug
```

The APK will be at `build/app/outputs/flutter-apk/app-debug.apk`. For a production release, configure your signing key and application ID before building a release APK. This bundle does not include a precompiled APK, Android SDK, Flutter SDK, or Gradle binaries. Android native scaffolding is generated by the supplied scripts. The project was not compiled in the preparation environment; run `flutter analyze`, `flutter test` and the manual checklist before relying on it.

## Interactive digital twin mode

The Home tab now renders a live isometric floor plan based on the rooms stored in your local save. Tap a room to enter, tap the floor to move your avatar, and tap placed furniture or registered appliances to interact. Decorate opens the existing drag-and-drop editor; room care rewards are still tied to self-confirmed real-life tasks. Browser preview is limited to 480 logical pixels. The room layout is automatically arranged, not a measured floor plan; movement is 2.5D without obstacle collision or live IoT data. All existing saves remain compatible.

## Game guide

| Screen | What to do |
|---|---|
| Welcome / account | Start as guest, register, or sign in locally |
| Home setup | Choose a home type/name and rooms |
| Home | Explore rooms, see your next task and open the chest |
| Rooms | Inspect room care, add rooms, mark a room tidy |
| Today | Use Quick Check, choose routines and manage reminders |
| Build | Select an owned item, tap the floor, drag to move, rotate or return to stock |
| Shop | Buy furniture using earned virtual coins; some items require a level |
| Collection | Open chests, play unlocked missions and visit your pet |
| Profile / Appliances | Manage devices, photos and maintenance |
| Appliance details | Track warranty and service dates; record a completed service |
| Service history | Review previous service records |
| Profile / avatar | Review progress and change avatar colors and hair |
| Achievements | Claim earned rewards once |
| Energy | Log daily kWh and optional LKR/kWh cost; see seven-day chart and monthly total |
| Notifications | Read game alerts and service reminders |
| Settings | Change names, sounds, haptics, reminders, sign out or delete account |

## Local storage and architecture

- `lib/main.dart`: entry point, onboarding, authentication and shell.
- `lib/game.dart`: pure Dart rules, models, catalog and save serialization.
- `lib/storage.dart`: SQLite database and local account management.
- `lib/services.dart`: observable controller, save queue, sound, photos and device reminders.
- `lib/theme.dart`: reusable game UI components.
- `lib/home_screens.dart`: dashboard, rooms, missions and interactive builder.
- `lib/appliance_screens.dart`: appliance management and service records.
- `lib/player_screens.dart`: shop, avatar, achievements, energy, notifications and settings.
- `assets/database/schema.sql`: SQLite schema, automatically executed on first launch. No separate SQL server required.
- `assets/art/`: bundled illustrations and furniture sprites; `assets/audio/`: short original reward/tap sound cues.
- `test/game_test.dart`: game rule tests to run with `flutter test`.

The database is created in the application's private data directory. `accounts` stores a unique local email, display name and salted PBKDF2-HMAC-SHA256 password hash; `saves` stores a JSON state snapshot per account; `settings` stores the current local session. Guest data is stored separately from registered accounts. Room, appliance, currency and mission updates are saved after changes. Camera/gallery images are copied into application storage. This is a device-local account system, not a cloud authentication service; no cross-device sync or password recovery is provided. SQLite game records are not independently encrypted. Clearing app data or uninstalling may erase saved progress. The included template database in `docs/` is for inspection, not needed at runtime.

Enable maintenance reminders in Settings and grant notification permission. Local notifications are scheduled approximately seven days before service at 9 AM (inexact OS delivery); due or near-due reminders are scheduled shortly after enabling/updating reminders. In-app due alerts are also available. Android OS restrictions can delay delivery. Care scores are game indicators, not appliance diagnostics. Energy costs are estimates using your entered rate. The virtual shop does not accept real money.

## Verification and troubleshooting

See `docs/TEST_PLAN.md` for test cases and `docs/IMPLEMENTATION_NOTES.md` for scope and limitations. The gameplay update passed Flutter analysis and 47 tests. A separate Chrome check verified the compiled tutorial, guest creation and SQLite WASM reload. The Android 16 device check covered installing the update, a cold launch and startup errors. It did not change the owner's real activities.

- Flutter command missing: install Flutter SDK and update PATH.
- Gradle/SDK problem: update Flutter stable, install Android SDK 35 or higher, use Android Studio's supported JDK, then run `flutter doctor -v`.
- No devices: start an emulator or enable USB debugging and approve the USB prompt; run `flutter devices`.
- Dependency download fails: check internet access; rerun `flutter pub get`.
- Notification missing: enable notifications in Settings and Android app permissions; test with a near-due date, allowing for inexact scheduling.

For iOS, use a Mac with Xcode and Flutter, generate an iOS wrapper in a temporary project, copy its `ios` directory into this project and add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` to `ios/Runner/Info.plist` before running. iOS setup and testing are outside the supplied Android bootstrap.

## Digital twin implementation update

The world uses Flutter widgets and a lightweight 2.5D sprite renderer in lib/world.dart. Seven room backgrounds support separate layers for the character, furniture, appliances and responsibilities. The approved character and matching generated movement frames use bounded image decoding.

`lib/placement.dart` contains normalized floor snapping, wall bounds, furniture spacing and sampled walking collision rules. Build and explore share the same floor projection. `RoomStage` interpolates character movement and sorts the actor and objects by floor depth. Houses support pinch zoom; rooms support pinch zoom, custom names and moving earlier in the saved house order. Existing purchases, daily rewards, service history and local authentication remain available.

No database schema migration or deletion is performed. Room naming and arrangement use existing room JSON fields and array order. Old furniture records retain their saved normalized coordinates; the upgraded projection changes their screen positions in both modes consistently. Existing overlapping furniture is preserved; move it to a clear tile before further placement nearby. Keep Chrome at localhost:8080 to retain the same browser storage origin.

Run from this directory:

```powershell
flutter pub get
flutter run -d chrome --web-port=8080
```

For Android, the native wrapper has been generated and configured with notification receivers, desugaring and the project launcher icons. Connect an authorized phone or start an emulator:

```powershell
flutter devices
flutter run -d YOUR_DEVICE_ID
flutter build apk --debug
```

If the system drive lacks space for Gradle, select a cache on a drive with free space before building:

```powershell
$env:GRADLE_USER_HOME = "$PWD\.gradle-cache"
flutter build apk --debug
```

Verification commands:

```powershell
dart format lib test
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
```

### Runtime limits

Movement checks a straight line against spacing radii. An obstructed route can require another tap. Individual action poses use the blue outfit. Outfit and hair preferences appear when the character is standing. The room artwork is pre-rendered. Some less common tasks use fallback icons.

The release build currently uses the project's debug signing configuration. Configure a private release key before distributing a store build. Keep the same signing identity for in-place updates. Test alerts, camera permissions, low-memory performance and the full saved-account journey on representative phones before distribution.
