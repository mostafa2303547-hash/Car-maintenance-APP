import '../../../l10n/app_localizations.dart';
import '../../cars/widgets/car_messages.dart';
import '../controllers/scan_controller.dart';

/// Turns the scan screens' issues and error keys into translated text.
extension ScanMessages on AppLocalizations {
  String scanIssue(ScanIssue issue) {
    return switch (issue) {
      ScanIssue.cameraDenied ||
      ScanIssue.cameraBlocked => cameraPermissionDenied,
      ScanIssue.noNumber => odometerNumberNotFound,
      ScanIssue.failed => scanFailed,
    };
  }

  /// [currentKm] is the car's odometer, already formatted.
  String? readingFieldError(String? key, String currentKm) {
    if (key == readingErrorLower) return readingLowerThan(currentKm);
    return carFieldError(key);
  }
}
