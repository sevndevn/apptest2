// lib/features/home/data/medical_conditions_page.dart
import 'package:flutter/material.dart';

class MedicalConditionsSheet extends StatelessWidget {
  final String? initialCondition;
  final List<String> availableConditions;

  const MedicalConditionsSheet({
    super.key,
    required this.initialCondition,
    required this.availableConditions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Conditions'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(''), // clear condition
            child: const Text('Clear'),
          ),
        ],
      ),
      body: Container(
        color: const Color(0xFFE0F7FA), // differentiate
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: availableConditions.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final c = availableConditions[i];
            final selected = c == initialCondition;
            return SizedBox(
              height: 44,
              child: FilledButton.tonal(
                onPressed: () => Navigator.of(context).pop(c),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      selected ? Theme.of(context).colorScheme.primaryContainer : null,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(c),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}