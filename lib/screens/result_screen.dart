import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/analysis_provider.dart';
import '../services/color_database.dart';
import '../widgets/color_swatch_card.dart';
import '../widgets/design_system.dart';
import '../widgets/monk_scale_slider.dart';

/// Editorial Colour Result studio screen matching Home Light Silk & Dark Botanical aesthetics.
class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final ScrollController _scrollController;
  bool _didStartMotion = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!_didStartMotion) {
      _didStartMotion = true;
      if (reduceMotion) {
        _entranceController.value = 1.0;
      } else {
        _entranceController.forward();
      }
    } else if (reduceMotion && _entranceController.isAnimating) {
      _entranceController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = VistoneStudioPalette.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final state = ref.watch(analysisProvider);
    final image = ref.watch(selectedImageProvider);

    if (state is! AnalysisSuccess) {
      return _ResultLoading(palette: palette);
    }

    final result = state.result;
    final seasonLabel = colorDatabase.getSeason(result.tone, result.undertone);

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
                                end: 0.35,
                                slideY: 8,
                                reduceMotion: reduceMotion,
                                child: StudioHeaderBar(
                                  palette: palette,
                                  eyebrow: 'YOUR COLOUR PROFILE',
                                  title: 'Monk Skin Tone Calibration',
                                  backSemanticLabel: 'Return home',
                                  onBack: () => context.go('/home'),
                                  trailing: AppIconButton(
                                    icon: LucideIcons.share2,
                                    semanticLabel: 'Share palette summary',
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      final seasonSuffix = seasonLabel != null
                                          ? ' · $seasonLabel'
                                          : '';
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Palette summary: Monk Tone ${result.tone} (${result.undertone}$seasonSuffix) · ${result.bestColors.length} signature shades ready.',
                                          ),
                                          duration: const Duration(seconds: 3),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 6,
                                      child: StudioReveal(
                                        animation: _entranceController,
                                        start: 0.08,
                                        end: 0.60,
                                        slideY: 16,
                                        reduceMotion: reduceMotion,
                                        child: _ResultMasterCard(
                                          palette: palette,
                                          progress: _entranceController,
                                          reduceMotion: reduceMotion,
                                          image: image,
                                          tone: result.tone,
                                          undertone: result.undertone,
                                          seasonLabel: seasonLabel,
                                          monkColors: result.monkColors,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xxl),
                                    Expanded(
                                      flex: 5,
                                      child: Column(
                                        children: [
                                          StudioReveal(
                                            animation: _entranceController,
                                            start: 0.16,
                                            end: 0.68,
                                            slideY: 14,
                                            reduceMotion: reduceMotion,
                                            child: _MetricsRow(
                                              palette: palette,
                                              toneConfidence:
                                                  result.toneConfidence,
                                              undertoneConfidence:
                                                  result.utConfidence,
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.lg),
                                          StudioReveal(
                                            animation: _entranceController,
                                            start: 0.24,
                                            end: 0.78,
                                            slideY: 14,
                                            reduceMotion: reduceMotion,
                                            child: _UndertoneAdvisory(
                                              palette: palette,
                                              undertone: result.undertone,
                                              seasonLabel: seasonLabel,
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
                                  start: 0.08,
                                  end: 0.60,
                                  slideY: 16,
                                  reduceMotion: reduceMotion,
                                  child: _ResultMasterCard(
                                    palette: palette,
                                    progress: _entranceController,
                                    reduceMotion: reduceMotion,
                                    image: image,
                                    tone: result.tone,
                                    undertone: result.undertone,
                                    seasonLabel: seasonLabel,
                                    monkColors: result.monkColors,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                StudioReveal(
                                  animation: _entranceController,
                                  start: 0.18,
                                  end: 0.72,
                                  slideY: 14,
                                  reduceMotion: reduceMotion,
                                  child: _MetricsRow(
                                    palette: palette,
                                    toneConfidence: result.toneConfidence,
                                    undertoneConfidence: result.utConfidence,
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.lg),
                              StudioReveal(
                                animation: _entranceController,
                                start: 0.24,
                                end: 0.80,
                                slideY: 14,
                                reduceMotion: reduceMotion,
                                child: MonkScaleSlider(
                                  monkColors: result.monkColors,
                                  detectedTone: result.tone,
                                ),
                              ),
                              if (!isWide) ...[
                                const SizedBox(height: AppSpacing.lg),
                                StudioReveal(
                                  animation: _entranceController,
                                  start: 0.30,
                                  end: 0.86,
                                  slideY: 12,
                                  reduceMotion: reduceMotion,
                                  child: _UndertoneAdvisory(
                                    palette: palette,
                                    undertone: result.undertone,
                                    seasonLabel: seasonLabel,
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.section),
                              StudioReveal(
                                animation: _entranceController,
                                start: 0.36,
                                end: 0.92,
                                slideY: 14,
                                reduceMotion: reduceMotion,
                                child: _SwatchesGroup(
                                  palette: palette,
                                  title: 'Shades to Reach For',
                                  subtitle:
                                      'Wear near your face to brighten your natural complexion.',
                                  label: 'SIGNATURE HARMONIES',
                                  icon: LucideIcons.sparkles,
                                  swatches: result.bestColors,
                                  undertone: result.undertone,
                                  isAvoid: false,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.section),
                              StudioReveal(
                                animation: _entranceController,
                                start: 0.44,
                                end: 0.98,
                                slideY: 14,
                                reduceMotion: reduceMotion,
                                child: _SwatchesGroup(
                                  palette: palette,
                                  title: 'Shades to Pause On',
                                  subtitle:
                                      'Can compete with your undertone. Wear as trousers or accessories instead.',
                                  label: 'STYLE AWAY FROM FACE',
                                  icon: LucideIcons.minusCircle,
                                  swatches: result.avoidColors,
                                  undertone: result.undertone,
                                  isAvoid: true,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.section),
                              StudioReveal(
                                animation: _entranceController,
                                start: 0.52,
                                end: 1.0,
                                slideY: 12,
                                reduceMotion: reduceMotion,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: AppPrimaryButton(
                                        label: 'Analyse another photo',
                                        icon: LucideIcons.refreshCw,
                                        trailingIcon: LucideIcons.arrowRight,
                                        onPressed: () {
                                          ref
                                              .read(analysisProvider.notifier)
                                              .reset();
                                          context.go('/home');
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      'Your personal colouring is unique. Use this palette as your creative playground.',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: palette.bodyInk),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    StudioFooterLockup(palette: palette),
                                  ],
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

class _ResultLoading extends StatelessWidget {
  final VistoneStudioPalette palette;

  const _ResultLoading({required this.palette});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: palette.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          StudioAtmosphereBackground(palette: palette),
          Center(
            child: Semantics(
              container: true,
              liveRegion: true,
              excludeSemantics: true,
              label: 'Preparing your color profile',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    value: reduceMotion ? 0.65 : null,
                    color: palette.accentForest,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Preparing your color profile...',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: palette.heroInk),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultMasterCard extends StatelessWidget {
  final VistoneStudioPalette palette;
  final Animation<double> progress;
  final bool reduceMotion;
  final File? image;
  final int tone;
  final String undertone;
  final String? seasonLabel;
  final List<String> monkColors;

  const _ResultMasterCard({
    required this.palette,
    required this.progress,
    required this.reduceMotion,
    required this.image,
    required this.tone,
    required this.undertone,
    required this.seasonLabel,
    required this.monkColors,
  });

  Color _toneColor() {
    if (tone >= 1 && tone <= monkColors.length) {
      final hex = monkColors[tone - 1].replaceAll('#', '').padLeft(6, '0');
      return Color(int.parse('FF$hex', radix: 16));
    }
    return AppColors.marigold;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isHighScale = MediaQuery.textScalerOf(context).scale(14) > 19.0;
    final minPortraitHeight = isHighScale ? 255.0 : 200.0;
    final toneColor = _toneColor();
    final onToneColor = toneColor.computeLuminance() > 0.1791
        ? Colors.black
        : AppColors.textInverse;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.bannerStart, palette.bannerEnd],
        ),
        borderRadius: BorderRadius.circular(AppRadii.uploadCard),
        border: Border.all(color: AppColors.sage.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: palette.bannerStart.withValues(alpha: 0.30),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.uploadCard),
        child: Column(
          children: [
            // Selfie crop header with smooth botanical emerald gradient scrim (grows safely with text scale)
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (screenHeight * 0.27).clamp(
                  minPortraitHeight,
                  320.0,
                ),
              ),
              child: IntrinsicHeight(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (image != null)
                      Image.file(
                        image!,
                        fit: BoxFit.cover,
                        semanticLabel: 'Analyzed selfie portrait',
                        errorBuilder: (_, __, ___) => ColoredBox(
                          color: AppColors.sageSoft.withValues(alpha: 0.25),
                        ),
                      )
                    else
                      ColoredBox(
                        color: AppColors.sageSoft.withValues(alpha: 0.25),
                      ),
                    ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              palette.bannerStart.withValues(alpha: 0.96),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        16,
                        AppSpacing.xl,
                        16,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: Alignment.topLeft,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.emeraldBannerStart.withValues(
                                  alpha: 0.92,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                                border: Border.all(
                                  color: AppColors.textInverse.withValues(
                                    alpha: 0.28,
                                  ),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 6,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const ExcludeSemantics(
                                      child: Icon(
                                        LucideIcons.badgeCheck,
                                        size: 14,
                                        color: AppColors.marigold,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'ANALYSIS VERIFIED',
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
                          const SizedBox(height: AppSpacing.xl),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Semantics(
                                container: true,
                                header: true,
                                child: Text(
                                  'Your Natural Palette',
                                  style: textTheme.displaySmall?.copyWith(
                                    color: AppColors.textInverse,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              AnimatedBuilder(
                                animation: progress,
                                builder: (context, _) {
                                  final raw = reduceMotion
                                      ? 1.0
                                      : ((progress.value - 0.16) / 0.44).clamp(
                                          0.0,
                                          1.0,
                                        );
                                  return GoldBrushArc(
                                    color: AppColors.marigold,
                                    progress: AppMotion.emphasized.transform(
                                      raw,
                                    ),
                                    width: 148,
                                  );
                                },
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

            // Lower botanical emerald spotlight with flowing waves
            EmeraldWaveBannerCard(
              palette: palette,
              progress: progress,
              reduceMotion: reduceMotion,
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Semantics(
                    container: true,
                    label: 'Detected Monk Skin Tone $tone',
                    child: ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: toneColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.textInverse.withValues(
                              alpha: 0.35,
                            ),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: toneColor.withValues(alpha: 0.45),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 68,
                            minHeight: 68,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'MST',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: onToneColor,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '$tone'.padLeft(2, '0'),
                                  style: textTheme.headlineMedium?.copyWith(
                                    color: onToneColor,
                                    fontWeight: FontWeight.w800,
                                    height: 1.05,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.sm,
                          runSpacing: 4,
                          children: [
                            Semantics(
                              container: true,
                              header: true,
                              child: Text(
                                '$undertone Undertone',
                                style: textTheme.titleLarge?.copyWith(
                                  color: palette.onBannerText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (seasonLabel != null)
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.textInverse.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.pill,
                                  ),
                                  border: Border.all(
                                    color: AppColors.textInverse.withValues(
                                      alpha: 0.22,
                                    ),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  child: Text(
                                    seasonLabel!,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: palette.onBannerText,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Harmonized with your biological light reflection and depth.',
                          style: textTheme.bodySmall?.copyWith(
                            color: palette.onBannerMuted,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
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

class _MetricsRow extends StatelessWidget {
  final VistoneStudioPalette palette;
  final double toneConfidence;
  final double undertoneConfidence;

  const _MetricsRow({
    required this.palette,
    required this.toneConfidence,
    required this.undertoneConfidence,
  });

  @override
  Widget build(BuildContext context) {
    final isHighScale = MediaQuery.textScalerOf(context).scale(14) > 20.0;

    final firstMetric = _MetricItem(
      palette: palette,
      label: 'TONE ACCURACY',
      value: '${(toneConfidence.clamp(0, 1) * 100).round()}%',
      sub: 'Monk Scale Match',
    );

    final secondMetric = _MetricItem(
      palette: palette,
      label: 'UNDERTONE PURITY',
      value: '${(undertoneConfidence.clamp(0, 1) * 100).round()}%',
      sub: 'Melanin Hue Balance',
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.cardFill,
        borderRadius: BorderRadius.circular(AppRadii.uploadCard),
        border: Border.all(color: palette.cardBorder),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadow,
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        child: isHighScale
            ? Column(
                children: [
                  firstMetric,
                  const SizedBox(height: AppSpacing.md),
                  Divider(height: 1, color: palette.dividerColor),
                  const SizedBox(height: AppSpacing.md),
                  secondMetric,
                ],
              )
            : IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(child: firstMetric),
                    Container(
                      width: 1,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      color: palette.dividerColor,
                    ),
                    Expanded(child: secondMetric),
                  ],
                ),
              ),
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final VistoneStudioPalette palette;
  final String label;
  final String value;
  final String sub;

  const _MetricItem({
    required this.palette,
    required this.label,
    required this.value,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: textTheme.headlineMedium?.copyWith(
              color: palette.heroInk,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.labelSmall?.copyWith(
              color: palette.mutedInk,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: palette.bodyInk),
          ),
        ],
      ),
    );
  }
}

class _UndertoneAdvisory extends StatelessWidget {
  final VistoneStudioPalette palette;
  final String undertone;
  final String? seasonLabel;

  const _UndertoneAdvisory({
    required this.palette,
    required this.undertone,
    required this.seasonLabel,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final seasonPhrase = seasonLabel != null
        ? ' Your curated $seasonLabel palette prioritizes'
        : ' Your palette prioritizes';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.cardFill,
        borderRadius: BorderRadius.circular(AppRadii.uploadCard),
        border: Border.all(color: palette.cardBorder),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadow,
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.badgeFill,
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: Icon(
                      LucideIcons.palette,
                      size: 22,
                      color: palette.badgeForeground,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    container: true,
                    header: true,
                    child: Text(
                      'What this means for styling',
                      style: textTheme.titleMedium?.copyWith(
                        color: palette.heroInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your $undertone undertone harmonizes best with shades matching your color temperature.$seasonPhrase colors that elevate clarity around your face—tap any swatch to preview.',
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.bodyInk,
                      height: 1.45,
                    ),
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

class _SwatchesGroup extends StatelessWidget {
  final VistoneStudioPalette palette;
  final String title;
  final String subtitle;
  final String label;
  final IconData icon;
  final List swatches;
  final String undertone;
  final bool isAvoid;

  const _SwatchesGroup({
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.label,
    required this.icon,
    required this.swatches,
    required this.undertone,
    required this.isAvoid,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(14);
    final railHeight = math.max(206.0, 148.0 + textScale * 5.2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: palette.mutedInk),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: palette.mutedInk,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          container: true,
          header: true,
          child: Text(
            title,
            style: textTheme.displaySmall?.copyWith(
              color: palette.heroInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: textTheme.bodySmall?.copyWith(color: palette.bodyInk),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: railHeight,
          child: ListView.separated(
            padding: const EdgeInsets.only(right: 6),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: swatches.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final swatch = swatches[index];
              return ColorSwatchCard(
                swatch: swatch,
                isAvoid: isAvoid,
                onTap: () => context.push(
                  '/color-preview',
                  extra: {
                    'swatch': swatch,
                    'isAvoid': isAvoid,
                    'undertone': undertone,
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
