import 'dart:io';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

import '../../domain/entities/drive_folder.dart';

class DriveDataSource {
  drive.DriveApi _api(http.Client client) => drive.DriveApi(client);

  Future<List<DriveFolder>> listFolders(http.Client client) async {
    final api = _api(client);

    final res = await api.files.list(
      q: "mimeType='application/vnd.google-apps.folder' and trashed=false",
      spaces: 'drive',
      $fields: "files(id,name)",
      pageSize: 50,
    );

    final files = res.files ?? [];
    return files
        .where((f) => f.id != null && f.name != null)
        .map((f) => DriveFolder(id: f.id!, name: f.name!))
        .toList();
  }

  Future<({String fileId, String fileName, String? webViewLink})> uploadImage({
    required http.Client client,
    required String folderId,
    required String filePath,
    required String fileName,
  }) async {
    final api = _api(client);

    final media = drive.Media(File(filePath).openRead(), File(filePath).lengthSync());

    final driveFile = drive.File()
      ..name = fileName
      ..parents = [folderId];

    final created = await api.files.create(
      driveFile,
      uploadMedia: media,
      $fields: "id,name,webViewLink",
    );

    if (created.id == null || created.name == null) {
      throw Exception('No se pudo crear el archivo en Drive.');
    }

    return (fileId: created.id!, fileName: created.name!, webViewLink: created.webViewLink);
  }
}
