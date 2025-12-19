import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/google_id_parser.dart';
import '../../domain/entities/digitalization_result.dart';
import '../../domain/entities/drive_folder.dart';
import '../../domain/entities/processed_image.dart';
import '../../domain/usecases/digitalizar_documento_usecase.dart';

enum DigitalizacionStatus {
  idle,
  picking,
  processing,
  loadingFolders,
  ready,
  running,
  done,
  error,
}

class DigitalizacionViewModel extends ChangeNotifier {
  static const _kDriveFolderInput = 'driveFolderInput';
  static const _kSheetsInput = 'sheetsInput';

  final DigitalizarDocumentoUseCase _useCase;

  DigitalizacionViewModel(this._useCase);

  DigitalizacionStatus status = DigitalizacionStatus.idle;
  String? stage;

  String? rawImagePath;
  ProcessedImage? processedImage;

  // Drive (input: link o ID)
  String driveFolderInput = '';
  String driveFolderId = '';

  // Opcional: listar carpetas
  List<DriveFolder> folders = [];
  DriveFolder? selectedFolder;

  // Sheets (input: link o ID)
  String sheetsInput = '';
  String sheetsId = '';

  DigitalizationResult? result;
  String? error;

  Timer? _saveDebounce;

  bool get isBusy =>
      status == DigitalizacionStatus.picking ||
      status == DigitalizacionStatus.processing ||
      status == DigitalizacionStatus.loadingFolders ||
      status == DigitalizacionStatus.running;

  File? get processedFile => processedImage == null ? null : File(processedImage!.path);

  bool get isUnderMaxKb => processedImage != null && processedImage!.kb <= AppConstants.maxKb;

  String get driveFolderIdShort => _shortId(driveFolderId);
  String get sheetsIdShort => _shortId(sheetsId);

  bool get canRun =>
      !isBusy &&
      processedImage != null &&
      driveFolderId.trim().isNotEmpty &&
      sheetsId.trim().isNotEmpty &&
      isUnderMaxKb;

  // =========================
  // INIT + PERSISTENCIA
  // =========================
  Future<void> init() async {
    try {
      final sp = await SharedPreferences.getInstance();

      driveFolderInput = (sp.getString(_kDriveFolderInput) ?? '').trim();
      driveFolderId = GoogleIdParser.driveFolderIdFrom(driveFolderInput) ?? '';

      sheetsInput = (sp.getString(_kSheetsInput) ?? '').trim();
      sheetsId = GoogleIdParser.spreadsheetIdFrom(sheetsInput) ?? '';

      notifyListeners();
    } catch (_) {
      // si falla prefs no bloqueamos el app
    }
  }

