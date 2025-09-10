// =========================
// lib/features/home/presentation/tabs/camera_tab.dart
// =========================
import 'package:flutter/material.dart';

class CameraTab extends StatelessWidget {
  const CameraTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFF3E0), // light orange
      child: const Center(
        child: Text(
          'Camera',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}