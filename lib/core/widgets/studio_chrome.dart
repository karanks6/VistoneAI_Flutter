import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../animations/app_motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import 'app_page.dart';

/// Unified studio palette tokens mirroring Home Screen's Light Silk and Dark Botanical Night themes.
@immutable
class VistoneStudioPalette {
  final bool isDark;
  final Color canvas;
  final Color heroInk;
  final Color bodyInk;
  final Color mutedInk;
  final Color accentForest;
  final Color goldAccent;
  final Color cardFill;
  final Color cardBorder;
  final Color cardShadow;
  final Color badgeFill;
  final Color badgeForeground;
  final Color bannerStart;
  final Color bannerEnd;
  final Color onBannerText;
  final Color onBannerMuted;
  final Color discOuter;
  final Color discMid;
  final Color discInner;
  final Color leafTint;
  final Color dividerColor;
  final Color swatchBorder;
  final Color focusRing;
  final Color fanStem;
  final Color fanHairline;
  final List<List<Color>> bladeStepPalettes;

  const VistoneStudioPalette({
    required this.isDark,
    required this.canvas,
    required this.heroInk,
    required this.bodyInk,
    required this.mutedInk,
    required this.accentForest,
    required this.goldAccent,
    required this.cardFill,
    required this.cardBorder,
    required this.cardShadow,
    required this.badgeFill,
    required this.badgeForeground,
    required this.bannerStart,
    required this.bannerEnd,
    required this.onBannerText,
    required this.onBannerMuted,
    required this.discOuter,
    required this.discMid,
    required this.discInner,
    required this.leafTint,
    required this.dividerColor,
    required this.swatchBorder,
    required this.focusRing,
    required this.fanStem,
    required this.fanHairline,
    required this.bladeStepPalettes,
  });

  factory VistoneStudioPalette.of(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<VistoneThemeTokens>();
    final isDark = theme.brightness == Brightness.dark;

    if (isDark) {
      return VistoneStudioPalette(
        isDark: true,
        canvas: tokens?.studioCanvas ?? AppColors.emeraldNight,
        heroInk: tokens?.studioInk ?? AppColors.nightText,
        bodyInk: theme.textTheme.bodyLarge?.color ?? AppColors.nightMuted,
        mutedInk: AppColors.sage,
        accentForest: tokens?.accentBotanical ?? AppColors.sage,
        goldAccent: tokens?.accentGold ?? AppColors.marigold,
        cardFill: tokens?.frostedCardFill ?? AppColors.emeraldNightCard,
        cardBorder:
            tokens?.frostedCardBorder ?? AppColors.emeraldNightCardBorder,
        cardShadow: Colors.black.withValues(alpha: 0.28),
        badgeFill: tokens?.mintBadgeFill ?? AppColors.sageBadgeDark,
        badgeForeground: tokens?.mintBadgeForeground ?? AppColors.sageSoft,
        bannerStart: tokens?.emeraldBannerStart ?? AppColors.emeraldBannerStart,
        bannerEnd: tokens?.emeraldBannerEnd ?? AppColors.emeraldBannerEnd,
        onBannerText: tokens?.onBannerText ?? AppColors.nightText,
        onBannerMuted: tokens?.onBannerMuted ?? AppColors.bannerMutedMint,
        discOuter: AppColors.forestDeep.withValues(alpha: 0.50),
        discMid: AppColors.forest.withValues(alpha: 0.34),
        discInner: AppColors.sage.withValues(alpha: 0.14),
        leafTint: AppColors.sage.withValues(alpha: 0.10),
        dividerColor: AppColors.nightLine,
        swatchBorder: AppColors.sageSoft.withValues(alpha: 0.68),
        focusRing: tokens?.accentGold ?? AppColors.marigold,
        fanStem: AppColors.nightText,
        fanHairline: AppColors.sage.withValues(alpha: 0.38),
        bladeStepPalettes: const [
          [Color(0xFFDCD6CC), Color(0xFFECE5DA), Color(0xFFF6EFE4)],
          [Color(0xFF496B5E), Color(0xFF6F8E81), Color(0xFFB8CBB6)],
          [Color(0xFF23424B), Color(0xFF365C68), Color(0xFF5D818E)],
        ],
      );
    }

    return VistoneStudioPalette(
      isDark: false,
      canvas: tokens?.studioCanvas ?? AppColors.silkCanvas,
      heroInk: tokens?.studioInk ?? AppColors.forestInk,
      bodyInk: AppColors.inkSoft,
      mutedInk: AppColors.forest,
      accentForest: tokens?.accentBotanical ?? AppColors.forest,
      goldAccent: AppColors.warning,
      cardFill: tokens?.frostedCardFill ?? AppColors.silkCard,
      cardBorder: tokens?.frostedCardBorder ?? AppColors.line,
      cardShadow: AppColors.ink.withValues(alpha: 0.06),
      badgeFill: tokens?.mintBadgeFill ?? AppColors.sageBadgeLight,
      badgeForeground: tokens?.mintBadgeForeground ?? AppColors.forestDeep,
      bannerStart: tokens?.emeraldBannerStart ?? AppColors.emeraldBannerStart,
      bannerEnd: tokens?.emeraldBannerEnd ?? AppColors.emeraldBannerEnd,
      onBannerText: tokens?.onBannerText ?? AppColors.textInverse,
      onBannerMuted: tokens?.onBannerMuted ?? AppColors.bannerMutedMint,
      discOuter: AppColors.sageSoft.withValues(alpha: 0.58),
      discMid: AppColors.sage.withValues(alpha: 0.32),
      discInner: AppColors.forest.withValues(alpha: 0.10),
      leafTint: AppColors.sage.withValues(alpha: 0.22),
      dividerColor: AppColors.line,
      swatchBorder: AppColors.inkSoft.withValues(alpha: 0.70),
      focusRing: AppColors.forestDeep,
      fanStem: AppColors.forestInk,
      fanHairline: AppColors.forest.withValues(alpha: 0.24),
      bladeStepPalettes: const [
        [Color(0xFFE7E2D9), Color(0xFFDDD3C7), Color(0xFFF6EFE4)],
        [Color(0xFF5D7068), Color(0xFF7D9087), Color(0xFFA0B1A7)],
        [Color(0xFF152934), Color(0xFF284352), Color(0xFF506775)],
      ],
    );
  }
}

