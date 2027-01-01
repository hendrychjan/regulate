import 'package:regulate/database/app_database.dart';
import 'package:regulate/repository/offset_rate_repository.dart';
import 'package:regulate/repository/positions_repository.dart';
import 'package:regulate/repository/settings_repository.dart';
import 'package:regulate/repository/watches_repository.dart';
import 'package:regulate/services/offset_service.dart';
import 'package:regulate/services/settings_service.dart';

class AppController {
  static AppController? _instance;

  static AppController get to {
    final instance = _instance;
    if (instance == null) {
      throw StateError('AppController has not been initialized');
    }
    return instance;
  }

  /// Drift database service
  AppDatabase db;

  // Repositories
  late final OffsetRateRepository offsetRateRepository;
  late final PositionsRepository positionsRepository;
  late final SettingsRepository settingsRepository;
  late final WatchesRepository watchesRepository;

  // Services
  late final OffsetService offsetService;
  SettingsService settingsService = SettingsService();

  AppController({AppDatabase? database}) : db = database ?? AppDatabase() {
    offsetService = OffsetService(
      () => settingsService.appSetting.useNetworkTime,
    );
    offsetRateRepository = OffsetRateRepository(db);
    positionsRepository = PositionsRepository(db);
    settingsRepository = SettingsRepository(db);
    watchesRepository = WatchesRepository(db);
    _instance = this;
  }
}
