import 'package:material_ui/material_ui.dart';
import 'package:regulate/forms/settings_form.dart';

class SettingsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Settings"), centerTitle: false),
      body: SettingsForm(),
    );
  }
}
