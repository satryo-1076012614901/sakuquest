import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/domain/models/envelope.dart';
import 'package:sakuquest/ui/core/labels.dart';

class EnvelopeFormResult {
  const EnvelopeFormResult(this.name, this.kind);

  final String name;
  final EnvelopeKind kind;
}

/// Form to add or edit an envelope. Returns [EnvelopeFormResult] or null.
class EnvelopeFormDialog extends StatefulWidget {
  const EnvelopeFormDialog({
    super.key,
    this.initialName,
    this.initialKind = EnvelopeKind.general,
  });

  final String? initialName;
  final EnvelopeKind initialKind;

  @override
  State<EnvelopeFormDialog> createState() => _EnvelopeFormDialogState();
}

class _EnvelopeFormDialogState extends State<EnvelopeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.initialName);
  late EnvelopeKind _kind = widget.initialKind;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialName == null ? 'Tambah pos' : 'Ubah pos'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nama pos'),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            DropdownButtonFormField<EnvelopeKind>(
              initialValue: _kind,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Jenis pos'),
              items: [
                for (final kind in selectableEnvelopeKinds)
                  DropdownMenuItem(value: kind, child: Text(envelopeKindLabel(kind))),
              ],
              onChanged: (kind) {
                if (kind != null) setState(() => _kind = kind);
              },
            ),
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
    Navigator.of(context).pop(EnvelopeFormResult(_name.text.trim(), _kind));
  }
}