/// Decorative Home-aligned background canvas with concentric sage discs, corner botanical
/// silhouettes, 4-point sparkles, scroll parallax, and full reduced-motion support.
class StudioAtmosphereBackground extends StatelessWidget {
  final VistoneStudioPalette palette;
  final Animation<double>? progress;
  final ScrollController? scrollController;
  final bool reduceMotion;

  const StudioAtmosphereBackground({
    super.key,
    required this.palette,
    this.progress,
    this.scrollController,
    this.reduceMotion = false,
  });

  @override
  Widget build(BuildContext context) {
    final listenables = <Listenable>[
      if (progress != null) progress!,
      if (scrollController != null) scrollController!,
    ];

    if (listenables.isEmpty) {
      return ExcludeSemantics(
        child: CustomPaint(
          painter: StudioAtmospherePainter(
            palette: palette,
            progress: 1.0,
            scrollOffset: 0.0,
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: Listenable.merge(listenables),
        builder: (context, _) {
          final p = reduceMotion ? 1.0 : (progress?.value ?? 1.0);
          final scrollOffset =
              (!reduceMotion &&
                  scrollController != null &&
                  scrollController!.hasClients)
              ? scrollController!.offset
              : 0.0;
          return CustomPaint(
            painter: StudioAtmospherePainter(
              palette: palette,
              progress: p,
              scrollOffset: scrollOffset,
            ),
          );
        },
      ),
    );
  }
}

/// Draws Home Screen's layered concentric botanical discs, foliage corners, and gold stars.
class StudioAtmospherePainter extends CustomPainter {
  final VistoneStudioPalette palette;
  final double progress;
  final double scrollOffset;

  StudioAtmospherePainter({
    required this.palette,
    required this.progress,
    required this.scrollOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final easeIn = AppMotion.standard.transform(
      (progress / 0.5).clamp(0.0, 1.0),
    );
    final parallaxY = -(scrollOffset * 0.12).clamp(-60.0, 60.0);

    final discOrigin = Offset(
      size.width * 0.94,
      size.height * 0.04 + parallaxY,
    );
    final baseRadius = math.min(size.width, size.height) * 0.54;

    canvas.drawCircle(
      discOrigin,
      baseRadius * 1.12 * (0.94 + 0.06 * easeIn),
      Paint()
        ..color = palette.discOuter.withValues(
          alpha: palette.discOuter.a * easeIn,
        ),
    );
    canvas.drawCircle(
      discOrigin + Offset(-baseRadius * 0.06, baseRadius * 0.06),
      baseRadius * 0.80 * (0.94 + 0.06 * easeIn),
      Paint()
        ..color = palette.discMid.withValues(alpha: palette.discMid.a * easeIn),
    );
    canvas.drawCircle(
      discOrigin + Offset(-baseRadius * 0.11, baseRadius * 0.11),
      baseRadius * 0.48 * (0.94 + 0.06 * easeIn),
      Paint()
        ..color = palette.discInner.withValues(
          alpha: palette.discInner.a * easeIn,
        ),
    );

    final leafPaint = Paint()
      ..color = palette.leafTint.withValues(alpha: palette.leafTint.a * easeIn)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    _drawLeafCluster(
      canvas,
      paint: leafPaint,
      origin: Offset(-size.width * 0.04, size.height * 0.80 - parallaxY * 0.5),
      scale: math.min(size.width, size.height) / 420.0,
      rotation: 0.40,
    );

    final starT = Curves.easeOutBack.transform(
      ((progress - 0.35) / 0.4).clamp(0.0, 1.0),
    );
    if (starT > 0.01) {
      final starPaint = Paint()
        ..color = palette.goldAccent.withValues(
          alpha: 0.78 * starT.clamp(0.0, 1.0),
        )
        ..style = PaintingStyle.fill;
      _drawFourPointStar(
        canvas,
        Offset(size.width * 0.84, size.height * 0.19 + parallaxY * 0.6),
        6.0 * starT.clamp(0.0, 1.15),
        starPaint,
      );
      _drawFourPointStar(
        canvas,
        Offset(size.width * 0.78, size.height * 0.23 + parallaxY * 0.6),
        3.5 * starT.clamp(0.0, 1.15),
        starPaint,
      );
    }
  }

  void _drawLeafCluster(
    Canvas canvas, {
    required Paint paint,
    required Offset origin,
    required double scale,
    required double rotation,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(rotation);
    canvas.scale(scale);

    const leaves = [
      (dx: 0.0, dy: 0.0, rot: -0.25, len: 112.0),
      (dx: 28.0, dy: -36.0, rot: 0.18, len: 92.0),
      (dx: -12.0, dy: -66.0, rot: -0.45, len: 74.0),
    ];
    for (final l in leaves) {
      canvas.save();
      canvas.translate(l.dx, l.dy);
      canvas.rotate(l.rot);
      final path = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-l.len * 0.28, -l.len * 0.45, 0, -l.len)
        ..quadraticBezierTo(l.len * 0.28, -l.len * 0.45, 0, 0)
        ..close();
      canvas.drawPath(path, paint);
      canvas.restore();
    }
    canvas.restore();
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant StudioAtmospherePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.scrollOffset != scrollOffset ||
      oldDelegate.palette != palette;
}

/// Editorial top navigation bar matching Home Screen's tracked VISTONE AI header layout.
class StudioHeaderBar extends StatelessWidget {
  final VistoneStudioPalette palette;
  final String title;
  final String eyebrow;
  final String backSemanticLabel;
  final VoidCallback onBack;
  final Widget? trailing;

  const StudioHeaderBar({
    super.key,
    required this.palette,
    required this.title,
    required this.eyebrow,
    required this.backSemanticLabel,
    required this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scaledFontSize = MediaQuery.textScalerOf(context).scale(14);

    return LayoutBuilder(
      builder: (context, constraints) {
        final shouldWrap = constraints.maxWidth < 330 || scaledFontSize > 16.0;

        final lockup = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              eyebrow,
              style: textTheme.labelMedium?.copyWith(
                color: palette.heroInk,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.8,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: textTheme.labelSmall?.copyWith(
                color: palette.mutedInk,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );

        if (shouldWrap) {
          return Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppIconButton(
                icon: LucideIcons.arrowLeft,
                semanticLabel: backSemanticLabel,
                onTap: onBack,
              ),
              lockup,
              if (trailing != null) trailing!,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AppIconButton(
              icon: LucideIcons.arrowLeft,
              semanticLabel: backSemanticLabel,
              onTap: onBack,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: lockup),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Flexible(flex: 0, child: trailing!),
            ],
          ],
        );
      },
    );
  }
}

/// Home-aligned curved warm gold underline accent for italic Playfair Display headlines.
class GoldBrushArc extends StatelessWidget {
  final Color color;
  final double progress;
  final double width;

  const GoldBrushArc({
    super.key,
    required this.color,
    this.progress = 1.0,
    this.width = 156,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, 10),
        painter: _GoldBrushArcPainter(color: color, progress: progress),
      ),
    );
  }
}

class _GoldBrushArcPainter extends CustomPainter {
  final Color color;
  final double progress;

  _GoldBrushArcPainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;

    final path = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.05,
        size.width,
        size.height * 0.56,
      );

    final metric = path.computeMetrics().first;
    final extracted = metric.extractPath(0, metric.length * progress);

    canvas.drawPath(
      extracted,
      Paint()
        ..color = color.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.6,
    );
  }

