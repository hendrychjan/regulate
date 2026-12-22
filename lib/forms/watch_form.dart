import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/input/form_base.dart';
import 'package:regulate/database/app_database.dart';

class WatchForm extends StatefulWidget {
  /// Form configuration
  final FormConfig<Watch> config;

  const new({super.key, required this.config});

  @override
  State<WatchForm> createState() => _WatchFormState();
}

class _WatchFormState extends State<WatchForm> {
  // Form fields controllers
  final _nameController = TextEditingController();

  /// Map the initial value to form fields
  Future<void> _mapObjectToForm() async {
    _nameController.text = widget.config.initialValue!.name;
  }

  /// Map the form field values to the result object
  Watch _mapFormToObject(Watch? initial) {
    final name = _nameController.text;

    return initial?.copyWith(name: name) ?? Watch(id: 0, name: name);
  }

  /// Build the actual form content
  Widget _buildFormFields() {
    return Column(
      children: [
        TextFormField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: "Name of your watch",
            prefixIcon: Icon(Icons.edit),
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            return null;
          },
        ),
      ],
    );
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
