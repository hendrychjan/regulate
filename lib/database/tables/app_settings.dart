import 'package:drift/drift.dart';

class AppSettings extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Whether to fetch network time or use the system time instead (can be )
  BoolColumn get useNetworkTime => boolean()();
}
