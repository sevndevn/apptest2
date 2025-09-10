import 'package:flutter/material.dart';
import '../../../../core/routes/app_router.dart';
import '../tabs/home_tab.dart';
import '../tabs/camera_tab.dart';
import '../tabs/grow_tab.dart';
import '../tabs/strains_tab.dart';
import '../tabs/profile_tab.dart';
import '../pages/add_environment_page.dart';
import '../pages/add_grow_page.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  int _index = 0;

  late final List<Widget> _pages = [
    const HomeTab(),
    const CameraTab(),
    const GrowTab(
      showInlineHeader: true,           // show "Add Grow"
      showInlineHeaderAddButton: false, // hide header's plus (we use overlay +)
    ),
    const StrainsTab(),
    const ProfileTab(),
];

  final _titles = const ['Home', 'Camera', 'Grow', 'Strains', 'Profile'];

  Future<void> _openAddPrompt() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('What would you like to add?',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx, 'env'),
                child: const Text('Add Environment'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: () => Navigator.pop(ctx, 'grow'),
                child: const Text('Add Plant/Grow'),
              ),
            ),
          ],
        ),
      ),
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
  }

  @override
  Widget build(BuildContext context) {
    final bool isGrow = _index == 2;

    return Scaffold(
      // Hide AppBar on Grow tab; keep it elsewhere
      appBar: isGrow
          ? null
          : AppBar(
              automaticallyImplyLeading: false,
              title: Text(_titles[_index]),
              actions: [
                IconButton(
                  tooltip: 'Sign out',
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRouter.signIn,
                      (_) => false,
                    );
                  },
                ),
              ],
            ),

      // Use a Stack so we can overlay a top-right "+" only on Grow
      body: Stack(
        children: [
          IndexedStack(index: _index, children: _pages),

          if (isGrow)
            Positioned(
              // top-right within the SafeArea, like an AppBar action
              top: MediaQuery.of(context).padding.top + 8,
              right: 8,
              child: IconButton.filledTonal(
                tooltip: 'Add',
                icon: const Icon(Icons.add),
                onPressed: _openAddPrompt,
              ),
            ),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon: Icon(Icons.camera_alt_rounded),
            label: 'Camera',
          ),
          NavigationDestination(
            icon: Icon(Icons.eco_outlined),
            selectedIcon: Icon(Icons.eco),
            label: 'Grows',
          ),
          NavigationDestination(
            icon: Icon(Icons.shuffle),
            label: 'Strains',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}