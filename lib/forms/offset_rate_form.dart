import 'package:drift/drift.dart' hide Column;
import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/input/form_base.dart';
import 'package:regulate/database/app_database.dart';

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

    _offsetRateController.text = initial.offsetRate?.toString() ?? '';
  }

  /// Map the form field values to the result object
  OffsetRate _mapFormToObject(OffsetRate? initial) {
    final offsetRateText = _offsetRateController.text.trim();
    final offsetRate = offsetRateText.isEmpty
        ? null
        : double.tryParse(offsetRateText);

    if (initial != null) {
      return initial.copyWith(
        offsetRate: Value<double?>(offsetRate),
        measuredPosition: widget.position.id,
        watch: widget.watch.id,
      );
    }

    return OffsetRate(
      id: 0,
      offsetRate: offsetRate,
      measuredPosition: widget.position.id,
      watch: widget.watch.id,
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
        const SizedBox(height: 16),
        TextFormField(
          controller: _offsetRateController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          decoration: const InputDecoration(
            labelText: 'Offset rate',
            prefixIcon: Icon(Icons.speed),
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter an offset rate';
            }
            if (double.tryParse(value.trim()) == null) {
              return 'Please enter a valid number';
            }
            return null;
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    _watchController.dispose();
    _positionController.dispose();
    _offsetRateController.dispose();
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
}
