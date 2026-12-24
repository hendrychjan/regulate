import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/input/form_base.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/forms/watch_form.dart';
import 'package:regulate/repository/watches_repository.dart';

class WatchesPage extends StatelessWidget {
  new({super.key});

  WatchesRepository get _watchesRepository =>
      AppController.to.watchesRepository;

  final GlobalKey<FormState> createWatchFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> updateWatchFormKey = GlobalKey<FormState>();

  /// Create/update a watch the database
  Future<void> _handleSaveWatch(Watch watch) async {
    await _watchesRepository.save(watch);
    Get.back();
  }

  /// Delete a watch from the database
  Future<void> _handleDeleteWatch(Watch watch) async {
    await _watchesRepository.delete(watch);
    Get.back();
  }

  /// Open a dialog for creating a new watch
  void _openCreateDialog() {
    Get.to(
      () => WatchForm(
        config: FormConfig(
          formKey: createWatchFormKey,
          title: "Create a watch",
          submitText: "Create",
          onSubmit: _handleSaveWatch,
        ),
      ),
      fullscreenDialog: true,
    );
  }

  /// Open a dialog for editing watches
  void _openEditDialog(Watch watch) {
    Get.to(
      () => WatchForm(
        config: FormConfig(
          formKey: updateWatchFormKey,
          submitText: "Update",
          title: "Update a watch",
          initialValue: watch,
          onSubmit: _handleSaveWatch,
          onDelete: _handleDeleteWatch,
        ),
      ),
      fullscreenDialog: true,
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
      onTap: () => _openEditDialog(watch),
      child: ListTile(
        title: Text(watch.name),
        trailing: Icon(Icons.arrow_right),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Watches"), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        heroTag: 'watches-add-fab',
        onPressed: _openCreateDialog,
        child: Icon(Icons.add),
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
