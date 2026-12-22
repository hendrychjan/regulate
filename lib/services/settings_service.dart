import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/repository/settings_repository.dart';

class SettingsService {
  late AppSetting appSetting;

  /// Shortcut to app settings repository
  SettingsRepository get _settingsRepository =>
      AppController.to.settingsRepository;

  /// Load settings (or initialize with default) and apply it
  Future<void> loadAndApplySettings() async {
    // Load settings
    appSetting = await _settingsRepository.getCurrentUserSettings();
  }

  /// Saves current settings state to memory
  Future<void> saveSettings() async {
    return _settingsRepository.save(appSetting);
  }
}
