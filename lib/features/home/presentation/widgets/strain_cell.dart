// =========================
// lib/features/home/presentation/widgets/strain_cell.dart
// =========================
import 'package:flutter/material.dart';
import '../../data/strain.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;


class StrainCell extends StatelessWidget {
  final Strain strain;
  final VoidCallback onTap;
  const StrainCell({super.key, required this.strain, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

Widget avatar;
if (strain.image != null && strain.image!.isNotEmpty) {
  avatar = Image.asset(
    strain.image!, // e.g., images/strain_blue_dream.png
    fit: BoxFit.cover,
    width: 50,
    height: 50,
    errorBuilder: (_, __, ___) {
      // Extra debug if it fails to load
      debugPrint('FAILED to load asset: ${strain.image}');
      return const Icon(Icons.image_not_supported, size: 28);
    },
  );
} else {
  avatar = const Icon(Icons.image, size: 28);
}

    String pct(double? v) => v == null ? '—' : v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 1);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 50x50 circular image with thin white outline
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.22), // soft shadow
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: ClipOval(child: avatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strain.name,
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text('Type: ${strain.type}', style: textTheme.bodySmall),
                    Text('Genetics: ${strain.genetics}', style: textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('THC: ${pct(strain.thc)}%', style: textTheme.bodySmall),
                    Text('CBD: ${pct(strain.cbd)}%', style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}