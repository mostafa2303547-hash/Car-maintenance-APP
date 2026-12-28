# Car Maintenance App

Flutter app (Android and iPhone) that tracks car maintenance by odometer reading. The user adds their own parts to each maintenance category, scans the odometer with the camera to update the km, and gets a reminder before each part is due. A student team of 5 builds it as a mobile course project. Tasks are tracked in the team's task tracker spreadsheet.

## Tech stack

- Flutter 3.50 or newer (stable channel), Dart 3, Material 3 from the `material_ui` package: import `package:material_ui/material_ui.dart` (and `package:cupertino_ui/cupertino_ui.dart` for Cupertino widgets), never the deprecated `package:flutter/material.dart` or `package:flutter/cupertino.dart`
- Architecture: MVC (see below). `provider` connects views to controllers (`ChangeNotifier`). Do not add Bloc, Riverpod or GetX.
- Firebase Authentication (email and password) and Cloud Firestore, on the free Spark plan
- `flutter_localizations` + `intl` with ARB files: Arabic and English, right-to-left (RTL) for Arabic
- `google_mlkit_text_recognition` + `image_picker`: reads the odometer number on the device
- `flutter_local_notifications` + `timezone` + `flutter_timezone`: scheduled reminders
- `permission_handler`, `url_launcher` (opens Google Maps links), `fl_chart` (spending charts), `shared_preferences` (language, theme, shown late reminders, and the phone's copy of the cars)
- Dev only: `flutter_launcher_icons` (app icon)

Ask before adding any package not listed here.

## Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter run
flutter gen-l10n          # regenerates translations (also runs on build)
flutterfire configure     # Firebase setup, leader only
```

Before finishing any task, `flutter analyze` must show no issues and `flutter test` must pass.

## Folder structure

```
lib/
  main.dart
  core/
    models/         # AppUser, Car, Category, Part, OdometerReading, Repair, Shop
    data/           # repositories, the only code that talks to Firebase: User, Car, Reading, Category, Part, Repair, Shop (built by repositories.dart); firestore_store.dart holds the shared paths and helpers; car_local_store.dart holds the cars saved on the phone
    services/       # auth_service.dart (the only code that talks to Firebase Auth; it is the auth repository), reminder_calculator.dart, reminder_scheduler.dart, notification_service.dart, ocr_service.dart
    controllers/    # app-wide controllers: AuthController, SelectedCarController, LanguageController, ThemeController
    theme/          # app_colors.dart, app_tokens.dart, app_text_styles.dart, app_theme.dart (dark + light)
    routes/         # route names and navigation
    widgets/        # shared widgets: StatusChip, SectionCard, EmptyState, CategoryIcon
    utils/          # number, date and EGP formatting
  features/
    auth/           # splash, login, sign up, forgot password
    cars/           # add/edit/delete car, car list and switcher
    home/
    maintenance/    # category grid, custom categories, part form, reminders list, part details
    scan/           # camera, confirm screen, manual entry, save reading
    services/       # Services tab: holds the Repairs and Shops tabs only
    repairs/        # repairs list, repair form, spending insights
    shops/          # shops list, shop form
    settings/       # More tab
  l10n/
    app_en.arb
    app_ar.arb
test/
  fakes/            # in-memory fake repositories for controller tests
```

Each feature folder has `views/`, `widgets/` and `controllers/` as needed. Example: `features/shops/views/shops_list_view.dart`, `features/shops/controllers/shop_form_controller.dart`.

## Architecture: MVC

| Layer | Where | Rules |
|---|---|---|
| **Model** | `core/models/`, `core/data/`, `core/services/` | Data classes (immutable, `fromMap`/`toMap`/`copyWith`), repositories that read and write Firebase, and pure logic such as `ReminderCalculator`. No Flutter widgets, no `BuildContext`. |
| **View** | `features/*/views/`, `features/*/widgets/` | Only UI. Reads state from a controller and calls controller methods on user actions. No Firebase calls, no business logic, no calculations. |
| **Controller** | `features/*/controllers/`, `core/controllers/` | One `ChangeNotifier` per screen or feature, named `<Feature>Controller`. Holds the screen state (data, `isLoading`, `error`), calls repositories and services, validates input, and calls `notifyListeners()` after every state change. |

Rules:
- Data flow: View → Controller → Repository → Firebase, and back up through `notifyListeners()`.
- Views use `context.watch<T>()` to rebuild and `context.read<T>()` inside callbacks.
- Register a screen's controller with `ChangeNotifierProvider` at that screen. Only app-wide controllers (auth, selected car, language, theme) and `ReminderScheduler` are created above `MaterialApp` in `main.dart`.
- Controllers receive repositories and services through the constructor, so tests can pass the fakes from `test/fakes/`.
- Controllers never import Flutter widgets or hold a `BuildContext`. Navigation, dialogs and snackbars happen in the view, based on the controller's result.
- Every controller with logic has a unit test.
- Until a dependency task is merged, build against the fake repositories or test data added in the Firestore console, and leave a `// TODO(<task-id>)` where the real call goes.

## Screens and navigation

- Bottom navigation: **Home, Maintenance, Services, More**
- Services has two tabs: **Repairs** and **Shops**
- Auth flow: Splash, then Login or Home. After sign up, a user with no cars goes to "Add your first car".
- The car switcher icon (⇄) in the app bar opens the only car list in the app; choosing a car changes every screen. More → My cars opens the same list.
- More has an Appearance setting: Dark, Light or System. `ThemeController` saves it on the phone with `shared_preferences` (not in Firestore); the default is Dark.
- There is no Fuel, Requests, Quotes or Planner screen, no notifications screen, and no shop details screen. Do not add them.

## Firestore data

Every document lives under the signed-in user:

```
users/{uid}                                 name, email, language ('en'|'ar'), notificationsEnabled, selectedCarId
users/{uid}/cars/{carId}                    name, currentOdometer, lastReadingDate, weeklyKm?, createdAt
users/{uid}/cars/{carId}/categories/{id}    name                       (custom categories only)
users/{uid}/cars/{carId}/parts/{id}         name, category, intervalKm?, intervalMonths?, lastChangeOdometer, lastChangeDate, notifyPercent
users/{uid}/cars/{carId}/readings/{id}      value, date, source ('camera'|'manual')
users/{uid}/cars/{carId}/repairs/{id}       title, category, shopId?, date, odometer, costEgp, notes
users/{uid}/shops/{id}                      name, mapsUrl?, worksOn[]
```

- Distances are whole km (`int`). Money is EGP (`double`). Dates are Firestore `Timestamp`. `?` means the field can be null.
- Offline persistence stays on. The app must work without internet and sync later.
- Cars are also saved on the phone in `shared_preferences` (`CarLocalStore`, one JSON list per user, key `cars_{uid}`). Screens read cars from there through `CarRepository`; Firestore's own queue uploads changes made offline, and its listener copies cloud changes back. Anything that changes a car must update both.
- Security rules: a user can only read and write `users/{their uid}/**`.

## Categories, parts and shops

- **6 built-in categories**, defined in code (not stored), keys: `oilFilter`, `tyres`, `brakes`, `motorService`, `suspension`, `electricalAc` (Oil & Filter, Tyres, Braking System, Motor Service, Suspension, Electrical & A/C). They cannot be renamed or deleted.
- **Custom categories** belong to one car only (`cars/{carId}/categories`). They can be renamed or deleted and use a wrench icon.
- `part.category` is a built-in key or a custom category id.
- **The app never creates parts or fills in data.** A new car's categories are empty and show "No parts yet" with an Add part button. The part form pre-fills nothing except the category and `notifyPercent` (10%, `Part.defaultNotifyPercent`).
- A part needs a name, at least one of `intervalKm` and `intervalMonths`, the last change (odometer not above the car's current odometer, date not in the future) and `notifyPercent` (1-50).
- **Mark as changed** sets the part's last change to the car's current odometer and today. It does not create a repair. Adding a repair never changes a part.
- `repair.category` is a built-in key, the car's custom category id, or `other`. `repair.shopId` is optional.
- **Shops** are the user's simple list of workshops: name, optional Google Maps link (opened with `url_launcher`) and `worksOn` (built-in keys and the names of custom categories from all the user's cars). No ratings, favourites, search, filters or repair history.

## Deleting

Firestore does not delete sub-data by itself, so repositories do it in a batch:
- **Car:** also deletes its parts, readings, repairs and custom categories.
- **Custom category:** also deletes its parts (the confirmation dialog says how many). Shops are left as they are. (Renaming a custom category also renames it in every shop's `worksOn`, in the same batch.)
- **Shop:** deletes only the shop. Repairs keep their `shopId` and simply show no shop name when the shop is not found.

## Reminder rules (core/services/reminder_calculator.dart)

Pure Dart, no Flutter or Firebase imports, fully unit tested. Every screen and the scheduler use this class; do not repeat the math anywhere else.

```
dailyKm         = car.weeklyKm / 7                                       (0 when weeklyKm is empty)
-- km side (only if intervalKm is set)
kmLeft          = intervalKm - (car.currentOdometer - lastChangeOdometer)
kmDueDate       = car.lastReadingDate + kmLeft / dailyKm days            (none if dailyKm == 0)
notifyAtKm      = lastChangeOdometer + intervalKm * (1 - notifyPercent / 100)
kmNotifyDate    = car.lastReadingDate + (notifyAtKm - car.currentOdometer) / dailyKm days
-- time side (only if intervalMonths is set)
timeDueDate     = lastChangeDate + intervalMonths
timeNotifyDate  = timeDueDate - (timeDueDate - lastChangeDate) * notifyPercent / 100
-- combined
dueDate         = the earlier of kmDueDate and timeDueDate; reason = km or time
notifyDate      = the earlier of kmNotifyDate and timeNotifyDate
-- progress (the bar on reminder cards)
kmUsedPercent   = (car.currentOdometer - lastChangeOdometer) / intervalKm * 100
timeUsedPercent = (today - lastChangeDate) / (timeDueDate - lastChangeDate) * 100
usedPercent     = the larger of the two, kept between 0 and 100
```

Status:
- **Due** (red): kmLeft <= 0, or today is on or after timeDueDate
- **Approaching** (orange): kmLeft <= intervalKm × notifyPercent / 100, or today is on or after timeNotifyDate
- **Not yet due** (green): otherwise
- A category's status is its worst part's status. A category with no parts is grey ("No parts yet").

Sort order everywhere ("most urgent first"): Due, then Approaching, then Not yet due; then the earliest dueDate; then the lowest kmLeft.

Reminder text (one number, whichever comes first):
- km first: "Due in about X days (Y km left)", or "Y km left" when weeklyKm is empty or 0
- time first: "Due in X days (time limit)"
- Due: "Due now (Y km over)" or "Due now (time limit passed)"

Required test case: last change at 50,000 km, interval 5,000 km, no time interval, notifyPercent 10, reading 52,000 km today, 400 km/week. Expected: Not yet due, 3,000 km left, notify at 54,500 km (about 44 days), usedPercent 40, "Due in about 53 days (3,000 km left)".

## Odometer

- Entered once when a car is added, and saved as the car's first reading (`source: manual`). Editing a car never changes the odometer.
- After that it only changes by saving a reading (scan or manual entry). Saving a reading updates the car's `currentOdometer` and `lastReadingDate` in the same batch.
- Reject a reading lower than the car's current odometer. Warn, but allow, a reading above `currentOdometer + dailyKm × daysSinceLastReading × 2 + 500`.
- The photo is processed on the device with ML Kit. **Never upload the photo** anywhere; only the number is saved.
- Pick the most likely odometer value (longest digit group) with a pure, unit-tested function, ignoring the trip meter, speed and other text. Always show a confirm screen where the user can correct the number, and always offer manual entry.

## Notifications (core/services/reminder_scheduler.dart)

- `ReminderScheduler` is app-wide and **listens by itself** to the signed-in user, `notificationsEnabled`, and every car's document and parts. No screen calls it.
- On any change, and every time the app opens, it cancels and reschedules: for each part one notification on its notifyDate and one on its dueDate, skipping dates in the past.
- Stable notification IDs derived from the part ID. Text in the app language, for example "Oil & Filter: about 500 km left".
- **Update-your-odometer reminder:** one for the whole account, not per car. About a month after the newest reading of any car (that reading's day of the month, 29-31 become 28, at 9:00), repeating monthly on the phone by itself (`DateTimeComponents.dayOfMonthAndTime`) until a new reading moves it. Plain text, no car name.
- Cancel everything on logout or when notifications are off. If there are more than 60, keep only the nearest 60 (iOS allows 64 pending); the odometer reminder always keeps its slot.
- Use `AndroidScheduleMode.inexactAllowWhileIdle` (exact alarms need an extra permission). Ask for notification permission on Android 13+ and iOS.

## Arabic and RTL (applies to every screen)

- No hard-coded user-facing strings. Add every string to **both** `app_en.arb` and `app_ar.arb`, then use `AppLocalizations.of(context)!`. Category display names come from the ARB files, never from the stored key.
- Use directional APIs: `EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end`, never `left`/`right`.
- Format numbers, dates and EGP amounts with the helpers in `core/utils/` (intl, current locale).
- One font, Cairo, for Arabic and English, bundled in `assets/fonts/` with its licence file and registered under `fonts:` in `pubspec.yaml` (not downloaded at runtime). Without that entry Flutter silently falls back to the default font.
- Check every new screen in Arabic and English, in dark and light: no cut-off text, no overflow, and icons point the right way.

## UI style

Follow the team's design system "MyCar" (https://claude.ai/artifact/UogGqtWu1trCrxxWnjyeg5; ask the leader for access). Its "Flutter theme code" section is what `core/theme/` holds.

- **Dark navy and blue is the main theme; light is an option.** `MaterialApp(theme: AppTheme.light, darkTheme: AppTheme.dark, themeMode: <from ThemeController>)`.
- **Never write a colour in `features/`:** no `Colors.*`, no `Color(0x…)`. Use `Theme.of(context).colorScheme` or `context.colors` (`AppColors`: `brandText`, `ok`/`okSoft`, `warn`/`warnSoft`, `danger`/`dangerSoft`, …). Blue fills are `colorScheme.primary`; blue text and icons are `context.colors.brandText`.
- Text styles only from `Theme.of(context).textTheme`; spacing, radii and sizes from `AppSpace`, `AppRadius` and `AppSize`. Do not pass `style:` to buttons, fields or cards: the theme already styles them.
- Cards: radius 16, 1px border, padding 16 (the theme's `CardTheme`). Status chips: green, orange, red or grey, always with an icon and a word. Chip filters with counts, for example "Braking System (1)". Text fields use Flutter's floating label.
- Icons: `Icons.*_rounded` only; the category icons are fixed in `CategoryIcon`. The odometer card on Home is the only gradient.
- Reuse the shared widgets in `core/widgets/` instead of restyling each screen. Wrap every screen in `SafeArea`.

## Platform setup

- **App ID:** Android package name `com.carmaintenance.app` (task 1.1), iOS bundle ID `com.carmaintenance.app.ios` (task 1.6: Apple already had `com.carmaintenance.app` registered to another account). Never change either one again; it breaks the Firebase config.
- **Firebase config files are committed:** `lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`. They are not secret (security rules protect the data). `flutterfire configure` generates them; never hand-edit them.
- **Android** (task 1.1): `minSdk` 21 or higher, core library desugaring enabled (needed by `flutter_local_notifications`), and `CAMERA`, `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED` in `AndroidManifest.xml`.
- **iOS uses Swift Package Manager, not CocoaPods.** `google_mlkit_text_recognition` only supports Swift Package Manager, so there is no `ios/Podfile` and no `pod install`: Xcode downloads the iOS packages on the first build. Never set `enable-swift-package-manager: false`. Commit the two `swiftpm/Package.resolved` files (they pin the package versions).
- **iOS** (task 1.6, leader's Mac only): minimum iOS 15.0 (`IPHONEOS_DEPLOYMENT_TARGET`, what ML Kit asks for); camera and photo usage messages in `Info.plist` with Arabic in `InfoPlist.strings`; `CFBundleLocalizations` with `en` and `ar`; the `flutter_local_notifications` lines in `AppDelegate.swift`. `permission_handler` turns on camera and photos by itself when `Info.plist` has their usage messages (notifications are on by default); after changing `Info.plist`, delete `~/Library/Developer/Xcode/DerivedData` once.
- The iPhone simulator has no camera: test scanning on a real iPhone.
- Teammates never edit the `ios/` folder. If a new plugin is approved, the leader builds once for iOS so Xcode adds it, and commits the updated `Package.resolved`.
- The project folder's name must not end with a space: Xcode trims it and the iOS build fails with "No such file or directory".

## Team workflow

- Task IDs come from the tracker (for example `3.1` reminder calculator, `5.1` add shop). Each task has a "Done when" check; a task is finished only when it passes on Android in both languages (on the iPhone for Mac-only tasks).
- One branch per task: `feature/<task-id>-<short-name>`, for example `feature/5.1-add-shop`. Never push to `main`; open a pull request to the leader.
- Commit messages start with the task ID: `[5.1] Add shop form with Maps link`.
- Stay inside the task's feature folder. Changes to `core/` (models, repositories, services, theme) need the leader's approval because every module depends on them. The leader reviews every pull request for MVC: no logic in views, no Firebase outside repositories.

## Do not

- Do not hand-edit the generated Firebase config files, and do not change the app ID.
- Do not change Xcode signing, the bundle ID or the iOS package setup unless the task is 1.2 or 1.6.
- Open `ios/Runner.xcworkspace`, never `Runner.xcodeproj`.
- Do not commit passwords, private keys or `.env` files.
- Do not add Firebase Storage, Cloud Functions or any paid Firebase feature.
- Do not pre-fill parts, intervals or any car data: the user enters everything.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- When graphify-out/graph.json exists, run `graphify query "<question>"` before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. Read raw files only for lines the graph or an earlier read already located. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.
