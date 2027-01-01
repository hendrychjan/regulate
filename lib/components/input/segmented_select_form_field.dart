import 'package:material_ui/material_ui.dart';

class SegmentedSelectFormField<T> extends StatelessWidget {
  final List<ButtonSegment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;

  const SegmentedSelectFormField({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      segments: segments,
      selected: {value},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}
