import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/dialog/delete_dialog.dart';

enum FormViewType { fullscreen, dialog, inline }

class FormConfig<T> {
  /// Form control field
  final GlobalKey<FormState> formKey;

  /// Title for the form (usually something like "Create a tag")
  final String title;

  /// Text to display on the submit button (usually "create" or "save")
  final String submitText;

  /// A flag whether the form is fullscreen (wrapped in scaffold) or in a dialog
  final FormViewType viewType;

  /// Optional initial value (when updating an existing object)
  final T? initialValue;

  /// Handler function for when the form is submitted
  final Future<void> Function(T) onSubmit;

  /// Handler function for when a delete event is fired and confirmed by user.
  ///
  /// If supplied, the delete button is shown. This callback should perform the
  /// deletion only; FormBase closes non-inline forms after it completes.
  final Future<void> Function(T)? onDelete;

  FormConfig({
    required this.formKey,
    required this.title,
    required this.submitText,
    this.viewType = FormViewType.fullscreen,
    this.initialValue,
    required this.onSubmit,
    this.onDelete,
  });
}

class FormBase<T> extends StatefulWidget {
  /// Form configuration - appearance and actions
  final FormConfig<T> config;

  /// Map the object to form fields
  final Future<void> Function() objectToFormMapper;

  /// Map the form field values to the object
  final T Function(T? initial) formToObjectMapper;

  /// A builder for the actual content of the form
  final Widget Function() formFieldsBuilder;

  const FormBase({
    super.key,
    required this.config,
    required this.objectToFormMapper,
    required this.formToObjectMapper,
    required this.formFieldsBuilder,
  });

  @override
  State<FormBase<T>> createState() => _FormBaseState<T>();
}

class _FormBaseState<T> extends State<FormBase<T>> {
  bool loading = false;

  /// Sugar for setting the state for loading to true
  void startLoading() {
    if (!mounted || loading) return;
    setState(() {
      loading = true;
    });
  }

  /// Sugar for setting the state for loading to false
  void stopLoading() {
    if (!mounted || !loading) return;
    setState(() {
      loading = false;
    });
  }

  /// Validate fields and fire the provided submit handler
  void _handleSubmit() async {
    if (loading) return;
    if (!widget.config.formKey.currentState!.validate()) return;

    startLoading();

    widget.config.formKey.currentState?.save();

    // Update the values
    T object = widget.formToObjectMapper(widget.config.initialValue);

    // Submit with the new version
    try {
      await widget.config.onSubmit(object);
      if (mounted && widget.config.viewType != FormViewType.inline) {
        Navigator.of(context).pop();
      }
    } finally {
      // Submit handlers may close this form before their Future completes.
      stopLoading();
    }
  }

  /// Show a delete confirmation dialog and fire the provided delete handler
  Future<void> _handleDelete() async {
    if (loading || widget.config.initialValue == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => const DeleteDialog(
        titleText: "Delete?",
        contentText: "The item will be permanently deleted.",
      ),
    );
    if (confirmed != true || !mounted) return;

    startLoading();
    try {
      await widget.config.onDelete!(widget.config.initialValue as T);
      if (mounted && widget.config.viewType != FormViewType.inline) {
        Navigator.of(context).pop();
      }
    } finally {
      stopLoading();
    }
  }

  @override
  void initState() {
    super.initState();

    /// Use the child provided function for value mapping of provided initial
    /// object to the form fields
    if (widget.config.initialValue == null) return;

    startLoading();

    widget.objectToFormMapper().then((v) => stopLoading());
  }

  @override
  Widget build(BuildContext context) {
    if (widget.config.viewType == FormViewType.inline) {
      if (loading) {
        return const Center(child: CircularProgressIndicator());
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: widget.config.formKey,
          child: widget.formFieldsBuilder(),
        ),
      );
    }

    if (widget.config.viewType == FormViewType.fullscreen) {
      // === Fulscreen variant ===
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.config.title),
          actions: [
            TextButton(
              onPressed: _handleSubmit,
              child: Text(widget.config.submitText),
            ),
            if (widget.config.initialValue != null &&
                widget.config.onDelete != null)
              TextButton(
                onPressed: _handleDelete,
                child: Text("Delete", style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
        body: (!loading)
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Form(
                    key: widget.config.formKey,
                    child: widget.formFieldsBuilder(),
                  ),
                ),
              )
            : Center(child: CircularProgressIndicator()),
      );
    } else {
      // === Dialog variant ===
      return AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        title: Text(widget.config.title),
        scrollable: true,
        content: (!loading)
            ? ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: widget.config.formKey,
                  child: widget.formFieldsBuilder(),
                ),
              )
            : const SizedBox(
                width: 240,
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: _handleSubmit,
            child: Text(widget.config.submitText),
          ),
        ],
      );
    }
  }
}
