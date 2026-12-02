import 'package:material_ui/material_ui.dart';

/// Molecule: message shown when a list is empty.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(child: Text(message, textAlign: TextAlign.center)),
    );
  }
}
