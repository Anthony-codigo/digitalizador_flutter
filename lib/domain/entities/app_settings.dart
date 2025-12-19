class AppSettings {
  final String driveFolderInput; // puede ser link o ID
  final String sheetsInput; // puede ser link o ID
  final String sheetsRange; // A1
  final bool showAdvancedRange;

  const AppSettings({
    required this.driveFolderInput,
    required this.sheetsInput,
    required this.sheetsRange,
    required this.showAdvancedRange,
  });

  static const empty = AppSettings(
    driveFolderInput: '',
    sheetsInput: '',
    sheetsRange: '',
    showAdvancedRange: false,
  );

  AppSettings copyWith({
    String? driveFolderInput,
    String? sheetsInput,
    String? sheetsRange,
    bool? showAdvancedRange,
  }) {
    return AppSettings(
      driveFolderInput: driveFolderInput ?? this.driveFolderInput,
      sheetsInput: sheetsInput ?? this.sheetsInput,
      sheetsRange: sheetsRange ?? this.sheetsRange,
      showAdvancedRange: showAdvancedRange ?? this.showAdvancedRange,
    );
  }
}
