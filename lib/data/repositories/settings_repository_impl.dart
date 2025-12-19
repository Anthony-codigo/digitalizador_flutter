import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource ds;

  SettingsRepositoryImpl(this.ds);

  @override
  Future<AppSettings> load() => ds.load();

  @override
  Future<void> save(AppSettings settings) => ds.save(settings);

  @override
  Future<void> clear() => ds.clear();
}
