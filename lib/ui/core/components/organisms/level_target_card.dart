import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/ui/core/components/molecules/label_value_row.dart';

/// Organism: progress of one resilience level toward its target.
class LevelTargetCard extends StatelessWidget {
  const LevelTargetCard({
    super.key,
    required this.title,
    required this.caption,
    required this.saved,
    required this.target,
    this.missingTargetMessage = 'Target belum dapat dihitung.',
  });

  final String title;
  final String caption;
  final int saved;

  /// Null or 0 means the target cannot be computed yet.
  final int? target;
  final String missingTargetMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = this.target;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(caption, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            if (target == null || target <= 0)
              Text(missingTargetMessage)
            else ...[
              LinearProgressIndicator(
                value: (saved / target).clamp(0.0, 1.0).toDouble(),
              ),
              const SizedBox(height: 8),
              LabelValueRow(label: 'Terkumpul', amount: saved),
              LabelValueRow(label: 'Target', amount: target),
            ],
          ],
        ),
      ),
    );
  }
}
