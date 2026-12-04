# Car Maintenance

Flutter app (Android and iPhone) that tracks car maintenance by odometer reading. Mobile course project, team of 5.

## App ID

| Platform | ID |
|---|---|
| Android package name | `com.carmaintenance.app` |
| iOS bundle ID | `com.carmaintenance.app` |

Chosen once in task 1.1. **Never change it**: the Firebase config files depend on it.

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
