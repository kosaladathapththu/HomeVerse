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
