import 'package:material_ui/material_ui.dart';

/// Template: app bar + body + optional "add" button, shared by list screens.
class ListPageTemplate extends StatelessWidget {
  const ListPageTemplate({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.onAdd,
    this.addLabel = 'Tambah',
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final VoidCallback? onAdd;
  final String addLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: SafeArea(child: body),
      floatingActionButton: onAdd == null
          ? null
          // heroTag null: several pages with a FAB live in one IndexedStack.
          : FloatingActionButton.extended(
              heroTag: null,
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(addLabel),
            ),
    );
  }
}
