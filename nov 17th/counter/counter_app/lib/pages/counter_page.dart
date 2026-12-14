
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/counter_provider.dart';
import '../widgets/counter_display.dart';
import '../widgets/counter_button.dart';

class CounterPage extends ConsumerWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riverpod Counter'),
        centerTitle: true,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CounterDisplay(count: count),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CounterButton(
                  icon: Icons.remove,
                  onPressed: () {
                    ref.read(counterProvider.notifier).decrement();
                  },
                ),

                const SizedBox(width: 25),

                CounterButton(
                  icon: Icons.add,
                  onPressed: () {
                    ref.read(counterProvider.notifier).increment();
                  },
                ),
              ],
            ),

            const SizedBox(height: 15),

            TextButton(
              onPressed: () {
                ref.read(counterProvider.notifier).reset();
              },
              child: const Text('Reset'),
            ),
          ],
        ),
      ),
    );
  }
}
