// =========================
// lib/features/home/presentation/tabs/home_tab.dart
// =========================
import 'package:flutter/material.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE3F2FD), // light blue
      child: const Center(
        child: Text(
          'Home',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}