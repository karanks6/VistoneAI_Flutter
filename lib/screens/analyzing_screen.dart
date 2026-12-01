import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/analysis_provider.dart';
import '../widgets/design_system.dart';

/// Biometric scan and Monk Tone classification studio screen aligned with Home aesthetics.
class AnalyzingScreen extends ConsumerStatefulWidget {
  const AnalyzingScreen({super.key});

  @override
  ConsumerState<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends ConsumerState<AnalyzingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _scanController;
  late final AnimationController _entranceController;
  late final ScrollController _scrollController;
  bool _didConfigureMotion = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (!_didConfigureMotion) {
      _didConfigureMotion = true;
      if (reduceMotion) {
        _entranceController.value = 1.0;
        _scanController.value = 0.5;
      } else {
        _entranceController.forward();
        _scanController.repeat(reverse: true);
      }
    } else if (reduceMotion) {
      if (_scanController.isAnimating) {
        _scanController.stop();
        _scanController.value = 0.5;
      }
      if (_entranceController.isAnimating) {
        _entranceController.value = 1.0;
      }
    }
  }

  @override
  void dispose() {
    _scanController.dispose();
    _entranceController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  int _indexFor(String stage) {
    const stages = [
      'Detecting face landmarks...',
      'Correcting lighting...',
      'Sampling skin pixels...',
      'Classifying skin tone...',
    ];
    final idx = stages.indexOf(stage);
    return idx >= 0 ? idx : 0;
  }

  void _showError(String message) {
    final palette = VistoneStudioPalette.of(context);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        backgroundColor: palette.cardFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.uploadCard),
          side: BorderSide(color: palette.cardBorder),
        ),
        title: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.badgeFill,
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  LucideIcons.alertCircle,
                  color: palette.badgeForeground,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Could not complete analysis',
                style: Theme.of(dialogContext).textTheme.headlineMedium
                    ?.copyWith(
                      color: palette.heroInk,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
            color: palette.bodyInk,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: palette.badgeForeground,
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go('/home');
            },
            child: const Text('Try Another Photo'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = VistoneStudioPalette.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final state = ref.watch(analysisProvider);
    final image = ref.watch(selectedImageProvider);
    final stage = state is AnalysisLoading
        ? state.stage
        : 'Initiating neural analysis...';
    final stageIndex = _indexFor(stage);

    ref.listen<AnalysisState>(analysisProvider, (previous, next) {
      if (!mounted) return;
      if (next is AnalysisSuccess) {
        context.go('/result');
      } else if (next is AnalysisError) {
        _showError(next.message);
      }
    });

    return Scaffold(
      backgroundColor: palette.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          StudioAtmosphereBackground(
            palette: palette,
            progress: _entranceController,
            scrollController: _scrollController,
            reduceMotion: reduceMotion,
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 680;
                final maxWidth = isWide ? 860.0 : 540.0;
                final horizontalPadding = isWide
                    ? AppSpacing.xxxl
                    : AppSpacing.xl;

                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            AppSpacing.md,
                            horizontalPadding,
                            AppSpacing.xxxl,
                          ),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              StudioReveal(
                                animation: _entranceController,
                                start: 0.0,
                                end: 0.40,
                                slideY: 8,
                                reduceMotion: reduceMotion,
                                child: StudioHeaderBar(
                                  palette: palette,
                                  eyebrow: 'VISTONE AI',
                                  title: 'Reading your palette',
                                  backSemanticLabel: 'Cancel and return home',
                                  onBack: () => context.go('/home'),
                                  trailing: _ActiveScanPill(palette: palette),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              StudioReveal(
                                animation: _entranceController,
                                start: 0.08,
                                end: 0.56,
                                slideY: 12,
                                reduceMotion: reduceMotion,
                                child: _AnalyzingHeadlineBlock(
                                  palette: palette,
                                  stage: stage,
                                  progress: _entranceController,
                                  reduceMotion: reduceMotion,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: StudioReveal(
                                        animation: _entranceController,
                                        start: 0.16,
                                        end: 0.72,
                                        slideY: 14,
                                        reduceMotion: reduceMotion,
                                        child: _PortraitScannerView(
                                          palette: palette,
                                          controller: _scanController,
                                          image: image,
                                          reduceMotion: reduceMotion,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xxl),
                                    Expanded(
                                      flex: 6,
                                      child: Column(
                                        children: [
                                          StudioReveal(
                                            animation: _entranceController,
                                            start: 0.24,
                                            end: 0.85,
                                            slideY: 14,
                                            reduceMotion: reduceMotion,
                                            child: _CalibrationStepsCard(
                                              palette: palette,
                                              activeIndex: stageIndex,
                                              reduceMotion: reduceMotion,
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.lg),
                                          StudioReveal(
                                            animation: _entranceController,
                                            start: 0.36,
                                            end: 0.98,
                                            slideY: 12,
                                            reduceMotion: reduceMotion,
                                            child: _OfflinePrivacyBanner(
                                              palette: palette,
                                              progress: _entranceController,
                                              reduceMotion: reduceMotion,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                StudioReveal(
                                  animation: _entranceController,
                                  start: 0.16,
                                  end: 0.72,
                                  slideY: 14,
                                  reduceMotion: reduceMotion,
                                  child: _PortraitScannerView(
                                    palette: palette,
                                    controller: _scanController,
                                    image: image,
                                    reduceMotion: reduceMotion,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xl),
                                StudioReveal(
                                  animation: _entranceController,
                                  start: 0.26,
                                  end: 0.88,
                                  slideY: 14,
                                  reduceMotion: reduceMotion,
                                  child: _CalibrationStepsCard(
                                    palette: palette,
                                    activeIndex: stageIndex,
                                    reduceMotion: reduceMotion,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                StudioReveal(
                                  animation: _entranceController,
                                  start: 0.38,
                                  end: 1.0,
                                  slideY: 12,
                                  reduceMotion: reduceMotion,
                                  child: _OfflinePrivacyBanner(
                                    palette: palette,
                                    progress: _entranceController,
                                    reduceMotion: reduceMotion,
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.xxl),
                              Center(
                                child: StudioFooterLockup(
                                  palette: palette,
                                  suffix: 'ON-DEVICE INFERENCE ENGINE',
                                ),
                              ),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveScanPill extends StatelessWidget {
  final VistoneStudioPalette palette;

  const _ActiveScanPill({required this.palette});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label: 'Analysis active',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.badgeFill,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: palette.accentForest.withValues(alpha: 0.35),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.badgeForeground,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox(width: 7, height: 7),
                ),
                const SizedBox(width: 6),
                Text(
                  'ACTIVE',
                  style: textTheme.labelSmall?.copyWith(
                    color: palette.badgeForeground,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnalyzingHeadlineBlock extends StatelessWidget {
  final VistoneStudioPalette palette;
  final String stage;
  final Animation<double> progress;
  final bool reduceMotion;

  const _AnalyzingHeadlineBlock({
    required this.palette,
    required this.stage,
    required this.progress,
    required this.reduceMotion,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final boldText = MediaQuery.boldTextOf(context);
    final leadWeight = boldText ? FontWeight.w700 : FontWeight.w600;
    final emphasisWeight = boldText ? FontWeight.w800 : FontWeight.w700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          header: true,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Calibrating your\n',
                  style: textTheme.displaySmall?.copyWith(
                    fontWeight: leadWeight,
                    height: 1.1,
                    color: palette.heroInk,
                  ),
                ),
                TextSpan(
                  text: 'natural light.',
                  style: textTheme.displaySmall?.copyWith(
                    fontWeight: emphasisWeight,
                    fontStyle: FontStyle.italic,
                    height: 1.1,
                    color: palette.heroInk,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        AnimatedBuilder(
          animation: progress,
          builder: (context, _) {
            final raw = reduceMotion
                ? 1.0
                : ((progress.value - 0.16) / 0.44).clamp(0.0, 1.0);
            return GoldBrushArc(
              color: palette.goldAccent,
              progress: AppMotion.emphasized.transform(raw),
              width: 142,
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        AnimatedSwitcher(
          duration: reduceMotion ? Duration.zero : AppMotion.routeTransition,
          switchInCurve: AppMotion.standard,
          layoutBuilder: (currentChild, previousChildren) => Stack(
            alignment: Alignment.centerLeft,
            children: [
              ...previousChildren,
              if (currentChild != null) currentChild,
            ],
          ),
          child: Column(
            key: ValueKey(stage),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                container: true,
                liveRegion: true,
                child: Text(
                  stage,
                  style: textTheme.titleMedium?.copyWith(
                    color: palette.heroInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Mapping 468 facial landmark coordinates and sampling 10,000+ skin pixels.',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.bodyInk,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PortraitScannerView extends StatelessWidget {
  final VistoneStudioPalette palette;
  final Animation<double> controller;
  final File? image;
  final bool reduceMotion;

  const _PortraitScannerView({
    required this.palette,
    required this.controller,
    required this.image,
    required this.reduceMotion,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'Portrait facial mesh scanner preview',
      child: AspectRatio(
        aspectRatio: 0.96,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.bannerStart,
            borderRadius: BorderRadius.circular(AppRadii.uploadCard),
            border: Border.all(color: palette.cardBorder, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: palette.bannerStart.withValues(alpha: 0.25),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.uploadCard),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (image != null)
                  Image.file(
                    image!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        ColoredBox(color: palette.badgeFill),
                  )
                else
                  ColoredBox(
                    color: palette.badgeFill,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ExcludeSemantics(
                          child: CustomPaint(
                            painter: CardCornerLeavesPainter(
                              color: palette.leafTint,
                            ),
                          ),
                        ),
                        Center(
                          child: Icon(
                            LucideIcons.user,
                            size: 80,
                            color: palette.badgeForeground.withValues(
                              alpha: 0.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Botanical emerald vignette
                ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.emeraldBannerStart.withValues(alpha: 0.14),
                          AppColors.emeraldBannerStart.withValues(alpha: 0.58),
                        ],
                      ),
                    ),
                  ),
                ),

                const Positioned.fill(
                  child: ExcludeSemantics(child: _ScanBrackets()),
                ),

                // Gold & botanical emerald precision scan sweep (paused smoothly on reduceMotion)
                ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: controller,
                    builder: (context, _) {
                      final scanPos = reduceMotion ? 0.5 : controller.value;
                      return Align(
                        alignment: Alignment(0, -0.88 + scanPos * 1.76),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  AppColors.marigold.withValues(alpha: 0.92),
                                  AppColors.sage,
                                  AppColors.marigold.withValues(alpha: 0.92),
                                  Colors.transparent,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.marigold.withValues(
                                    alpha: 0.65,
                                  ),
                                  blurRadius: 16,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const SizedBox(
                              height: 3,
                              width: double.infinity,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Floating scanner badge
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.emeraldBannerStart.withValues(
                          alpha: 0.88,
                        ),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(
                          color: AppColors.textInverse.withValues(alpha: 0.24),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const ExcludeSemantics(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.marigold,
                                  shape: BoxShape.circle,
                                ),
                                child: SizedBox(width: 7, height: 7),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'FACIAL MESH SCANNER',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.textInverse,
                                  letterSpacing: 1.1,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanBrackets extends StatelessWidget {
  const _ScanBrackets();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(22),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: _BracketCorner(rotation: 0),
          ),
          Align(
            alignment: Alignment.topRight,
            child: _BracketCorner(rotation: 1),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: _BracketCorner(rotation: 2),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: _BracketCorner(rotation: 3),
          ),
        ],
      ),
    );
  }
}

class _BracketCorner extends StatelessWidget {
  final int rotation;

  const _BracketCorner({required this.rotation});

  @override
  Widget build(BuildContext context) {
    return RotatedBox(
      quarterTurns: rotation,
      child: const DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.textInverse, width: 2.2),
            left: BorderSide(color: AppColors.textInverse, width: 2.2),
          ),
        ),
        child: SizedBox(height: 24, width: 24),
      ),
    );
  }
}

class _CalibrationStepsCard extends StatelessWidget {
  final VistoneStudioPalette palette;
  final int activeIndex;
  final bool reduceMotion;

  const _CalibrationStepsCard({
    required this.palette,
    required this.activeIndex,
    required this.reduceMotion,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isHighScale = MediaQuery.textScalerOf(context).scale(14) > 19.0;
    final circleSize = isHighScale ? 44.0 : 34.0;
    const steps = [
      ('Face Landmark Mesh', 'Locating forehead, cheeks & chin'),
      ('Lighting Calibration', 'Normalizing ambient color casts'),
      ('Skin Tone Sampling', 'Extracting median CIELAB pixels'),
      ('Monk Palette Synthesis', 'Generating tailored harmony swatches'),
    ];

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
                children: List.generate(steps.length, (index) {
                  final done = index < activeIndex;
                  final active = index == activeIndex;
                  final item = steps[index];

                  final badgeFill = done
                      ? (palette.isDark ? palette.badgeFill : AppColors.success)
                      : active
                      ? palette.bannerEnd
                      : palette.badgeFill;

                  final badgeIconColor = done
                      ? (palette.isDark
                            ? palette.badgeForeground
                            : AppColors.textInverse)
                      : palette.badgeForeground;

                  return Semantics(
                    container: true,
                    label:
                        '${item.$1}, ${item.$2}, ${done ? "Complete" : (active ? "Analyzing" : "Pending")}',
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: index == steps.length - 1 ? 0 : AppSpacing.md,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          ExcludeSemantics(
                            child: AnimatedContainer(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : AppMotion.routeTransition,
                              width: circleSize,
                              height: circleSize,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: badgeFill,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: active
                                      ? palette.accentForest
                                      : palette.cardBorder,
                                  width: active ? 1.5 : 1.0,
                                ),
                              ),
                              child: done
                                  ? Icon(
                                      LucideIcons.check,
                                      size: 16,
                                      color: badgeIconColor,
                                    )
                                  : active
                                  ? SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        value: reduceMotion ? 0.65 : null,
                                        strokeWidth: 2.0,
                                        color: AppColors.textInverse,
                                      ),
                                    )
                                  : Text(
                                      '${index + 1}',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: palette.badgeForeground,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.$1,
                                  style: textTheme.titleSmall?.copyWith(
                                    color: palette.heroInk,
                                    fontWeight: active || done
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.$2,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: palette.bodyInk,
                                  ),
                                ),
                                if (isHighScale && (done || active)) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  _StageStatusBadge(
                                    label: done ? 'COMPLETE' : 'ANALYZING',
                                    fill: done
                                        ? palette.badgeFill
                                        : palette.bannerEnd,
                                    foreground: done
                                        ? palette.badgeForeground
                                        : AppColors.textInverse,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (!isHighScale && done) ...[
                            const SizedBox(width: AppSpacing.sm),
                            _StageStatusBadge(
                              label: 'COMPLETE',
                              fill: palette.badgeFill,
                              foreground: palette.badgeForeground,
                            ),
                          ] else if (!isHighScale && active) ...[
                            const SizedBox(width: AppSpacing.sm),
                            _StageStatusBadge(
                              label: 'ANALYZING',
                              fill: palette.bannerEnd,
                              foreground: AppColors.textInverse,
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageStatusBadge extends StatelessWidget {
  final String label;
  final Color fill;
  final Color foreground;

  const _StageStatusBadge({
    required this.label,
    required this.fill,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _OfflinePrivacyBanner extends StatelessWidget {
  final VistoneStudioPalette palette;
  final Animation<double> progress;
  final bool reduceMotion;

  const _OfflinePrivacyBanner({
    required this.palette,
    required this.progress,
    required this.reduceMotion,
  });

  @override
  Widget build(BuildContext context) {
    return EmeraldWaveBannerCard(
      palette: palette,
      progress: progress,
      reduceMotion: reduceMotion,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(LucideIcons.lock, size: 18, color: AppColors.marigold),
          const SizedBox(width: AppSpacing.md),
          Container(
            width: 1,
            height: 22,
            color: AppColors.textInverse.withValues(alpha: 0.24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Offline processing: No biometric data or imagery leaves your device.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: palette.onBannerText,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
