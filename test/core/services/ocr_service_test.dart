import 'package:car_maintenance/core/services/ocr_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OcrService.pickOdometerNumber', () {
    test('picks the longest number and ignores trip and speed lines', () {
      final result = OcrService.pickOdometerNumber(
        'ODO 85432 TRIP A 123456 SPEED 180',
      );
      expect(result, '85432');
    });

    test('returns null when no numbers are found', () {
      expect(OcrService.pickOdometerNumber('NO READING'), isNull);
    });

    test('reads a single odometer number', () {
      expect(OcrService.pickOdometerNumber('KM 123456'), '123456');
    });

    test('joins a thousands separator in the odometer value', () {
      expect(OcrService.pickOdometerNumber('ODO 85,432'), '85432');
    });

    test('returns null when all number lines are trip or speed', () {
      expect(OcrService.pickOdometerNumber('TRIP 100\nSPEED 60'), isNull);
    });
  });
}
