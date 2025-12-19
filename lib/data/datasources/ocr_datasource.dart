import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrDataSource {
  // ✅ Definimos el recognizer con el script Latino (Español/Inglés)
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  Future<String> extractText(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);

    try {
      // ✅ Procesamos la imagen directamente con el recognizer instanciado
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      return recognizedText.text.replaceAll('\r', '\n').trim();
    } catch (e) {
      return "Error al reconocer texto: $e";
    }
    // Nota: El close() es mejor llamarlo cuando destruyas el Widget o la App, 
    // pero si lo quieres aquí por seguridad, usa _textRecognizer.close().
  }
}