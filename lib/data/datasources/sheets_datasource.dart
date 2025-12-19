import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:http/http.dart' as http;

class SheetsDataSource {
  // A=fecha, B=archivo, C=link, D=linea OCR (primera hoja del archivo)
  static const String _rangeA1 = 'A:D';
  static const int _maxLines = 200;

  Future<String?> appendOcrAuto({
    required http.Client client,
    required String spreadsheetId,
    required String fileName,
    required String? driveWebViewLink,
    required String ocrText,
  }) async {
    final api = sheets.SheetsApi(client);

    final nowIso = DateTime.now().toIso8601String();
    final link = (driveWebViewLink ?? '').trim();

    final lines = _normalizeLines(ocrText).take(_maxLines).toList();
    if (lines.isEmpty) {
      lines.add('(sin texto detectado)');
    }

    // Link clickeable (USER_ENTERED interpreta fórmula)
    final linkCell = link.isEmpty ? '' : '=HYPERLINK("$link","Abrir")';

    // ✅ Solo la primera fila lleva fecha/archivo/link. El resto solo la línea OCR.
    final values = <List<Object?>>[];
    for (var i = 0; i < lines.length; i++) {
      if (i == 0) {
        values.add([nowIso, fileName, linkCell, lines[i]]);
      } else {
        values.add(['', '', '', lines[i]]);
      }
    }

    final vr = sheets.ValueRange(values: values);

    final resp = await api.spreadsheets.values.append(
      vr,
      spreadsheetId,
      _rangeA1,
      valueInputOption: 'USER_ENTERED',
      insertDataOption: 'INSERT_ROWS',
    );

    return resp.updates?.updatedRange ?? 'OK';
  }

  Iterable<String> _normalizeLines(String text) sync* {
    final raw = text.replaceAll('\r', '\n').split('\n');
    for (final r in raw) {
      final t = r.trim();
      if (t.isNotEmpty) yield t;
    }
  }
}
