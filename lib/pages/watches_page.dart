import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/input/form_base.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/forms/watch_form.dart';
import 'package:regulate/repository/watches_repository.dart';

class WatchesPage extends StatelessWidget {
  WatchesPage({super.key});

  WatchesRepository get _watchesRepository =>
      AppController.to.watchesRepository;

  final GlobalKey<FormState> createWatchFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> updateWatchFormKey = GlobalKey<FormState>();

  /// Create/update a watch the database
  Future<void> _handleSaveWatch(Watch watch) async {
    await _watchesRepository.save(watch);
  }

  /// Delete a watch from the database
  Future<void> _handleDeleteWatch(Watch watch) async {
    await _watchesRepository.delete(watch);
  }

  /// Open a dialog for creating a new watch
  void _openCreateDialog(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => WatchForm(
          config: FormConfig(
            formKey: createWatchFormKey,
            title: "Create a watch",
            submitText: "Create",
            onSubmit: _handleSaveWatch,
          ),
        ),
      ),
    );
  }

  /// Open a dialog for editing watches
  void _openEditDialog(BuildContext context, Watch watch) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => WatchForm(
          config: FormConfig(
            formKey: updateWatchFormKey,
            submitText: "Update",
            submitIcon: Icons.save,
            title: "Update a watch",
            initialValue: watch,
            onSubmit: _handleSaveWatch,
            onDelete: _handleDeleteWatch,
          ),
        ),
      ),
    );
  }

  /// Create a list view item from a watch
  Widget _watchItemBuilder(
    BuildContext context,
    int index,
    List<Watch> watches,
  ) {
    final watch = watches[index];

    return GestureDetector(
      onTap: () => _openEditDialog(context, watch),
      child: ListTile(
        title: Text(watch.name),
        trailing: Icon(Icons.arrow_right),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Watches'),
        centerTitle: false,
        actions: [
          IconButton(
            key: const ValueKey('watches-add'),
            tooltip: 'Add',
            onPressed: () => _openCreateDialog(context),
            color: Theme.of(context).colorScheme.primary,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: StreamBuilder<List<Watch>>(
        stream: _watchesRepository.getAllStream(),
        builder: (context, snapshot) {
          // Check the stream state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No watches yet'));
          }

          // Create list items from stream's items
          final watches = snapshot.data!;
          return ListView.builder(
            itemCount: watches.length,
            itemBuilder: (context, index) =>
                _watchItemBuilder(context, index, watches),
          );
        },
      ),
    );
  }
}
