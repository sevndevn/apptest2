import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;


class AddPlantGrowPage extends StatefulWidget {
  const AddPlantGrowPage({super.key});

  @override
  State<AddPlantGrowPage> createState() => _AddPlantGrowPageState();
}

class _AddPlantGrowPageState extends State<AddPlantGrowPage> {
  int? _hovered;       // which card is hovered (desktop/web)
  int? _selected;      // which medium is selected

  final _items = const <_Medium>[
    _Medium(
      label: 'Solo Cup',
      outlineAsset: 'icons/icons_growmeds/solo_cup_nc.png',
      colorAsset: 'icons/icons_growmeds/solo_cup_c.png',
      hint: 'Great for seedlings & early veg',
    ),
    _Medium(
      label: 'Pot',
      outlineAsset: 'icons/icons_growmeds/pot_nc.png',
      colorAsset: 'icons/icons_growmeds/pot_c.png',
      hint: 'Standard for full-cycle grows',
    ),
  ];

  Alignment get _gradientFocus {
    // ambient gradient shifts left/right depending on hover/selection
    final i = _hovered ?? _selected;
    if (i == null) return Alignment.topCenter;
    return i == 0 ? const Alignment(-0.6, -0.4) : const Alignment(0.6, -0.4);
  }

  void _select(int index) {
    setState(() => _selected = index);
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Medium set to ${_items[index].label}'),
        duration: const Duration(milliseconds: 900),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // Ambient animated gradient
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOutCubic,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: _gradientFocus,
                end: Alignment.bottomCenter,
                colors: [
                  cs.surfaceContainerHighest.withOpacity(0.9),
                  cs.surface,
                ],
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header + step hint
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      const Text(
                        'Choose Grow Medium',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      Text(
                        '1 of 5',
                        style: TextStyle(
                          color: cs.onSurface.withOpacity(0.6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Pick where your plant will live',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ),
                const SizedBox(height: 16),

                // Horizontal scrollable row of cards (scales to more options)
                SizedBox(
                  height: 300, // match taller cards
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    scrollDirection: Axis.horizontal,
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 24),
                    itemBuilder: (context, index) {
                      final m = _items[index];
                      final hovered = _hovered == index;
                      final selected = _selected == index;
                      return Center(
                        child: _MediumCard(
                          medium: m,
                          hovered: hovered,
                          selected: selected,
                          onHover: (isHover) => setState(() {
                            _hovered =
                                isHover ? index : (_hovered == index ? null : _hovered);
                          }),
                          onTap: () => _select(index),
                        ),
                      );
                    },
                  ),
                ),

                const Spacer(),

                // Next button (disabled until selection)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _selected == null
                          ? null
                          : () {
                              Navigator.of(context).maybePop();
                            },
                      child: const Text('Next'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Medium {
  final String label;
  final String outlineAsset;
  final String colorAsset;
  final String hint;
  const _Medium({
    required this.label,
    required this.outlineAsset,
    required this.colorAsset,
    required this.hint,
  });
}

class _MediumCard extends StatelessWidget {
  final _Medium medium;
  final bool hovered;
  final bool selected;
  final void Function(bool) onHover;
  final VoidCallback onTap;

  const _MediumCard({
    required this.medium,
    required this.hovered,
    required this.selected,
    required this.onHover,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // visual states
    final lift = hovered || selected;
    final scale = hovered ? 1.04 : (selected ? 1.02 : 1.0);
    final shadowOpacity = hovered ? 0.22 : (selected ? 0.16 : 0.10);
    final ringOpacity = hovered ? 0.30 : (selected ? 0.35 : 0.0);

    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          scale: scale,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 170),
            curve: Curves.easeOutCubic,
            width: 240, // bigger width
            height: 260, // bigger height
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? cs.surfaceContainerHighest
                  : cs.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(shadowOpacity),
                  blurRadius: lift ? 18 : 10,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(
                width: selected ? 2 : 1,
                color: selected ? cs.primary : cs.outlineVariant,
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Outer glow ring (subtle)
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: ringOpacity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: cs.primary,
                              blurRadius: 24,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Content
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon cross-fade: outline → color on hover/selected
                    SizedBox(
                      height: 130, // slightly bigger image area
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 160),
                            opacity: (hovered || selected) ? 0.0 : 1.0,
                            child: Image.asset(
                              medium.outlineAsset,
                              fit: BoxFit.contain,
                              height: 130,
                            ),
                          ),
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 160),
                            opacity: (hovered || selected) ? 1.0 : 0.0,
                            child: Image.asset(
                              medium.colorAsset,
                              fit: BoxFit.contain,
                              height: 130,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      medium.label,
                      style: TextStyle(
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      medium.hint,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),

                // Selected check chip (top-right)
                if (selected)
                  Positioned(
                    top: -6,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.check, size: 14, color: Colors.white),
                          SizedBox(width: 4),
                          Text('Selected',
                              style: TextStyle(fontSize: 12, color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}