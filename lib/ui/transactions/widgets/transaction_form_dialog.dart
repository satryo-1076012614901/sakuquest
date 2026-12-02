import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/ui/core/components/molecules/amount_input_field.dart';
import 'package:sakuquest/ui/core/labels.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_draft.dart';

/// Form to record a transaction. Returns a [TransactionDraft] or null.
class TransactionFormDialog extends StatefulWidget {
  const TransactionFormDialog({super.key, required this.envelopes});

  final List<Envelope> envelopes;

  @override
  State<TransactionFormDialog> createState() => _TransactionFormDialogState();
}

class _TransactionFormDialogState extends State<TransactionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  TransactionType _type = TransactionType.expense;
  int? _fromId;
  int? _toId;

  bool get _needsFrom =>
      _type == TransactionType.expense || _type == TransactionType.transfer;
  bool get _needsTo =>
      _type == TransactionType.allocation || _type == TransactionType.transfer;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catat transaksi'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<TransactionType>(
                initialValue: _type,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Jenis transaksi'),
                items: [
                  for (final type in TransactionType.values)
                    DropdownMenuItem(value: type, child: Text(transactionTypeLabel(type))),
                ],
                onChanged: (type) {
                  if (type != null) setState(() => _type = type);
                },
              ),
              AmountInputField(controller: _amount, label: 'Nominal'),
              if (_needsFrom)
                _envelopeField(
                  key: const ValueKey('from'),
                  label: 'Dari pos',
                  value: _fromId,
                  onChanged: (id) => _fromId = id,
                ),
              if (_needsTo)
                _envelopeField(
                  key: const ValueKey('to'),
                  label: 'Ke pos',
                  value: _toId,
                  onChanged: (id) => _toId = id,
                ),
              TextFormField(
                controller: _note,
                decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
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

  Widget _envelopeField({
    required Key key,
    required String label,
    required int? value,
    required ValueChanged<int?> onChanged,
  }) {
    return DropdownButtonFormField<int>(
      key: key,
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final envelope in widget.envelopes)
          DropdownMenuItem(value: envelope.id, child: Text(envelope.name)),
      ],
      onChanged: onChanged,
      validator: (selected) => selected == null ? 'Wajib dipilih' : null,
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final note = _note.text.trim();
    Navigator.of(context).pop(
      TransactionDraft(
        type: _type,
        amount: int.parse(_amount.text),
        fromEnvelopeId: _needsFrom ? _fromId : null,
        toEnvelopeId: _needsTo ? _toId : null,
        note: note.isEmpty ? null : note,
      ),
    );
  }
}
