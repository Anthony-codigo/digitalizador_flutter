class GoogleIdParser {
  // Sheets: https://docs.google.com/spreadsheets/d/<ID>/edit...
  static String? spreadsheetIdFrom(String input) {
    final s = input.trim();
    if (s.isEmpty) return null;

    final re = RegExp(r'/spreadsheets/d/([a-zA-Z0-9-_]+)');
    final m = re.firstMatch(s);
    if (m != null) return m.group(1);

    // si ya pegó el ID directo
    if (RegExp(r'^[a-zA-Z0-9-_]{20,}$').hasMatch(s)) return s;
    return null;
  }

  // Drive folder: https://drive.google.com/drive/folders/<ID>
  static String? driveFolderIdFrom(String input) {
    final s = input.trim();
    if (s.isEmpty) return null;

    final re = RegExp(r'/drive/folders/([a-zA-Z0-9-_]+)');
    final m = re.firstMatch(s);
    if (m != null) return m.group(1);

    // si ya pegó el ID directo
    if (RegExp(r'^[a-zA-Z0-9-_]{20,}$').hasMatch(s)) return s;
    return null;
  }
}
