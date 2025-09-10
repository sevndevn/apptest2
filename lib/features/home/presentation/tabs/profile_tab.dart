// =========================
// lib/features/home/presentation/tabs/profile_tab.dart
// =========================
import 'package:flutter/material.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFEBEE), // light pink
      child: const Center(
        child: Text(
          'Profile',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}