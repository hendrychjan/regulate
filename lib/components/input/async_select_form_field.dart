import 'package:material_ui/material_ui.dart';

class AsyncSelectFormField<T> extends FormField<T> {
  final Function(T?)? onChanged;

  AsyncSelectFormField({
    super.key,
    required Future<List<T>> getOptions,
    required String Function(T) itemTitleBuilder,
    required FormFieldSetter<T> super.onSaved,
    required InputDecoration decoration,
    this.onChanged,
    super.initialValue,
    super.validator,
    AutovalidateMode super.autovalidateMode = AutovalidateMode.disabled,
  }) : super(
         builder: (FormFieldState<T> state) {
           return FutureBuilder<List<T>>(
             future: getOptions,
             builder: (context, asyncSnapshot) {
               if (asyncSnapshot.hasData) {
                 final options = asyncSnapshot.data ?? [];
                 return InputDecorator(
                   decoration: decoration.copyWith(errorText: state.errorText),
                   isEmpty: state.value == null,
                   child: DropdownButtonHideUnderline(
                     child: DropdownButton<T>(
                       value: state.value,
                       isExpanded: true,
                       onChanged: (T? newValue) {
                         state.didChange(newValue);
                         onChanged?.call(newValue);
                       },
                       items: options.map((T option) {
                         return DropdownMenuItem<T>(
                           value: option,
                           child: Text(itemTitleBuilder(option)),
                         );
                       }).toList(),
                     ),
                   ),
                 );
               }

               return InputDecorator(
                 decoration: decoration,
                 isEmpty: state.value == null,
                 child: const Center(child: CircularProgressIndicator()),
               );
             },
           );
         },
       );
}