  Future<void> saveSettingsNow() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kDriveFolderInput, driveFolderInput.trim());
    await sp.setString(_kSheetsInput, sheetsInput.trim());
  }

  void _scheduleAutoSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 600), () {
      // ignore: discarded_futures
      saveSettingsNow();
    });
  }

  Future<void> clearSavedSettings() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kDriveFolderInput);
    await sp.remove(_kSheetsInput);

    driveFolderInput = '';
    driveFolderId = '';
    sheetsInput = '';
    sheetsId = '';

    selectedFolder = null;
    folders = [];

    notifyListeners();
  }

  // =========================
  // UI helpers
  // =========================
  void _setStatus(DigitalizacionStatus s, {String? stageText}) {
    status = s;
    stage = stageText;
    notifyListeners();
  }

  String processedKbLabel({required int minKb, required int maxKb}) {
    if (processedImage == null) return '';
    final kb = processedImage!.kb;

    if (kb > maxKb) return 'Tamaño final: $kb KB (muy grande: debe ser <= $maxKb KB)';
    if (kb < minKb) return 'Tamaño final: $kb KB (OK, más liviana que el ideal $minKb–$maxKb KB)';
    return 'Tamaño final: $kb KB (OK)';
  }

  // =========================
  // Setters con parsing + autosave
  // =========================
  void setDriveFolderInput(String value) {
    driveFolderInput = value.trim();
    driveFolderId = GoogleIdParser.driveFolderIdFrom(driveFolderInput) ?? '';
    selectedFolder = null; // si pega ID, ya no dependemos del dropdown
    _scheduleAutoSave();
    notifyListeners();
  }

  void setSelectedFolder(DriveFolder? folder) {
    selectedFolder = folder;
    if (folder != null) {
      driveFolderId = folder.id;
      driveFolderInput = folder.id; // visible/guardado
      _scheduleAutoSave();
    }
    notifyListeners();
  }

  void setSheetsInput(String value) {
    sheetsInput = value.trim();
    sheetsId = GoogleIdParser.spreadsheetIdFrom(sheetsInput) ?? '';
    _scheduleAutoSave();
    notifyListeners();
  }

  // =========================
  // Drive folders (opcional)
  // =========================
  Future<void> loadDriveFolders() async {
    try {
      error = null;
      _setStatus(DigitalizacionStatus.loadingFolders, stageText: 'Cargando carpetas de Drive...');
      folders = await _useCase.loadDriveFolders();
      if (folders.isNotEmpty) {
        selectedFolder ??= folders.first;
      }
      _setStatus(DigitalizacionStatus.ready, stageText: 'Carpetas cargadas (si tu cuenta lo permite).');
    } catch (_) {
      folders = [];
      _setStatus(
        DigitalizacionStatus.ready,
        stageText: 'No se pudieron listar carpetas. Pega el link/ID de la carpeta.',
      );
    }
  }

  // =========================
  // Imagen: cámara / galería
  // =========================
  Future<void> pickAndPrepareFromCamera() async {
    await _pickAndPrepare(
      pickFn: _useCase.pickImageFromCamera,
      openingText: 'Abriendo cámara...',
    );
  }

  Future<void> pickAndPrepareFromGallery() async {
    await _pickAndPrepare(
      pickFn: _useCase.pickImageFromGallery,
      openingText: 'Abriendo galería...',
    );
  }

  Future<void> _pickAndPrepare({
    required Future<String?> Function() pickFn,
    required String openingText,
  }) async {
    try {
      error = null;
      result = null;

      _setStatus(DigitalizacionStatus.picking, stageText: openingText);
      final picked = await pickFn();

      if (picked == null) {
        _setStatus(DigitalizacionStatus.idle, stageText: null);
        return;
      }

      rawImagePath = picked;

      _setStatus(DigitalizacionStatus.processing, stageText: 'Recortando y comprimiendo...');
      final cropped = await _useCase.cropImage(picked);
      final pathToCompress = cropped ?? picked;

      processedImage = await _useCase.compressImage(
        path: pathToCompress,
        minKb: AppConstants.minKb,
        maxKb: AppConstants.maxKb,
      );

      _setStatus(DigitalizacionStatus.ready, stageText: 'Listo. Configura destino y ejecuta.');
    } catch (e) {
      _setStatus(DigitalizacionStatus.error, stageText: null);
      error = e.toString();
      notifyListeners();
    }
  }

  // =========================
  // Ejecución principal
  // =========================
  Future<void> runFlow() async {
    try {
      error = null;
      result = null;

      if (processedImage == null) {
        throw Exception('Primero selecciona una imagen.');
      }
      if (!isUnderMaxKb) {
        throw Exception('La imagen quedó muy grande. Intenta recortar más.');
      }
      if (driveFolderId.trim().isEmpty) {
        throw Exception('Configura la carpeta de Drive (link o ID).');
      }
      if (sheetsId.trim().isEmpty) {
        throw Exception('Configura el Spreadsheet de Sheets (link o ID).');
      }

      _setStatus(DigitalizacionStatus.running, stageText: 'Subiendo a Drive → OCR → Sheets...');

      final fileName = 'scan_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final r = await _useCase.run(
        processedImage: processedImage!,
        driveFolderId: driveFolderId.trim(),
        driveFileName: fileName,
        spreadsheetId: sheetsId.trim(),
      );

      result = r;
      _setStatus(DigitalizacionStatus.done, stageText: 'Proceso completado.');
    } catch (e) {
      _setStatus(DigitalizacionStatus.error, stageText: null);
      error = e.toString();
      notifyListeners();
    }
  }

  // =========================
  // Reset (NO borra destino)
  // =========================
  void resetFlowOnly() {
    rawImagePath = null;
    processedImage = null;
    result = null;
    error = null;
    stage = null;
    status = DigitalizacionStatus.idle;
    notifyListeners();
  }

  String _shortId(String id) {
    final v = id.trim();
    if (v.isEmpty) return '';
    if (v.length <= 14) return v;
    return '${v.substring(0, 6)}...${v.substring(v.length - 6)}';
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    super.dispose();
  }
}
