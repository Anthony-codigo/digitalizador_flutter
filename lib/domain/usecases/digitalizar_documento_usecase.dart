import '../entities/digitalization_result.dart';
import '../entities/drive_folder.dart';
import '../entities/processed_image.dart';
import '../repositories/auth_repository.dart';
import '../repositories/drive_repository.dart';
import '../repositories/image_repository.dart';
import '../repositories/ocr_repository.dart';
import '../repositories/sheets_repository.dart';

class DigitalizarDocumentoUseCase {
  final AuthRepository authRepository;
  final ImageRepository imageRepository;
  final DriveRepository driveRepository;
  final OcrRepository ocrRepository;
  final SheetsRepository sheetsRepository;

  // Debe coincidir con SheetsDataSource (_maxLines)
  static const int _maxLines = 200;

  DigitalizarDocumentoUseCase({
    required this.authRepository,
    required this.imageRepository,
    required this.driveRepository,
    required this.ocrRepository,
    required this.sheetsRepository,
  });

  Future<String?> pickImageFromCamera() => imageRepository.pickImageFromCamera();
  Future<String?> pickImageFromGallery() => imageRepository.pickImageFromGallery();

  Future<String?> cropImage(String path) => imageRepository.cropImagePath(path);

  Future<ProcessedImage> compressImage({
    required String path,
    required int minKb,
    required int maxKb,
  }) {
    return imageRepository.compressToRangeKb(
      sourcePath: path,
      minKb: minKb,
      maxKb: maxKb,
    );
  }

  Future<List<DriveFolder>> loadDriveFolders() async {
    final client = await authRepository.getAuthenticatedClient();
    return driveRepository.listFolders(client);
  }

  Future<DigitalizationResult> run({
    required ProcessedImage processedImage,
    required String driveFolderId,
    required String driveFileName,
    required String spreadsheetId,
  }) async {
    final client = await authRepository.getAuthenticatedClient();

    final uploaded = await driveRepository.uploadImage(
      client: client,
      folderId: driveFolderId,
      filePath: processedImage.path,
      fileName: driveFileName,
    );

    final text = await ocrRepository.extractText(processedImage.path);

    // 👇 calculamos cuántas filas se van a insertar
    final rowsAppended = _countOcrRows(text);

    final sheetsStatus = await sheetsRepository.appendOcrAuto(
      client: client,
      spreadsheetId: spreadsheetId,
      fileName: uploaded.fileName,
      driveWebViewLink: uploaded.webViewLink,
      ocrText: text,
    );

    return DigitalizationResult(
      image: processedImage,
      driveFileId: uploaded.fileId,
      driveFileName: uploaded.fileName,
      driveWebViewLink: uploaded.webViewLink,
      ocrText: text,
      sheetsStatus: sheetsStatus,
      rowsAppended: rowsAppended, // ✅ AQUI ESTABA FALTANDO
    );
  }

  int _countOcrRows(String ocrText) {
    final lines = _normalizeLines(ocrText).take(_maxLines).toList();
    if (lines.isEmpty) return 1; // (sin texto detectado)
    return lines.length;
  }

  Iterable<String> _normalizeLines(String text) sync* {
    final raw = text.replaceAll('\r', '\n').split('\n');
    for (final r in raw) {
      final t = r.trim();
      if (t.isNotEmpty) yield t;
    }
  }
}
