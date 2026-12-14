import 'package:flutter/material.dart';

class CounterDisplay extends StatelessWidget {
  final int count;

  const CounterDisplay({
    super.key,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Counter Value',
          style: TextStyle(fontSize: 20),
        ),
        const SizedBox(height: 15),
        Text(
          '$count',
          style: const TextStyle(
            fontSize: 60,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
