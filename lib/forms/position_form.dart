import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/input/form_base.dart';
import 'package:regulate/components/input/spacer_form_field.dart';
import 'package:regulate/database/app_database.dart';

class PositionForm extends StatefulWidget {
  /// Form configuration
  final FormConfig<Position> config;

  /// Watch for which this position is recorded
  final Watch watch;

  const new({super.key, required this.config, required this.watch});

  @override
  State<PositionForm> createState() => _PositionFormState();
}

class _PositionFormState extends State<PositionForm> {
  final _watchController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _watchController.text = widget.watch.name;
  }

  /// Map the initial value to form fields
  Future<void> _mapObjectToForm() async {
    final initial = widget.config.initialValue;
    if (initial == null) return;

    _descriptionController.text = initial.description;
  }

  /// Map the form field values to the result object
  Position _mapFormToObject(Position? initial) {
    final description = _descriptionController.text.trim();

    if (initial != null) {
      return initial.copyWith(description: description, watch: widget.watch.id);
    }

    return Position(id: 0, description: description, watch: widget.watch.id);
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
        const SpacerFormField(),
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Position description',
            prefixIcon: Icon(Icons.screen_rotation),
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a position description';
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
    _descriptionController.dispose();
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
