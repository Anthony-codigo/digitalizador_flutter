import 'package:http/http.dart' as http;

import '../../domain/entities/drive_folder.dart';
import '../../domain/repositories/drive_repository.dart';
import '../datasources/drive_datasource.dart';

class DriveRepositoryImpl implements DriveRepository {
  final DriveDataSource dataSource;

  DriveRepositoryImpl(this.dataSource);

  @override
  Future<List<DriveFolder>> listFolders(http.Client client) {
    return dataSource.listFolders(client);
  }

  @override
  Future<({String fileId, String fileName, String? webViewLink})> uploadImage({
    required http.Client client,
    required String folderId,
    required String filePath,
    required String fileName,
  }) {
    return dataSource.uploadImage(
      client: client,
      folderId: folderId,
      filePath: filePath,
      fileName: fileName,
    );
  }
}
