import 'package:http/http.dart' as http;

import '../../domain/repositories/auth_repository.dart';
import '../datasources/google_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final GoogleAuthDataSource dataSource;

  AuthRepositoryImpl(this.dataSource);

  @override
  Future<http.Client> getAuthenticatedClient() {
    return dataSource.getClient();
  }
}
