import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/nback_viewmodel.dart';
import '../../models/game_settings.dart';
import '../widgets/stimulus_grid.dart';

class GameScreen extends StatefulWidget {
  static const routeName = '/game';

  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  String? _errorOnButton; // 'visual' or 'audio'
  bool _gameOverDialogShown = false;

  void _triggerError(String buttonKey) {
    setState(() => _errorOnButton = buttonKey);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      setState(() => _errorOnButton = null);
    });
  }

  void _showGameOverDialog(BuildContext context, NBackViewModel vm) {
    final s = vm.state!;
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text(
            'Round finished',
            // 🔺 dialog title in red
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Score: ${s.score}',
                style: const TextStyle(color: Colors.red),
              ),
              Text(
                'Correct responses: ${s.correct}',
                style: const TextStyle(color: Colors.red),
              ),
              Text(
                'Wrong guesses: ${s.wrong}',
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                vm.resetGame();
                Navigator.of(context)
                  ..pop()
                  ..pop();
              },
              child: const Text('Back to home'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _gameOverDialogShown = false;
                });
                vm.resetGame();
                vm.startGame();
                Navigator.of(context).pop();
              },
              child: const Text('Play again'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NBackViewModel>(
      builder: (context, vm, child) {
        final state = vm.state;
        final settings = vm.settings;

        if (state == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('N-Back Game'),
            ),
            body: Center(
              child: FilledButton(
                onPressed: () {
                  vm.startGame();
                },
                child: const Text('Start round'),
              ),
            ),
          );
        }

        if (state.isGameOver && !_gameOverDialogShown) {
          _gameOverDialogShown = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showGameOverDialog(context, vm);
          });
        }

        return WillPopScope(
          onWillPop: () async {
            vm.resetGame();
            return true;
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                '${settings.nBack}-back (${_modeShortLabel(settings.mode)})',
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Top info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Event ${state.currentEvent} / ${settings.totalEvents}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Time left: ${state.secondsLeft}s',
                        style: TextStyle(
                          // 🔺 Red only when low, otherwise use theme (blue)
                          color: state.secondsLeft <= 10 ? Colors.red : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Score: ${state.score}'),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Correct: ${state.correct}   Wrong: ${state.wrong}',
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Stimulus area (responsive for landscape / portrait)
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Center(
                          child: _buildStimulusArea(
                            settings,
                            state,
                            constraints,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Match buttons (single or dual)
                  _buildMatchButtons(context, vm, settings, state),

                  const SizedBox(height: 8),

                  // End game
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: state.isGameOver
                          ? null
                          : () {
                        vm.endGame();
                      },
                      icon: const Icon(Icons.stop),
                      label: const Text('End game'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStimulusArea(
      GameSettings settings,
      dynamic state,
      BoxConstraints constraints,
      ) {
    final shortestSide = constraints.biggest.shortestSide;
    final gridSizePx = shortestSide * 0.6;

    if (settings.mode == StimulusMode.visual) {
      return SizedBox.square(
        dimension: gridSizePx,
        child: StimulusGrid(
          gridSize: settings.gridSize,
          highlightedIndex: state.currentPosition ?? 0,
        ),
      );
    }

    if (settings.mode == StimulusMode.audio) {
      return _AudioStimulusDisplay(letter: state.currentLetter);
    }

    // Dual mode: visual + audio
    final gridWidget = SizedBox.square(
      dimension: gridSizePx * 0.8,
      child: StimulusGrid(
        gridSize: settings.gridSize,
        highlightedIndex: state.currentPosition ?? 0,
      ),
    );

    final audioWidget = _AudioStimulusDisplay(letter: state.currentLetter);

    if (constraints.maxWidth > constraints.maxHeight) {
      // Landscape: side by side
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          gridWidget,
          audioWidget,
        ],
      );
    } else {
      // Portrait: stacked
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          gridWidget,
          const SizedBox(height: 16),
          audioWidget,
        ],
      );
    }
  }

  Widget _buildMatchButtons(
      BuildContext context,
      NBackViewModel vm,
      GameSettings settings,
      dynamic state,
      ) {
    final isGameOver = state.isGameOver;

    if (settings.mode == StimulusMode.visual) {
      return SizedBox(
        width: double.infinity,
        child: _buildMatchButton(
          context: context,
          id: 'visual',
          label: 'MATCH',
          isHighlighted: _errorOnButton == 'visual',
          onPressed: isGameOver
              ? null
              : () {
            final ok = vm.answerVisualMatch();
            if (!ok) _triggerError('visual');
          },
        ),
      );
    }

    if (settings.mode == StimulusMode.audio) {
      return SizedBox(
        width: double.infinity,
        child: _buildMatchButton(
          context: context,
          id: 'audio',
          label: 'MATCH',
          isHighlighted: _errorOnButton == 'audio',
          onPressed: isGameOver
              ? null
              : () {
            final ok = vm.answerAudioMatch();
            if (!ok) _triggerError('audio');
          },
        ),
      );
    }

    // Dual mode: two buttons
    return Row(
      children: [
        Expanded(
          child: _buildMatchButton(
            context: context,
            id: 'visual',
            label: 'VISUAL MATCH',
            isHighlighted: _errorOnButton == 'visual',
            onPressed: isGameOver
                ? null
                : () {
              final ok = vm.answerVisualMatch();
              if (!ok) _triggerError('visual');
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMatchButton(
            context: context,
            id: 'audio',
            label: 'AUDIO MATCH',
            isHighlighted: _errorOnButton == 'audio',
            onPressed: isGameOver
                ? null
                : () {
              final ok = vm.answerAudioMatch();
              if (!ok) _triggerError('audio');
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMatchButton({
    required BuildContext context,
    required String id,
    required String label,
    required bool isHighlighted,
    required VoidCallback? onPressed,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: isHighlighted
            ? Colors.red.shade200
            : Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white, // keep button text white
          ),
        ),
      ),
    );
  }

  String _modeShortLabel(StimulusMode mode) {
    switch (mode) {
      case StimulusMode.visual:
        return 'Visual';
      case StimulusMode.audio:
        return 'Audio';
      case StimulusMode.dual:
        return 'Dual';
    }
  }
}

class _AudioStimulusDisplay extends StatelessWidget {
  final String? letter;

  const _AudioStimulusDisplay({required this.letter});

  @override
  Widget build(BuildContext context) {
    final displayLetter = (letter ?? '').isEmpty ? ' ' : (letter ?? '');
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Listen to the letter',
          style: TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 16),
        CircleAvatar(
          radius: 40,
          child: Text(
            displayLetter,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),

      ],
    );
  }
}
