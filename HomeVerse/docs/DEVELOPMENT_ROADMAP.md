# HomeVerse development roadmap

## Batch 1: guided play and progression (source implementation)
- Time-based greeting, clear routine labels, capped daily-goal progress and direct room guidance.
- Guided activity button, animated walk before the question, target star and object art in the confirmation dialog.
- XP-based adventure trail through level 100, aligned with the existing furniture gifts and Dream House unlock.
- Replayable practice scene with no real rewards or changes to responsibilities.
- Existing Dream House, save schema, accounts, mini-games, notifications and collections retained.

Verification: adventure rule tests are included. Run Flutter analysis and tests, then verify on a separate guest profile on Android and Chrome. This batch has not been compiled or device-tested by the remote editor.

## Batch 2: living rooms and usable collectibles (source implementation)
- Four virtual time-of-day atmospheres, sunlight motes, garden butterflies and night fireflies.
- Isolated paint layer, reduced-motion support, and no continuous animation in room previews.
- Walking destination feedback and corrected isometric facing direction.
- First-win mini-game celebration and explicit replay message.
- Collectible furniture reward previews and direct navigation to Build with the gift selected. Existing placement and stock validation still apply.
- No new dependencies, no save migration and no additional currency grants.

Verification: scene period and collectible prize mapping tests added. Flutter compilation, runtime visual checks and performance measurement remain pending.

## Remaining work
- Further sprite quality and character animation polish, depending on device visual feedback.
- Additional chapter experiences and mini-game improvements.
- Implement validated versioned backup and restore, excluding credentials and reviewing photo handling.
- Test all existing and new flows, accessibility, Android release build and browser compatibility.

## Batch 3: daily-life usability and stabilization
Existing changes on the branch include the compact Today dashboard, custom
calendar with attendance tracking, routine and calendar reminders, redesigned
room editor, profile passport and categorized albums.

Follow-up: remove four reported analyzer notices; exclude skipped activities
from daily goal and room counts without granting completion rewards; add a
calendar shortcut on Home. No database schema change.

The user's local baseline before this follow-up passed 82 tests. A new
regression test for skipped activities is included; analysis, tests and Android
verification of this follow-up must be run locally.

Still to do: physical-device verification (including name changes and reminder
delivery), additional visual polish, safe backup/restore and optional sync.

## Batch 4: portable local backup and transfer
- Settings > Backup & transfer: copy current progress as a versioned text
  backup and paste a backup for validation and preview before replacement.
- Includes gameplay and personal calendar progress, rewards and inventory.
  Excludes credentials and appliance photos/paths.
- Uses the existing transactional SQLite save and conflict detection.
  Requires explicit replacement confirmation; never merges profiles.
- Restored reminders are disabled until enabled on the destination device.
  A new game-shell key resets stale screen selections after restore.
- Backup checksum detects corruption, not tampering; backups are unencrypted.
  Keep copies private. No cloud service or new dependency.
- Unit tests cover valid round trip, corruption, size, version and malformed
  records. Run local Flutter analysis and tests; transfer between real devices
  is not yet verified.

Future: optional encrypted file export and cloud synchronization; further
real-life visual polish and Android release testing.

## Batch 5: real-life companion and weekly journey
- Home suggests tasks for the current routine; respects Busy, Rest, Away and
  a same-day decision not to leave. Other tasks stay accessible in Today.
- Natural prompts in room guidance and confirmation dialogs, without
  inferring appliance states or granting automatic completion.
- Skipped objects are visually paused, not shown as urgently pending;
  object transition duration respects reduced-motion preferences.
- Profile > My life journey: seven-day history with separate home, personal,
  attendance, skipped, not-going and unconfirmed counts; earlier weeks
  can be browsed. Reports are read-only and use current calendar records.
- No schema or reward changes. Existing iOS platform files are retained.
- Regression tests added; local Flutter analysis, tests and device verification
  are required. No new visual assets were needed for this batch.

## Batch 6: easier decorating and room navigation
- Quick place finds a free floor tile using the same collision rules as manual
  placement. No purchase or movement of other objects is automatic.
- One-step undo/redo for furniture placement, move (including drag), rotation
  and removal. Session only; verifies room layout, current stock and obstacles
  before restoring. Does not roll back unrelated progress or rewards.
- Character can route around furniture using a bounded grid and collision-checked
  segments. Reduced motion still works; inaccessible objects remain manually
  confirmable. A crowded room may require choosing another destination.
- Tests cover routing, quick placement, undo/redo and stale layout protection.
  No new dependencies, assets or database schema changes. Run local analysis and
  tests, and verify both room movement and decorating on a phone.

## Batch 7: colorful personal planner and album shortcuts
- Month/week layouts, localized weekday alignment, date navigation that keeps
  the selected day when changing months, and color-coded Home/Tasks/Events.
- Compact daily agenda with filters, collapsed finished decisions and routines,
  attendance prompts, quick task confirmation and separate event/habit creation.
- Future completion restrictions and existing calendar recurrence/reward rules
  preserved. No automatic attendance or new reward grants.
- Owned furniture and milestone album entries open the room decorator with
  the selected available item. No purchase or placement occurs automatically.
