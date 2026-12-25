import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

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
          onPressed: () => Get.back<void>(),
          child: Text("Cancel", style: TextStyle(color: Colors.grey)),
        ),
        TextButton(
          onPressed: () => Get.back<bool>(result: true),
          child: Text("Delete", style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}
