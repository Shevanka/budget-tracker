import 'package:flutter/material.dart';

/// Filled text field with a small label above the value and a pencil that
/// marks it as editable.
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.validator,
    this.textCapitalization = TextCapitalization.sentences,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final TextCapitalization textCapitalization;

  /// The field starts at one line and grows up to this many.
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      textCapitalization: textCapitalization,
      minLines: 1,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.titleSmall,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: const ExcludeSemantics(
          child: Icon(Icons.edit_outlined, size: 20),
        ),
      ),
      validator: validator,
    );
  }
}
