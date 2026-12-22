import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/domain/models/debt.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/domain/models/transaction.dart';
import 'package:sakuquest/ui/core/components/molecules/amount_input_field.dart';
import 'package:sakuquest/ui/core/labels.dart';
import 'package:sakuquest/ui/transactions/view_models/transaction_draft.dart';

/// Form to record a transaction. Returns a [TransactionDraft] or null.
class TransactionFormDialog extends StatefulWidget {
  const TransactionFormDialog({
    super.key,
    required this.envelopes,
    this.debts = const [],
  });

  final List<Envelope> envelopes;

  /// Debts that an expense can pay. The debt field is hidden when empty.
  final List<Debt> debts;

  @override
  State<TransactionFormDialog> createState() => _TransactionFormDialogState();
}

class _TransactionFormDialogState extends State<TransactionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _principal = TextEditingController();
  final _note = TextEditingController();
  TransactionType _type = TransactionType.expense;
  int? _fromId;
  int? _toId;
  Debt? _debt;

  bool get _needsFrom =>
      _type == TransactionType.expense ||
      _type == TransactionType.transfer ||
      _type == TransactionType.deallocation;
  bool get _canPayDebt =>
      _type == TransactionType.expense && widget.debts.isNotEmpty;
  bool get _needsTo =>
      _type == TransactionType.allocation || _type == TransactionType.transfer;

  @override
  void initState() {
    super.initState();
    _amount.addListener(_suggestPrincipal);
  }

  String _lastAmount = '';

  /// Fills in the principal from the amount. The user lowers it when part of
  /// the payment is interest.
  void _suggestPrincipal({bool force = false}) {
    // The listener also fires when only the cursor moves.
    if (!force && _amount.text == _lastAmount) return;
    _lastAmount = _amount.text;
    final debt = _debt;
    final amount = int.tryParse(_amount.text);
    if (debt == null || amount == null) return;
    _principal.text = math.min(amount, debt.remainingPrincipal).toString();
  }

  @override
  void dispose() {
    _amount.dispose();
    _principal.dispose();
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
              if (_canPayDebt)
                DropdownButtonFormField<Debt?>(
                  key: const ValueKey('debt'),
                  initialValue: _debt,
                  isExpanded: true,
                  decoration:
                      const InputDecoration(labelText: 'Bayar utang (opsional)'),
                  items: [
                    const DropdownMenuItem<Debt?>(child: Text('Bukan bayar utang')),
                    for (final debt in widget.debts)
                      DropdownMenuItem<Debt?>(value: debt, child: Text(debt.name)),
                  ],
                  onChanged: (debt) {
                    setState(() => _debt = debt);
                    _suggestPrincipal(force: true);
                  },
                ),
              if (_canPayDebt && _debt != null) ...[
                AmountInputField(
                  controller: _principal,
                  label: 'Porsi pokok',
                  allowZero: true,
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Porsi pokok mengurangi sisa utang. Kurangi nilainya bila '
                    'sebagian pembayaran adalah bunga.',
                  ),
                ),
              ],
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
    final debt = _canPayDebt ? _debt : null;
    Navigator.of(context).pop(
      TransactionDraft(
        type: _type,
        amount: int.parse(_amount.text),
        fromEnvelopeId: _needsFrom ? _fromId : null,
        toEnvelopeId: _needsTo ? _toId : null,
        debtId: debt?.id,
        principalAmount: debt == null ? null : int.parse(_principal.text),
        note: note.isEmpty ? null : note,
      ),
    );
  }
}
