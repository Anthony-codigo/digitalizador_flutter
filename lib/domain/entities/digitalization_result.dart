import 'processed_image.dart';

class DigitalizationResult {
  final ProcessedImage image;
  final String driveFileId;
  final String driveFileName;
  final String? driveWebViewLink;
  final String ocrText;

  final String? sheetsStatus;
  final int rowsAppended;

  const DigitalizationResult({
    required this.image,
    required this.driveFileId,
    required this.driveFileName,
    required this.driveWebViewLink,
    required this.ocrText,
    required this.sheetsStatus,
    required this.rowsAppended,
  });
}
