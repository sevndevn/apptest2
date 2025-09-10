// =========================
// lib/features/home/presentation/tabs/grow_tab.dart
// =========================
import 'package:flutter/material.dart';
import '../pages/add_environment_page.dart';
import '../pages/add_grow_page.dart';

class GrowTab extends StatefulWidget {
  const GrowTab({
    super.key,
    this.showInlineHeader = true,
    this.showInlineHeaderAddButton = true, // NEW
  });

  final bool showInlineHeader;
  final bool showInlineHeaderAddButton; // NEW

  @override
  State<GrowTab> createState() => _GrowTabState();
}

class _GrowTabState extends State<GrowTab> {
  final List<String> _environments = [];
  final List<String> _grows = [];

  Future<void> _openAddPrompt() async {
  final choice = await showDialog<String>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.30),
    builder: (ctx) {
      final btnStyle = FilledButton.styleFrom(
        backgroundColor: Theme.of(ctx).colorScheme.primary,
        foregroundColor: Theme.of(ctx).colorScheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8), // less rounded
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
      );

      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10), // more square dialog
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480), // bigger
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'What would you like to add?',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: btnStyle,
                    onPressed: () => Navigator.pop(ctx, 'env'),
                    child: const Text('Add Environment'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: btnStyle,
                    onPressed: () => Navigator.pop(ctx, 'grow'),
                    child: const Text('Add Plant/Grow'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  if (!mounted || choice == null) return;

  if (choice == 'env') {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddEnvironmentPage()),
    );
  } else if (choice == 'grow') {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddPlantGrowPage()),
    );
  }
  setState(() {});
}
  @override
  Widget build(BuildContext context) {
    final hasItems = _environments.isNotEmpty || _grows.isNotEmpty;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          if (widget.showInlineHeader)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                const Text(
                  'Add Grow',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                if (widget.showInlineHeaderAddButton)                // NEW
                  IconButton(
                    tooltip: 'Add',
                    icon: const Icon(Icons.add),
                    onPressed: _openAddPrompt,
                  ),
              ],
            ),
          ),

          Expanded(
            child: hasItems
                ? ListView(
                    padding: const EdgeInsets.only(bottom: 12),
                    children: [
                      if (_environments.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                          child: Text('Environments',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        ..._environments.map(
                          (e) => ListTile(
                            title: Text(e),
                            leading: const Icon(Icons.eco_outlined),
                          ),
                        ),
                      ],
                      if (_grows.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Text('Grows',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        ..._grows.map(
                          (g) => ListTile(
                            title: Text(g),
                            leading: const Icon(Icons.local_florist_outlined),
                          ),
                        ),
                      ],
                    ],
                  )
                : const Center(
                    child: Text(
                      'No Environments or Grows, Press + to Add',
                      style: TextStyle(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}