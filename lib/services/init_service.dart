import 'package:regulate/controllers/app_controller.dart';

class InitService {
  static Future<void> initApp() async {
    AppController();

    await AppController.to.settingsService.loadAndApplySettings();
  }
}
