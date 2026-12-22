import 'package:regulate/const.dart';
import 'package:regulate/database/app_database.dart';

class SettingsRepository {
  final AppDatabase _db;

  SettingsRepository(this._db);

  /// Save (create or update) an app settings preset
  Future<void> save(AppSetting appSetting) async {
    await _db.into(_db.appSettings).insertOnConflictUpdate(appSetting);
  }

  /// Get the settings preset for the current user, create and return a default
  /// one if it doesnt exist yet
  Future<AppSetting> getCurrentUserSettings() async {
    // Currently only single user is supported, so there should by just one
    // instance of settings (with id 0)
    AppSetting? setting = await (_db.select(
      _db.appSettings,
    )..where((x) => x.id.equals(1))).getSingleOrNull();

    if (setting != null) return setting;

    // Create new default settings
    await _db
        .into(_db.appSettings)
        .insert(
          AppSettingsCompanion.insert(
            useNetworkTime: Const.defaults.useNetworkTime,
          ),
        );

    // Currently only single user is supported, so there should by just one
    // instance of settings (with id 1)
    setting = await (_db.select(
      _db.appSettings,
    )..where((x) => x.id.equals(1))).getSingleOrNull();

    if (setting != null) return setting;

    throw Exception("Failed to create and save default settings.");
  }
}
