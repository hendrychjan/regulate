import 'package:flutter_test/flutter_test.dart';
import 'package:regulate/services/offset_service.dart';

void main() {
  final service = OffsetService(() => false);

  test('compares watch readings across midnight and noon', () {
    final beforeMidnight = DateTime(2025, 1, 1, 23, 59, 50);
    expect(
      service.calculateWatchTimeDeviation(
        preciseTime: beforeMidnight,
        hour: 12,
        minute: 0,
        second: 10,
        period: WatchTimePeriod.am,
      ),
      const Duration(seconds: 20),
    );
    expect(
      service.calculateWatchTimeDeviation(
        preciseTime: beforeMidnight,
        hour: 11,
        minute: 59,
        second: 40,
        period: WatchTimePeriod.pm,
      ),
      const Duration(seconds: -10),
    );
    expect(
      service.calculateWatchTimeDeviation(
        preciseTime: DateTime(2025, 1, 1, 11, 59, 50),
        hour: 12,
        minute: 0,
        second: 10,
        period: WatchTimePeriod.any,
      ),
      const Duration(seconds: 20),
    );
  });

  test(
    'reports on-time and ambiguous readings without guessing a direction',
    () {
      final noon = DateTime(2025, 1, 1, 12);
      expect(
        service.calculateWatchTimeDeviation(
          preciseTime: noon,
          hour: 12,
          minute: 0,
          second: 0,
          period: WatchTimePeriod.pm,
        ),
        Duration.zero,
      );
      expect(
        service.calculateWatchTimeDeviation(
          preciseTime: noon,
          hour: 6,
          minute: 0,
          second: 0,
          period: WatchTimePeriod.any,
        ),
        isNull,
      );
      expect(
        service.calculateWatchTimeDeviation(
          preciseTime: noon,
          hour: 12,
          minute: 0,
          second: 0,
          period: WatchTimePeriod.am,
        ),
        isNull,
      );
    },
  );

  test('validates input and formats the absolute error', () {
    expect(
      () => service.calculateWatchTimeDeviation(
        preciseTime: DateTime(2025),
        hour: 0,
        minute: 0,
        second: 0,
        period: WatchTimePeriod.any,
      ),
      throwsRangeError,
    );
    expect(
      service.formatWatchTimeDeviation(const Duration(seconds: 3723)),
      '01:02:03',
    );
    expect(
      service.formatWatchTimeDeviation(const Duration(seconds: -61)),
      '00:01:01',
    );
  });
}
