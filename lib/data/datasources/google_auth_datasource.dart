import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../core/utils/google_http_client.dart';

class GoogleAuthDataSource {
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;

    await _googleSignIn.initialize(
      serverClientId: AppConstants.googleServerClientId.isEmpty
          ? null
          : AppConstants.googleServerClientId,
    );

    _initialized = true;
  }

  Future<http.Client> getClient() async {
    await _ensureInitialized();

    // 1) Intento "silencioso" (lightweight)
    GoogleSignInAccount? account;
    try {
      account = await _googleSignIn.attemptLightweightAuthentication();
    } catch (_) {
      account = null;
    }

    // 2) Si no hay sesión, pedir autenticación interactiva (desde un botón)
    if (account == null) {
      account = await _googleSignIn.authenticate(
        scopeHint: AppConstants.googleScopes,
      );
    }

    // 3) Pedir headers OAuth para Drive/Sheets (puede mostrar UI si falta permiso)
    final headers = await _googleSignIn.authorizationClient.authorizationHeaders(
      AppConstants.googleScopes,
      promptIfNecessary: true,
    );

    if (headers == null || headers.isEmpty) {
      throw Exception('No se pudo obtener autorización (headers OAuth) para Drive/Sheets.');
    }

    return GoogleHttpClient(headers);
  }
}
