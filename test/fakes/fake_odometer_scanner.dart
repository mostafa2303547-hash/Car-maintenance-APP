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

  @override
  Future<String?> readNumber(String photoPath) async => number;

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  void dispose() => disposed = true;
}
