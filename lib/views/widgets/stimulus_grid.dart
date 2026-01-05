import 'package:flutter/material.dart';

class StimulusGrid extends StatelessWidget {
  final int gridSize;
  final int highlightedIndex;

  const StimulusGrid({
    super.key,
    required this.gridSize,
    required this.highlightedIndex,
  });

  @override
  Widget build(BuildContext context) {
    final totalCells = gridSize * gridSize;

    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridSize,
        ),
        itemCount: totalCells,
        itemBuilder: (context, index) {
          final isActive = index == highlightedIndex;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isActive
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.black12),
            ),
          );
        },
      ),
    );
  }
}
