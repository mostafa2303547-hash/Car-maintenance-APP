import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/data/car_repository.dart';
import '../../../core/models/car.dart';
import '../../../core/models/odometer_reading.dart';
import '../../../core/services/ocr_service.dart';
import 'odometer_validator.dart';

class ScanController extends ChangeNotifier {
  ScanController({
    required this.car,
    required CarRepository carRepository,
    OcrService? ocrService,
    ImagePicker? imagePicker,
  }) : _carRepository = carRepository,
       _ocrService = ocrService ?? OcrService(),
       _imagePicker = imagePicker ?? ImagePicker();

  final Car car;
  final CarRepository _carRepository;
  final OcrService _ocrService;
  final ImagePicker _imagePicker;

  File? selectedImage;
  String? detectedNumber;
  bool isLoading = false;
  bool permissionDenied = false;
  String? error;

  Future<void> takePhoto() async {
    permissionDenied = false;
    error = null;
    selectedImage = null;
    detectedNumber = null;

    try {
      final permission = await Permission.camera.request();
      if (!permission.isGranted) {
        permissionDenied = true;
        notifyListeners();
        return;
      }
      await _pickImage(ImageSource.camera);
    } catch (_) {
      error = 'scanFailed';
      notifyListeners();
    }
  }

  Future<void> pickFromGallery() async {
    permissionDenied = false;
    error = null;
    // image_picker uses Android's system Photo Picker. No broad storage
    // permission is needed for the selected photo.
    await _pickImage(ImageSource.gallery);
  }

  Future<void> _pickImage(ImageSource source) async {
    selectedImage = null;
    detectedNumber = null;
    try {
      isLoading = true;
      notifyListeners();

      final picked = await _imagePicker.pickImage(source: source);
      if (picked == null) return;

      selectedImage = File(picked.path);
      detectedNumber = await _ocrService.readOdometer(selectedImage!);
      if (detectedNumber == null) {
        error = 'noNumber';
      }
    } catch (_) {
      error = 'scanFailed';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  OdometerValidation validateReading(int value, DateTime now) {
    return OdometerValidator.validate(
      currentOdometer: car.currentOdometer,
      newReading: value,
      weeklyKm: car.weeklyKm,
      lastReadingDate: car.lastReadingDate,
      now: now,
    );
  }

  /// Returns lower, warning, or saved. The view asks the user before calling
  /// again with [allowWarning] when the result is warning.
  String saveReading({
    required int value,
    required ReadingSource source,
    bool allowWarning = false,
  }) {
    final validation = validateReading(value, DateTime.now());
    if (validation == OdometerValidation.lower) return 'lower';
    if (validation == OdometerValidation.warning && !allowWarning) {
      return 'warning';
    }

    try {
      _carRepository.addReading(car, value, source);
      return 'saved';
    } on ArgumentError {
      return 'lower';
    }
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }
}
