import 'package:material_ui/material_ui.dart';

class Const {
  Const._();

  static const defaults = _Defaults();
  static const config = _Config();
}

class _Defaults {
  const _Defaults();

  // Theme
  final Color seedColor = const Color(0xFF3B82F6);

  // User settings
  final bool useNetworkTime = true;

  // Capture precise time automatically
  final bool capturePreciseTimeAutomatically = true;
}

class _Config {
  const _Config();

  // Database related
  final int schemaVersion = 1;
  final String databaseName = "regulate_drift_database";
}
