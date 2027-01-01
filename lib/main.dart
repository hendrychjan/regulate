import 'package:material_ui/material_ui.dart';
import 'package:regulate/const.dart';
import 'package:regulate/pages/init_page.dart';

// Icon buttons already inset their icons by 12 pixels.
const appBarTheme = AppBarTheme(
  actionsPadding: EdgeInsetsDirectional.only(end: 4),
);

void main() {
  runApp(
    MaterialApp(
      title: 'Regulate',
      home: const InitPage(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Const.defaults.seedColor,
          brightness: Brightness.light,
        ),
        appBarTheme: appBarTheme,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Const.defaults.seedColor,
          brightness: Brightness.dark,
        ),
        appBarTheme: appBarTheme,
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
    ),
  );
}
