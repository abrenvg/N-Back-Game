import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/nback_viewmodel.dart';
import '../../models/game_settings.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NBackViewModel>();
    final settings = vm.settings;
    final seconds = settings.eventInterval.inMilliseconds / 1000.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Single & Dual N-Back'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, SettingsScreen.routeName);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // High score card
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.star, size: 32),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'High score',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          vm.highScore.toString(),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            // 🔺 High score in red
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Mode selection (single visual, single audio, dual)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Stimulus mode',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Visual'),
                  selected: settings.mode == StimulusMode.visual,
                  onSelected: (_) => vm.updateMode(StimulusMode.visual),
                ),
                ChoiceChip(
                  label: const Text('Audio'),
                  selected: settings.mode == StimulusMode.audio,
                  onSelected: (_) => vm.updateMode(StimulusMode.audio),
                ),
                ChoiceChip(
                  label: const Text('Dual (visual + audio)'),
                  selected: settings.mode == StimulusMode.dual,
                  onSelected: (_) => vm.updateMode(StimulusMode.dual),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Current settings summary (as required)
            Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current settings',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Mode: ${_modeLabel(settings.mode)}',
                    ),
                    Text('N-back: ${settings.nBack}'),
                    Text(
                      'Time between events: ${seconds.toStringAsFixed(1)} s',
                    ),
                    Text('Events per round: ${settings.totalEvents}'),
                    Text('Grid size: ${settings.gridSize} × ${settings.gridSize}'),
                    Text('Number of spoken letters: ${settings.numLetters}'),
                    const SizedBox(height: 8),
                    const Text(
                      'Each round lasts up to 1 minute or until you press "End game".',
                      // no explicit color → theme text blue
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // Start button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  vm.startGame();
                  Navigator.pushNamed(context, GameScreen.routeName);
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text(
                  'Start new round',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _modeLabel(StimulusMode mode) {
    switch (mode) {
      case StimulusMode.visual:
        return 'Visual only';
      case StimulusMode.audio:
        return 'Audio only';
      case StimulusMode.dual:
        return 'Dual (visual + audio)';
    }
  }
}
