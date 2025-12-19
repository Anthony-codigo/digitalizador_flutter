import 'package:http/http.dart' as http;

abstract class SheetsRepository {
  /// Inserta en la primera hoja en columnas A:D:
  /// A=fecha ISO, B=nombre archivo, C=link drive, D=linea OCR
  Future<String?> appendOcrAuto({
    required http.Client client,
    required String spreadsheetId,
    required String fileName,
    required String? driveWebViewLink,
    required String ocrText,
  });
}
