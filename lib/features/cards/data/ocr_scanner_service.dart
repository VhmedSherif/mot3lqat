import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class OcrScannerService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> scanTextFromCamera() async {
    final picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked == null) return null;

    final file = File(picked.path);
    try {
      final inputImage = InputImage.fromFilePath(file.path);
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      try {
        final recognized = await recognizer.processImage(inputImage);
        return recognized.text;
      } finally {
        await recognizer.close();
      }
    } finally {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
