import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/pages/root_page.dart';
import 'package:regulate/services/init_service.dart';

class InitPage extends StatelessWidget {
  const new({super.key});

  /// Run all init tasks and then go to the root page
  void _initializeApp() async {
    // Run all necessary on-launch app initialization tasks
    await InitService.initApp();

    // Go to the root page
    Get.offAll(() => RootPage());
  }

  @override
  Widget build(BuildContext context) {
    // Run the initialization task in background
    Future.delayed(Duration.zero, _initializeApp);

    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
