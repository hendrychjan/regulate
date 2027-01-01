import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/info_card.dart';
import 'package:regulate/components/input/date_time_form_field.dart';
import 'package:regulate/components/input/form_base.dart';
import 'package:regulate/components/input/segmented_select_form_field.dart';
import 'package:regulate/components/input/spacer_form_field.dart';
import 'package:regulate/const.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';

enum _OffsetRateEntryMode { manual, timed }

class OffsetRateForm extends StatefulWidget {
  /// Form configuration
  final FormConfig<OffsetRate> config;

  /// Watch for which this offset rate is recorded
  final Watch watch;

  /// Position for which this offset rate is recorded
  final Position position;

  const new({
    super.key,
    required this.config,
    required this.watch,
    required this.position,
  });

  @override
  State<OffsetRateForm> createState() => _OffsetRateFormState();
}

class _OffsetRateFormState extends State<OffsetRateForm> {
  final _watchController = TextEditingController();
  final _positionController = TextEditingController();
  final _offsetRateController = TextEditingController();
  final _preciseTimeStartController = TextEditingController();
  final _watchTimeStartController = TextEditingController();
  final _preciseTimeEndController = TextEditingController();
  final _watchTimeEndController = TextEditingController();
  final _calculatedRateController = TextEditingController();

  static final _dateTimeFormat = DateFormat('y-MM-dd HH:mm:ss');

  _OffsetRateEntryMode _mode = _OffsetRateEntryMode.manual;
  DateTime? _preciseTimeStart;
  DateTime? _watchTimeStart;
  DateTime? _preciseTimeEnd;
  DateTime? _watchTimeEnd;
  bool _isTimedModeLocked = false;
  bool _capturePreciseTimeWithWatchTime =
      Const.defaults.capturePreciseTimeAutomatically;

  @override
  void initState() {
    super.initState();
    _watchController.text = widget.watch.name;
    _positionController.text = widget.position.description;
  }

  /// Map the initial value to form fields
  Future<void> _mapObjectToForm() async {
    final initial = widget.config.initialValue;
    if (initial == null) return;

    _preciseTimeStart = initial.preciseTimeStart;
    _watchTimeStart = initial.watchTimeStart;
    _preciseTimeEnd = initial.preciseTimeEnd;
    _watchTimeEnd = initial.watchTimeEnd;
    _preciseTimeStartController.text = _formatDateTime(_preciseTimeStart);
    _watchTimeStartController.text = _formatDateTime(_watchTimeStart);
    _preciseTimeEndController.text = _formatDateTime(_preciseTimeEnd);
    _watchTimeEndController.text = _formatDateTime(_watchTimeEnd);
    _syncCalculatedRate();

    if (initial.offsetRate != null) {
      // Manual measurements are identified by their rate and recorded date.
      _mode = _OffsetRateEntryMode.manual;
      _offsetRateController.text = initial.offsetRate.toString();
    } else {
      // A saved record without a manual rate is a timed measurement draft.
      _mode = _OffsetRateEntryMode.timed;
      _isTimedModeLocked = _hasAnyTiming(initial);
    }
  }

  bool _hasAnyTiming(OffsetRate value) =>
      value.preciseTimeStart != null ||
      value.watchTimeStart != null ||
      value.preciseTimeEnd != null ||
      value.watchTimeEnd != null;

  String _formatDateTime(DateTime? value) =>
      value == null ? '' : _dateTimeFormat.format(value.toLocal());

  String get _preciseTimeSource =>
      AppController.to.offsetService.currentPreciseTimeSource;

  String _formatCalculatedOffset(double? offsetRate) {
    if (offsetRate == null) return '';

    final totalSeconds = offsetRate.round().abs();
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final sign = offsetRate < 0 ? '-' : '+';

    return '$sign${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  void _syncCalculatedRate() {
    _calculatedRateController.text = _formatCalculatedOffset(
      _calculateOffsetRate(),
    );
  }

