import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/nback_viewmodel.dart';

class SettingsScreen extends StatelessWidget {
  static const routeName = '/settings';

  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NBackViewModel>();
    final settings = vm.settings;

    final seconds =
        settings.eventInterval.inMilliseconds / 1000.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(
              'Configure N-back parameters',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            // N-back set
            Text(
              'N-back value: ${settings.nBack}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: settings.nBack.toDouble(),
              min: 1,
              max: 3,
              divisions: 2,
              label: '${settings.nBack}-back',
              onChanged: (v) {
                vm.updateN(v.round());
              },
            ),
            const SizedBox(height: 16),

            // Events per round
            Text(
              'Number of events in a round: ${settings.totalEvents}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: settings.totalEvents.toDouble(),
              min: 10,
              max: 40,
              divisions: 3,
              label: '${settings.totalEvents}',
              onChanged: (v) {
                vm.updateTotalEvents(v.round());
              },
            ),
            const SizedBox(height: 16),

            // Time between events
            Text(
              'Time between events: ${seconds.toStringAsFixed(1)} s',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: seconds,
              min: 1.0,
              max: 3.0,
              divisions: 4,
              label: '${seconds.toStringAsFixed(1)} s',
              onChanged: (v) {
                vm.updateEventInterval(v);
              },
            ),
            const SizedBox(height: 16),

            // Grid size
            Text(
              'Grid size for visual stimuli',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('3 × 3'),
                  selected: settings.gridSize == 3,
                  onSelected: (_) => vm.updateGridSize(3),
                ),
                ChoiceChip(
                  label: const Text('5 × 5'),
                  selected: settings.gridSize == 5,
                  onSelected: (_) => vm.updateGridSize(5),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // number of letters
            Text(
              'Number of spoken letters: ${settings.numLetters}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: settings.numLetters.toDouble(),
              min: 3,
              max: 7,
              divisions: 4,
              label: '${settings.numLetters}',
              onChanged: (v) {
                vm.updateNumLetters(v.round());
              },
            ),
            const SizedBox(height: 32),

            FilledButton.icon(
              onPressed: () async {
                await vm.saveSettings();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Settings saved')),
                  );
                  Navigator.pop(context);
                }
              },
              icon: const Icon(Icons.save),
              label: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
