import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';

class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? backgroundColor;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = AppRadii.lg,
    this.backgroundColor,
    this.borderColor,
    this.boxShadow,
    this.onTap,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;
  bool _focused = false;

  void _trigger() {
    if (widget.onTap == null) return;
    HapticFeedback.selectionClick();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bg =
        widget.backgroundColor ??
        Theme.of(context).cardTheme.color ??
        AppColors.surface;
    final border =
        widget.borderColor ?? (isDark ? AppColors.nightLine : AppColors.line);
    final focusColor = isDark ? AppColors.marigold : AppColors.forestDeep;
    final shadow = widget.boxShadow ?? AppShadows.card;

    final content = AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 140),
      constraints: widget.onTap != null
          ? const BoxConstraints(minHeight: 48)
          : null,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(
          color: _focused ? focusColor : border,
          width: _focused ? 2.0 : 1.0,
        ),
        boxShadow: _pressed ? AppShadows.cardActive : shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap != null ? _trigger : null,
          onTapDown: widget.onTap != null
              ? (_) => setState(() => _pressed = true)
              : null,
          onTapCancel: widget.onTap != null
              ? () => setState(() => _pressed = false)
              : null,
          onTapUp: widget.onTap != null
              ? (_) => setState(() => _pressed = false)
              : null,
          borderRadius: BorderRadius.circular(widget.radius),
          splashColor: AppColors.clay.withValues(alpha: 0.08),
          highlightColor: AppColors.clay.withValues(alpha: 0.04),
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ),
    );

    if (widget.onTap == null) return content;

    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (focused) => setState(() => _focused = focused),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _trigger();
            return null;
          },
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) {
            _trigger();
            return null;
          },
        ),
      },
      child: AnimatedScale(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 120),
        scale: (_pressed && !reduceMotion) ? 0.98 : 1.0,
        curve: Curves.easeOutCubic,
        child: content,
      ),
    );
  }
}