  void _showPreciseTimeError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not get $_preciseTimeSource: $error')),
    );
  }

  void _setDateTime({
    required DateTime value,
    required bool isPrecise,
    required bool isStart,
  }) {
    setState(() {
      if (isStart && isPrecise) {
        _preciseTimeStart = value;
      } else if (isStart) {
        _watchTimeStart = value;
      } else if (isPrecise) {
        _preciseTimeEnd = value;
      } else {
        _watchTimeEnd = value;
      }
      _syncCalculatedRate();
    });
  }

  void _applyCapturedTime(
    DateTime? time,
    Object? error, {
    required bool isStart,
  }) {
    setState(() {
      if (isStart) {
        _preciseTimeStart = time;
        _preciseTimeStartController.text = _formatDateTime(time);
      } else {
        _preciseTimeEnd = time;
        _preciseTimeEndController.text = _formatDateTime(time);
      }
      _syncCalculatedRate();
    });
    if (error != null) {
      _showPreciseTimeError(error);
    }
  }

  double? _calculateOffsetRate() {
    return AppController.to.offsetService.calculateOffsetRate(
      preciseStart: _preciseTimeStart,
      watchStart: _watchTimeStart,
      preciseEnd: _preciseTimeEnd,
      watchEnd: _watchTimeEnd,
    );
  }

  String? _validateManualRate(String? value) {
    final offsetRate = AppController.to.offsetService.parseManualOffsetRate(
      value,
    );
    if (value == null || value.trim().isEmpty) {
      return 'Enter the measured offset rate';
    }
    if (offsetRate == null) {
      return 'Enter a valid number';
    }
    return null;
  }

  String? _validateManualDateTime() {
    if (_preciseTimeEnd == null) {
      return 'Choose when this measurement was recorded';
    }
    return null;
  }

  String? _validatePreciseStart(String? _) =>
      _preciseTimeStart == null ? 'Enter the precise start time.' : null;

  String? _validateWatchStart(String? _) =>
      _watchTimeStart == null ? 'Enter the watch start time.' : null;

  String? _validatePreciseEnd(String? _) {
    if (_preciseTimeEnd == null && _watchTimeEnd != null) {
      return 'Enter the precise end time.';
    }
    if (_preciseTimeEnd != null &&
        _preciseTimeStart != null &&
        !_preciseTimeEnd!.isAfter(_preciseTimeStart!)) {
      return 'Must be after the precise start time.';
    }
    return null;
  }

  String? _validateWatchEnd(String? _) {
    if (_watchTimeEnd == null && _preciseTimeEnd != null) {
      return 'Enter the watch end time.';
    }
    if (_watchTimeEnd != null &&
        _watchTimeStart != null &&
        !_watchTimeEnd!.isAfter(_watchTimeStart!)) {
      return 'Must be after the watch start time.';
    }
    return null;
  }

  /// Map the form field values to the result object.
  OffsetRate _mapFormToObject(OffsetRate? initial) {
    final rate = _mode == _OffsetRateEntryMode.manual
        ? AppController.to.offsetService.parseManualOffsetRate(
            _offsetRateController.text,
          )
        : _calculateOffsetRate();

    return OffsetRate(
      id: initial?.id ?? 0,
      offsetRate: rate,
      measuredPosition: widget.position.id,
      watch: widget.watch.id,
      preciseTimeStart: _preciseTimeStart,
      watchTimeStart: _watchTimeStart,
      preciseTimeEnd: _preciseTimeEnd,
      watchTimeEnd: _watchTimeEnd,
    );
  }

  Widget _buildDateTimeField({
    Key? key,
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required bool isPrecise,
    required bool isStart,
    required bool enabled,
    required bool includeDate,
    bool showCurrentTimeButton = false,
    String? Function(String?)? validator,
  }) {
    final capture = !isPrecise && _capturePreciseTimeWithWatchTime;
    return DateTimeFormField(
      key: key,
      controller: controller,
      enabled: enabled,
      includeSeconds: true,
      includeDate: includeDate,
      firstDate: DateTime(1900),
      onChange: (value) =>
          _setDateTime(value: value, isPrecise: isPrecise, isStart: isStart),
      currentTimeProvider: showCurrentTimeButton
          ? AppController.to.offsetService.getCurrentPreciseTime
          : null,
      onCurrentTimeError: showCurrentTimeButton ? _showPreciseTimeError : null,
      currentTimeTooltip: 'Use current $_preciseTimeSource',
      captureOnOpen: capture
          ? AppController.to.offsetService.getCurrentPreciseTime
          : null,
      onCapture: capture
          ? (time, error) => _applyCapturedTime(time, error, isStart: isStart)
          : null,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: Icon(
          includeDate ? Icons.calendar_today : Icons.access_time,
        ),
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildManualFields() {
    return Column(
      children: [
        TextFormField(
          key: const ValueKey('measurement-rate'),
          controller: _offsetRateController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          decoration: const InputDecoration(
            labelText: 'Offset rate (seconds per day)',
            prefixIcon: Icon(Icons.speed),
            border: OutlineInputBorder(),
          ),
          validator: _validateManualRate,
        ),
        const SpacerFormField(),
        _buildDateTimeField(
          label: 'Measurement date and time',
          icon: Icons.event,
          controller: _preciseTimeEndController,
          isPrecise: true,
          isStart: false,
          enabled: true,
          includeDate: true,
          showCurrentTimeButton: true,
        ),
        FormField<bool>(
          validator: (_) => _validateManualDateTime(),
          builder: (state) => state.errorText == null
              ? const SizedBox.shrink()
              : Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12, top: 4),
                    child: Text(
                      state.errorText!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
        ),
        const SpacerFormField(),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('The selected date is used to order measurements.'),
        ),
      ],
    );
  }

  Widget _buildTimedFields() {
    return Column(
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Automatically capture precise time'),
          subtitle: Text(
            'Automatically capture precise time when an observed watch time is entered.',
          ),
          value: _capturePreciseTimeWithWatchTime,
          onChanged: (value) {
            setState(
              () => _capturePreciseTimeWithWatchTime =
                  value ?? Const.defaults.capturePreciseTimeAutomatically,
            );
          },
        ),
        const SpacerFormField(),
        _buildDateTimeField(
          key: const ValueKey('precise-start'),
          label: 'Precise start time',
          icon: Icons.schedule,
          controller: _preciseTimeStartController,
          isPrecise: true,
          isStart: true,
          enabled: true,
          includeDate: false,
          showCurrentTimeButton: true,
          validator: _validatePreciseStart,
        ),
        const SpacerFormField(),
        _buildDateTimeField(
          key: const ValueKey('watch-start'),
          label: 'Watch start time',
          icon: Icons.watch,
          controller: _watchTimeStartController,
          isPrecise: false,
          isStart: true,
          enabled: true,
          includeDate: false,
          validator: _validateWatchStart,
        ),
        const SpacerFormField(),
        _buildDateTimeField(
          key: const ValueKey('precise-end'),
          label: 'Precise end time',
          icon: Icons.schedule,
          controller: _preciseTimeEndController,
          isPrecise: true,
          isStart: false,
          enabled: true,
          includeDate: false,
          showCurrentTimeButton: true,
          validator: _validatePreciseEnd,
        ),
        const SpacerFormField(),
        _buildDateTimeField(
          key: const ValueKey('watch-end'),
          label: 'Watch end time',
          icon: Icons.watch,
          controller: _watchTimeEndController,
          isPrecise: false,
          isStart: false,
          enabled: true,
          includeDate: false,
          validator: _validateWatchEnd,
        ),
        const SpacerFormField(),
        TextFormField(
          key: const ValueKey('calculated-offset'),
          controller: _calculatedRateController,
          enabled: false,
          decoration: const InputDecoration(
            labelText: 'Calculated offset (±HH:MM:SS)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.speed),
          ),
        ),
      ],
    );
  }

  /// Build the actual form content
  Widget _buildFormFields() {
    return Column(
      children: [
        if (_mode == _OffsetRateEntryMode.timed) ...[
          const InfoCard(
            message:
                'Record the precise time and the time shown on the watch. Save the '
                'start times, then return later to enter the end times.',
          ),
          const SpacerFormField(),
        ],
        TextFormField(
          key: const ValueKey('measurement-watch'),
          controller: _watchController,
          enabled: false,
          decoration: const InputDecoration(
            labelText: 'Watch',
            prefixIcon: Icon(Icons.watch),
            border: OutlineInputBorder(),
          ),
        ),
        const SpacerFormField(),
        TextFormField(
          controller: _positionController,
          enabled: false,
          decoration: const InputDecoration(
            labelText: 'Position',
            prefixIcon: Icon(Icons.screen_rotation),
            border: OutlineInputBorder(),
          ),
        ),
        const SpacerFormField(),
        if (_isTimedModeLocked)
          Chip(
            avatar: Icon(_hasFinished ? Icons.check_circle : Icons.timelapse),
            label: Text(
              _hasFinished ? 'Finished measurement' : 'In-progress measurement',
            ),
          )
        else
          SegmentedSelectFormField<_OffsetRateEntryMode>(
            segments: const [
              ButtonSegment(
                value: _OffsetRateEntryMode.manual,
                label: Text('Enter manually'),
                icon: Icon(Icons.edit),
              ),
              ButtonSegment(
                value: _OffsetRateEntryMode.timed,
                label: Text('Measure over time', key: ValueKey('timed-mode')),
                icon: Icon(Icons.timer_outlined),
              ),
            ],
            value: _mode,
            onChanged: (mode) {
              setState(() {
                _mode = mode;
                if (_mode == _OffsetRateEntryMode.timed) {
                  _preciseTimeEnd = null;
                  _preciseTimeEndController.clear();
                } else {
                  _preciseTimeStart = null;
                  _watchTimeStart = null;
                  _preciseTimeEnd = null;
                  _watchTimeEnd = null;
                  _preciseTimeStartController.clear();
                  _watchTimeStartController.clear();
                  _preciseTimeEndController.clear();
                  _watchTimeEndController.clear();
                }
              });
            },
          ),
        const SpacerFormField(),
        if (_mode == _OffsetRateEntryMode.manual)
          _buildManualFields()
        else
          _buildTimedFields(),
      ],
    );
  }

  @override
  void dispose() {
    _watchController.dispose();
    _positionController.dispose();
    _offsetRateController.dispose();
    _preciseTimeStartController.dispose();
    _watchTimeStartController.dispose();
    _preciseTimeEndController.dispose();
    _watchTimeEndController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormBase(
      config: widget.config,
      objectToFormMapper: _mapObjectToForm,
      formToObjectMapper: _mapFormToObject,
      formFieldsBuilder: _buildFormFields,
    );
  }

  bool get _hasFinished => _preciseTimeEnd != null && _watchTimeEnd != null;
}
