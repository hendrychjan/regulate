import 'package:drift/drift.dart';
import 'package:regulate/database/app_database.dart';

class PositionsRepository {
  final AppDatabase _db;

  new(this._db);

  /// Save (create or update) this position.
  Future<int> save(Position position) async {
    final positionId = position.id;
    if (positionId == 0) {
      return _db
          .into(_db.positions)
          .insert(
            position.toCompanion(false).copyWith(id: const Value.absent()),
          );
    }

    await _db.update(_db.positions).replace(position);
    return positionId;
  }

  /// Delete this position.
  Future<void> delete(Position position) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.offsetRates,
      )..where((rate) => rate.measuredPosition.equals(position.id))).go();
      await (_db.delete(_db.positions)..whereSamePrimaryKey(position)).go();
    });
  }

  /// Get all positions for the given watch.
  Future<List<Position>> getAll(Watch watch) async {
    return (_db.select(
      _db.positions,
    )..where((position) => position.watch.equals(watch.id))).get();
  }

  /// Get all positions for the given watch in a constantly updated stream.
  Stream<List<Position>> getAllStream(Watch watch) {
    return (_db.select(
      _db.positions,
    )..where((position) => position.watch.equals(watch.id))).watch();
  }
}
