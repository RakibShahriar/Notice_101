# Notice 101 acceptance plan

The assessment covers one student notice board at `/notices`. Page numbers
refer to the four-page assessment brief kept outside the repository.

## Verification record

The final swipe implementation passed 10 tests, analysis and formatting.
On one Pixel 6 emulator, the app retained read state after a process restart,
showed an error with Wi-Fi and mobile data disabled and recovered on Retry
after both were restored. Pull to refresh retained the list. The
[30-second phone recording](demo/notice101.mp4) shows expansion, save failure
and filtering. The eight [phone screenshots](screenshots) cover launch, lists, expanded notices, filters, languages and themes.
Full phone checks, TalkBack and iOS remain unverified.

At commit `fca269b`, a fresh Git archive passed locked package resolution,
generation, formatting, analysis and all eight tests in `test/notices_test.dart`.
The table below lists acceptance targets. The following record distinguishes
automated results from outstanding checks.

The clean export also built the release web app. Both Android APKs built
with Kotlin incremental compilation disabled. Android SDK tools verified
v2 signatures, the debug flag on the debug variant only, and packaged JSON
for notices and both languages. Android reported a missing Cupertino icon
font during tree shaking. The notice board uses Material icons. Inspect
system menus and icons during phone review.

| Area | Verified by automated checks | Remaining verification |
| --- | --- | --- |
| Toolchain and structure | Flutter 3.50.3 stable, Dart 3.14.3, generated models and providers, no data import in presentation | iOS build requires macOS |
| Fixture and API | 12 IDs, bilingual fields, times, round trips, malformed input, seven unread, offline rejection, one-shot failures, concurrent saves and repeat bulk counts | Check offline behavior on an actual network interface |
| List and states | Skeleton at 4,999 ms, load retry, empty inbox, retained cards on refresh error, filters and caught up | Phone comparison with both wireframes and pull gesture |
| Writes | Immediate decrement, retained expansion, duplicate suppression, out-of-order rollback, refresh overlap, bulk rollback, Retry, reset, storage failure and repository restart | Force-close and reopen the process |
| Localization and theme | English and Bangla at 320 logical pixels and double text scale, dark theme, visible translated titles | Physical glyphs, screen reader, contrast and saved settings after restart |
| Optional work | Category filtering, attachment visibility, swipe, explicit unread persistence, failed and stale Undo | Check gestures with TalkBack on hardware |

See [phone checks and captures](phone.md) before submission.

## Decisions from the brief

- **Timing (pp. 2–3).** The loading instructions and mandatory fetch specify
  five seconds. Use that delay for both GETs and the general half-second
  guidance for POSTs. Inject the clock and delays for tests.
- **Data (pp. 3–4).** Preserve the five supplied records and add seven fictional
  ones. Only `n_001` and `n_003` start unread among the supplied five. Calculate
  the badge from the full fixture. Display clock time because the source gives
  no dates or time zones for relative labels like “Yesterday”.
- **Wireframes (pp. 1–3).** Include the required count beside Notices even
  though the sketch omits it. The category chips in the sketch are optional.
  Keep the full body inside the expanded card.
- **Offline and empty (pp. 2–3).** Use an in-process mock. Treat a missing
  network interface or a debug override as offline. An interface alone cannot
  prove internet access. Provide an empty-array substitution at the mock
  response and a debug switch to reproduce it without editing the fixture.

## Mandatory work

