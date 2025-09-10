import 'package:flutter/material.dart';

class AddEnvironmentPage extends StatelessWidget {
  const AddEnvironmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          color: const Color(0xFFE8F5E9), // light green to differentiate
          child: const Center(
            child: Text(
              'Add Environment (coming soon)',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }
}