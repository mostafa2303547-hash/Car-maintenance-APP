import 'package:flutter/foundation.dart';

import '../../../core/data/reading_repository.dart';
import '../../../core/models/car.dart';
import '../../../core/models/odometer_reading.dart';
import '../../cars/car_form_validator.dart';
import 'odometer_scanner.dart';
import 'odometer_validator.dart';

/// Why the scan screen shows a message instead of going on.
enum ScanIssue {
  /// The camera was refused; asking again may work.
  cameraDenied,

  /// The camera is off in the phone's settings.
  cameraBlocked,

  /// The photo was read but no number was found. The confirm screen still
  /// opens, empty, so the user can type it.
  noNumber,

  /// The camera, the gallery or the reader failed.
  failed,
}

/// The result of [ScanController.save].
enum ReadingSaveResult {
  saved,

  /// Much higher than expected: the view asks, then calls [ScanController.save]
  /// again with `confirmed: true`.
  needsConfirm,

  /// Not saved; [ScanController.readingError] says why.
  invalid,
}

/// ARB key: the reading is lower than the car's current odometer.
const readingErrorLower = 'readingLowerThan';

/// The Scan odometer screen and its confirm screen: takes or picks a photo,
/// reads the number on the phone, checks the reading and saves it.
class ScanController extends ChangeNotifier {
  ScanController({
    required this.car,
    required ReadingRepository readingRepository,
    required this._scanner,
    DateTime Function()? clock,
    this.readTimeout = const Duration(seconds: 20),
  }) : _readings = readingRepository,
       _clock = clock ?? DateTime.now;

  /// How long the reader may take before the user types the number instead.
  final Duration readTimeout;

  /// The selected car when the screen opened.
  final Car car;
  final ReadingRepository _readings;
  final OdometerScanner _scanner;
  final DateTime Function() _clock;

  /// The photo being confirmed; null for manual entry.
  String? photoPath;

  /// The number read from [photoPath], or null.
  String? detectedNumber;

  bool isBusy = false;
  ScanIssue? issue;

  /// ARB key of the reading field's error, or null.
  String? readingError;

  bool _disposed = false;

  /// Asks for the camera, takes a photo and reads it. Returns true when a
  /// photo is ready for the confirm screen.
  Future<bool> takePhoto() async {
    if (isBusy) return false;
    _start();
    try {
      final access = await _scanner.requestCamera();
      if (access != CameraAccess.granted) {
        issue = access == CameraAccess.blocked
            ? ScanIssue.cameraBlocked
            : ScanIssue.cameraDenied;
        return false;
      }
      return await _readPhoto(fromCamera: true);
    } catch (_) {
      issue = ScanIssue.failed;
      return false;
    } finally {
      _finish();
    }
  }

  /// Picks a photo from the gallery and reads it. Returns true when a photo
  /// is ready for the confirm screen.
  Future<bool> pickFromGallery() async {
    if (isBusy) return false;
    _start();
    try {
      return await _readPhoto(fromCamera: false);
    } catch (_) {
      issue = ScanIssue.failed;
      return false;
    } finally {
      _finish();
    }
  }

  /// "Type it manually": the confirm screen without a photo.
  void startManualEntry() {
    photoPath = null;
    detectedNumber = null;
    issue = null;
    readingError = null;
    notifyListeners();
  }

  Future<void> openSettings() => _scanner.openSettings();

  /// Checks [text] and saves it as the car's new reading. A reading much
  /// higher than expected needs [confirmed].
  ReadingSaveResult save(String text, {bool confirmed = false}) {
    final error = validateOdometer(text);
    if (error != null) return _invalid(error);
    final value = parseKm(text)!;

    final check = OdometerValidator.validate(
      currentOdometer: car.currentOdometer,
      newReading: value,
      weeklyKm: car.weeklyKm,
      lastReadingDate: car.lastReadingDate,
      now: _clock(),
    );
    if (check == OdometerValidation.lower) return _invalid(readingErrorLower);
    if (check == OdometerValidation.warning && !confirmed) {
      _setReadingError(null);
      return ReadingSaveResult.needsConfirm;
    }

    try {
      _readings.addReading(
        car,
        value,
        photoPath == null ? ReadingSource.manual : ReadingSource.camera,
      );
    } on ArgumentError {
      return _invalid(readingErrorLower);
    }
    _setReadingError(null);
    return ReadingSaveResult.saved;
  }

  /// Checks the field when the user leaves it, without saving.
  void checkReading(String text) {
    final error = validateOdometer(text);
    if (error != null) return _setReadingError(error);
    final value = parseKm(text)!;
    _setReadingError(value < car.currentOdometer ? readingErrorLower : null);
  }

  /// When Android closed the app while the camera was open, picks up the
  /// photo that was taken. Returns true when it is ready for the confirm
  /// screen.
  Future<bool> recoverLostPhoto() async {
    if (isBusy) return false;
    _start();
    try {
      final path = await _scanner.lostPhoto();
      if (path == null) return false;
      await _read(path);
      return true;
    } catch (_) {
      // Nothing to recover: the screen simply starts as usual.
      return false;
    } finally {
      _finish();
    }
  }

  Future<bool> _readPhoto({required bool fromCamera}) async {
    final path = await _scanner.pickPhoto(fromCamera: fromCamera);
    if (path == null) return false;
    await _read(path);
    return true;
  }

  /// Reads [path]. A reader that fails or never answers is treated like a
  /// photo without a number: the confirm screen still opens so the user can
  /// type it, instead of the photo being lost.
  Future<void> _read(String path) async {
    photoPath = path;
    try {
      detectedNumber = await _scanner
          .readNumber(path)
          .timeout(readTimeout, onTimeout: () => null);
    } catch (_) {
      detectedNumber = null;
    }
    // Keep only a number the field can hold.
    final number = detectedNumber;
    if (number != null && validateOdometer(number) != null) {
      detectedNumber = null;
    }
    if (detectedNumber == null) issue = ScanIssue.noNumber;
  }

  void _start() {
    isBusy = true;
    issue = null;
    readingError = null;
    photoPath = null;
    detectedNumber = null;
    notifyListeners();
  }

  void _finish() {
    isBusy = false;
    if (!_disposed) notifyListeners();
  }

  ReadingSaveResult _invalid(String key) {
    _setReadingError(key);
    return ReadingSaveResult.invalid;
  }

  void _setReadingError(String? key) {
    if (readingError == key) return;
    readingError = key;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _scanner.dispose();
    super.dispose();
  }
}
