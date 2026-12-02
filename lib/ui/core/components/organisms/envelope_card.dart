import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/ui/core/components/atoms/amount_text.dart';

/// Organism: one envelope with its remaining balance.
class EnvelopeCard extends StatelessWidget {
  const EnvelopeCard({
    super.key,
    required this.name,
    required this.kindLabel,
    required this.balance,
    this.onTap,
    this.onDelete,
  });

  final String name;
  final String kindLabel;
  final int balance;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(name),
        subtitle: Text(kindLabel),
        onTap: onTap,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AmountText(balance),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Hapus',
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}
