import '../../domain/repositories/ocr_repository.dart';
import '../datasources/ocr_datasource.dart';

class OcrRepositoryImpl implements OcrRepository {
  final OcrDataSource dataSource;

  OcrRepositoryImpl(this.dataSource);

  @override
  Future<String> extractText(String imagePath) => dataSource.extractText(imagePath);
}
