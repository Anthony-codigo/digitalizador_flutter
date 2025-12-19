import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/app_settings.dart';

class SettingsLocalDataSource {
  static const _kDriveFolderInput = 'driveFolderInput';
  static const _kSheetsInput = 'sheetsInput';
  static const _kSheetsRange = 'sheetsRange';
  static const _kShowAdvancedRange = 'showAdvancedRange';

  Future<AppSettings> load() async {
    final sp = await SharedPreferences.getInstance();
    return AppSettings(
      driveFolderInput: sp.getString(_kDriveFolderInput) ?? '',
      sheetsInput: sp.getString(_kSheetsInput) ?? '',
      sheetsRange: sp.getString(_kSheetsRange) ?? '',
      showAdvancedRange: sp.getBool(_kShowAdvancedRange) ?? false,
    );
  }

  Future<void> save(AppSettings s) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kDriveFolderInput, s.driveFolderInput);
    await sp.setString(_kSheetsInput, s.sheetsInput);
    await sp.setString(_kSheetsRange, s.sheetsRange);
    await sp.setBool(_kShowAdvancedRange, s.showAdvancedRange);
  }

  Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kDriveFolderInput);
    await sp.remove(_kSheetsInput);
    await sp.remove(_kSheetsRange);
    await sp.remove(_kShowAdvancedRange);
  }
}
