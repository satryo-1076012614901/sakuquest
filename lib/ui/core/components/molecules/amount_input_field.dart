import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Molecule: digits-only rupiah input with validation.
class AmountInputField extends StatelessWidget {
  const AmountInputField({
    super.key,
    required this.controller,
    required this.label,
    this.allowZero = false,
  });

  final TextEditingController controller;
  final String label;
  final bool allowZero;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label, prefixText: 'Rp'),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        final parsed = int.tryParse(value ?? '');
        if (parsed == null) return 'Wajib diisi';
        if (!allowZero && parsed == 0) return 'Harus lebih dari 0';
        return null;
      },
    );
  }
}
