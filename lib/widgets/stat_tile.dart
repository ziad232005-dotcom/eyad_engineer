import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'panel.dart';

/// One figure under its title.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.title,
    required this.value,
    this.color = AppColors.text,
    this.note,
    this.highlighted = false,
    this.large = false,
  });

  final String title;
  final String value;
  final Color color;
  final String? note;
  final bool highlighted;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Panel(
      highlighted: highlighted,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.muted)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: large ? 42 : 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (note != null)
            Text(
              note!,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
        ],
      ),
    );
  }
}

/// Tiles of equal width and height side by side.
class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [for (final tile in tiles) Expanded(child: tile)],
      ),
    );
  }
}
