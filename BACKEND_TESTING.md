# Backend logic testing (before connecting the remaining UI)

This project includes automated tests for the odometer feature and reminder logic.
The tests run locally and do not require the Authentication or Car Selection screens.

## Run on Windows

1. Extract the project ZIP.
2. Open the extracted `Car-maintenance-APP-main` folder in Android Studio or VS Code.
3. Make sure Flutter is installed and available in PATH (`flutter --version`).
4. Double-click `scripts/test_backend.bat`, or run these commands from the project root:

```bash
flutter pub get
flutter test
flutter analyze
```

## Run only the feature tests

```bash
flutter test test/features/scan/controllers/odometer_validator_test.dart
flutter test test/features/scan/controllers/scan_controller_test.dart
flutter test test/features/scan/scan_views_test.dart
flutter test test/core/services/ocr_service_test.dart
flutter test test/core/services/reminder_calculator_test.dart
flutter test test/core/services/reminder_scheduler_test.dart
```

## What is covered

- Odometer validation: lower readings are rejected; plausible readings are accepted; unusually high readings require confirmation.
- Scan controller: verifies the save decision and verifies that the repository receives the expected value and source. The repository is a fake in this unit test.
- OCR text parsing: tests how recognized text is converted into an odometer number. It does not test the physical camera or ML Kit recognition on a real photo.
- Reminder calculation: checks notification and due dates using fixed test dates.
- Reminder scheduling logic: checks candidate generation, nearest-notification limit, and stable notification IDs.

## Important limitation

These are unit tests for backend/business logic. They do not connect to the live Firebase project, write real Firestore documents, or display Android notifications. The ScanController test uses a fake repository. Firebase integration testing and device testing are separate next steps, after the Firebase test configuration is agreed with the team.

## If a test fails

Copy the complete terminal output, especially the first error and the test name. Do not edit Firebase configuration or production data to make a unit test pass.

## Trying the odometer screens

The temporary Odometer UI Test screen is gone: Scan odometer now opens from Home (the floating button on Android, the button in the odometer card on iPhone) for the selected car, after signing in. Test a lower reading (it is refused under the field), a normal higher reading (saved, Home says so) and a much higher one (asks first). Widget tests for the same cases are in `test/features/scan/scan_views_test.dart`.
