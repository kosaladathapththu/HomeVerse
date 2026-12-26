# HomeVerse habit simulation implementation

## Delivered gameplay

Home exploration remains the main entry point. Selected responsibilities create independent, tappable objects inside rooms. Players walk around objects, inspect their current observation, confirm real-life completion and receive a visual response and saved rewards. The Missions tab provides a quick alternative.

- Household responsibility suggestions cover Bedroom, Living room, Kitchen, Bathroom, Study, Utility room and Garden.
- Players explicitly choose relevant activities. Responsibility objects cost no coins. Activities can be paused and edited.
- Custom activities support descriptions, rooms, objects, categories, priorities, preferred times, reminders, start dates and normalized object positions.
- Daily, weekly, selected weekdays, custom intervals, one-time and optional recurrence use the local calendar. Plant suggestions start with a configurable seven-day interval.
- Morning, leaving-home and evening groups show progress. Completing a selected routine awards 50 XP and 25 coins once per day.
- Explicit confirmation records observations. Unknown and not-applicable states remain available. Safety observations need fresh confirmation on their next scheduled day. Off-day plant visuals retain the previous observation.
- Completion rewards default to 20 XP and 10 coins. Rubbish suggestions award 15 XP and 5 coins. Duplicate occurrence rewards are blocked.
- A daily chest awards 40 XP, 30 coins and one gem after completing all selected scheduled activities. A seven-activity calendar-week challenge awards 75 XP and 50 coins once.
- Collectible milestones include plants, a miniature cottage, an outfit, a companion-pet album entry and an expansion album entry. Seven completions also award a placeable plant. Twenty completions award a bookshelf. Album completion has a single bonus.
- Existing XP, levels, currencies, achievements, furniture inventory and appliance management remain available. New level titles cover the requested milestones.
- Saved daily schedules support daily, weekly and monthly completion rates, completed-activity charts, routine totals and frequently missed recorded occurrences.
- Selected reminders support quiet hours, per-activity switches, native Android scheduling and browser in-app alerts. Native responsibility reminders are scheduled over the coming seven days whenever schedules synchronize.
- Appliance details can add a maintenance responsibility using the recorded service date. Players can edit its weekly schedule in Missions.

## Interfaces

The existing splash/loading, welcome, authentication, home creation, room picker, world exploration, room details, furniture shop, builder, inventory, player profile, achievements, appliance forms, maintenance history, notifications and settings remain connected.

New interfaces provide household responsibility selection, editable custom responsibilities, routine-filtered daily activities, object confirmation details, weekly rewards, a daily chest, a collectible album, habit statistics and reminder preferences. Routine configuration is reached from the home screen and Missions after home creation.

## Visual assets

The existing approved character, room environment and furniture are reused. Profile and world views now share the same full-body character renderer. The character has a ground shadow and retains existing tweened movement and direction changes. The green outfit becomes selectable at level 5.

New assets were generated with the built-in imagegen tool, inspected and copied into `assets/art/`.

| Asset | Purpose |
| --- | --- |
| `habit_sink.png` | Dirty sink and dishes |
| `habit_sink_clean.png` | Empty polished sink after confirmation |
| `habit_bed_untidy.png` | Rumpled bedding before confirmation |
| `habit_avatar_green.png` | Forest-green outfit variant |

The existing `bed.png` supplies the tidy state. Sprite transitions use animated switching, opacity, reward stars and care effects. Confirming room lights changes a room-lighting overlay. Textured backgrounds remain separate from interactive sprite nodes. Decoded object images are capped at a 256-pixel cache width.

### Generation prompts

1. Create a single game sprite asset for HomeVerse, stylized realistic 3D isometric household game. A stainless steel kitchen sink in an oak countertop unit with a small pile of dirty dishes, three-quarter isometric view, warm natural light upper left, detailed textures, soft contact shadow. Entire object isolated on genuine transparent background, centered, no labels, no floor, no room, no UI. Render suitable to sit beside realistic wooden furniture sprites at mobile size.
2. Create the clean state of this exact isometric game sprite. Preserve cabinet, faucet, countertop, plant, soap dispenser, perspective, framing, scale, warm lighting and transparent background exactly. Remove all plates, bowls, mugs, glasses, food residue and dish towel. Leave a clean empty polished stainless steel sink. No other changes.
3. Create an untidy variant of this exact isometric bed game sprite. Preserve the blue upholstered frame, camera perspective, object scale, cream and blue bedding colors, soft upper-left lighting and whole-object framing. Make the duvet rumpled and partly pulled aside and pillows disorganized. Isolated transparent background. No people, floor, UI or text. Match the existing sprite precisely.
4. Create one exact outfit color variant of this approved HomeVerse full-body game character. Change ONLY blue fabric of the hoodie to forest green and blue fabric accents of shoes to matching forest green. Keep face, hair, skin, body, pose, cargo pants, white shirt, white fabric trim, shoelaces, detailed realistic stylized 3D rendering, perspective and lighting exactly the same. Entire full body including feet in frame, centered with minimal transparent padding, genuinely transparent background. No text or other objects.

