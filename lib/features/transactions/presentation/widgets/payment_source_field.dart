import 'package:flutter/material.dart';

import '../../../../core/utils/display_names.dart';
import '../../../../core/widgets/widgets.dart';

/// Chips for the usual payment sources, plus a text field for any other.
///
/// [controller] holds the source as stored, so cash is "Cash".
class PaymentSourceField extends StatefulWidget {
  const PaymentSourceField({
    super.key,
    required this.controller,
    this.label = 'Dibayar dengan',
  });

  final TextEditingController controller;
  final String label;

  static const List<String> commonSources = [
    'Cash',
    'BCA',
    'Mandiri',
    'GoPay',
    'OVO',
    'DANA',
    'ShopeePay',
  ];

  @override
  State<PaymentSourceField> createState() => _PaymentSourceFieldState();
}

class _PaymentSourceFieldState extends State<PaymentSourceField> {
  static const String _other = 'Lainnya';

  late bool _isOther = _commonSource == null;

  /// The usual source that the controller holds, if any.
  String? get _commonSource {
    final current = widget.controller.text.trim().toLowerCase();
    return PaymentSourceField.commonSources
        .where((source) => source.toLowerCase() == current)
        .firstOrNull;
  }

  void _select(String value) => setState(() {
        final wasOther = _isOther;
        _isOther = value == _other;
        if (!_isOther) {
          widget.controller.text = value;
        } else if (!wasOther) {
          widget.controller.clear();
        }
      });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(widget.label),
        const SizedBox(height: 4),
        AppChoiceChips<String>(
          values: const [...PaymentSourceField.commonSources, _other],
          labelOf: sourceDisplayName,
          selected: _isOther ? _other : _commonSource,
          onSelected: _select,
        ),
        if (_isOther) ...[
          const SizedBox(height: 4),
          LabeledTextField(
            controller: widget.controller,
            label: 'Nama bank, e-wallet, atau kartu',
            hint: 'Misalnya BRI',
            textCapitalization: TextCapitalization.words,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Isi nama sumber uang'
                : null,
          ),
        ],
      ],
    );
  }
}
