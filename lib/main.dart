import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/const.dart';
import 'package:regulate/pages/init_page.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'Regulate',
      navigatorKey: Get.key,
      home: const InitPage(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Const.defaults.seedColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Const.defaults.seedColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    ),
  );
}
