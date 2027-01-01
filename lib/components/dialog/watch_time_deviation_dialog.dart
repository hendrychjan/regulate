import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/info_card.dart';
import 'package:regulate/components/input/date_time_form_field.dart';
import 'package:regulate/components/input/segmented_select_form_field.dart';
import 'package:regulate/components/input/spacer_form_field.dart';
import 'package:regulate/services/offset_service.dart';

class WatchTimeDeviationDialog extends StatefulWidget {
  final OffsetService offsetService;

  const WatchTimeDeviationDialog({super.key, required this.offsetService});

  @override
  State<WatchTimeDeviationDialog> createState() =>
      _WatchTimeDeviationDialogState();
}

class _WatchTimeDeviationDialogState extends State<WatchTimeDeviationDialog> {
  final _watchTimeController = TextEditingController();
  final _preciseTimeController = TextEditingController();
  WatchTimePeriod _period = WatchTimePeriod.any;
  DateTime? _watchTime;
  DateTime? _preciseTime;
  Object? _captureError;

  @override
  void dispose() {
    _watchTimeController.dispose();
    _preciseTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final watchTime = _watchTime;
    final preciseTime = _preciseTime;
    String? result;
    if (watchTime != null && preciseTime != null) {
      final deviation = widget.offsetService.calculateWatchTimeDeviation(
        preciseTime: preciseTime,
        hour: watchTime.hour % 12 == 0 ? 12 : watchTime.hour % 12,
        minute: watchTime.minute,
        second: watchTime.second,
        period: _period,
      );
      if (deviation == null) {
        result = 'This reading could be equally fast or slow. Check the watch time and AM/PM.';
      } else if (deviation == Duration.zero) {
        result = 'Your watch is on time.';
      } else {
        final direction = deviation.isNegative ? 'slow' : 'fast';
        result =
            'Your watch is ${widget.offsetService.formatWatchTimeDeviation(deviation)} $direction.';
      }
    }

    return AlertDialog(
      title: const Text('Watch time deviation'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Select the watch time when you observe it; precise time is captured '
            'automatically. Only the time of day is compared: choose AM or PM '
            'below, or Any for the closest match. '
            'Reference: ${widget.offsetService.currentPreciseTimeSource}.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SpacerFormField(),
          SegmentedSelectFormField<WatchTimePeriod>(
            segments: const [
              ButtonSegment(
                value: WatchTimePeriod.am,
                label: Text('AM', key: ValueKey('period-am')),
              ),
              ButtonSegment(
                value: WatchTimePeriod.pm,
                label: Text('PM', key: ValueKey('period-pm')),
              ),
              ButtonSegment(
                value: WatchTimePeriod.any,
                label: Text('Any', key: ValueKey('period-any')),
              ),
            ],
            value: _period,
            onChanged: (period) => setState(() => _period = period),
          ),
          const SpacerFormField(),
          DateTimeFormField(
            key: const ValueKey('watch-time-deviation-precise-time'),
            controller: _preciseTimeController,
            enabled: false,
            includeSeconds: true,
            decoration: const InputDecoration(
              labelText: 'Precise time',
              prefixIcon: Icon(Icons.schedule),
              border: OutlineInputBorder(),
            ),
          ),
          const SpacerFormField(),
          DateTimeFormField(
            key: const ValueKey('watch-time-deviation-watch-time'),
            controller: _watchTimeController,
            includeSeconds: true,
            includeDate: false,
            decoration: const InputDecoration(
              labelText: 'Watch time',
              prefixIcon: Icon(Icons.watch),
              suffixIcon: Icon(Icons.access_time),
              border: OutlineInputBorder(),
            ),
            captureOnOpen: widget.offsetService.getCurrentPreciseTime,
            onChange: (time) {
              setState(() {
                _watchTime = time;
                _preciseTime = null;
                _preciseTimeController.clear();
                _captureError = null;
              });
            },
            onCapture: (time, error) {
              setState(() {
                _preciseTime = time;
                _preciseTimeController.text = time?.toIso8601String() ?? '';
                _captureError = error;
              });
            },
          ),
          if (_captureError != null) ...[
            const SpacerFormField(),
            Text(
              'Could not get ${widget.offsetService.currentPreciseTimeSource}: $_captureError',
              key: const ValueKey('watch-time-deviation-capture-error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ] else if (result != null) ...[
            const SpacerFormField(),
            Semantics(
              liveRegion: true,
              child: InfoCard(
                key: const ValueKey('watch-time-deviation-result'),
                type: InfoCardType.message,
                icon: Icons.straighten,
                message: result,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
