import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// On-device OCR.
///
/// IMPORTANT: ML Kit's on-device recognizer supports Latin, Chinese,
/// Devanagari, Japanese and Korean scripts only — NOT Arabic.
/// This service is therefore Latin-script (English etc.) only, and the UI
/// labels it as such. Arabic OCR is planned for phase 2
/// (PaddleOCR / Tesseract on-device) and is NOT claimed here.
class OcrService {
  OcrService._();
  static final OcrService instance = OcrService._();

  Future<String> recognizeLatinText(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final input = InputImage.fromFilePath(imagePath);
      final result = await recognizer.processImage(input);
      return result.text;
    } finally {
      recognizer.close();
    }
  }
}
