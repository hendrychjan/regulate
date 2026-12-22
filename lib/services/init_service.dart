import 'package:get/get.dart';
import 'package:regulate/controllers/app_controller.dart';

class InitService {
  static Future<void> initApp() async {
    // Initialize GetX controllers
    _initControllers();

    // Load user settings
    await AppController.to.settingsService.loadAndApplySettings();
  }

  static void _initControllers() {
    Get.put(AppController());
  }
}
