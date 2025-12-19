import 'package:http/http.dart' as http;
import '../entities/drive_folder.dart';

abstract class DriveRepository {
  Future<List<DriveFolder>> listFolders(http.Client client);

  Future<({String fileId, String fileName, String? webViewLink})> uploadImage({
    required http.Client client,
    required String folderId,
    required String filePath,
    required String fileName,
  });
}
