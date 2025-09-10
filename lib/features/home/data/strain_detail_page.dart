// =========================
// lib/features/home/presentation/tabs/strain_detail_page.dart
// =========================
import 'package:flutter/material.dart';
import '../../home/data/strain.dart';

class StrainDetailPage extends StatefulWidget {
  final Strain strain;
  const StrainDetailPage({super.key, required this.strain});

  @override
  State<StrainDetailPage> createState() => _StrainDetailPageState();
}

class _StrainDetailPageState extends State<StrainDetailPage> {
  bool _fav = false;
  int _rating = 0;

  String _pct(double? v) =>
      v == null ? '—' : '${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2)}%';

  TextStyle get _sectionTitle =>
      const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1.2);

  TextStyle get _subheadBold =>
      const TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

  TextStyle get _labelBold =>
      const TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

  TextStyle get _value =>
      const TextStyle(fontSize: 16, fontWeight: FontWeight.w400);

  Widget _kv(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: RichText(
        text: TextSpan(
          style: _value.copyWith(color: Colors.black),
          children: [
            TextSpan(text: '$label:  ', style: _labelBold),
            TextSpan(text: value.isEmpty ? '—' : value),
          ],
        ),
      ),
    );
  }

  void _onRate(int value) async {
    setState(() => _rating = value);
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave a review?'),
        content: Text(
            'You rated ${widget.strain.name} $value ${value == 1 ? "star" : "stars"}. Would you like to write a brief review?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes')),
        ],
      ),
    );
    if (res == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review flow coming soon.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strain;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Big image
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 520),
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(color: Colors.white),
                    child: s.image != null && s.image!.isNotEmpty
                        ? Image.asset(s.image!, fit: BoxFit.contain)
                        : const Center(child: Icon(Icons.image, size: 64)),
                  ),
                ),
              ),
            ),

            // "Strain Name" + actual name (left) and actions (right)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Strain Name', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                        const SizedBox(height: 2),
                        Text(
                          s.name,
                          style: const TextStyle(fontSize: 18),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: _fav ? 'Remove from favorites' : 'Add to favorites',
                  onPressed: () => setState(() => _fav = !_fav),
                  icon: Icon(_fav ? Icons.favorite : Icons.favorite_border),
                ),
                IconButton(
                  tooltip: 'Share',
                  onPressed: () {
                    // Hook up share_plus later if desired.
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Share coming soon.')),
                    );
                  },
                  icon: const Icon(Icons.ios_share),
                ),
              ],
            ),

            const SizedBox(height: 16),

           // Rate Strain row
            Row(
              children: [
                const Text('Rate Strain', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const Spacer(), // <-- pushes stars to the right
                for (int i = 1; i <= 5; i++)
                  IconButton(
                    padding: const EdgeInsets.all(0),
                    constraints: const BoxConstraints(),
                    onPressed: () => _onRate(i),
                    icon: Icon(i <= _rating ? Icons.star : Icons.star_border),
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // Strain Details header
            Text('Strain Details', style: _sectionTitle),

            const SizedBox(height: 10),

            // Details key-value lines
            _kv('Genetics', s.genetics),
            _kv('Plant Type', s.type),
            _kv('THC', _pct(s.thc)),
            _kv('CBD', _pct(s.cbd)),
            _kv('Yield', s.yieldLabel ?? '—'),
            _kv('Growth Difficulty', s.growingDifficulty ?? '—'),
            _kv('Flowering', s.floweringTime ?? '—'),
            _kv('Harvest', s.harvestingWindow ?? '—'),
            _kv('Height', s.height ?? '—'),
            _kv('Indoor Yield', s.indoorYield ?? '—'),
            _kv('Outdoor Yield', s.outdoorYield ?? '—'),

            const SizedBox(height: 18),

            // Potential Effects
            const Text('Potential Effects', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            _kv('Feelings', (s.effects ?? const []).join(', ')),
            _kv('Negatives', (s.negativeEffects ?? const []).join(', ')),

            const SizedBox(height: 12),

            // Medical Uses
            const Text('Medical Uses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              (s.medicalUses ?? const []).isNotEmpty ? (s.medicalUses ?? const []).join(', ') : '—',
              style: _value,
            ),

            const SizedBox(height: 12),

            // Flavors
            const Text('Flavors', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(s.flavor ?? '—', style: _value),

            const SizedBox(height: 18),

            // Description
            const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              (s.description ?? '—').trim(),
              style: const TextStyle(fontSize: 16, height: 1.35),
            ),

            const SizedBox(height: 24),

            // Tiny footer spacing
            Container(
              height: 1,
              color: cs.surfaceVariant,
              margin: const EdgeInsets.only(top: 8),
            ),
          ],
        ),
      ),
    );
  }
}