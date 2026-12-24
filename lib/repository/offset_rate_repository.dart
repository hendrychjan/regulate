import 'package:drift/drift.dart';
import 'package:regulate/database/app_database.dart';

class OffsetRateRepository {
  final AppDatabase _db;

  new(this._db);

  /// Save (create or update) this offset rate.
  Future<int> save(OffsetRate offsetRate) async {
    final offsetRateId = offsetRate.id;
    if (offsetRateId == 0) {
      return _db
          .into(_db.offsetRates)
          .insert(
            offsetRate.toCompanion(false).copyWith(id: const Value.absent()),
          );
    }

    await _db.update(_db.offsetRates).replace(offsetRate);
    return offsetRateId;
  }

  /// Delete this offset rate.
  Future<void> delete(OffsetRate offsetRate) async {
    await (_db.delete(_db.offsetRates)..whereSamePrimaryKey(offsetRate)).go();
  }

  /// Get all offset rates for the given watch.
  Future<List<OffsetRate>> getAll(Position position) async {
    return (_db.select(_db.offsetRates)..where(
          (offsetRate) => offsetRate.measuredPosition.equals(position.id),
        ))
        .get();
  }

  /// Get all offset rates for the given watch in a constantly updated stream.
  Stream<List<OffsetRate>> getAllStream(Position position) {
    return (_db.select(_db.offsetRates)..where(
          (offsetRate) => offsetRate.measuredPosition.equals(position.id),
        ))
        .watch();
  }
}
