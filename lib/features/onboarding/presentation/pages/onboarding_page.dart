// lib/features/onboarding/presentation/pages/onboarding_page.dart
import 'package:flutter/material.dart';
import '../../../../core/routes/app_router.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

/// Simple config class for each slide
class OnboardItem {
  final String title;       // "Beginner" | "Novice" | "Expert"
  final String buttonText;  // same label as title for now
  final Color background;
  final String? imageAsset;

  const OnboardItem({
    required this.title,
    required this.buttonText,
    required this.background,
    this.imageAsset,
  });
}

/// Reusable slide widget
class OnboardSlide extends StatelessWidget {
  final OnboardItem data;
  final VoidCallback onPressed;

  const OnboardSlide({super.key, required this.data, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: data.background,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (data.imageAsset != null) ...[
                  Image.asset(
                    data.imageAsset!,
                    width: 240,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.image_not_supported, size: 120),
                  ),
                  const SizedBox(height: 20),
                ],
                Text(
                  data.title,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                // Center button (per slide)
                FilledButton(
                  onPressed: onPressed,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  ),
                  child: Text(data.buttonText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  final _items = const [
    OnboardItem(
      title: 'Beginner',
      buttonText: 'Beginner',
      background: Color(0xFFE3F2FD), // light blue
    ),
    OnboardItem(
      title: 'Novice',
      buttonText: 'Novice',
      background: Color(0xFFE8F5E9), // light green
    ),
    OnboardItem(
      title: 'Expert',
      buttonText: 'Expert',
      background: Color(0xFFFFF3E0), // light orange
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirmAndHandleSelect(OnboardItem item) async {
  final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Confirm'),
          content: Text('Are you sure you want to set your grow experience to ${item.title}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('No'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Yes'),
            ),
          ],
        ),
      ) ??
      false;

  if (!confirmed) return;

  // Immediately go to Landing after confirming
  Navigator.of(context).pushNamedAndRemoveUntil(
    AppRouter.landing,
    (_) => false,
  );

  // (Optional) quick feedback while testing
  // ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Selected: ${item.title}')));
}

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_items.length, (i) {
        final active = i == _index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: active ? 22 : 8,
          decoration: BoxDecoration(
            color: active ? Colors.black87 : Colors.black26,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // hide back arrow
        title: const Text('Onboarding'),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => OnboardSlide(
                data: _items[i],
                onPressed: () => _confirmAndHandleSelect(_items[i]),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildDots(),
          const SizedBox(height: 16),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  // BACK button (disabled on first slide)
                  TextButton(
                    onPressed: _index == 0
                        ? null
                        : () => _controller.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            ),
                    child: const Text('Back'),
                  ),
                  const Spacer(),
                  FilledButton.tonal(
                    onPressed: () {
                      if (_index < _items.length - 1) {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      } else {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRouter.landing,
                          (_) => false,
                        );
                      }
                    },
                    child: Text(_index < _items.length - 1 ? 'Next' : 'Done'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
