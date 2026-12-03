import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/gemini_test_cubit.dart';
import '../cubits/scan_cubit.dart';

/// Steps 1 and 2: send a test prompt and see Gemini's raw text answer.
class TestGeminiCard extends StatelessWidget {
  const TestGeminiCard({super.key});

  @override
  Widget build(BuildContext context) {
    final image = context.select((ScanCubit c) => c.state.image);
    final state = context.watch<GeminiTestCubit>().state;
    final cubit = context.read<GeminiTestCubit>();
    final busy = state.status == GeminiTestStatus.loading;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Test Gemini', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.waving_hand_outlined),
                  label: const Text('Say hello'),
                  onPressed: busy ? null : cubit.sayHello,
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.image_search),
                  label: const Text('Describe image'),
                  onPressed: busy || image == null
                      ? null
                      : () => cubit.describe(image),
                ),
              ],
            ),
            const SizedBox(height: 12),
            switch (state.status) {
              GeminiTestStatus.idle => const Text(
                'Tap a button to ask Gemini.',
              ),
              GeminiTestStatus.loading => const LinearProgressIndicator(),
              GeminiTestStatus.done => SelectableText(state.text),
              GeminiTestStatus.error => Text(
                state.text,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            },
          ],
        ),
      ),
    );
  }
}