- Existing data and reminders retained; no dependencies or schema changes.
- Added calendar view unit tests. Local Flutter analysis, widget tests and
  device visual testing remain required.

## Batch 8: compact illustrated planner polish
- Default week view, existing month view available, illustrated header, status chips and three-item pages instead of unbounded daily lists.
- Household routines grouped by time, with individual object icons and paging.
- Entry form uses pastel cards, illustrated header, equal date/time tiles, type/category/priority chips, optional details and a fixed save button. Existing custom categories, recurrence, reminders and data remain supported.
- Fixed three visible walking-route analyzer style notices. Local analysis, tests and device screenshots still required.

### Calendar footer hotfix
Bound the sticky Create entry / Save changes button height so Scaffold cannot allocate the entire display to the footer. Extended the calendar widget test to check the button height, visible name field, and submission using the actual bottom button. Local test execution is still required.

## Batch 9: lifetime real-life furniture gifts
- Six claimable furniture gifts based on unique saved home confirmations, calendar reward records and distinct active days. No streak resets, new currencies or new automatic reward grants.
- Life rewards page in Rewards and Profile, illustrated gift cards, progress, Ready/Collected filters and direct room editor links.
- Uses existing furniture artwork and inventory; no schema changes or external services. Claims use durable bonus keys and the existing serialized save path. Existing confirmation history counts toward eligibility.
- Added tests for eligibility, duplicate prevention, mixed confirmation days and JSON persistence. Local Flutter execution and visual verification remain required.

## Batch 10: avatar wardrobe and expression preview
- Five outfit options: existing blue and green plus rose, violet and teal variants, unlocked at levels 8, 15 and 25. Locked outfits can be previewed without equipping or spending currency.
- Existing character art is recolored selectively in memory at a bounded sprite resolution; original artwork remains the fallback. Walking and expression sprites use the equipped palette. Side-part hair is applied to the idle avatar; action sprites retain their original hairstyle.
- Wardrobe is reachable from Profile and the Outfits album. Existing save fields remain unchanged. New tests cover unlock checks, persistence and color selection.
- Corrected PNG extensions for calendar and life-reward illustrations. Local Flutter analysis, renderer checks and phone testing remain necessary.

## Batch 11: HomeVerse arcade
- Arcade hub brings together Room Match and two new short quiz-style games: Room sorter and Home choices. Six shuffled questions per game, no countdown, replay without penalty.
- A perfect round unlocks a one-time furniture prize (dresser or floor lamp), claimed via the existing serialized save path and durable bonus ledger. Replay never pays twice; neither game confirms real-world tasks or grants activity XP.
- Arcade prizes album and direct room decorator shortcut. Existing furniture art, saved data and dependencies retained. Round progress is session-only.
- Model regression tests added. Flutter analysis, full tests and physical-device checks still required.

## Batch 12: notification actions
- Foreground Review action opens the relevant household check, calendar occurrence, routine or appliance. Individual home alerts also offer Remind in 15 min, which opens HomeVerse and saves a new reminder time for that occurrence.
- Snooze validates account, occurrence, original scheduled time, pending state, day mode and quiet hours; it cannot confirm work, earn XP or cross midnight. Legacy review payloads still work; versioned payloads refresh previously scheduled notifications.
- Android action receiver and iOS categories/notification delegate configured using the existing plugin. Android timing remains inexact and OS-dependent. No background completion, data schema change or new permission requested.
- Three new model tests; previous 107 local tests passed before this batch. Android and iOS real notification delivery and cold launch need device verification.

## Batch 13: optional private device synchronization (deployment required)
- Added an opt-in mobile sync screen, HTTPS client, session-only private keys, revision-checked writes, and a shared-base conflict planner. The existing 30-second clock checks the server while the app is open. First transfer and divergent saves require an explicit choice; no last-write-wins merge.
- Local SQLite remains authoritative offline; incoming saves use the existing transactional save queue and refresh reminders. Device settings and matching appliance photo references remain local. No credentials are included in progress snapshots.
- Included a dependency-free Node.js reference service under sync-server/ and a private HTTPS deployment guide. No live backend, public account service or background sync has been configured. Reconnect after app restart. Server saves are plaintext at rest; no photos or passwords are uploaded.
- Four model tests added. Local Flutter analysis/test, server deployment, Android/iOS networking and real two-phone testing remain required.

## Batch 14: startup and local save performance
- Mount each navigation tab only on first visit, retaining previously opened pages and their scroll/editor state. Hidden tab tickers remain disabled. The loading screen paints before notification plugin setup; once the saved profile is ready it renders without waiting for reminder scheduling.
- Art cards request bounded, reusable decode-size buckets based on their display width and device pixel ratio. Small illustrations no longer always request 960-pixel bitmaps; full-width art retains the existing 960-pixel cap. No source artwork removed or quality-changing compression added.
- Local save transactions preserve the existing optimistic conflict guard, skip an identical main snapshot write, and reconcile actual mirrored habit/reward rows with batched changes only. Removed rows are deleted, missing rows repaired, unchanged records retained. No database migration or save-format change.
- Four regression tests for decode sizing, database row deltas and lazy tab state. Previous 114 Flutter tests passed before this batch; fresh local tests and physical-device performance profiling remain required. No speed or memory percentage is claimed.
