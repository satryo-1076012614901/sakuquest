import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/ui/core/components/atoms/amount_text.dart';

/// Molecule: a label on the left and a rupiah amount on the right.
class LabelValueRow extends StatelessWidget {
  const LabelValueRow({super.key, required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          AmountText(amount),
        ],
      ),
    );
  }
}
