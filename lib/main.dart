import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/pages/init_page.dart';

const _seedColor = Color(0xFF3B82F6);

void main() {
  runApp(
    MaterialApp(
      title: 'Regulate',
      navigatorKey: Get.key,
      home: const InitPage(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    ),
  );
}
