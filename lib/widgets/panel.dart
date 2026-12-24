import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A bordered surface that groups related content.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.highlighted = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Draws the panel in gold, for the figure that matters most.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? AppColors.goldSurface : AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: highlighted ? AppColors.goldBorder : AppColors.border,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
