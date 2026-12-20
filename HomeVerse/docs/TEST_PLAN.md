# Verification plan

These are test procedures, not claims that a test run passed. Execute after the Android bootstrap.

| ID | Procedure | Expected result |
|---|---|---|
| T01 | Run `flutter analyze` | Resolve any SDK/package/API or source error before building |
| T02 | Run `flutter test` | All pure game-model tests pass |
| T03 | Start as guest; create a house with two rooms | Dashboard shows two rooms and 250 coins |
| T04 | Complete a cleaning mission twice | Only first completion rewards coins and XP |
| T05 | Record an energy reading; complete energy mission | Reading saved; mission reward once |
| T06 | Complete remaining missions | Daily bonus added once, gem and streak update |
| T07 | Buy item with enough coins; attempt unaffordable purchase | Price deducted correctly, insufficient funds blocked |
| T08 | Place starter bed, move, rotate, return to inventory | Room updates and owned count remains consistent |
| T09 | Add appliance; choose photo and room | Appliance card appears and details persist |
| T10 | Record completed service | History records date, next date advances and reward appears |
| T11 | Claim first-home achievement twice | Reward can be claimed once |
| T12 | Customize avatar and change sound/haptics | Changes persist on restart |
| T13 | Close/reopen app | Account and game progress restored |
| T14 | Register another local account and sign out/in | Accounts have independent saves; incorrect password rejected |
| T15 | Enable maintenance reminders and select near-due date | In-app due alert where appropriate; OS reminder subject to permission and timing |
| T16 | Record energy on seven dates | Chart and cost summary reflect actual data, missing dates distinguished |
| T17 | Delete local account after confirmation | Local save removed; app returns to welcome |
| T18 | Use app on small Android phone and emulator | Screens scroll; no clipped controls or unintended overflow |
| T19 | Run with airplane mode after installation | Core game and local persistence still work |

Save screenshots, test logs and any bugs for your coursework evidence. Record device model, Android version, Flutter version, test date and actual result; do not invent results.
