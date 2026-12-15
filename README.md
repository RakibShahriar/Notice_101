# Notice 101

A single-screen Flutter notice board for students. The phase 02 foundation
opens `/notices` with a localized empty inbox in English or Bangla and follows
the system theme. Notice data, fetching and read actions are planned separately.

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

## Check the project

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

The root widget initializes localization and Riverpod. A generated provider
owns the router so language and theme changes can reuse it. App wiring lives
in `lib/app`. The notices feature separates presentation, domain contracts
and data implementations. The latter two folders are reserved for later phases.

Flutter 3.50 uses the [standalone Material package](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui).
The app pairs its localization delegates with easy_localization so that built-in
controls and the app's own text both switch to Bangla.

See the [acceptance plan](docs/acceptance.md) and [AI prompt log](docs/ai-prompts.md).
