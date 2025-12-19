import 'package:http/http.dart' as http;

abstract class AuthRepository {
  Future<http.Client> getAuthenticatedClient();
}
