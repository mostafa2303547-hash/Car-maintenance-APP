import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/services/ocr_service.dart';

/// What the phone says about the camera.
enum CameraAccess {
  granted,

  /// Refused this time; the app may ask again.
  denied,

  /// Refused for good or restricted: only the phone's settings can change it.
  blocked,
}

/// Everything the scan screen needs from the phone: the camera permission,
/// a photo and the number read from it. [ScanController] gets one through
/// its constructor, so tests pass a fake and never touch the camera.
abstract interface class OdometerScanner {
  Future<CameraAccess> requestCamera();

  /// The picked photo's path on the phone, or null when the user cancelled.
  Future<String?> pickPhoto({required bool fromCamera});

  /// The odometer number found in the photo, or null.
  Future<String?> readNumber(String photoPath);

  Future<void> openSettings();

  void dispose();
}

/// The real phone: permission_handler, image_picker and ML Kit on the
/// device. The photo never leaves the phone; only the number is saved.
class DeviceOdometerScanner implements OdometerScanner {
  DeviceOdometerScanner({ImagePicker? picker, OcrService? ocr})
    : _picker = picker ?? ImagePicker(),
      _ocr = ocr ?? OcrService();

  final ImagePicker _picker;
  final OcrService _ocr;

  @override
  Future<CameraAccess> requestCamera() async {
    final status = await Permission.camera.request();
    if (status.isGranted || status.isLimited) return CameraAccess.granted;
    if (status.isPermanentlyDenied || status.isRestricted) {
      return CameraAccess.blocked;
    }
    return CameraAccess.denied;
  }

  @override
  Future<String?> pickPhoto({required bool fromCamera}) async {
    // The gallery uses the system photo picker: no storage permission.
    final picked = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
    );
    return picked?.path;
  }

  @override
  Future<String?> readNumber(String photoPath) =>
      _ocr.readOdometer(File(photoPath));

  @override
  Future<void> openSettings() => openAppSettings();

  @override
  void dispose() => _ocr.dispose();
}