| Requirement | Planned automated check | Planned inspection or phone check |
| --- | --- | --- |
| Stack and boundaries (p. 3) | Run generation, analysis and a route smoke test. Check for data imports in presentation. | Verify latest stable Flutter and Dart 3, generated Riverpod providers, flutter_riverpod, riverpod_annotation, go_router, Dio and Freezed. Inspect features/notices/{data,domain,presentation} and app-level bindings. |
| Local JSON (pp. 3–4) | Decode and round-trip 12 unique IDs, categories, English and Bangla titles and bodies, HH:mm:ss times and boolean flags. Reject malformed input. | Compare n_001–n_005 visually with p. 4, especially Bangla. Check n_006–n_012 for fictional content and varied lengths. |
| Repository and mock reads (pp. 3–4) | GET /notices and /notices?filter=unread return 200 with server_time and notices. Confirm filtering after saves and on refresh. Reject unknown routes. | Inspect Dio binding and confirm no real network traffic, server or keys. |
| Mock writes (pp. 3–4) | POST /notices/{id}/read returns 200 with id and is_read true. POST /notices/read-all returns 200 with updated count. Check timing, repeat calls, zero updates and unchanged state on failure. | Refresh after individual and bulk saves to verify session state. |
| Debug failures (p. 3) | Arm load and save together. Each fails once on the next matching request, then succeeds. Check independence and absence of random failures. | Trigger both paths from the debug switch and verify controls are absent in release. |
| Board and filters (pp. 1–3) | Assert one screen, All and Unread membership, global count, category, title, time and readable status labels. | Compare rounded outlined cards, icon tiles, compact header and Mark all read to p. 1. Check bold text and New in grayscale. Read cards stay legible. |
| Initial load (pp. 2–3) | Pump to 4,999 ms with the mock enabled. Verify placeholder rows, then resolve at five seconds and check the list. | Compare icon blocks and two-line skeletons with p. 2 for the entire delay. |
| Empty and caught up (p. 2) | Return an empty array and check the inbox message. With all notices read, select Unread and check “You're all caught up”. | Compare centered icon, heading and supporting text with p. 2. Pull to refresh both views. |
| Fetch error and refresh (pp. 2–3) | Fail initial fetch, then retry successfully. Fail refresh and preserve visible cards. Test pull on short lists. | Disable Wi-Fi and mobile data, launch, check friendly error and Retry, reconnect and retry. Compare with p. 2. |
| Open and mark read (pp. 1–3) | Hold POST open. Verify immediate expansion, full body, badge decrement and one request for repeated taps. Reopening a read card sends none. | In Unread, keep the opened card visible until collapse or filter change. Confirm scroll position and no detail route. |
| Individual rollback (pp. 1–3) | Complete two saves in reverse order with one failure. Restore only that ID and its badge contribution. Test targeted Retry and stale retries. | Check the body remains readable and a single friendly snackbar offers Retry without raw errors. |
| Mark all read (pp. 2–3) | Start with mixed flags. Check immediate zero, duplicate and conflict protection, exact rollback, bulk Retry and refresh races. | Trigger from Unread, force failure and compare each flag with All. Retry and confirm caught-up state. |
| Persistence (pp. 3–4) | Recreate mock and repository with saved preferences. Test single, bulk, concurrent and failed saves, stale IDs, corrupt data and storage errors. | Force-close and reopen after success and after rollback. A simulated restart alone cannot verify this. |
| Language and theme (pp. 1, 3) | Check easy_localization key parity, bilingual content, both themes, narrow layouts, 200% text and status semantics. | Audit user text, theme spacing and colors. Inspect Bangla glyphs and contrast on a phone. Start from #0891B2, #E6F6FA, #0F2530 and #E5484D. |

## Data flow and overlapping writes

1. Initialize one in-memory Dio mock from the asset and confirmed local read
   IDs. The repository fetches through that mock. A Riverpod controller reads
   the domain contract and supplies immutable state to the screen.
2. Keep confirmed records, pending IDs, expansion and filter separate. On tap,
   expand and add the pending ID before awaiting the save. Derive the visible
   read flags and global badge from the same state, then filter the list.
3. Ignore duplicate saves for one ID. Allow different IDs to finish in either
   order. If A fails after B succeeds, remove only A from pending. Restoring
   the whole list would lose B. Queue each failure with its own retry target.
4. Start bulk saves only when individual saves are idle. Block conflicting
   writes during bulk save. Apply a temporary all-read view and discard it on
   failure. Ignore refresh results that overlap writes and refetch when idle.
   This can cost another five seconds but prevents stale flags from resurfacing.
5. After a successful POST, serialize local updates using the latest confirmed
   IDs. Never persist pending flags. If storage fails, keep the session result,
   warn that it may be lost on restart and offer a storage-only retry.

## Optional work

Attempt these only after mandatory checks pass.

| Bonus (p. 3) | Planned check |
| --- | --- |
| Category chips | Combine Classes, Exams and General with All and Unread. Clear the selection, check empty results and verify the global count. |
| Attachment chip | Show only for a valid link. Check localized in-place link details without external requests. |
| Swipe and Undo | Test both directions, a non-swipe alternative, failed saves, stale Undo, rapid input, bulk conflicts and restart persistence of explicit unread flags. |

## Submission evidence

- [x] Inspect `git log --oneline` for at least three meaningful commits and
  check `git status`. Verify setup and generation from a clean checkout.
- [x] Record SDK versions and actual results of `dart format --output=none --set-exit-if-changed .`,
  `flutter analyze`, `flutter test` and available device tests.
- [x] Write a README covering setup, run commands, debug scenarios, decisions,
  cuts, limitations and future improvements. Explain the files and choices.
- [ ] Link the [numbered AI prompt log](ai-prompts.md) from the README.
  Check for missing planning or debugging messages before submission.
- [ ] Capture the board, expansion, rollback, loading, empty, caught-up and
  error states on one phone. Include Bangla, dark mode and any shipped bonus.
  Record 30 seconds on that phone showing the delay, tap, rollback, Retry and
  bulk success. Verify duration, playback, legibility and README links.
