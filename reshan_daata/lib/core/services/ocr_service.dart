import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A core service responsible for capturing images and extracting raw text 
/// using Google's on-device ML Kit.
class OcrService {
  final ImagePicker _imagePicker = ImagePicker();
  
  // We use the default script (Latin) which handles English and numbers perfectly.
  // We can upgrade to Devanagari (Marathi/Hindi) later if required for handwritten texts.
  final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// Opens the camera or gallery, captures an image, and returns the extracted text.
  /// Returns null if the user cancels the camera operation.
  Future<String?> processImage(ImageSource source) async {
    try {
      // 1. Pick the image
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90, // High quality for better OCR accuracy
      );

      if (pickedFile == null) return null; // User cancelled

      // 2. Prepare the image for ML Kit
      final inputImage = InputImage.fromFilePath(pickedFile.path);

      // 3. Process the image and extract text
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      // 4. Return the raw string block
      return recognizedText.text;
      
    } catch (e) {
      debugPrint('OCR Service Error: $e');
      throw Exception('Failed to process image: $e');
    }
  }

  /// Always clean up ML resources to prevent memory leaks!
  void dispose() {
    _textRecognizer.close();
  }
}

/// Provider to inject the OCR Service globally across our app.
final ocrServiceProvider = Provider<OcrService>((ref) {
  final service = OcrService();
  ref.onDispose(() => service.dispose()); // Auto-cleans memory when the provider dies
  return service;
});