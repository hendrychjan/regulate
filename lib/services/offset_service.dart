import 'package:ntp/ntp.dart';
import 'package:regulate/database/app_database.dart';

/// Time and offset calculations used by watch precision measurements.
class OffsetService {
  final bool Function() _useNetworkTime;

  OffsetService(this._useNetworkTime);

  String get currentPreciseTimeSource =>
      _useNetworkTime() ? 'network time' : 'device time';

  /// Return the current precise time according to the user's time-source setting.
  ///
  /// The result is normalized to local time and whole-second precision, matching
  /// the precision used by the measurement inputs.
  Future<DateTime> getCurrentPreciseTime() async {
    final time = _useNetworkTime()
        ? await NTP.now(timeout: const Duration(seconds: 5))
        : DateTime.now();
    final localTime = time.toLocal();

    return DateTime(
      localTime.year,
      localTime.month,
      localTime.day,
      localTime.hour,
      localTime.minute,
      localTime.second,
    );
  }

  /// Calculate the signed offset in seconds per day.
  ///
  /// Positive values mean the watch gained time relative to precise time;
  /// negative values mean it lost time.
  double? calculateOffsetRate({
    required DateTime? preciseStart,
    required DateTime? watchStart,
    required DateTime? preciseEnd,
    required DateTime? watchEnd,
  }) {
    if (preciseStart == null ||
        watchStart == null ||
        preciseEnd == null ||
        watchEnd == null) {
      return null;
    }

    final preciseElapsed = preciseEnd.difference(preciseStart).inMicroseconds;
    final watchElapsed = watchEnd.difference(watchStart).inMicroseconds;
    if (preciseElapsed <= 0 || watchElapsed <= 0) return null;

    return (watchElapsed - preciseElapsed) / preciseElapsed * 86400;
  }

  double? parseManualOffsetRate(String? input) {
    if (input == null) return null;
    return double.tryParse(input.trim());
  }

  /// Determine the display state for a measurement.
  String getMeasurementState(OffsetRate rate) {
    final hasStart =
        rate.preciseTimeStart != null || rate.watchTimeStart != null;
    final hasEnd = rate.preciseTimeEnd != null || rate.watchTimeEnd != null;

    if (hasStart && rate.preciseTimeEnd != null && rate.watchTimeEnd != null) {
      return 'Finished';
    }
    if (hasStart || (hasEnd && rate.offsetRate == null)) return 'In progress';
    if (rate.offsetRate != null || hasEnd) return 'Finished';
    return 'Not started';
  }
}
