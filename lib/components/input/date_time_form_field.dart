import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class DateTimeFormField extends StatefulWidget {
  final TextEditingController controller;
  final InputDecoration? decoration;
  final String? Function(String?)? validator;
  final void Function(DateTime)? onChange;

  /// Whether to ask for seconds after selecting the date and time.
  final bool includeSeconds;

  /// Whether to select a date; otherwise use the date when the picker opens.
  final bool includeDate;
  final bool enabled;
  final DateTime? firstDate;

  /// Shows a button that sets the field from this provider when supplied.
  final Future<DateTime> Function()? currentTimeProvider;
  final void Function(Object error)? onCurrentTimeError;
  final String? currentTimeTooltip;

  /// Captures a value when the picker opens, without committing it on cancel.
  final Future<DateTime> Function()? captureOnOpen;

  /// Receives the captured value or error after a selection is confirmed.
  final void Function(DateTime? time, Object? error)? onCapture;

  const DateTimeFormField({
    super.key,
    required this.controller,
    this.decoration,
    this.validator,
    this.onChange,
    this.includeSeconds = false,
    this.includeDate = true,
    this.enabled = true,
    this.firstDate,
    this.currentTimeProvider,
    this.onCurrentTimeError,
    this.currentTimeTooltip,
    this.captureOnOpen,
    this.onCapture,
  }) : assert((captureOnOpen == null) == (onCapture == null)),
       assert((currentTimeProvider == null) == (onCurrentTimeError == null));

  @override
  State<DateTimeFormField> createState() => _DateTimeFormFieldState();
}

class _DateTimeFormFieldState extends State<DateTimeFormField> {
  final _innerController = TextEditingController();
  bool _settingCurrentTime = false;

  DateFormat get _displayFormat => widget.includeSeconds
      ? DateFormat('y-MM-dd HH:mm:ss')
      : DateFormat.yMd().add_jm();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncDisplay);
    _syncDisplay();
  }

  @override
  void didUpdateWidget(DateTimeFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncDisplay);
      widget.controller.addListener(_syncDisplay);
    }
    _syncDisplay();
  }

  void _syncDisplay() {
    final value = DateTime.tryParse(widget.controller.text);
    _innerController.text = value == null
        ? widget.controller.text
        : _displayFormat.format(
            widget.includeSeconds ? value.toLocal() : value,
          );
  }

  Future<({DateTime? time, Object? error})> _capture(
    Future<DateTime> Function() capture,
  ) async {
    try {
      return (time: await capture(), error: null);
    } catch (error) {
      return (time: null, error: error);
    }
  }

  Future<void> _setCurrentTime() async {
    final field = widget;
    setState(() => _settingCurrentTime = true);
    final result = await _capture(field.currentTimeProvider!);
    if (!mounted) return;
    setState(() => _settingCurrentTime = false);
    if (result.error != null) {
      field.onCurrentTimeError!(result.error!);
      return;
    }
    final time = result.time!;
    field.controller.text = time.toIso8601String();
    field.onChange?.call(time);
  }

  Future<void> _pickDateTime() async {
    final field = widget;
    final current = DateTime.tryParse(field.controller.text);
    final now = DateTime.now();
    final initial = current ?? now;
    var capturePending = field.captureOnOpen != null;
    final capture = field.captureOnOpen == null
        ? null
        : _capture(field.captureOnOpen!)
              .whenComplete(() => capturePending = false);

    final date = field.includeDate
        ? await showDatePicker(
            context: context,
            initialDate: initial,
            firstDate: field.firstDate ?? DateTime(2000),
            lastDate: DateTime(2100),
          )
        : now;
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;

    var seconds = 0;
    if (field.includeSeconds) {
      final selectedSeconds = await showDialog<int>(
        context: context,
        builder: (_) => _SecondsPicker(
          initialSecond: current?.second ?? 0,
          capture: capture,
        ),
      );
      if (selectedSeconds == null || !mounted) return;
      seconds = selectedSeconds;
    } else if (capturePending) {
      final navigator = Navigator.of(context);
      final route = DialogRoute<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PopScope(
          canPop: false,
          child: AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Capturing time…'),
              ],
            ),
          ),
        ),
      );
      navigator.push(route);
      await capture;
      if (navigator.mounted && route.isActive) navigator.removeRoute(route);
      if (!mounted) return;
    }

    final captured = await capture;
    if (!mounted) return;
    final value = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
      seconds,
    );
    field.controller.text = value.toIso8601String();
    field.onChange?.call(value);
    if (!mounted) return;
    if (captured != null) field.onCapture!(captured.time, captured.error);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncDisplay);
    _innerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      readOnly: true,
      canRequestFocus: false,
      enabled: widget.enabled,
      controller: _innerController,
      decoration: widget.decoration,
      validator: widget.validator,
      onTap: widget.enabled ? _pickDateTime : null,
    );
    if (widget.currentTimeProvider == null) return field;
    return Row(
      children: [
        Expanded(child: field),
        IconButton(
          tooltip: widget.currentTimeTooltip,
          onPressed: widget.enabled && !_settingCurrentTime
              ? _setCurrentTime
              : null,
          icon: const Icon(Icons.update),
        ),
      ],
    );
  }
}

class _SecondsPicker extends StatefulWidget {
  const _SecondsPicker({required this.initialSecond, this.capture});

  final int initialSecond;
  final Future<({DateTime? time, Object? error})>? capture;

  @override
  State<_SecondsPicker> createState() => _SecondsPickerState();
}

class _SecondsPickerState extends State<_SecondsPicker> {
  late final _controller = TextEditingController(
    text: widget.initialSecond.toString().padLeft(2, '0'),
  );
  String? _error;
  bool _waiting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Enter seconds'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Seconds',
          hintText: '0–59',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _waiting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _waiting
              ? null
              : () async {
                  final value = int.tryParse(_controller.text.trim());
                  if (value == null || value < 0 || value > 59) {
                    setState(
                      () => _error = 'Enter a whole number from 0 to 59',
                    );
                    return;
                  }
                  if (widget.capture != null) {
                    setState(() => _waiting = true);
                    await widget.capture;
                    if (!context.mounted) return;
                  }
                  Navigator.of(context).pop(value);
                },
          child: Text(_waiting ? 'Capturing time…' : 'OK'),
        ),
      ],
    );
  }
}
