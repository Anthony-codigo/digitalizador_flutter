class AppConstants {
  // Rango de compresión requerido por tu app
  static const int minKb = 50;
  static const int maxKb = 100;

  // Sheets (default)
  static const String defaultSheetsRange = 'Sheet1!A:A';

  // Scopes OAuth (los mismos que configuraste en Google Cloud)
  static const List<String> googleScopes = <String>[
    'https://www.googleapis.com/auth/drive.file',
    'https://www.googleapis.com/auth/spreadsheets',
  ];

  // Web Client ID (fijo). Si algún día quieres volver a usar --dart-define,
  // simplemente lo pasas y sobreescribe este defaultValue.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        'Aqui coloca la clave que sale del google cloud para usar las apis',
  );
}
