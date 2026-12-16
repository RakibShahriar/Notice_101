# Notice 101 AI prompt log

This log starts with the first visible request in this workspace. The attached
[15-step guide](#reference-guide) is reference material. Its example prompts have not been sent
individually. Any earlier planning conversations still need to be supplied.

## 1

````text
start
````

## 2

````text
start phase 02
````

## 3

````text
read the rest of the prompts to understand the project and the goal. Finish the whole project ask me if need anything
````

## 4

````text
Can we do it a bit later after finishing other works
````

## 5

````text
The app is build?
````

## 6

````text
Can you run the app on the emulator so I can see it?
````

## 7

````text
is the app uploaded somewhere? So I can download it from there
````

## 8

````text
is there anyother platform where you can upload it it
````

## 9

````text
okay upload it to my b github
````

## 10

````text
No a public repository
````

## 11

````text
give QR so I can download by scaning
````

## 12

````text
this was my assessment is everything in order?
````

## 13

````text
Finish all the remaining work including the bonus feature and upload the source code to my GitHub with the commit history.
````

## 14

````text
In ai prompts.md upload
````

---

## Reference guide

The following is the complete planning document supplied as `Notice_101_Codex_Prompts.md`.
Its numbered blocks are templates. The actual requests appear above.

# Notice 101 | Flutter assessment for 10 Minute School
## A build plan in 15 copy-ready Codex prompts

Open a dedicated project folder in Codex. Attach Assessment Brief.pdf to the first message and keep the PDF outside the repository. Use the same conversation throughout. Paste one numbered block at a time. Read the changes, run the app and resolve failing checks before moving on. If the conversation changes, reattach the brief and ask Codex to read AGENTS.md and the current Git status before continuing.

**Keep an honest record.** The brief asks for every AI prompt. This guide is a plan. Your actual log should include your earlier planning requests, the prompts you actually send and any debugging follow-ups, in order. Provide earlier messages separately if Codex cannot see them. Keep personal details and credentials out of prompts. Never claim a manual check until you performed it.

**Priority.** Finish 01–11 first. Attempt 12 and 13 only with a working core. Always do 14 and 15. Commit working milestones as you go. Keep the repository private during development and verify reviewer access before submitting.

## 01 · Understand the brief and establish the working agreement
~~~
Act as my Flutter engineering partner for the 10 Minute School Notice 101 assessment. Read all four pages of the attached Assessment Brief.pdf, including the actual wireframe images on pages 1 and 2. Inspect the workspace and Git status. If the PDF is inaccessible, say so and ask for it. Preserve existing work. Do only this phase.

Create a short AGENTS.md with the following standing instructions for every phase. Work in small reviewable changes. Never overwrite unrelated work, push, publish, submit, or use real API keys. Before each phase, append my exact message verbatim as one numbered entry in docs/ai-prompts.md, including this first message and subsequent fixes. Use a safe delimiter if my message contains Markdown. Never reconstruct unseen prompts, log private reasoning, or invent checks. Flag missing earlier prompts for me to supply. After each phase, report files changed, commands and actual results, manual checks still needed, one design trade-off, and one interview question for me. Keep code simple enough for me to explain. Commit coherent, tested milestones locally with specific messages, staging only relevant files. Never fabricate history. If a check fails, investigate and fix it within scope or report the blocker before advancing.

Create docs/acceptance.md mapping each requirement to a planned automated or manual check. Separate mandatory work, optional work and submission evidence. Resolve conflicting instructions using a 5-second GET, approximately 500 ms POST, five supplied records plus seven fictional ones, and offline simulation without an external server. Plan one screen and no unrelated features. Explain the proposed data flow and the risks around overlapping writes. Do not implement the app yet.
~~~

## 02 · Establish a runnable Flutter project
~~~
Follow AGENTS.md. Inspect flutter --version, dart --version, flutter doctor -v and available devices. Verify the latest stable Flutter release against official sources if available. Use stable Flutter with Dart 3 and report the actual versions. Do not change a shared SDK or system settings without asking. Initialize a Flutter project named notice_101 safely in this workspace if needed. Keep the assessment PDF, secrets and build outputs out of Git.

Resolve mutually compatible versions of flutter_riverpod, riverpod_annotation, riverpod_generator, build_runner, freezed, freezed_annotation, json_serializable, json_annotation, go_router, dio, easy_localization, shared_preferences and connectivity_plus. Use Flutter test tooling and add other dependencies only if justified. Commit the application lockfile. Set up a single /notices route, ProviderScope, localization initialization, light and dark themes and a minimal localized screen. Replace the counter demo and its tests. Use features/notices/{data,domain,presentation}. Bind concrete dependencies at the app boundary so presentation never imports data. Verify code generation, formatting, analysis, a smoke test and a launch if a device is available. Record the reproducible setup commands. Commit the runnable foundation.
~~~

## 03 · Define the bilingual fixtures and domain model
~~~
Follow AGENTS.md. Read page 4 of the brief visually so PDF extraction does not insert spaces into Bangla words. Create assets/data/notices.json with exactly 12 fictional notices. Preserve the five provided IDs, categories, times, flags and bilingual meanings. Correct only obvious extraction artifacts. Add n_006 through n_012 with natural English and Bangla titles and bodies, mixed flags, classes/exams/general categories, one long title, and one long body. Use the supplied HH:mm:ss time format. Include one optional fictional HTTPS attachment URL on a new record for later use. Register the asset.

Define a small immutable Freezed Notice with JSON mapping, typed category and a repository contract for fetching all or unread notices, marking one read and marking all read. Keep Flutter UI and Dio types out of domain code. Decide how to present time-only data without inventing dates or time zones. Test all 12 records, unique IDs, bilingual completeness, initial unread count calculated from the fixture, valid times, serialization and malformed input. Run generation and checks. Explain the contract and initial count.
~~~

## 04 · Build the deterministic mock API
~~~
Follow AGENTS.md. Implement an in-process Dio mock adapter or equivalent Dio-backed fake. Bind it only to the app's mock client and reject unknown routes without using the network. Support GET /notices and GET /notices?filter=unread returning server_time and notices, POST /notices/{id}/read returning id and is_read, and POST /notices/read-all returning updated. Keep one in-memory source of mock server state throughout the session. GET waits 5 seconds and POST about 500 ms. Inject delays and the clock so tests run quickly. Use deterministic one-shot failure flags for the next load and next save independently. Consume each once when the matching request begins. Failed saves leave the server unchanged. Never generate random failures.

Add an injectable connectivity abstraction. In the app, detect a missing network interface at request time and simulate an offline failure. Provide a manual offline override for testing. Do not ping a real server or claim interface status proves internet access. Support an empty response fixture and document the single place to substitute an empty array. Add tests for response shapes, filtering after saves, idempotence, updated count, failure then success, empty and offline paths. Run checks.
~~~

## 05 · Persist only confirmed changes
~~~
Follow AGENTS.md. Implement the repository and local read-flag storage. Use one versioned preference entry with confirmed read IDs, or a small ID-to-bool map if supporting unread later. On launch merge valid saved overrides into the seed data before the first GET. Preserve seed flags for unknown or newly added records. Ignore stale IDs safely. Do not reset the mock on refresh.

A failed mock POST must never persist an optimistic change. Serialize local writes so two successful requests cannot overwrite each other. Handle storage write errors explicitly. If the mock has already accepted a change, keep the confirmed session state and surface a localized persistence warning with a way to retry storage, without resending the POST. Explain the chosen consistency model. Use injectable fakes to test restart with a new repository and API instance, mark-all persistence, failed requests, concurrent successes, malformed storage, and storage failure. Commit the tested data layer.
~~~

## 06 · Implement optimistic Riverpod state with race tests
~~~
Follow AGENTS.md. Use generated Riverpod providers and immutable state. Keep confirmed notices, pending read IDs, expanded ID, active filter and loading/error information distinct. Derive effective read flags and the global unread count from one source. Never keep a second mutable badge counter. Use stable notice IDs. Read the repository via its domain contract.

Tapping an unread card expands it and updates its badge immediately before awaiting the POST. Repeated taps must not enqueue duplicate writes. Read cards may expand or collapse without a POST. Allow independent saves on different IDs. On failure remove only the failed optimistic change and expose one consumable localized Retry action targeting that ID. Retrying must not toggle the card. If the user already read the item again, stale retries are harmless. In Unread, temporarily retain the expanded item so its body stays readable until collapsed or the filter changes. The badge remains accurate.

For Mark all read, operate on all notices, disable the control while single saves are pending, block conflicting writes during the bulk request, and roll back exactly the previous flags on failure. Keep existing content during refresh. Prevent stale GETs from undoing newer changes by serializing refresh with writes or discarding stale responses and refetching. Explain the strategy. Test with controlled Futures, including two writes completing in reverse order, one failing, a duplicate tap, failed bulk retry, a refresh race and an already-read item. Demonstrate state before completing each Future.
~~~

## 07 · Build the notice board to match the wireframe
~~~
Follow AGENTS.md. Recheck the page 1 wireframes. Build one calm, scannable Notices screen. Use a SafeArea, compact heading with global unread badge and Mark all read action, All and Unread chips, and a refreshable scrolling list of rounded outlined cards. Use category icons, readable time, descriptive title and a visible localized New label plus bold weight for unread notices. Read notices should recede while remaining legible. Use the brief's cyan, pale cyan, dark ink and red as theme inputs. Use theme tokens for spacing, radii, typography and accessible light/dark colors. No gradients, decorative dashboards or extra routes.

Connect cards to the controller. Expand the complete body inside the tapped card with a short size animation, preserving scroll position and text visibility. Respect reduced motion. Use stable keys, clear touch targets and screen-reader labels. Keep localized text out of widgets. Handle small screens, long Bangla strings and large fonts without clipping. Verify the screen imports no data files. Add widget tests for expansion, the immediate badge change, the pinned Unread card, and read-card reopening. Show a rendered screenshot if a device is available.
~~~

## 08 · Finish loading, empty, error and rollback UX
~~~
Follow AGENTS.md. Match page 2 of the brief. Display skeleton cards throughout the 5-second initial fetch. Use a centered empty inbox message when there are no notices and a distinct “You're all caught up” message when the Unread list is empty. Show a friendly fetch error and Retry when no data is available. Preserve existing cards and show a non-blocking error if pull-to-refresh fails. Pull-to-refresh must work for empty and short lists too.

Wire a one-time snackbar for individual and bulk save failures. Restore the correct flags and count immediately. Keep the expanded text readable after failure. Give Retry the original operation, prevent duplicate snackbars on rebuild and handle multiple failures without losing their targets. Never show raw exceptions. Make the UI recover after reconnecting and tapping Retry. Test skeleton visibility just before five seconds, completion after five seconds, both empty states, failed refresh, individual and bulk rollback, and retry. Use a controlled clock or widget tester pump durations. Avoid settling an infinitely animated skeleton. Commit this working vertical slice.
~~~

## 09 · Verify Bangla, themes and accessibility
~~~
Follow AGENTS.md. Provide a compact language menu for English and বাংলা and a system/light/dark theme setting without adding a second page. Preserve preferences on restart. Audit all strings, including category names, time display, badges, semantics, errors, snackbar actions, tooltips, attachment labels and debug controls. Use easy_localization for UI text and the correct bilingual JSON fields for content. Check translation key parity and natural Bangla phrasing. Avoid remote font dependencies. Verify Bangla glyphs on a phone and flag any visual checks you cannot perform.

Test a narrow phone viewport, 200% text scaling, both languages and both themes. Avoid rigid card heights, clipped actions and low-contrast read items. Make expanded state, unread status and the badge meaningful to screen readers. Add regression tests for overflow, switching languages and preserving the current list while changing theme. Run checks and report remaining issues.
~~~

## 10 · Make the assessment easy to review
~~~
Follow AGENTS.md. Add a small debug-only control in the existing screen that opens a localized bottom sheet. Provide Fail next load, Fail next save, Empty response, Simulate offline, and Reset demo data. Make the next-load and next-save flags independent and visibly reset when consumed. Explain how to trigger each scenario, including pulling to refresh versus restarting the app. Reset only this demo's notice state and pending test switches, with no global preference wipe. Prevent reset while writes are pending. Ensure debug controls are absent in normal release builds.

Document how the evaluator can run the debug version and reproduce an initial load error, save failure, failed Mark all read, retry, empty state, five-second skeleton and restart persistence. Include a real airplane-mode check with Wi-Fi and mobile data off, and a reconnect-then-Retry check. Verify no real HTTP traffic occurs. Test reset and failure consumption. Commit the review controls.
~~~

## 11 · Core quality gate
~~~
Follow AGENTS.md. Review the actual project against every mandatory line of the PDF and docs/acceptance.md. Run formatting, code generation, flutter analyze and flutter test. Add integration coverage for open/refresh/persistence, save failure/retry, and Mark all read followed by the caught-up state. Distinguish a simulated repository restart from a real process restart. Run device tests only if a device is available. Check the dependency graph, disposal during delayed requests, forbidden presentation-to-data imports, missing localization keys, duplicate requests and silent exceptions. Fix reproducible defects and add focused regression tests. Avoid speculative abstractions.

Report each required item as passed, failed or unverified, with evidence. Give me a short checklist of tests to perform on a physical phone. Do not describe a check as passed based on code inspection alone. Stop bonus work until mandatory defects are resolved. Commit tested fixes.
~~~

## 12 · Optional categories and attachments
~~~
Follow AGENTS.md. Proceed only if core checks are green. Implement the brief's category chips for Classes, Exams and General using the existing style. Make category selection independent of All/Unread. Show a clear way to remove a category filter, and a localized category-specific empty message when other categories still have unread notices. Keep the global count accurate and make the scope of Mark all read clear.

Show a localized attachment chip only when a notice includes a valid link. For fictional links, provide a clearly labeled mock preview or link details in place without external network calls. Document the limitation. Test category combinations, clearing filters, chip visibility, narrow screens and Bangla. Keep the layout uncluttered. If these changes risk the core, report the issue and defer them.
~~~

## 13 · Optional swipe and undo
~~~
Follow AGENTS.md. First assess the effort and risk of adding swipe-to-read/unread with Undo. If core reliability or submission time is at risk, defer this phase and record the reason. Otherwise extend the mock API with a documented idempotent unread operation, persist explicit true and false flags, and route both directions through the same optimistic controller. Do not delete cards when swiped. Provide an accessible non-swipe alternative. Prevent gesture conflicts with expansion and pull-to-refresh.

Undo must restore the prior state even when requested during an in-flight operation. Serialize intent per ID or offer Undo once the save succeeds. Avoid stale Undo actions reversing later edits. Test failure, undo failure, double swipe, unread-filter removal, restart after marking unread and conflict with Mark all read. Remove or defer the bonus if any regression remains. Commit only working functionality.
~~~

## 14 · Final engineering audit and README
~~~
Follow AGENTS.md. Review as a senior Flutter engineer evaluating a junior product engineer. Find the highest-impact defects and address them with minimal changes and focused tests. Check actual Flutter and Dart versions, lockfile, declared assets, code generation from a fresh checkout, formatting, analysis, unit/widget tests and a release APK build if Android tooling is available. Verify the app can run from a clean checkout without relying on local untracked files. Do not delete work or use destructive Git commands. Inspect git status and git log for at least three meaningful commits. If helpful and time permits, add a small CI workflow for generation, formatting, analysis and tests. Never claim a cloud run succeeded unless verified.

Write a concise README covering purpose, supported platform, setup, exact commands, SDK versions, debug controls, architecture, persistence and rollback, design trade-offs, assumptions about the PDF, what was cut, known limits, future improvements and test results. Add an AI usage section linking docs/ai-prompts.md with every actual prompt one by one. Explain what AI helped with and leave unverified personal review claims for me. Link only media that exists. Give me a list of missing evidence and any earlier prompt history I need to supply. Commit the verified documentation and checks.
~~~

## 15 · Demonstration and handoff
~~~
Follow AGENTS.md. Prepare the final submission using a single phone for all captures. Check available devices and recording tools. If you have a connected test device, capture actual screenshots and a 30-second recording with the app running. Otherwise provide exact capture instructions for my platform and filenames for me to use. Never fabricate screenshots or test results. Use fictional data and avoid personal notifications. Capture loading, list, expanded, rollback with Retry, empty inbox, caught-up filter, fetch error, Bangla, dark mode and any implemented bonus states. Store evidence under docs/screenshots and docs/demo or document an accessible video link. Verify playback, duration, readable captions if any, and README links. Keep binaries out of Git unless needed for delivery.

Use the recording plan below. Rehearse once, keep the real five-second fetch and prioritize proof of rollback over optional features. After I provide any missing captures, verify them, update the README, complete the prompt log including this message, and commit the final evidence. Report the current branch, commit history, clean/dirty status, exact files to submit and remaining manual steps. Do not publish or contact the recruiter. Then quiz me one question at a time on the actual implementation. Start with how a failed save is isolated from a successful save on another notice.
~~~

## 30-second recording plan

Start with clean demo data. Use the debug build and rehearse the taps. If the phone is slow, leave language and theme changes to screenshots.

| Seconds | What reviewers see |
|---|---|
| 00–05 | Initial skeletons for the full fetch delay |
| 05–09 | Open an unread card. Pause on the body and changed badge. |
| 09–13 | Arm Fail next save and close the debug sheet. |
| 13–18 | Tap a different unread card. Show the drop, rollback and snackbar. |
| 18–21 | Tap Retry. Pause on the confirmed count. |
| 21–26 | Mark all read, then select Unread. |
| 26–30 | Show the caught-up state and return to All. |

## Reusable repair prompt
~~~
Follow AGENTS.md and log this exact message. Reproduce the issue below, explain the root cause in plain language, add a failing regression test where practical, make the smallest reliable fix and rerun relevant checks. Do not change unrelated features or weaken assertions. Report what I should verify manually.

Expected behavior: [fill in]
Observed behavior: [fill in]
Steps, device and logs: [fill in, with secrets removed]
~~~

## Final personal review

- Explain the path from a tap to Riverpod, repository, mock response, storage and UI.
- Demonstrate that switching to Unread does not hide the open notice mid-read.
- Force a failed save, then a failed bulk save. Confirm the exact restored counts.
- Force-close and reopen after a successful save. Test offline launch and recovery on the same phone.
- Compare the English and Bangla layouts with the PDF. Review all filenames and prompts.
- Verify the Git link and media permissions from a reviewer’s perspective. Submit only after you can explain the files and decisions.
