import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'design_system.dart';

/// Interactive 10-tier Monk Skin Tone spectrum card styled in Vistone's botanical theme.
class MonkScaleSlider extends StatefulWidget {
  final List<String> monkColors;
  final int detectedTone;

  const MonkScaleSlider({
    super.key,
    required this.monkColors,
    required this.detectedTone,
  });

  @override
  State<MonkScaleSlider> createState() => _MonkScaleSliderState();
}

class _MonkScaleSliderState extends State<MonkScaleSlider> {
  late int _inspectedTone;

  @override
  void initState() {
    super.initState();
    _inspectedTone = widget.detectedTone;
  }

  Color _parseHex(String value) {
    final cleaned = value.replaceAll('#', '').padLeft(6, '0');
    return Color(int.parse('FF$cleaned', radix: 16));
  }

  Widget _buildToneCell({
    required BuildContext context,
    required VistoneStudioPalette palette,
    required int tone,
    required Color toneColor,
    required bool reduceMotion,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final isMatch = tone == widget.detectedTone;
    final isInspected = tone == _inspectedTone;

    return Semantics(
      container: true,
      button: true,
      selected: isInspected,
      label:
          'Monk Skin Tone ${tone.toString().padLeft(2, '0')}${isMatch ? ", your detected match" : ""}',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _inspectedTone = tone);
          },
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isMatch)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Icon(
                        LucideIcons.chevronDown,
                        size: 13,
                        color: palette.heroInk,
                      ),
                    )
                  else
                    const SizedBox(height: 16),
                  AnimatedContainer(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    curve: AppMotion.standard,
                    width: double.infinity,
                    height: isInspected ? 42 : (isMatch ? 34 : 26),
                    decoration: BoxDecoration(
                      color: toneColor,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      border: Border.all(
                        color: isInspected
                            ? palette.heroInk
                            : isMatch
                            ? AppColors.marigold
                            : palette.swatchBorder,
                        width: isInspected ? 2.5 : (isMatch ? 2.0 : 1.0),
                      ),
                      boxShadow: isInspected
                          ? [
                              BoxShadow(
                                color: palette.accentForest.withValues(
                                  alpha: 0.30,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '$tone',
                    style: textTheme.labelSmall?.copyWith(
                      color: (isInspected || isMatch)
                          ? palette.heroInk
                          : palette.bodyInk,
                      fontWeight: (isInspected || isMatch)
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = VistoneStudioPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isSelectedDetected = _inspectedTone == widget.detectedTone;
    final total = widget.monkColors.length;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.cardFill,
        borderRadius: BorderRadius.circular(AppRadii.uploadCard),
        border: Border.all(color: palette.cardBorder),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadow,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.uploadCard),
        child: Stack(
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: CardCornerLeavesPainter(color: palette.leafTint),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.scale,
                              size: 16,
                              color: palette.accentForest,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                'MONK SKIN TONE SCALE',
                                style: textTheme.labelSmall?.copyWith(
                                  color: palette.mutedInk,
                                  letterSpacing: 1.3,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: isSelectedDetected
                                ? palette.badgeFill
                                : palette.canvas,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            border: Border.all(
                              color: isSelectedDetected
                                  ? palette.accentForest.withValues(alpha: 0.45)
                                  : palette.cardBorder,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: Text(
                              isSelectedDetected
                                  ? 'YOUR MATCH: MST ${_inspectedTone.toString().padLeft(2, '0')}'
                                  : 'INSPECTING: MST ${_inspectedTone.toString().padLeft(2, '0')}',
                              style: textTheme.labelSmall?.copyWith(
                                color: isSelectedDetected
                                    ? palette.badgeForeground
                                    : palette.heroInk,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '10-point inclusive skin spectrum developed for AI equity and color calibration.',
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.bodyInk,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      // Use single row on wider containers; clean 5x2 split on phones so every cell >= 48dp wide.
                      final singleRow = constraints.maxWidth >= 500;
                      if (singleRow) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(total, (index) {
                            return Expanded(
                              child: _buildToneCell(
                                context: context,
                                palette: palette,
                                tone: index + 1,
                                toneColor: _parseHex(widget.monkColors[index]),
                                reduceMotion: reduceMotion,
                              ),
                            );
                          }),
                        );
                      }

                      final firstHalfCount = (total / 2).ceil();
                      return Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(firstHalfCount, (index) {
                              return Expanded(
                                child: _buildToneCell(
                                  context: context,
                                  palette: palette,
                                  tone: index + 1,
                                  toneColor: _parseHex(
                                    widget.monkColors[index],
                                  ),
                                  reduceMotion: reduceMotion,
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(total - firstHalfCount, (
                              offset,
                            ) {
                              final index = firstHalfCount + offset;
                              return Expanded(
                                child: _buildToneCell(
                                  context: context,
                                  palette: palette,
                                  tone: index + 1,
                                  toneColor: _parseHex(
                                    widget.monkColors[index],
                                  ),
                                  reduceMotion: reduceMotion,
                                ),
                              );
                            }),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
