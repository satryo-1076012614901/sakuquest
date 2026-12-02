import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/ui/core/formatters/rupiah_formatter.dart';

/// Atom: a rupiah amount. Negative amounts use the error color.
class AmountText extends StatelessWidget {
  const AmountText(this.amount, {super.key, this.style});

  final int amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = style ?? theme.textTheme.titleMedium;
    return Text(
      formatRupiah(amount),
      style: amount < 0 ? base?.copyWith(color: theme.colorScheme.error) : base,
    );
  }
}
