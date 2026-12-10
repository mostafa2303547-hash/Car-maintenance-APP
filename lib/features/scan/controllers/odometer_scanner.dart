import 'dart:async';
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

  /// A photo taken just before Android closed the app to free memory (the
  /// camera app is large), or null. Asked once when Scan opens.
  Future<String?> lostPhoto();

  /// The odometer number found in the photo, or null.
  Future<String?> readNumber(String photoPath);

  Future<void> openSettings();

  void dispose();
}

/// The real phone: permission_handler, image_picker and ML Kit on the
/// device. The photo never leaves the phone; only the number is saved.
class DeviceOdometerScanner implements OdometerScanner {
  DeviceOdometerScanner({ImagePicker? picker, this._ocr})
    : _picker = picker ?? ImagePicker();

  /// The longest side of the photo, in pixels. Phone cameras take 12 to 200
  /// megapixel photos; decoding one whole for ML Kit and for the preview
  /// ran out of memory and closed the app. An odometer reads well at this
  /// size.
  static const maxPhotoSide = 1920.0;

  final ImagePicker _picker;

  /// Made on first use, so opening and closing Scan without a photo never
  /// starts or closes ML Kit.
  OcrService? _ocr;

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
      maxWidth: maxPhotoSide,
      maxHeight: maxPhotoSide,
      imageQuality: 90,
      requestFullMetadata: false,
    );
    return picked?.path;
  }

  @override
  Future<String?> lostPhoto() async {
    // Only Android can lose a photo this way.
    if (!Platform.isAndroid) return null;
    final response = await _picker.retrieveLostData();
    if (response.isEmpty) return null;
    return response.file?.path;
  }

  @override
  Future<String?> readNumber(String photoPath) {
    final ocr = _ocr ??= OcrService();
    return ocr.readOdometer(File(photoPath));
  }

  @override
  Future<void> openSettings() => openAppSettings();

  @override
  void dispose() => _ocr?.dispose();
}
