import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/utils/file_utils.dart';
import '../../domain/entities/processed_image.dart';

class ImageDataSource {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickImageFromCamera() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.camera);
    return file?.path;
  }

  Future<String?> pickImageFromGallery() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    return file?.path;
  }

  Future<String?> cropImagePath(String sourcePath) async {
    final CroppedFile? cropped = await ImageCropper().cropImage(
      sourcePath: sourcePath,
      compressFormat: ImageCompressFormat.jpg,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Recortar',
          lockAspectRatio: false,
        ),
        IOSUiSettings(title: 'Recortar'),
      ],
    );
    return cropped?.path;
  }

  Future<ProcessedImage> compressToRangeKb({
    required String sourcePath,
    required int minKb,
    required int maxKb,
  }) async {
    final int maxBytes = maxKb * 1024;

    Uint8List? bestBytes;
    int bestQuality = 95;

    for (int q = 95; q >= 20; q -= 5) {
      final Uint8List? result = await FlutterImageCompress.compressWithFile(
        sourcePath,
        quality: q,
        format: CompressFormat.jpeg,
      );
      if (result == null) continue;

      if (result.lengthInBytes <= maxBytes) {
        bestBytes = result;
        bestQuality = q;
        break;
      }
    }

    bestBytes ??= await FlutterImageCompress.compressWithFile(
      sourcePath,
      quality: 20,
      format: CompressFormat.jpeg,
    );

    if (bestBytes == null) {
      throw Exception('No se pudo comprimir la imagen.');
    }

    final dir = Directory.systemTemp;
    final outPath = '${dir.path}/img_${DateTime.now().millisecondsSinceEpoch}_q$bestQuality.jpg';
    final outFile = File(outPath);
    await outFile.writeAsBytes(bestBytes);

    final bytes = await FileUtils.bytesOf(outPath);
    final kb = FileUtils.toKb(bytes);
    final withinRange = kb >= minKb && kb <= maxKb;

    return ProcessedImage(
      path: outPath,
      bytes: bytes,
      kb: kb,
      withinRange: withinRange,
    );
  }
}
