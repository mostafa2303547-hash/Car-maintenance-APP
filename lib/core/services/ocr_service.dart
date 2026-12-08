import 'dart:async';
import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Reads text on the phone. The photo is never uploaded.
class OcrService {
  final TextRecognizer _recognizer =
      TextRecognizer(script: TextRecognitionScript.latin);

  Future<String?> readOdometer(File image) async {
    final inputImage = InputImage.fromFile(image);
    final result = await _recognizer.processImage(inputImage);
    return pickOdometerNumber(result.text);
  }

  /// Pure function: picks the longest digit group, ignoring known non-odometer
  /// lines such as TRIP and SPEED.
  static String? pickOdometerNumber(String text) {
    // Remove values attached to labels that are not the odometer. This also
    // works when the camera OCR returns several values on one line.
    final cleaned = text.replaceAll(
      RegExp(
        r'\b(?:trip(?:\s*[a-z])?|speed|avg|average|rpm|fuel|range|temp|time)\b\s*[:#]?\s*[\d.,]*',
        caseSensitive: false,
      ),
      ' ',
    );
    final normalized = cleaned.replaceAll(
      RegExp(r'(?<=\d)[,.](?=\d{3}\b)'),
      '',
    );
    final numbers = RegExp(r'\d+')
        .allMatches(normalized)
        .map((match) => match.group(0)!)
        .toList();

    if (numbers.isEmpty) return null;
    numbers.sort((a, b) => b.length.compareTo(a.length));
    return numbers.first;
  }

  void dispose() {
    unawaited(_recognizer.close());
  }
}
