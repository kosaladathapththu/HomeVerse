# HomeVerse development roadmap

## Batch 1: guided play and progression (source implementation)
- Time-based greeting, clear routine labels, capped daily-goal progress and direct room guidance.
- Guided activity button, animated walk before the question, target star and object art in the confirmation dialog.
- XP-based adventure trail through level 100, aligned with the existing furniture gifts and Dream House unlock.
- Replayable practice scene with no real rewards or changes to responsibilities.
- Existing Dream House, save schema, accounts, mini-games, notifications and collections retained.

Verification: adventure rule tests are included. Run Flutter analysis and tests, then verify on a separate guest profile on Android and Chrome. This batch has not been compiled or device-tested by the remote editor.

## Remaining work
- Improve room artwork, character animations and lightweight environmental effects.
- Extend chapter experiences, mini-games and collectible interactions.
- Implement validated versioned backup and restore, excluding credentials and reviewing photo handling.
- Test all existing and new flows, accessibility, Android release build and browser compatibility.
