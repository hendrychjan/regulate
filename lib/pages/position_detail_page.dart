import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/input/form_base.dart';
import 'package:regulate/components/input/spacer_form_field.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/forms/offset_rate_form.dart';

class PositionDetailPage extends StatefulWidget {
  final Watch watch;
  final Position position;

  const PositionDetailPage({
    super.key,
    required this.watch,
    required this.position,
  });

  @override
  State<PositionDetailPage> createState() => _PositionDetailPageState();
}

class _PositionDetailPageState extends State<PositionDetailPage>
    with SingleTickerProviderStateMixin {
  static final _measurementDateTimeFormat = DateFormat('y-MM-dd HH:mm:ss');

  final GlobalKey<FormState> _positionFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _createOffsetRateFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _updateOffsetRateFormKey = GlobalKey<FormState>();

  late final TabController _tabController;
  late Position _position;
  bool _positionDeleted = false;

  @override
  void initState() {
    super.initState();
    _position = widget.position;
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(_handleTabChanged);
  }

  void _handleTabChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_handleTabChanged)
      ..dispose();
    super.dispose();
  }

  Future<void> _savePosition(Position position) async {
    await AppController.to.positionsRepository.save(position);
    if (mounted) setState(() => _position = position);
  }

  Future<void> _submitPosition() async {
    final formState = _positionFormKey.currentState;
    if (formState == null || !formState.validate()) return;

    formState.save();
    await _savePosition(_position);
  }

  Future<void> _deletePosition(Position position) async {
    await AppController.to.positionsRepository.delete(position);
    if (mounted) setState(() => _positionDeleted = true);
  }

  Future<void> _confirmDeletePosition() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete position?'),
        content: const Text('The position will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _deletePosition(_position);
  }

  Future<void> _saveOffsetRate(OffsetRate offsetRate) async {
    await AppController.to.offsetRateRepository.save(offsetRate);
  }

  Future<void> _deleteOffsetRate(OffsetRate offsetRate) async {
    await AppController.to.offsetRateRepository.delete(offsetRate);
  }

  void _openOffsetRateForm({OffsetRate? offsetRate}) {
    final isEditing = offsetRate != null;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => OffsetRateForm(
          watch: widget.watch,
          position: _position,
          config: FormConfig(
            formKey: isEditing
                ? _updateOffsetRateFormKey
                : _createOffsetRateFormKey,
            title: isEditing ? 'Update measurement' : 'Add measurement',
            submitText: isEditing ? 'Update' : 'Create',
            submitIcon: isEditing ? Icons.save : null,
            initialValue: offsetRate,
            onSubmit: _saveOffsetRate,
            onDelete: isEditing ? _deleteOffsetRate : null,
          ),
        ),
      ),
    );
  }

  Widget _buildPositionEditor() {
    if (_positionDeleted) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('This position has been deleted.'),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back to positions'),
              ),
            ],
          ),
        ),
      );
    }

    return FormBase<Position>(
      config: FormConfig<Position>(
        formKey: _positionFormKey,
        title: 'Edit position',
        submitText: 'Save',
        viewType: FormViewType.inline,
        initialValue: _position,
        onSubmit: _savePosition,
        onDelete: _deletePosition,
      ),
      objectToFormMapper: () async {},
      formToObjectMapper: (_) => _position,
      formFieldsBuilder: () => Column(
        children: [
          TextFormField(
            initialValue: widget.watch.name,
            enabled: false,
            decoration: const InputDecoration(
              labelText: 'Watch',
              prefixIcon: Icon(Icons.watch),
              border: OutlineInputBorder(),
            ),
          ),
          const SpacerFormField(),
          TextFormField(
            key: ValueKey(_position.id),
            initialValue: _position.description,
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
            onSaved: (value) {
              _position = _position.copyWith(description: value?.trim() ?? '');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOffsetRates() {
    return StreamBuilder<List<OffsetRate>>(
      stream: AppController.to.offsetRateRepository.getAllStream(_position),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          Error.throwWithStackTrace(
            snapshot.error!,
            snapshot.stackTrace ?? StackTrace.current,
          );
        }

        final rates = snapshot.data ?? [];
        if (rates.isEmpty) {
          return const Center(child: Text('No measurements yet'));
        }

        return ListView.separated(
          itemCount: rates.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final rate = rates[index];
            final details = <String>[];
            final hasTimedStart =
                rate.preciseTimeStart != null || rate.watchTimeStart != null;
            if (hasTimedStart) {
              details.add(
                'Precise: ${_formatTime(rate.preciseTimeStart)} – '
                '${_formatTime(rate.preciseTimeEnd)}',
              );
            } else if (rate.preciseTimeEnd != null) {
              details.add('Recorded: ${_formatTime(rate.preciseTimeEnd)}');
            }
            if (rate.watchTimeStart != null || rate.watchTimeEnd != null) {
              details.add(
                'Watch: ${_formatTime(rate.watchTimeStart)} – '
                '${_formatTime(rate.watchTimeEnd)}',
              );
            }

            return ListTile(
              title: Text(
                rate.offsetRate == null
                    ? 'Offset rate: Not calculated'
                    : 'Offset rate: ${rate.offsetRate!.toStringAsFixed(2)} s/day',
              ),
              subtitle: details.isEmpty ? null : Text(details.join('\n')),
              isThreeLine: details.length > 1,
              trailing: Chip(
                label: Text(_measurementState(rate)),
                backgroundColor: _measurementStateColor(
                  _measurementState(rate),
                ),
                visualDensity: VisualDensity.compact,
              ),
              onTap: () => _openOffsetRateForm(offsetRate: rate),
            );
          },
        );
      },
    );
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '—';
    return _measurementDateTimeFormat.format(time.toLocal());
  }

  String _measurementState(OffsetRate rate) {
    return AppController.to.offsetService.getMeasurementState(rate);
  }

  Color _measurementStateColor(String state) {
    final scheme = Theme.of(context).colorScheme;
    return switch (state) {
      'Finished' => scheme.primaryContainer,
      'In progress' => scheme.tertiaryContainer,
      _ => scheme.surfaceContainerHighest,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_position.description),
        centerTitle: false,
        actions: [
          if (_tabController.index == 0 && !_positionDeleted) ...[
            IconButton(
              key: const ValueKey('position-save'),
              tooltip: 'Save',
              onPressed: _submitPosition,
              color: Theme.of(context).colorScheme.primary,
              icon: const Icon(Icons.save),
            ),
            IconButton(
              key: const ValueKey('position-delete'),
              tooltip: 'Delete',
              onPressed: _confirmDeletePosition,
              color: Colors.red,
              icon: const Icon(Icons.delete),
            ),
          ],
          if (_tabController.index == 1)
            IconButton(
              key: const ValueKey('measurement-add'),
              tooltip: 'Add',
              onPressed: () => _openOffsetRateForm(),
              color: Theme.of(context).colorScheme.primary,
              icon: const Icon(Icons.add),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.edit), text: 'Edit'),
            Tab(
              key: ValueKey('position-measurements-tab'),
              icon: Icon(Icons.speed),
              text: 'Measurements',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildPositionEditor(), _buildOffsetRates()],
      ),
    );
  }
}
