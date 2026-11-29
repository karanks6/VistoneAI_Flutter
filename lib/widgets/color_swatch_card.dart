import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/color_swatch.dart' as models;
import 'design_system.dart';

/// Museum-inspired silk and color-block swatch card matching Vistone's editorial studio aesthetic.
class ColorSwatchCard extends StatefulWidget {
  final models.ColorSwatch swatch;
  final bool isAvoid;
  final VoidCallback? onTap;

  const ColorSwatchCard({
    super.key,
    required this.swatch,
    this.isAvoid = false,
    this.onTap,
  });

  @override
  State<ColorSwatchCard> createState() => _ColorSwatchCardState();
}

class _ColorSwatchCardState extends State<ColorSwatchCard> {
  bool _pressed = false;
  bool _focused = false;

  Color _color() {
    final hex = widget.swatch.hex.replaceAll('#', '').padLeft(6, '0');
    return Color(int.parse('FF$hex', radix: 16));
  }

  void _handleActivate() {
    HapticFeedback.lightImpact();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final color = _color();
    final palette = VistoneStudioPalette.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final textTheme = Theme.of(context).textTheme;
    final tag = 'swatch-${widget.swatch.hex}-${widget.isAvoid}';
    final statusWord = widget.isAvoid ? 'PAUSE' : 'WEAR';

    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (focused) => setState(() => _focused = focused),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _handleActivate();
            return null;
          },
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) {
            _handleActivate();
            return null;
          },
        ),
      },
      child: Semantics(
        container: true,
        button: true,
        focusable: true,
        focused: _focused,
        excludeSemantics: true,
        label:
            '${widget.swatch.name}, ${widget.swatch.hex.toUpperCase()}. ${widget.isAvoid ? "Shade to pause on" : "Signature shade to wear"}. Tap to preview.',
        onTap: _handleActivate,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) {
            setState(() => _pressed = false);
            _handleActivate();
          },
          behavior: HitTestBehavior.opaque,
          child: AnimatedScale(
            duration: reduceMotion ? Duration.zero : AppMotion.micro,
            scale: (_pressed && !reduceMotion) ? 0.96 : 1.0,
            curve: AppMotion.standard,
            child: Hero(
              tag: tag,
              child: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: 166,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.cardFill,
                      borderRadius: BorderRadius.circular(AppRadii.uploadCard),
                      border: Border.all(
                        color: _focused
                            ? palette.focusRing
                            : palette.cardBorder,
                        width: _focused ? 2.5 : 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _pressed
                              ? color.withValues(alpha: 0.22)
                              : palette.cardShadow,
                          blurRadius: _pressed ? 10 : 18,
                          offset: Offset(0, _pressed ? 2 : 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppRadii.uploadCard - 1,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Upper pure color canvas
                          Expanded(
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: color),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Align(
                                  alignment: Alignment.topLeft,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: palette.cardFill,
                                          borderRadius: BorderRadius.circular(
                                            AppRadii.pill,
                                          ),
                                          border: Border.all(
                                            color: palette.swatchBorder,
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 4,
                                          ),
                                          child: Text(
                                            statusWord,
                                            style: textTheme.labelSmall
                                                ?.copyWith(
                                                  color: palette.heroInk,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.9,
                                                ),
                                          ),
                                        ),
                                      ),
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: palette.cardFill,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: palette.swatchBorder,
                                            width: 0.8,
                                          ),
                                        ),
                                        child: SizedBox(
                                          width: 28,
                                          height: 28,
                                          child: Icon(
                                            widget.isAvoid
                                                ? LucideIcons.minus
                                                : LucideIcons.arrowUpRight,
                                            size: 14,
                                            color: palette.heroInk,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Silk typography footer for guaranteed >=4.5:1 contrast across any hex
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              AppSpacing.md,
                              AppSpacing.md,
                              AppSpacing.md,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.swatch.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleSmall?.copyWith(
                                    color: palette.heroInk,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        widget.swatch.hex.toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.labelSmall?.copyWith(
                                          color: palette.mutedInk,
                                          letterSpacing: 0.8,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      LucideIcons.sparkles,
                                      size: 13,
                                      color: palette.goldAccent,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
