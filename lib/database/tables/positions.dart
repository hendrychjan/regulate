import 'package:drift/drift.dart';

class Positions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Description of the position
  TextColumn get description => text().withLength(min: 1)();
}
