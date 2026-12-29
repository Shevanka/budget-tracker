import 'package:flutter/material.dart';

import '../utils/currency_formatter.dart';

/// The one large amount on a screen, with a small label above it.
class BigAmount extends StatelessWidget {
  const BigAmount({
    super.key,
    required this.label,
    required this.amount,
    this.color,
  });

  final String label;
  final int amount;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount.toIdr(),
              style: theme.textTheme.displaySmall?.copyWith(color: color),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Large input for the main amount of a form.
class BigAmountField extends StatelessWidget {
  const BigAmountField({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String> validator;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    // The amount is large already, so it only grows a little with the system
    // text size. Otherwise its last digits would fall outside the field.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => _buildField(context, value.text.length),
      ),
    );
  }

  Widget _buildField(BuildContext context, int length) {
    final theme = Theme.of(context);
    final style = theme.textTheme.displaySmall?.copyWith(
      fontSize: length <= 9 ? 40 : (length <= 11 ? 32 : 26),
    );

    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      inputFormatters: const [CurrencyInputFormatter()],
      style: style,
      decoration: InputDecoration(
        labelText: label,
        // Shown at 75%, so 20 matches the 15 used for labels elsewhere.
        labelStyle: theme.textTheme.bodyMedium?.copyWith(
          fontSize: 20,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        prefixText: 'Rp ',
        prefixStyle: style,
        hintText: '0',
        hintStyle: style?.copyWith(
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
        ),
        filled: false,
        contentPadding: const EdgeInsets.only(top: 4),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
      ),
      validator: validator,
    );
  }
}
