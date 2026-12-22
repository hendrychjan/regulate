import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/input/select_form_field.dart';
import 'package:regulate/controllers/app_controller.dart';

class SettingsForm extends StatefulWidget {
  const SettingsForm({super.key});

  @override
  State<SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<SettingsForm> {
  final _appCtl = AppController.to;

  final List<_SelectOption<bool>> _timeSourceOptions = [
    _SelectOption("Precise network time (requires internet)", true),
    _SelectOption("Local device time (may be inaccurate)", false),
  ];

  late bool _useNetworkTimeController;

  void _handleChangeWakelockMode(_SelectOption<bool>? modeOpt) {
    if (modeOpt == null) return;

    // Save wakelock mode settings
    _appCtl.settingsService.appSetting = _appCtl.settingsService.appSetting
        .copyWith(useNetworkTime: modeOpt.value);
    _appCtl.settingsRepository.save(_appCtl.settingsService.appSetting);

    setState(() {
      _useNetworkTimeController = modeOpt.value;
    });
  }

  @override
  void initState() {
    _useNetworkTimeController =
        _appCtl.settingsService.appSetting.useNetworkTime;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Time source (network time or device)
            SelectFormField<_SelectOption<bool>>(
              options: _timeSourceOptions,
              itemTitleBuilder: (_SelectOption opt) => opt.label,
              onSaved: (_SelectOption? sel) {
                if (sel == null) return;

                setState(() {
                  _useNetworkTimeController = sel.value;
                });
              },
              onChanged: _handleChangeWakelockMode,
              decoration: InputDecoration(
                labelText: "Wakelock",
                prefixIcon: Icon(Icons.display_settings),
                border: OutlineInputBorder(),
              ),
              initialValue: _timeSourceOptions.firstWhere(
                (_SelectOption opt) => opt.value == _useNetworkTimeController,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectOption<T> {
  String label;
  T value;

  _SelectOption(this.label, this.value);
}
