import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../utils/app_exception.dart';

class OcrService {
  Future<String> extractText(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final image = InputImage.fromFilePath(imagePath);
      final result = await recognizer.processImage(image);
      final text = result.text.trim();
      if (text.isEmpty) {
        throw const AppException(
          'No text was found. Retake the photo in brighter light.',
        );
      }
      return text;
    } on AppException {
      rethrow;
    } catch (error) {
      throw AppException(
        'The menu could not be read. Retake the photo and retry.',
        cause: error,
      );
    } finally {
      await recognizer.close();
    }
  }
}
