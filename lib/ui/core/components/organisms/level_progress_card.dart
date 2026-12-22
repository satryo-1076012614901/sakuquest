import 'package:material_ui/material_ui.dart';
import 'package:sakuquest/ui/core/components/atoms/status_badge.dart';
import 'package:sakuquest/ui/core/components/molecules/label_value_row.dart';

/// Organism: status of one resilience level and its progress to the target.
class LevelProgressCard extends StatelessWidget {
  const LevelProgressCard({
    super.key,
    required this.title,
    required this.caption,
    required this.statusLabel,
    required this.statusIcon,
    this.isHighlighted = false,
    this.progress,
    this.amounts = const [],
    this.message,
  });

  final String title;
  final String caption;
  final String statusLabel;
  final IconData statusIcon;

  /// True for a level that needs the user's attention now.
  final bool isHighlighted;

  /// 0 to 1, or null to hide the bar.
  final double? progress;
  final List<(String label, int amount)> amounts;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = this.message;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge(
              icon: statusIcon,
              label: statusLabel,
              emphasized: isHighlighted,
            ),
            const SizedBox(height: 8),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(caption, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            if (progress != null) ...[
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 8),
            ],
            for (final (label, amount) in amounts)
              LabelValueRow(label: label, amount: amount),
            if (message != null) Text(message),
          ],
        ),
      ),
    );
  }
}
