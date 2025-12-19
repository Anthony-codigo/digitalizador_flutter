import 'package:http/http.dart' as http;

import '../../domain/repositories/sheets_repository.dart';
import '../datasources/sheets_datasource.dart';

class SheetsRepositoryImpl implements SheetsRepository {
  final SheetsDataSource dataSource;

  SheetsRepositoryImpl(this.dataSource);

  @override
  Future<String?> appendOcrAuto({
    required http.Client client,
    required String spreadsheetId,
    required String fileName,
    required String? driveWebViewLink,
    required String ocrText,
  }) {
    return dataSource.appendOcrAuto(
      client: client,
      spreadsheetId: spreadsheetId,
      fileName: fileName,
      driveWebViewLink: driveWebViewLink,
      ocrText: ocrText,
    );
  }
}