## Persistence and migration

SQLite moves from schema version 1 to 2. The upgrade creates `habit_definitions`, `habit_occurrences` and `reward_transactions` using idempotent SQL. Each table uses an account identifier and entry key as its composite primary key, with an account foreign key.

The existing `accounts`, `settings` and `saves` tables are retained. The existing save JSON gains a version marker and an additive `habits` section containing definitions, per-occurrence visual observations, completion history, reward transactions, collectibles, bonus claims, quiet hours and daily schedule snapshots. Old saves deserialize with empty habit data and retain their existing progress.

Saving updates the snapshot and the three derived habit tables in one SQLite transaction. Controller changes are serialized. Failed writes restore the pre-action state. Optimistic snapshot comparison rejects stale writes from another window and reloads the latest state before the player repeats the action.

The Chrome SQLite WASM and IndexedDB initialization and database filename are retained. Browser storage still belongs to the browser profile, hostname and port.

## Verification

All 34 Flutter tests passed on commit `7e50f5a` with `flutter test --no-pub --concurrency=1`. Dependency resolution succeeded and the last completed analyzer run reported no issues. An earlier web build succeeded. The latest web rebuild and Chrome test run have no confirmed result. The Android build stalled on dependency downloads amid C drive exhaustion. The retry used D drive storage, but no debug APK was available at verification time.

The automated coverage includes recurrence, date renewal, routine rewards, object observations, repeat confirmations, XP and coins, titles, collectibles, old-save compatibility, migration SQL contracts, mobile layouts, room-object interaction, persisted completion snapshots, failed-write rollback, serialized confirmations, furniture placement and movement collision.

## Remaining limitations

- Several household objects use existing furniture artwork or semantic icons with state effects. A complete set of realistic before-and-after sprites for every object remains unfinished.
- Seven separate room environments now appear in the home gallery, setup, editor and exploration. Built-in architecture and fixtures are static artwork. Player furniture and activity sprites are independent layers.
- Movement uses a full-body sprite with tweening and flipping. Multi-frame walking, collision-aware pathfinding and continuous idle animation remain unfinished.
- Character customization currently provides blue and green outfits. Additional hair, skin and outfit render variants remain unfinished. Earlier saved customization values remain stored.
- Pet and expansion collectibles currently appear in the album. Animated room pets and a dedicated expansion-unlock experience remain unfinished.
- Statistics use schedules recorded on days the application was opened. Missing earlier schedules are unavailable for historical completion-rate reconstruction.
- Native reminders are scheduled over a seven-day horizon and refresh when the application synchronizes. Device notification delivery and background behavior require physical Android testing.
- Migration SQL and legacy JSON compatibility have automated tests. An upgrade against a copy of a real user database and cross-window persistence require additional end-to-end verification.
- Manual browser verification was blocked by the unavailable browser automation host and a native-window timeout.
- The attached scope exceeds the delivered visual and animation coverage. Further work is required before claiming every requested interface and asset meets the full product vision.

## Run locally

PowerShell commands for this machine use the working SDK at `D:\Software\fluter\flutter`. C drive ran out of space during verification, so task-local temporary storage is on D drive.

```powershell
Set-Location 'D:\Local Repository\HomeVerse\HomeVerse'
New-Item -ItemType Directory -Force '.dart_tool/task_temp' | Out-Null
$env:TEMP = Join-Path $PWD '.dart_tool/task_temp'
$env:TMP = $env:TEMP
& 'D:\Software\fluter\flutter\bin\flutter.bat' pub get
& 'D:\Software\fluter\flutter\bin\flutter.bat' run -d chrome --web-port=8080
```

The preview server started during this session uses `http://localhost:8080`. Stop that server before starting another process on the same port.

```powershell
& 'D:\Software\fluter\flutter\bin\dart.bat' format lib test
& 'D:\Software\fluter\flutter\bin\flutter.bat' analyze
& 'D:\Software\fluter\flutter\bin\flutter.bat' test --concurrency=1
& 'D:\Software\fluter\flutter\bin\flutter.bat' test --platform chrome --concurrency=1
& 'D:\Software\fluter\flutter\bin\flutter.bat' build web
& 'D:\Software\fluter\flutter\bin\flutter.bat' build apk --debug
```

The web output directory is `build/web`. A successful Android debug build produces `build/app/outputs/flutter-apk/app-debug.apk`.
