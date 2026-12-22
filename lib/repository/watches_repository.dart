import 'package:drift/drift.dart';
import 'package:regulate/database/app_database.dart';

class WatchesRepository {
  final AppDatabase _db;

  new(this._db);

  /// Save (create or update) this watch
  Future<int> save(Watch watch) async {
    int watchId = watch.id;
    if (watchId == 0) {
      // Create a new object
      watchId = await _db
          .into(_db.watches)
          .insert(watch.toCompanion(false).copyWith(id: Value.absent()));
    } else {
      // Update an existing object
      await _db.update(_db.watches).replace(watch);
    }

    return watchId;
  }

  /// Delete this watch
  Future<void> delete(Watch watch) async {
    await (_db.delete(_db.watches)..whereSamePrimaryKey(watch)).go();
  }

  /// Get all watches
  Future<List<Watch>> getAll() async {
    return _db.select(_db.watches).get();
  }

  /// Get all watches in a stream, constantly updated
  Stream<List<Watch>> getAllStream() {
    return _db.select(_db.watches).watch();
  }
}
