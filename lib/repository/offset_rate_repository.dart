import 'package:drift/drift.dart';
import 'package:regulate/database/app_database.dart';

class RunningMeasurement {
  final OffsetRate rate;
  final Watch watch;
  final Position position;

  const RunningMeasurement({
    required this.rate,
    required this.watch,
    required this.position,
  });
}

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

  /// Get all running measurements in a constantly updated stream.
  Stream<List<RunningMeasurement>> getRunningStream() {
    final query = _db.select(_db.offsetRates).join([
      innerJoin(_db.watches, _db.watches.id.equalsExp(_db.offsetRates.watch)),
      innerJoin(
        _db.positions,
        _db.positions.id.equalsExp(_db.offsetRates.measuredPosition),
      ),
    ]);

    return query.watch().map((rows) {
      return rows
          .map((row) {
            final rate = row.readTable(_db.offsetRates);
            final hasStart =
                rate.preciseTimeStart != null || rate.watchTimeStart != null;
            final hasEnd =
                rate.preciseTimeEnd != null || rate.watchTimeEnd != null;
            final isRunning =
                (hasStart &&
                    !(rate.preciseTimeEnd != null &&
                        rate.watchTimeEnd != null)) ||
                (hasEnd && rate.offsetRate == null);

            if (!isRunning) return null;

            return RunningMeasurement(
              rate: rate,
              watch: row.readTable(_db.watches),
              position: row.readTable(_db.positions),
            );
          })
          .whereType<RunningMeasurement>()
          .toList();
    });
  }
}
