import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/ui/core/components/molecules/amount_input_field.dart';
import 'package:sakuquest/ui/core/labels.dart';

class DebtFormResult {
  const DebtFormResult({
    required this.name,
    required this.category,
    required this.remainingPrincipal,
    required this.monthlyInstallment,
  });

  final String name;
  final DebtCategory category;
  final int remainingPrincipal;
  final int monthlyInstallment;
}

/// Form to add or edit a debt. Returns [DebtFormResult] or null.
class DebtFormDialog extends StatefulWidget {
  const DebtFormDialog({super.key, this.initial});

  final Debt? initial;

  @override
  State<DebtFormDialog> createState() => _DebtFormDialogState();
}

class _DebtFormDialogState extends State<DebtFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.initial?.name);
  late final TextEditingController _principal =
      TextEditingController(text: widget.initial?.remainingPrincipal.toString());
  late final TextEditingController _installment =
      TextEditingController(text: widget.initial?.monthlyInstallment.toString());
  late DebtCategory _category = widget.initial?.category ?? DebtCategory.consumer;

  @override
  void dispose() {
    _name.dispose();
    _principal.dispose();
    _installment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Tambah utang' : 'Ubah utang'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Nama utang',
                  hintText: 'mis. Paylater HP',
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              DropdownButtonFormField<DebtCategory>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  for (final category in DebtCategory.values)
                    DropdownMenuItem(
                      value: category,
                      child: Text(debtCategoryLabel(category)),
                    ),
                ],
                onChanged: (category) {
                  if (category != null) setState(() => _category = category);
                },
              ),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Produktif: utang rumah, kendaraan untuk operasional kerja, dan '
                  'perangkat elektronik untuk bekerja. Selain itu konsumtif.',
                ),
              ),
              AmountInputField(
                controller: _principal,
                label: 'Sisa pokok',
                allowZero: true,
              ),
              AmountInputField(
                controller: _installment,
                label: 'Cicilan per bulan',
                allowZero: true,
              ),
            ],
          ),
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
    Navigator.of(context).pop(
      DebtFormResult(
        name: _name.text.trim(),
        category: _category,
        remainingPrincipal: int.parse(_principal.text),
        monthlyInstallment: int.parse(_installment.text),
      ),
    );
  }
}
