import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/input/form_base.dart';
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

  Future<void> _setPreciseTimeToNow({required bool isStart}) async {
    try {
      final currentTime = await AppController.to.offsetService
          .getCurrentPreciseTime();
      if (!mounted) return;

      setState(() {
        if (isStart) {
          _preciseTimeStart = currentTime;
          _preciseTimeStartController.text = _formatDateTime(currentTime);
        } else {
          _preciseTimeEnd = currentTime;
          _preciseTimeEndController.text = _formatDateTime(currentTime);
        }
        _syncCalculatedRate();
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not get $_preciseTimeSource: $error')),
      );
    }
  }

  Future<void> _pickDateTime({
    required BuildContext fieldContext,
    required bool isPrecise,
    required bool isStart,
  }) async {
    final current = isStart
        ? (isPrecise ? _preciseTimeStart : _watchTimeStart)
        : (isPrecise ? _preciseTimeEnd : _watchTimeEnd);
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: fieldContext,
      initialDate: current ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (pickedDate == null || !mounted || !fieldContext.mounted) return;

    final pickedTime = await showTimePicker(
      context: fieldContext,
      initialTime: current == null
          ? TimeOfDay.fromDateTime(now)
          : TimeOfDay.fromDateTime(current.toLocal()),
    );
    if (pickedTime == null || !mounted || !fieldContext.mounted) return;

    final secondsController = TextEditingController(
      text: (current?.toLocal().second ?? 0).toString().padLeft(2, '0'),
    );
    String? secondsError;
    final pickedSeconds = await showDialog<int>(
      context: fieldContext,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Enter seconds'),
          content: TextField(
            controller: secondsController,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Seconds',
              hintText: '0–59',
              errorText: secondsError,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final value = int.tryParse(secondsController.text.trim());
                if (value == null || value < 0 || value > 59) {
                  setDialogState(() {
                    secondsError = 'Enter a whole number from 0 to 59';
                  });
                  return;
                }
                Navigator.of(dialogContext).pop(value);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
    secondsController.dispose();
    if (pickedSeconds == null || !mounted) return;

    final value = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
      pickedSeconds,
    );
    setState(() {
      if (isStart && isPrecise) {
        _preciseTimeStart = value;
        _preciseTimeStartController.text = _formatDateTime(value);
      } else if (isStart) {
        _watchTimeStart = value;
        _watchTimeStartController.text = _formatDateTime(value);
      } else if (isPrecise) {
        _preciseTimeEnd = value;
        _preciseTimeEndController.text = _formatDateTime(value);
      } else {
        _watchTimeEnd = value;
        _watchTimeEndController.text = _formatDateTime(value);
      }
      _syncCalculatedRate();
    });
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
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required bool isPrecise,
    required bool isStart,
    required bool enabled,
    bool showCurrentTimeButton = false,
    String? Function(String?)? validator,
  }) {
    final field = TextFormField(
      controller: controller,
      readOnly: true,
      enabled: enabled,
      onTap: enabled
          ? () => _pickDateTime(
              fieldContext: context,
              isPrecise: isPrecise,
              isStart: isStart,
            )
          : null,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: const Icon(Icons.calendar_today),
        border: const OutlineInputBorder(),
      ),
    );

    if (!showCurrentTimeButton) return field;

    return Row(
      children: [
        Expanded(child: field),
        IconButton(
          tooltip: 'Use current $_preciseTimeSource',
          onPressed: enabled
              ? () => _setPreciseTimeToNow(isStart: isStart)
              : null,
          icon: const Icon(Icons.my_location),
        ),
      ],
    );
  }

  Widget _buildManualFields() {
    return Column(
      children: [
        TextFormField(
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
        const SizedBox(height: 8),
        _buildDateTimeField(
          label: 'Measurement date and time',
          icon: Icons.event,
          controller: _preciseTimeEndController,
          isPrecise: true,
          isStart: false,
          enabled: true,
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
        const SizedBox(height: 8),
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
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Record the precise time and the time shown on the watch. Save the '
            'start times, then return later to enter the end times.',
          ),
        ),
        const SizedBox(height: 12),
        _buildDateTimeField(
          label: 'Precise start time',
          icon: Icons.schedule,
          controller: _preciseTimeStartController,
          isPrecise: true,
          isStart: true,
          enabled: true,
          showCurrentTimeButton: true,
          validator: _validatePreciseStart,
        ),
        const SizedBox(height: 8),
        _buildDateTimeField(
          label: 'Watch start time',
          icon: Icons.watch,
          controller: _watchTimeStartController,
          isPrecise: false,
          isStart: true,
          enabled: true,
          validator: _validateWatchStart,
        ),
        const SizedBox(height: 16),
        _buildDateTimeField(
          label: 'Precise end time',
          icon: Icons.schedule,
          controller: _preciseTimeEndController,
          isPrecise: true,
          isStart: false,
          enabled: true,
          showCurrentTimeButton: true,
          validator: _validatePreciseEnd,
        ),
        const SizedBox(height: 8),
        _buildDateTimeField(
          label: 'Watch end time',
          icon: Icons.watch,
          controller: _watchTimeEndController,
          isPrecise: false,
          isStart: false,
          enabled: true,
          validator: _validateWatchEnd,
        ),
        const SizedBox(height: 16),
        TextFormField(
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
        TextFormField(
          controller: _watchController,
          enabled: false,
          decoration: const InputDecoration(
            labelText: 'Watch',
            prefixIcon: Icon(Icons.watch),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _positionController,
          enabled: false,
          decoration: const InputDecoration(
            labelText: 'Position',
            prefixIcon: Icon(Icons.screen_rotation),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 20),
        if (_isTimedModeLocked)
          Chip(
            avatar: Icon(_hasFinished ? Icons.check_circle : Icons.timelapse),
            label: Text(
              _hasFinished ? 'Finished measurement' : 'In-progress measurement',
            ),
          )
        else
          SegmentedButton<_OffsetRateEntryMode>(
            segments: const [
              ButtonSegment(
                value: _OffsetRateEntryMode.manual,
                label: Text('Enter manually'),
                icon: Icon(Icons.edit),
              ),
              ButtonSegment(
                value: _OffsetRateEntryMode.timed,
                label: Text('Measure over time'),
                icon: Icon(Icons.timer_outlined),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (selection) {
              setState(() {
                _mode = selection.first;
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
        const SizedBox(height: 16),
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
