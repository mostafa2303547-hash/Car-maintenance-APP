import 'dart:async';

import 'package:car_maintenance/features/scan/controllers/odometer_scanner.dart';

/// A phone with a pretend camera: [access] is the permission answer,
/// [photoPath] the photo taken or picked (null: the user cancelled) and
/// [number] what the reader finds on it. Set [fail] to make the camera or
/// gallery throw.
class FakeOdometerScanner implements OdometerScanner {
  FakeOdometerScanner({
    this.access = CameraAccess.granted,
    this.photoPath = '/fake/odometer.jpg',
    this.number,
    this.fail = false,
  });

  CameraAccess access;
  String? photoPath;
  String? number;
  bool fail;

  int cameraRequests = 0;
  int settingsOpened = 0;
  final List<bool> picks = [];
  bool disposed = false;

  @override
  Future<CameraAccess> requestCamera() async {
    cameraRequests++;
    return access;
  }

  @override
  Future<String?> pickPhoto({required bool fromCamera}) async {
    picks.add(fromCamera);
    if (fail) throw StateError('camera failed');
    return photoPath;
  }

  /// A photo Android kept when it closed the app during the camera.
  String? lost;

  /// Set to make the reader throw.
  bool readFails = false;

  /// Set to make the reader never answer.
  bool readHangs = false;

  @override
  Future<String?> lostPhoto() async {
    final path = lost;
    lost = null;
    return path;
  }

  @override
  Future<String?> readNumber(String photoPath) async {
    if (readFails) throw StateError('reader failed');
    if (readHangs) return Completer<String?>().future;
    return number;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  void dispose() => disposed = true;
}
