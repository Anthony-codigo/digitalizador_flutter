import '../entities/processed_image.dart';

abstract class ImageRepository {
  Future<String?> pickImageFromCamera();
  Future<String?> pickImageFromGallery();

  Future<String?> cropImagePath(String sourcePath);

  /// Devuelve una imagen comprimida intentando caer en [minKb..maxKb]
  Future<ProcessedImage> compressToRangeKb({
    required String sourcePath,
    required int minKb,
    required int maxKb,
  });
}
