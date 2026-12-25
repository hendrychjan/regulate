import 'package:drift/drift.dart';
import 'package:regulate/database/tables/watches.dart';

class Positions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Description of the position
  TextColumn get description => text().withLength(min: 1)();

  /// The watch that this offset measurement belongs to
  IntColumn get watch =>
      integer().references(Watches, #id, onDelete: KeyAction.cascade)();
}
