import 'package:drift/drift.dart';
import 'package:regulate/database/tables/positions.dart';
import 'package:regulate/database/tables/watches.dart';

class OffsetRates extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Offset rate in a given position
  RealColumn get offsetRate => real().nullable()();

  /// Optinally if this is an offset measurement for a given position
  IntColumn get measuredPosition => integer().references(Positions, #id)();

  /// The watch that this offset measurement belongs to
  IntColumn get watch => integer().references(Watches, #id)();

  /// Precise time when the measurement has begun
  DateTimeColumn get preciseTimeStart => dateTime().nullable()();

  /// Time observed on the watch when the measurement has begun
  DateTimeColumn get watchTimeStart => dateTime().nullable()();

  /// Precise time when the measurement has ended
  DateTimeColumn get preciseTimeEnd => dateTime().nullable()();

  /// Time observed on the watch when the measurement has ended
  DateTimeColumn get watchTimeEnd => dateTime().nullable()();
}
