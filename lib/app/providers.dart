import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/datasources/drive_datasource.dart';
import '../data/datasources/google_auth_datasource.dart';
import '../data/datasources/image_datasource.dart';
import '../data/datasources/ocr_datasource.dart';
import '../data/datasources/sheets_datasource.dart';

import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/drive_repository_impl.dart';
import '../data/repositories/image_repository_impl.dart';
import '../data/repositories/ocr_repository_impl.dart';
import '../data/repositories/sheets_repository_impl.dart';

import '../domain/usecases/digitalizar_documento_usecase.dart';
import '../presentation/viewmodels/digitalizacion_viewmodel.dart';

List<SingleChildWidget> buildAppProviders() {
  // Datasources
  final authDs = GoogleAuthDataSource();
  final driveDs = DriveDataSource();
  final sheetsDs = SheetsDataSource();
  final imageDs = ImageDataSource();
  final ocrDs = OcrDataSource();

  // Repositories
  final authRepo = AuthRepositoryImpl(authDs);
  final driveRepo = DriveRepositoryImpl(driveDs);
  final sheetsRepo = SheetsRepositoryImpl(sheetsDs);
  final imageRepo = ImageRepositoryImpl(imageDs);
  final ocrRepo = OcrRepositoryImpl(ocrDs);

  // Usecase
  final digitalizarUseCase = DigitalizarDocumentoUseCase(
    authRepository: authRepo,
    imageRepository: imageRepo,
    driveRepository: driveRepo,
    ocrRepository: ocrRepo,
    sheetsRepository: sheetsRepo,
  );

  return [
    ChangeNotifierProvider(
      create: (_) {
        final vm = DigitalizacionViewModel(digitalizarUseCase);
        // ignore: discarded_futures
        vm.init(); // ✅ carga Drive/Sheets guardado
        return vm;
      },
    ),
  ];
}
