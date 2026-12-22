import 'package:drift/drift.dart';

class Watches extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Name of the watch
  TextColumn get name => text().withLength(min: 1)();
}
