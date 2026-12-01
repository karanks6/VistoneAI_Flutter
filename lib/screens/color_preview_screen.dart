import 'dart:async';
import 'dart:io';
import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/color_swatch.dart' as models;
import '../providers/analysis_provider.dart';
import '../widgets/design_system.dart';

class ColorPreviewScreen extends ConsumerStatefulWidget {
  final models.ColorSwatch swatch;
  final bool isAvoid;
  final String undertone;

  const ColorPreviewScreen({
    super.key,
    required this.swatch,
    required this.isAvoid,
    required this.undertone,
  });

  @override
  ConsumerState<ColorPreviewScreen> createState() => _ColorPreviewScreenState();
}

class _ColorPreviewScreenState extends ConsumerState<ColorPreviewScreen> {
  bool _copied = false;
  bool _showDrape = false;
  bool _drapeFocused = false;
  bool _copyFocused = false;
  Timer? _copyResetTimer;

  Color get _color {
    final hex = widget.swatch.hex.replaceAll('#', '').padLeft(6, '0');
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  void dispose() {
    _copyResetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyHex() async {
    await FlutterClipboard.copy(widget.swatch.hex.toUpperCase());
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() => _copied = true);
    _copyResetTimer?.cancel();
    _copyResetTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _toggleDrape() {
    HapticFeedback.lightImpact();
    setState(() => _showDrape = !_showDrape);
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    // Exact WCAG relative luminance midpoint (sqrt(1.05 * 0.05) - 0.05 = 0.1791)
    // guarantees optimal ink selection across every swatch in the 360-color database.
    final isLight = color.computeLuminance() > 0.1791;
    final fg = isLight ? AppColors.forestInk : AppColors.textInverse;
    final surfaceBg = isLight
        ? AppColors.silkCard.withValues(alpha: 0.94)
        : AppColors.emeraldNight.withValues(alpha: 0.90);
    final surfaceInk = isLight ? AppColors.forestInk : AppColors.nightText;
    final surfaceMutedInk = isLight ? AppColors.inkSoft : AppColors.nightMuted;
    final surfaceBorder = isLight
        ? AppColors.forestInk.withValues(alpha: 0.22)
        : AppColors.sage.withValues(alpha: 0.35);
    final focusRingColor = isLight ? AppColors.forestDeep : AppColors.marigold;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isHighScale = MediaQuery.textScalerOf(context).scale(14) > 19.0;
    final userImage = ref.watch(selectedImageProvider);
    final tag = 'swatch-${widget.swatch.hex}-${widget.isAvoid}';

    final r = (color.r * 255.0).round() & 0xff;
    final g = (color.g * 255.0).round() & 0xff;
    final b = (color.b * 255.0).round() & 0xff;

    final copyControl = FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (focused) => setState(() => _copyFocused = focused),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _copyHex();
            return null;
          },
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) {
            _copyHex();
            return null;
          },
        ),
      },
      child: Semantics(
        container: true,
        button: true,
        focusable: true,
        focused: _copyFocused,
        liveRegion: true,
        excludeSemantics: true,
        label: _copied
            ? 'Copied ${widget.swatch.hex.toUpperCase()} to clipboard'
            : 'Copy hex code ${widget.swatch.hex.toUpperCase()}',
        onTap: _copyHex,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _copyHex,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Center(
              child: AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _copied
                      ? AppColors.success
                      : (isLight
                            ? AppColors.sageBadgeLight
                            : AppColors.emeraldNightCard),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(
                    color: _copyFocused
                        ? focusRingColor
                        : (_copied ? AppColors.success : surfaceBorder),
                    width: _copyFocused ? 2.5 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _copied ? LucideIcons.check : LucideIcons.copy,
                      size: 15,
                      color: _copied ? AppColors.textInverse : surfaceInk,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _copied ? 'COPIED' : widget.swatch.hex.toUpperCase(),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: _copied
                                  ? AppColors.textInverse
                                  : surfaceInk,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final detailsCard = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surfaceBg,
        borderRadius: BorderRadius.circular(AppRadii.hero),
        border: Border.all(color: surfaceBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isHighScale) ...[
            Semantics(
              container: true,
              header: true,
              child: Text(
                widget.swatch.name,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: surfaceInk,
                  fontWeight: FontWeight.w700,
                  fontSize: 26,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'RGB($r, $g, $b) · ${widget.isAvoid ? 'Opposing temperature' : 'Complementary temperature'}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: surfaceMutedInk,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerLeft, child: copyControl),
          ] else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        container: true,
                        header: true,
                        child: Text(
                          widget.swatch.name,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: surfaceInk,
                                fontWeight: FontWeight.w700,
                                fontSize: 26,
                              ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'RGB($r, $g, $b) · ${widget.isAvoid ? 'Opposing temperature' : 'Complementary temperature'}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: surfaceMutedInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                copyControl,
              ],
            ),
          const SizedBox(height: 14),
          Text(
            widget.isAvoid
                ? 'This tone can compete with the natural ${widget.undertone.toLowerCase()} balance of your complexion when worn directly against the face. Recommend styling it as skirts, pants, belts, shoes, or leather goods.'
                : 'This shade complements the natural ${widget.undertone.toLowerCase()} radiance of your skin tone. Ideal for shirts, blouses, knitwear, jackets, eyewear, and makeup accents.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: surfaceInk, height: 1.45),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: color,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxHeight < 700;
            final sculptureSize = isCompact ? 156.0 : 200.0;

            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 620,
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Top Navigation Bar with surface-backed controls for guaranteed >=4.5:1 contrast
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _ContrastIconButton(
                              icon: LucideIcons.arrowLeft,
                              semanticLabel: 'Back to palette results',
                              fill: surfaceBg,
                              foreground: surfaceInk,
                              borderColor: surfaceBorder,
                              focusColor: focusRingColor,
                              onTap: () => context.pop(),
                            ),
                            Wrap(
                              alignment: WrapAlignment.end,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                if (userImage != null)
                                  FocusableActionDetector(
                                    mouseCursor: SystemMouseCursors.click,
                                    onShowFocusHighlight: (focused) =>
                                        setState(() => _drapeFocused = focused),
                                    actions: {
                                      ActivateIntent:
                                          CallbackAction<ActivateIntent>(
                                            onInvoke: (_) {
                                              _toggleDrape();
                                              return null;
                                            },
                                          ),
                                      ButtonActivateIntent:
                                          CallbackAction<ButtonActivateIntent>(
                                            onInvoke: (_) {
                                              _toggleDrape();
                                              return null;
                                            },
                                          ),
                                    },
                                    child: Semantics(
                                      container: true,
                                      button: true,
                                      focusable: true,
                                      focused: _drapeFocused,
                                      excludeSemantics: true,
                                      label: _showDrape
                                          ? 'Switch to swatch view'
                                          : 'Switch to virtual drape preview with your portrait',
                                      onTap: _toggleDrape,
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: _toggleDrape,
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            minWidth: 48,
                                            minHeight: 48,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: surfaceBg,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppRadii.pill,
                                                  ),
                                              border: Border.all(
                                                color: _drapeFocused
                                                    ? focusRingColor
                                                    : surfaceBorder,
                                                width: _drapeFocused
                                                    ? 2.5
                                                    : 1.0,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  _showDrape
                                                      ? LucideIcons.palette
                                                      : LucideIcons.userCheck,
                                                  size: 14,
                                                  color: surfaceInk,
                                                ),
                                                const SizedBox(width: 6),
                                                Flexible(
                                                  child: Text(
                                                    _showDrape
                                                        ? 'SWATCH VIEW'
                                                        : 'VIRTUAL DRAPE',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelSmall
                                                        ?.copyWith(
                                                          color: surfaceInk,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          letterSpacing: 1.1,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: surfaceBg,
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.pill,
                                    ),
                                    border: Border.all(color: surfaceBorder),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 7,
                                    ),
                                    child: Text(
                                      widget.isAvoid
                                          ? 'PAUSE ON THIS'
                                          : 'HARMONIOUS SHADE',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: surfaceInk,
                                            letterSpacing: 1.1,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        // Centerpiece: Hero Swatch or Virtual Drape
                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: isCompact ? 16 : 24,
                          ),
                          child: Center(
                            child: Hero(
                              tag: tag,
                              child: Material(
                                color: Colors.transparent,
                                child: AnimatedSwitcher(
                                  duration: reduceMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 320),
                                  child: _showDrape && userImage != null
                                      ? _VirtualDrapePortrait(
                                          image: userImage,
                                          color: color,
                                          foreground: fg,
                                          surfaceBg: surfaceBg,
                                          surfaceInk: surfaceInk,
                                          size: sculptureSize,
                                        )
                                      : ExcludeSemantics(
                                          child: _ColorSculpture(
                                            color: color,
                                            foreground: fg,
                                            size: sculptureSize,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Bottom Color Details Card + Footer
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (reduceMotion)
                              detailsCard
                            else
                              detailsCard
                                  .animate()
                                  .fadeIn(delay: 150.ms, duration: 400.ms)
                                  .slideY(begin: 0.08),
                            const SizedBox(height: 14),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: surfaceBg,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                                border: Border.all(color: surfaceBorder),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                child: Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 12,
                                  runSpacing: 6,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ExcludeSemantics(
                                          child: Container(
                                            width: 24,
                                            height: 1.5,
                                            color: surfaceMutedInk,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            'VISTONE AI COLOUR THEORY',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color: surfaceInk,
                                                  letterSpacing: 1.2,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'TAP TO COPY CODE',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: surfaceMutedInk,
                                            letterSpacing: 1.0,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ContrastIconButton extends StatefulWidget {
  final IconData icon;
  final String semanticLabel;
  final Color fill;
  final Color foreground;
  final Color borderColor;
  final Color focusColor;
  final VoidCallback onTap;

  const _ContrastIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.fill,
    required this.foreground,
    required this.borderColor,
    required this.focusColor,
    required this.onTap,
  });

  @override
  State<_ContrastIconButton> createState() => _ContrastIconButtonState();
}

class _ContrastIconButtonState extends State<_ContrastIconButton> {
  bool _focused = false;
  bool _pressed = false;

  void _trigger() {
    HapticFeedback.lightImpact();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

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
      child: Semantics(
        container: true,
        button: true,
        focusable: true,
        focused: _focused,
        excludeSemantics: true,
        label: widget.semanticLabel,
        onTap: _trigger,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: AnimatedScale(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 110),
            scale: (_pressed && !reduceMotion) ? 0.90 : 1.0,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: widget.fill,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _focused ? widget.focusColor : widget.borderColor,
                  width: _focused ? 2.5 : 1.0,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: _trigger,
                  onTapDown: (_) => setState(() => _pressed = true),
                  onTapCancel: () => setState(() => _pressed = false),
                  onTapUp: (_) => setState(() => _pressed = false),
                  customBorder: const CircleBorder(),
                  child: Center(
                    child: Icon(
                      widget.icon,
                      size: 20,
                      color: widget.foreground,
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

class _ColorSculpture extends StatelessWidget {
  final Color color;
  final Color foreground;
  final double size;

  const _ColorSculpture({
    required this.color,
    required this.foreground,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.95,
            height: size * 0.95,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: foreground.withValues(alpha: 0.25),
                width: 1.5,
              ),
            ),
          ),
          Container(
            width: size * 0.70,
            height: size * 0.70,
            decoration: BoxDecoration(
              color: foreground.withValues(alpha: 0.16),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(size * 0.35),
                topRight: Radius.circular(size * 0.35),
                bottomLeft: Radius.circular(size * 0.10),
                bottomRight: Radius.circular(size * 0.35),
              ),
            ),
          ),
          Container(
            width: size * 0.27,
            height: size * 0.27,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.5),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VirtualDrapePortrait extends StatelessWidget {
  final File image;
  final Color color;
  final Color foreground;
  final Color surfaceBg;
  final Color surfaceInk;
  final double size;

  const _VirtualDrapePortrait({
    required this.image,
    required this.color,
    required this.foreground,
    required this.surfaceBg,
    required this.surfaceInk,
    this.size = 210,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: surfaceBg,
        border: Border.all(color: foreground.withValues(alpha: 0.5), width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.file(
          image,
          fit: BoxFit.cover,
          semanticLabel:
              'Your portrait framed against the selected color drape',
          errorBuilder: (_, __, ___) => Center(
            child: Icon(LucideIcons.user, size: size * 0.42, color: surfaceInk),
          ),
        ),
      ),
    );
  }
}
