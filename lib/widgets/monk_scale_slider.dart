import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'design_system.dart';

/// Classic 10-bar single-row interactive Monk Skin Tone scale aligned with Vistone's studio theme.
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
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _inspectedTone = widget.detectedTone;
  }

  @override
  void didUpdateWidget(covariant MonkScaleSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detectedTone != widget.detectedTone ||
        oldWidget.monkColors.length != widget.monkColors.length) {
      _inspectedTone = widget.detectedTone;
    }
  }

  Color _parseHex(String value) {
    final cleaned = value.replaceAll('#', '').padLeft(6, '0');
    return Color(int.parse('FF$cleaned', radix: 16));
  }

  void _selectTone(int tone) {
    if (widget.monkColors.isEmpty) return;
    final clamped = tone.clamp(1, widget.monkColors.length);
    if (clamped != _inspectedTone) {
      HapticFeedback.selectionClick();
      setState(() => _inspectedTone = clamped);
    }
  }

  void _pickAt(double localX, double width) {
    if (width <= 0 || widget.monkColors.isEmpty) return;
    final index = (localX / width * widget.monkColors.length).floor();
    _selectTone(index + 1);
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
                      spacing: AppSpacing.xs,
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
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'MONK SKIN TONE SCALE',
                                style: textTheme.labelSmall?.copyWith(
                                  color: palette.mutedInk,
                                  letterSpacing: 1.0,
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
                              horizontal: 9,
                              vertical: 4,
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
                  const SizedBox(height: AppSpacing.lg),

                  // Classic single-row 10-column vertical capsule scale with full >=48dp interactive surface
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final barWidth = constraints.maxWidth;

                      return FocusableActionDetector(
                        mouseCursor: SystemMouseCursors.click,
                        onShowFocusHighlight: (focused) =>
                            setState(() => _isFocused = focused),
                        shortcuts: {
                          const SingleActivator(LogicalKeyboardKey.arrowRight):
                              const _StepSliderToneIntent(1),
                          const SingleActivator(LogicalKeyboardKey.arrowUp):
                              const _StepSliderToneIntent(1),
                          const SingleActivator(LogicalKeyboardKey.arrowLeft):
                              const _StepSliderToneIntent(-1),
                          const SingleActivator(LogicalKeyboardKey.arrowDown):
                              const _StepSliderToneIntent(-1),
                          const SingleActivator(LogicalKeyboardKey.home):
                              const _SetSliderToneIntent(1),
                          SingleActivator(LogicalKeyboardKey.end):
                              _SetSliderToneIntent(total),
                        },
                        actions: {
                          _StepSliderToneIntent:
                              CallbackAction<_StepSliderToneIntent>(
                                onInvoke: (intent) {
                                  _selectTone(_inspectedTone + intent.delta);
                                  return null;
                                },
                              ),
                          _SetSliderToneIntent:
                              CallbackAction<_SetSliderToneIntent>(
                                onInvoke: (intent) {
                                  _selectTone(intent.tone);
                                  return null;
                                },
                              ),
                        },
                        child: Semantics(
                          container: true,
                          slider: true,
                          focusable: true,
                          focused: _isFocused,
                          excludeSemantics: true,
                          label: 'Monk Skin Tone 10-point scale',
                          value: isSelectedDetected
                              ? 'MST ${_inspectedTone.toString().padLeft(2, '0')}, your detected match'
                              : 'MST ${_inspectedTone.toString().padLeft(2, '0')}, match is MST ${widget.detectedTone.toString().padLeft(2, '0')}',
                          increasedValue: _inspectedTone < total
                              ? 'MST ${(_inspectedTone + 1).toString().padLeft(2, '0')}'
                              : 'MST ${_inspectedTone.toString().padLeft(2, '0')}',
                          decreasedValue: _inspectedTone > 1
                              ? 'MST ${(_inspectedTone - 1).toString().padLeft(2, '0')}'
                              : 'MST ${_inspectedTone.toString().padLeft(2, '0')}',
                          onIncrease: _inspectedTone < total
                              ? () => _selectTone(_inspectedTone + 1)
                              : null,
                          onDecrease: _inspectedTone > 1
                              ? () => _selectTone(_inspectedTone - 1)
                              : null,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapUp: (details) =>
                                _pickAt(details.localPosition.dx, barWidth),
                            onHorizontalDragUpdate: (details) =>
                                _pickAt(details.localPosition.dx, barWidth),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppRadii.md,
                                ),
                                border: _isFocused
                                    ? Border.all(
                                        color: palette.focusRing,
                                        width: 2.0,
                                      )
                                    : null,
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: _isFocused ? 4 : 0,
                                  vertical: 2,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: List.generate(total, (index) {
                                    final tone = index + 1;
                                    final isMatch = tone == widget.detectedTone;
                                    final isInspected = tone == _inspectedTone;
                                    final toneColor = _parseHex(
                                      widget.monkColors[index],
                                    );

                                    return Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 2.5,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (isMatch)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 4,
                                                ),
                                                child: ExcludeSemantics(
                                                  child: Icon(
                                                    LucideIcons.chevronDown,
                                                    size: 13,
                                                    color: palette.heroInk,
                                                  ),
                                                ),
                                              )
                                            else
                                              const SizedBox(height: 17),
                                            AnimatedContainer(
                                              duration: reduceMotion
                                                  ? Duration.zero
                                                  : const Duration(
                                                      milliseconds: 220,
                                                    ),
                                              curve: Curves.easeOutCubic,
                                              height: isInspected
                                                  ? 52
                                                  : (isMatch ? 42 : 32),
                                              decoration: BoxDecoration(
                                                color: toneColor,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppRadii.pill,
                                                    ),
                                                border: Border.all(
                                                  color: isInspected
                                                      ? palette.heroInk
                                                      : isMatch
                                                      ? (palette.isDark
                                                            ? AppColors.marigold
                                                            : AppColors.warning)
                                                      : palette.swatchBorder,
                                                  width: isInspected
                                                      ? 2.5
                                                      : (isMatch ? 2.0 : 1.0),
                                                ),
                                                boxShadow: isInspected
                                                    ? [
                                                        BoxShadow(
                                                          color: toneColor
                                                              .withValues(
                                                                alpha: 0.48,
                                                              ),
                                                          blurRadius: 8,
                                                          offset: const Offset(
                                                            0,
                                                            3,
                                                          ),
                                                        ),
                                                      ]
                                                    : null,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            AnimatedDefaultTextStyle(
                                              duration: reduceMotion
                                                  ? Duration.zero
                                                  : const Duration(
                                                      milliseconds: 180,
                                                    ),
                                              style: textTheme.labelSmall!
                                                  .copyWith(
                                                    color:
                                                        (isInspected || isMatch)
                                                        ? palette.heroInk
                                                        : palette.bodyInk,
                                                    fontWeight:
                                                        (isInspected || isMatch)
                                                        ? FontWeight.w800
                                                        : FontWeight.w600,
                                                  ),
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(
                                                  '$tone',
                                                  maxLines: 1,
                                                  softWrap: false,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ),
                        ),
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

class _StepSliderToneIntent extends Intent {
  final int delta;
  const _StepSliderToneIntent(this.delta);
}

class _SetSliderToneIntent extends Intent {
  final int tone;
  const _SetSliderToneIntent(this.tone);
}
