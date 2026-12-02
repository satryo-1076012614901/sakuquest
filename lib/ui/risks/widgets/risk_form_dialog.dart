import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/ui/core/components/molecules/amount_input_field.dart';

class RiskFormResult {
  const RiskFormResult(this.name, this.estimatedCost);

  final String name;
  final int estimatedCost;
}

/// Form to add or edit a risk item. Returns [RiskFormResult] or null.
class RiskFormDialog extends StatefulWidget {
  const RiskFormDialog({super.key, this.initialName, this.initialCost});

  final String? initialName;
  final int? initialCost;

  @override
  State<RiskFormDialog> createState() => _RiskFormDialogState();
}

class _RiskFormDialogState extends State<RiskFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.initialName);
  late final TextEditingController _cost =
      TextEditingController(text: widget.initialCost?.toString());

  @override
  void dispose() {
    _name.dispose();
    _cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialName == null ? 'Tambah risiko' : 'Ubah risiko'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nama risiko',
                hintText: 'mis. Ganti layar HP',
              ),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            AmountInputField(controller: _cost, label: 'Estimasi biaya'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(RiskFormResult(_name.text.trim(), int.parse(_cost.text)));
  }
}
