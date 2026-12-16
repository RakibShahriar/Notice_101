# Notice 101

Open a school notice to read it in place. The badge drops immediately.
If saving fails, the badge recovers and Retry repeats the original action.
The single `/notices` screen has English and Bangla text, system, light and
dark themes, and 12 fictional notices. Seven start unread.

**[Watch the 30-second demo](docs/demo/notice101.mp4)** · [Android downloads](https://github.com/RakibShahriar/Notice_101/releases/latest) · [All screenshots](docs/screenshots)

<img src="docs/screenshots/list.png" width="220" alt="Seven unread notices"> <img src="docs/screenshots/expanded.png" width="220" alt="Class notice expanded in place"> <img src="docs/screenshots/dark.png" width="220" alt="Bangla exam notices in dark mode">

Swipe a card in either direction or tap its envelope to toggle read status.
Undo becomes available after the save succeeds. The card stays in All, even
when marking it read removes it from Unread.

### Demo evidence

The demo is a phone screen recording. The screenshots below were captured separately on a Pixel 6 Android 14 emulator.

| Flow | Screens |
| --- | --- |
| Fetch | [Loading](docs/screenshots/loading.png), [empty](docs/screenshots/empty.png), [error](docs/screenshots/error.png), [pull to refresh](docs/screenshots/refreshing.png) |
| Recovery | [Single rollback](docs/screenshots/rollback.png), [bulk rollback](docs/screenshots/bulk.png), [caught up](docs/screenshots/caught.png) |
| Extra controls | [Swipe and Undo](docs/screenshots/undo.png), [exam attachment](docs/screenshots/exams.png), [Bangla](docs/screenshots/bangla.png), [debug controls](docs/screenshots/controls.png) |

## Run locally

Use Flutter 3.50.3 stable with Dart 3.14.3. The project includes Android,
iOS and web targets. Use macOS with Xcode to run iOS.

On the development PC, use these PowerShell settings for the current terminal
to select the project SDK and keep the package and Gradle caches on D.
Skip this block when using your own Flutter installation.

```powershell
$env:Path = "D:\Notice101-tools\flutter\bin;$env:Path"
$env:PUB_CACHE = 'D:\Notice101-tools\pub-cache'
$env:GRADLE_USER_HOME = 'D:\Notice101-tools\gradle'
$env:ANDROID_HOME = 'D:\Notice101-tools\android-sdk'
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:GRADLE_OPTS = '-Dorg.gradle.project.kotlin.incremental=false'
```

From the repository root, with the Flutter SDK's `bin` directory on PATH, run

```sh
flutter --version
dart --version
flutter doctor -v
flutter devices
flutter pub get --enforce-lockfile
dart run build_runner build
flutter run -d chrome
```

For a phone, replace `chrome` with its device ID from `flutter devices`.
Run generation again after changing annotated providers or models.

For an ARM64 Android phone, the following commands produce the assessment
and demo APKs in `build/app/outputs/flutter-apk/`. The PowerShell block above
disables Kotlin incremental compilation for this terminal because the plugin
cache failed to close with the project and dependencies on separate drives.

```sh
flutter build apk --release --target-platform android-arm64
flutter build apk --debug --target-platform android-arm64
flutter build web --release
```

Use the debug APK for recording. Install it on an authorized test phone with
`adb install -r build/app/outputs/flutter-apk/app-debug.apk`. Open Notice 101
and select Reset demo data before rehearsal.

## Try the failure cases

Run a debug build. The sliders button opens Demo controls. The overflow
menu changes language and theme. Both preferences survive a restart.

1. **Reset demo data** clears only the notice IDs and test flags. Wait for
   five seconds of skeletons. Open Class rescheduled and watch 7 become 6.
   Pull down to refresh. Force-close and relaunch to check persistence.
2. **Fail next save** applies once. Dismiss the sheet and open another unread
   card. Its New label returns after about half a second. Tap Retry. Repeat
   with Mark all read to restore the previous mix of flags, then retry and
   select Unread to see the caught-up message.
3. **Empty response** followed by Refresh shows the empty inbox. The equivalent
   fixture edit is to set the notices array in `assets/data/notices.json` to
   `[]` and relaunch. With the switch still on, arm **Fail next load** and
   refresh for the full-page error. Turn off Empty response, dismiss and retry.
   With cards present, a failed refresh preserves the list and offers Retry.
4. **Simulate offline** stays enabled until cleared. It affects saves too.
   To test real offline launch, disable Wi-Fi and mobile data on the phone,
   force-close and relaunch, then reconnect and tap Retry. Network interface
   presence alone does not establish internet access. Switches reset on restart.

The load and save switches operate independently. Demo controls are excluded
from release builds. Category chips narrow either list. Tap again to clear.
The badge and Mark all read always cover all categories. The exam timetable
has an attachment preview that displays a fictional URL without opening it.

## Check the project

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Ten automated tests passed, including failed Undo, stale actions, competing
writes and a simulated restart. Emulator checks covered process restart,
offline launch with Wi-Fi and mobile data disabled, reconnect and Retry.
For a physical device repeat the
[phone checklist](docs/phone.md) and [acceptance plan](docs/acceptance.md).

## Design decisions

The root widget initializes localization and Riverpod. A generated provider
owns the router so language and theme changes can reuse it. App wiring lives
in `lib/app`. The notices feature separates presentation, domain contracts
and data implementations. A Freezed model maps the asset's snake_case keys.
The five original entries retain their clock times. Seven additional records
exercise longer text. Display uses hours and minutes because dates are absent.

The Riverpod controller tracks pending IDs separately from effective card flags.
It derives the badge before filtering. An expanded Unread card stays visible
until collapse, another selection or refresh. Saves on different IDs can finish
in any order. Each failure reverts just the IDs changed by that operation.
Bulk writes wait for an idle board. Refresh waits for pending writes and
opening cards pauses during a fetch to avoid stale responses.

The mock also accepts `POST /notices/{id}/unread`. A revision per notice
prevents stale Undo actions from reversing a newer change. A leading `!` on a
stored ID preserves explicit unread choices for notices that started read.
Older lists of plain read IDs remain valid.

The dedicated Dio interceptor resolves or rejects every request locally.
GET takes five seconds and POST takes 500 ms. The session mock changes only
on success. A serialized queue writes confirmed IDs to SharedPreferences.
Storage failure leaves the session intact and offers a local retry. Closing
before that retry can lose the change.

Flutter 3.50 uses the [standalone Material package](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui).
The app pairs its localization delegates with easy_localization so that built-in
controls and the app's own text both switch to Bangla.

## Scope and AI use

Attachment previews show fictional link details only. Future work includes testing gestures with
a screen reader and adding device integration tests. Android release builds
use the template development signing key for assessment use only.

AI assisted with planning, implementation, debugging, tests and documentation.
The [15-step prompt guide](docs/ai-prompts.md) contains the planning templates.
The conversation transcript is omitted from this version.
