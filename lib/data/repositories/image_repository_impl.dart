import '../../domain/entities/processed_image.dart';
import '../../domain/repositories/image_repository.dart';
import '../datasources/image_datasource.dart';

class ImageRepositoryImpl implements ImageRepository {
  final ImageDataSource dataSource;

  ImageRepositoryImpl(this.dataSource);

  @override
  Future<String?> pickImageFromCamera() => dataSource.pickImageFromCamera();

  @override
  Future<String?> pickImageFromGallery() => dataSource.pickImageFromGallery();

  @override
  Future<String?> cropImagePath(String sourcePath) => dataSource.cropImagePath(sourcePath);

  @override
  Future<ProcessedImage> compressToRangeKb({
    required String sourcePath,
    required int minKb,
    required int maxKb,
  }) {
    return dataSource.compressToRangeKb(
      sourcePath: sourcePath,
      minKb: minKb,
      maxKb: maxKb,
    );
  }
}
