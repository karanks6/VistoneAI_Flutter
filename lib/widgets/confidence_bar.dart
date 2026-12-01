import 'package:flutter/material.dart';
import 'design_system.dart';

class ConfidenceBar extends StatelessWidget {
  final String label;
  final double value;

  const ConfidenceBar({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final accent = isDark ? AppColors.sage : AppColors.forest;
    final track = isDark ? AppColors.sageBadgeDark : AppColors.sageSoft;
    final clamped = value.clamp(0.0, 1.0).toDouble();
    final percentage = (clamped * 100).round();

    return Semantics(
      container: true,
      label: label,
      value: '$percentage%',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(
                '$percentage%',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: clamped),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 850),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) => ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                minHeight: 7,
                value: reduceMotion ? clamped : progress,
                backgroundColor: track,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
