import 'package:material_ui/material_ui.dart';

enum InfoCardType { info, warning, error, message }

class InfoCard extends StatelessWidget {
  final String message;
  final InfoCardType type;
  final IconData? icon;

  const InfoCard({
    super.key,
    required this.message,
    this.type = InfoCardType.info,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final warningScheme = type == InfoCardType.warning
        ? ColorScheme.fromSeed(
            seedColor: Colors.amber,
            brightness: colorScheme.brightness,
          )
        : colorScheme;
    final (background, foreground, border, defaultIcon) = switch (type) {
      InfoCardType.info => (
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
        colorScheme.outlineVariant,
        Icons.info_outline,
      ),
      InfoCardType.warning => (
        warningScheme.primaryContainer,
        warningScheme.onPrimaryContainer,
        warningScheme.primary,
        Icons.warning_amber_outlined,
      ),
      InfoCardType.error => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        colorScheme.error,
        Icons.error_outline,
      ),
      InfoCardType.message => (
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
        colorScheme.primary,
        Icons.chat_bubble_outline,
      ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Icon(icon ?? defaultIcon, color: foreground),
          ),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
