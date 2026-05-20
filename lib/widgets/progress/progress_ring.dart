import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Circular progress indicator with percentage label.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.percent,
    this.size = 80,
    this.strokeWidth = 6,
    this.color = AppColors.indigo,
  });

  final int percent;
  final double size;
  final double strokeWidth;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: percent / 100,
              strokeWidth: strokeWidth,
              backgroundColor: color.withValues(alpha: 0.15),
              color: color,
            ),
          ),
          Text(
            '$percent%',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
