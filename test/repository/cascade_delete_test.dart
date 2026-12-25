import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/repository/offset_rate_repository.dart';
import 'package:regulate/repository/positions_repository.dart';
import 'package:regulate/repository/watches_repository.dart';

void main() {
  late AppDatabase database;
  late WatchesRepository watchesRepository;
  late PositionsRepository positionsRepository;
  late OffsetRateRepository offsetRateRepository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    watchesRepository = WatchesRepository(database);
    positionsRepository = PositionsRepository(database);
    offsetRateRepository = OffsetRateRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('deleting a watch removes its positions and measurements', () async {
    final watchId = await watchesRepository.save(
      Watch(id: 0, name: 'Test watch'),
    );
    final positionId = await positionsRepository.save(
      Position(id: 0, description: 'Dial up', watch: watchId),
    );
    await offsetRateRepository.save(
      OffsetRate(
        id: 0,
        offsetRate: 1.5,
        measuredPosition: positionId,
        watch: watchId,
        preciseTimeStart: null,
        watchTimeStart: null,
        preciseTimeEnd: DateTime(2026, 12, 24),
        watchTimeEnd: null,
      ),
    );
    final otherWatchId = await watchesRepository.save(
      Watch(id: 0, name: 'Other watch'),
    );
    final otherPositionId = await positionsRepository.save(
      Position(id: 0, description: 'Dial down', watch: otherWatchId),
    );
    final otherRateId = await offsetRateRepository.save(
      OffsetRate(
        id: 0,
        offsetRate: -2.0,
        measuredPosition: otherPositionId,
        watch: otherWatchId,
        preciseTimeStart: null,
        watchTimeStart: null,
        preciseTimeEnd: DateTime(2026, 12, 24),
        watchTimeEnd: null,
      ),
    );

    await watchesRepository.delete(Watch(id: watchId, name: 'Test watch'));

    expect(await database.select(database.watches).get(), hasLength(1));
    expect(await database.select(database.positions).get(), hasLength(1));
    final remainingRates = await database.select(database.offsetRates).get();
    expect(remainingRates, hasLength(1));
    expect(remainingRates.single.id, otherRateId);
  });

  test('deleting a position removes its measurements', () async {
    final watchId = await watchesRepository.save(
      Watch(id: 0, name: 'Test watch'),
    );
    final positionId = await positionsRepository.save(
      Position(id: 0, description: 'Dial up', watch: watchId),
    );
    await offsetRateRepository.save(
      OffsetRate(
        id: 0,
        offsetRate: 1.5,
        measuredPosition: positionId,
        watch: watchId,
        preciseTimeStart: null,
        watchTimeStart: null,
        preciseTimeEnd: DateTime(2026, 12, 24),
        watchTimeEnd: null,
      ),
    );
    final otherPositionId = await positionsRepository.save(
      Position(id: 0, description: 'Dial down', watch: watchId),
    );
    final otherRateId = await offsetRateRepository.save(
      OffsetRate(
        id: 0,
        offsetRate: -2.0,
        measuredPosition: otherPositionId,
        watch: watchId,
        preciseTimeStart: null,
        watchTimeStart: null,
        preciseTimeEnd: DateTime(2026, 12, 24),
        watchTimeEnd: null,
      ),
    );

    await positionsRepository.delete(
      Position(id: positionId, description: 'Dial up', watch: watchId),
    );

    final remainingPositions = await database.select(database.positions).get();
    expect(remainingPositions, hasLength(1));
    expect(remainingPositions.single.id, otherPositionId);
    final remainingRates = await database.select(database.offsetRates).get();
    expect(remainingRates, hasLength(1));
    expect(remainingRates.single.id, otherRateId);
    expect(await database.select(database.watches).get(), hasLength(1));
  });
}