  @override
  bool shouldRepaint(covariant _GoldBrushArcPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// Subtle translucent eucalyptus corner leaves inside silk editorial cards.
class CardCornerLeavesPainter extends CustomPainter {
  final Color color;

  CardCornerLeavesPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.save();
    canvas.translate(-10, 48);
    canvas.rotate(0.65);
    _drawLeaf(canvas, paint, 82);
    canvas.translate(16, -24);
    canvas.rotate(0.32);
    _drawLeaf(canvas, paint, 62);
    canvas.restore();

    canvas.save();
    canvas.translate(size.width + 8, size.height - 22);
    canvas.rotate(-2.4);
    _drawLeaf(canvas, paint, 90);
    canvas.translate(14, -24);
    canvas.rotate(0.28);
    _drawLeaf(canvas, paint, 68);
    canvas.restore();
  }

  void _drawLeaf(Canvas canvas, Paint paint, double len) {
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-len * 0.28, -len * 0.45, 0, -len)
      ..quadraticBezierTo(len * 0.28, -len * 0.45, 0, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CardCornerLeavesPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Deep botanical emerald banner with flowing sage wave ribbons (Home bottom banner sibling).
class EmeraldWaveBannerCard extends StatelessWidget {
  final VistoneStudioPalette palette;
  final Animation<double>? progress;
  final bool reduceMotion;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const EmeraldWaveBannerCard({
    super.key,
    required this.palette,
    this.progress,
    this.reduceMotion = false,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.bannerStart, palette.bannerEnd],
        ),
        borderRadius: BorderRadius.circular(AppRadii.uploadCard),
        border: Border.all(
          color: AppColors.sage.withValues(alpha: 0.22),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.bannerStart.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.uploadCard),
        child: Stack(
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: progress == null
                    ? CustomPaint(
                        painter: _EmeraldWaveRibbonPainter(progress: 1.0),
                      )
                    : AnimatedBuilder(
                        animation: progress!,
                        builder: (context, _) => CustomPaint(
                          painter: _EmeraldWaveRibbonPainter(
                            progress: reduceMotion ? 1.0 : progress!.value,
                          ),
                        ),
                      ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _EmeraldWaveRibbonPainter extends CustomPainter {
  final double progress;

  _EmeraldWaveRibbonPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final slide = (1.0 - AppMotion.standard.transform(progress)) * 28.0;

    final ribbon1 = Path()
      ..moveTo(size.width * 0.48 + slide, size.height)
      ..quadraticBezierTo(
        size.width * 0.64,
        size.height * 0.42,
        size.width * 0.96,
        size.height * 0.08,
      )
      ..lineTo(size.width, size.height * 0.16)
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.56,
        size.width * 0.72 + slide,
        size.height,
      )
      ..close();

    canvas.drawPath(
      ribbon1,
      Paint()..color = AppColors.sage.withValues(alpha: 0.16),
    );

    final ribbon2 = Path()
      ..moveTo(size.width * 0.62 + slide, size.height)
      ..quadraticBezierTo(
        size.width * 0.76,
        size.height * 0.54,
        size.width,
        size.height * 0.34,
      )
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(
      ribbon2,
      Paint()..color = AppColors.sage.withValues(alpha: 0.11),
    );
  }

  @override
  bool shouldRepaint(covariant _EmeraldWaveRibbonPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Home-matched bottom editorial studio lockup ("● VISTONE AI · ON-DEVICE COLOUR STUDIO").
class StudioFooterLockup extends StatelessWidget {
  final VistoneStudioPalette palette;
  final String suffix;

  const StudioFooterLockup({
    super.key,
    required this.palette,
    this.suffix = 'ON-DEVICE COLOUR STUDIO',
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final statusStyle = textTheme.labelSmall?.copyWith(
      color: palette.heroInk,
      letterSpacing: 1.5,
      fontWeight: FontWeight.w600,
    );

    return Semantics(
      container: true,
      label: 'Vistone AI, $suffix',
      child: ExcludeSemantics(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.accentForest,
                shape: BoxShape.circle,
              ),
              child: const SizedBox(width: 7, height: 7),
            ),
            Text('VISTONE AI', style: statusStyle),
            Text('·', style: statusStyle),
            Text(suffix, style: statusStyle),
          ],
        ),
      ),
    );
  }
}

/// Choreographed entrance opacity + gentle glide helper respecting reduced-motion settings.
class StudioReveal extends StatelessWidget {
  final Animation<double> animation;
  final double start;
  final double end;
  final double slideY;
  final bool reduceMotion;
  final Widget child;

  const StudioReveal({
    super.key,
    required this.animation,
    required this.start,
    required this.end,
    required this.slideY,
    required this.reduceMotion,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (reduceMotion) return child;

    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final raw = ((animation.value - start) / (end - start)).clamp(0.0, 1.0);
        final eased = AppMotion.standard.transform(raw);
        return Opacity(
          opacity: eased,
          child: Transform.translate(
            offset: Offset(0, (1.0 - eased) * slideY),
            child: child,
          ),
        );
      },
    );
  }
}
