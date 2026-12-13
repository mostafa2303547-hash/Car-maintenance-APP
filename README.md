# Car Maintenance

Flutter app (Android and iPhone) that tracks car maintenance by odometer reading. Mobile course project, team of 5.

## App ID

| Platform | ID |
|---|---|
| Android package name | `com.carmaintenance.app` |
| iOS bundle ID | `com.carmaintenance.app.ios` |

The iOS ID differs because Apple already had `com.carmaintenance.app` registered to another account (task 1.6). **Never change either ID**: the Firebase config files depend on them.

## Getting started

You need Flutter (stable channel) and Android Studio with the Android SDK. Check with `flutter doctor`.

```bash
git clone https://github.com/mostafa2303547-hash/Car-maintenance-APP.git
cd Car-maintenance-APP
flutter pub get
flutter run        # with an Android emulator or phone connected
flutter analyze    # must say "No issues found!"
flutter test
```

## iPhone (leader's Mac only)

Teammates build for Android only and never edit the `ios/` folder.

- **Swift Package Manager, not CocoaPods.** `google_mlkit_text_recognition` only supports Swift Package Manager, so there is no `Podfile` and no `pod install`. Xcode downloads the iOS packages on the first build. The two `swiftpm/Package.resolved` files pin their versions and are committed.
- **Minimum iOS 15.0**, the version ML Kit asks for.
- **Permissions:** `permission_handler` turns on camera and photos by itself because `Info.plist` has their usage messages (Arabic in `ios/Runner/ar.lproj/InfoPlist.strings`). After changing `Info.plist`, delete `~/Library/Developer/Xcode/DerivedData` once.
- **ML Kit text model:** Swift Package Manager cannot ship ML Kit's model, so `ios/Runner/LatinOCRResources.bundle` (from the [google-mlkit-swiftpm 9.0.3 release](https://github.com/d-date/google-mlkit-swiftpm/releases/tag/9.0.3)) is committed and listed in the Runner target's Copy Bundle Resources, and the Runner target has the linker flags `-ObjC -all_load`. Without the bundle, the first scan crashes with "Invalid model path.". If `google_mlkit_text_recognition` is upgraded, check whether it needs a newer bundle.
- **ML Kit on the simulator:** it builds and runs on the iPhone simulator on an Apple Silicon Mac. The simulator has no camera, so test scanning on a real iPhone (picking a photo works on the simulator).
- **Folder name:** the project folder's name must not end with a space, or the iOS build fails with "No such file or directory".
- **Open `ios/Runner.xcworkspace`** in Xcode, never `Runner.xcodeproj`.

## How to add text

The app is in English and Arabic. Never type user-facing text in Dart code.

1. Add the text to **both** files, with the same key:
   - `lib/l10n/app_en.arb`: `"addPart": "Add part",`
   - `lib/l10n/app_ar.arb`: `"addPart": "إضافة قطعة",`
2. Run `flutter gen-l10n` (it also runs on every build).
3. Use it in a view:
   ```dart
   final l10n = AppLocalizations.of(context)!;
   Text(l10n.addPart)
   ```
4. Text with a value uses a placeholder, for example `"kmLeft": "{km} km left"` with `"@kmLeft": {"placeholders": {"km": {"type": "String"}}}`, then `l10n.kmLeft(formatNumber(km, code))`.

Numbers, dates and money go through the helpers in `lib/core/utils/formatters.dart`: `formatNumber`, `formatDate`, `formatEgp`. Pass them `context.watch<LanguageController>().languageCode`. Use `EdgeInsetsDirectional` and `start`/`end` (never `left`/`right`) so Arabic lays out right to left, and check every screen in both languages.

## Working on a task

Read [CLAUDE.md](CLAUDE.md) first: it has the architecture (MVC), folder structure, data model and team rules.

- One branch per task: `feature/<task-id>-<short-name>`, for example `feature/5.1-add-shop`.
- Commit messages start with the task ID: `[5.1] Add shop form with Maps link`.
- Never push to `main`; open a pull request to the leader.
