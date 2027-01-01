import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/input/form_base.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/pages/position_detail_page.dart';
import 'package:regulate/forms/position_form.dart';
import 'package:regulate/repository/positions_repository.dart';
import 'package:regulate/repository/watches_repository.dart';

class PositionsPage extends StatefulWidget {
  const PositionsPage({super.key});

  @override
  State<PositionsPage> createState() => _PositionsPageState();
}

class _PositionsPageState extends State<PositionsPage> {
  WatchesRepository get _watchesRepository =>
      AppController.to.watchesRepository;

  PositionsRepository get _positionsRepository =>
      AppController.to.positionsRepository;

  final GlobalKey<FormState> createPositionFormKey = GlobalKey<FormState>();
  int? _selectedWatchId;

  Future<void> _handleSavePosition(Position position) async {
    await _positionsRepository.save(position);
  }

  void _openCreateDialog(BuildContext context, Watch watch) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PositionForm(
          watch: watch,
          config: FormConfig(
            formKey: createPositionFormKey,
            title: 'Create a position',
            submitText: 'Create',
            onSubmit: _handleSavePosition,
          ),
        ),
      ),
    );
  }

  void _openPositionDetails(
    BuildContext context,
    Watch watch,
    Position position,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PositionDetailPage(watch: watch, position: position),
      ),
    );
  }

  Watch? _resolveSelectedWatch(List<Watch> watches) {
    if (watches.isEmpty) return null;

    for (final watch in watches) {
      if (watch.id == _selectedWatchId) return watch;
    }

    return watches.first;
  }

  Widget _buildWatchFilter(List<Watch> watches) {
    final selectedWatch = _resolveSelectedWatch(watches);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Watch',
          floatingLabelBehavior: FloatingLabelBehavior.always,
          prefixIcon: Icon(Icons.watch),
          border: OutlineInputBorder(),
          isDense: true,
        ),
        isEmpty: selectedWatch == null,
        child: DropdownButtonHideUnderline(
          child: DropdownButton<Watch>(
            value: selectedWatch,
            isExpanded: true,
            hint: const Text('Select a watch'),
            items: watches.map((watch) {
              return DropdownMenuItem<Watch>(
                value: watch,
                child: Text(watch.name),
              );
            }).toList(),
            onChanged: (watch) {
              if (watch == null) return;
              setState(() {
                _selectedWatchId = watch.id;
              });
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPositionsBody(Watch watch) {
    return StreamBuilder<List<Position>>(
      stream: _positionsRepository.getAllStream(watch),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          Error.throwWithStackTrace(
            snapshot.error!,
            snapshot.stackTrace ?? StackTrace.current,
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No positions yet'));
        }

        final positions = snapshot.data!;
        return ListView.builder(
          itemCount: positions.length,
          itemBuilder: (context, index) {
            final position = positions[index];
            return GestureDetector(
              onTap: () => _openPositionDetails(context, watch, position),
              child: ListTile(
                title: Text(position.description),
                trailing: const Icon(Icons.arrow_right),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Watch>>(
      stream: _watchesRepository.getAllStream(),
      builder: (context, watchSnapshot) {
        if (watchSnapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Positions'), centerTitle: false),
            body: const Center(child: CircularProgressIndicator()),
          );
        } else if (watchSnapshot.hasError) {
          Error.throwWithStackTrace(
            watchSnapshot.error!,
            watchSnapshot.stackTrace ?? StackTrace.current,
          );
        }

        final watches = watchSnapshot.data ?? [];
        final selectedWatch = _resolveSelectedWatch(watches);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Positions'),
            centerTitle: false,
            actions: [
              if (selectedWatch != null)
                IconButton(
                  key: const ValueKey('positions-add'),
                  tooltip: 'Add',
                  onPressed: () => _openCreateDialog(context, selectedWatch),
                  color: Theme.of(context).colorScheme.primary,
                  icon: const Icon(Icons.add),
                ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(80),
              child: _buildWatchFilter(watches),
            ),
          ),
          body: selectedWatch == null
              ? const Center(child: Text('Create a watch first'))
              : _buildPositionsBody(selectedWatch),
        );
      },
    );
  }
}
