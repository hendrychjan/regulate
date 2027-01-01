import 'package:material_ui/material_ui.dart';

class DeleteDialog extends StatelessWidget {
  final String titleText;
  final String contentText;

  const DeleteDialog({
    super.key,
    required this.titleText,
    required this.contentText,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(titleText),
      content: Text(contentText),
      actions: [
        TextButton(
          key: const ValueKey('delete-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text("Cancel", style: TextStyle(color: Colors.grey)),
        ),
        TextButton(
          key: const ValueKey('delete-confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text("Delete", style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}
