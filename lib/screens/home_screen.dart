import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/theme_provider.dart';
import '../widgets/design_system.dart';
import 'upload_bottom_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final ImagePickCallback? onPickImage;

  const HomeScreen({super.key, this.onPickImage});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  void _showUploadOptions(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => UploadBottomSheet(onPickImage: widget.onPickImage),
    );
  }

  void _showGuideBottomSheet(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _GuideBottomSheet(),
    );
  }

  void _showTipDialog(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
  }) {
    HapticFeedback.lightImpact();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.nightSurface : AppColors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadii.sheet),
          ),
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.nightLine : AppColors.line,
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Center(
                    child: Container(
                      height: 4,
                      width: 42,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.nightLine
                            : AppColors.lineStrong,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.sageBadgeDark
                              : AppColors.sageBadgeLight,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          color: isDark
                              ? AppColors.sageSoft
                              : AppColors.forestDeep,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Semantics(
                        container: true,
                        header: true,
                        child: Text(
                          title,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.nightText : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.nightMuted
                        : AppColors.textSecondary,
                    height: 1.5,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: AppPrimaryButton(
                    label: 'Understood',
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textScale = MediaQuery.textScalerOf(context).scale(14);
    final isHighScale = textScale > 19.0;

    // Canvas coordinate reference system: 853 x 1844
    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0C1E1B)
          : const Color(0xFFFAF7F2),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final viewportHeight = constraints.maxHeight;
              final minCanvasHeight = isHighScale
                  ? math.max(viewportHeight, 1080.0)
                  : math.max(viewportHeight, 760.0);
              final effectiveHeight = math.max(viewportHeight, minCanvasHeight);

              // Proportional coordinate scaling against the 853 x 1844 canvas
              final sx = width / 853.0;
              final sy = effectiveHeight / 1844.0;

              // Non-overlapping >=48dp top-right touch targets centered on artwork circles
              final hitSize = math.max(48.0, 60 * sx);
              final helpLeft = math.min(
                width - hitSize,
                (758 + 30) * sx - hitSize / 2,
              );
              final themeLeft = math.max(
                0.0,
                math.min(helpLeft - hitSize, (686 + 30) * sx - hitSize / 2),
              );
              final topControlsTop = math.max(
                0.0,
                (92 + 30) * sy - hitSize / 2,
              );

              // Color tokens matching user typography specification:
              final cBrand = isDark
                  ? AppColors.nightText
                  : const Color(0xFF1A1D1A);
              final cBrandSub = isDark
                  ? AppColors.nightMuted
                  : const Color(0xFF1A1D1A);
              final cDark = isDark
                  ? AppColors.nightText
                  : const Color(0xFF0C251C);
              final cCardTitle = isDark
                  ? AppColors.nightText
                  : const Color(0xFF222523);
              final cCardSub = isDark
                  ? AppColors.nightMuted
                  : const Color(0xFF5D615F);
              final cBody = isDark
                  ? AppColors.nightMuted
                  : const Color(0xFF424543);
              final cCardHead = isDark
                  ? AppColors.nightText
                  : const Color(0xFF133A2D);
              final cCardBody = isDark
                  ? AppColors.nightMuted
                  : const Color(0xFF555856);
              final cPrivacy = isDark
                  ? AppColors.sage
                  : const Color(0xFF1E5645);
              const cButtonText = Colors.white;
              final cFooter = isDark
                  ? const Color(0xFFB4BDB6)
                  : const Color(0xFF133A2D);
              final cFooterDot = isDark
                  ? AppColors.sage
                  : const Color(0xFF133A2D);

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: SizedBox(
                  width: width,
                  height: effectiveHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // 1. Base photographic artwork template spanning the full canvas
                      Positioned.fill(
                        child: ExcludeSemantics(
                          child: Image.asset(
                            isDark
                                ? 'assets/images/Dark Green Beauty App Interface.png'
                                : 'assets/images/Text-Free Sage Beauty App Interface.png',
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),

                      // 2. Top Header Brand Typography
                      Positioned(
                        left: 126 * sx,
                        top: 116 * sy,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'VISTONE AI',
                              style: GoogleFonts.inter(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 1.8,
                                color: cBrand,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Colour Studio',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w400,
                                letterSpacing: 0.2,
                                color: cBrandSub,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 3. Top-Right Theme Toggle Button (>= 48x48dp, keyboard focusable)
                      Positioned(
                        left: themeLeft,
                        top: topControlsTop,
                        width: hitSize,
                        height: hitSize,
                        child: _AccessibleOverlayControl(
                          semanticLabel: isDark
                              ? 'Switch to light theme'
                              : 'Switch to dark theme',
                          focusColor: isDark
                              ? AppColors.marigold
                              : AppColors.forestDeep,
                          borderRadius: AppRadii.pill,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            ref.read(themeProvider.notifier).toggleTheme();
                          },
                          child: isDark
                              ? Center(
                                  child: Container(
                                    width: math.max(32.0, 59 * sx),
                                    height: math.max(32.0, 59 * sx),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFF0F221E),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.9,
                                        ),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Icon(
                                      LucideIcons.sunMedium,
                                      color: Colors.white,
                                      size: math.max(16.0, 24 * sx),
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),

                      // 4. Top-Right Help Button (>= 48x48dp, keyboard focusable)
                      Positioned(
                        left: helpLeft,
                        top: topControlsTop,
                        width: hitSize,
                        height: hitSize,
                        child: _AccessibleOverlayControl(
                          semanticLabel: 'How Vistone sees colour guide',
                          focusColor: isDark
                              ? AppColors.marigold
                              : AppColors.forestDeep,
                          borderRadius: AppRadii.pill,
                          onTap: () => _showGuideBottomSheet(context),
                          child: const SizedBox.expand(),
                        ),
                      ),

                      // 5. Hero Headline + Subtitle Column
                      Positioned(
                        left: 48 * sx,
                        top: 232 * sy,
                        width: (isHighScale ? 500 : 430) * sx,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Semantics(
                              container: true,
                              header: true,
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Dress in your\n',
                                      style: GoogleFonts.playfairDisplay(
                                        fontSize: isHighScale ? 24 : 32,
                                        fontWeight: FontWeight.w600,
                                        height: 1.1,
                                        letterSpacing: -0.5,
                                        color: cDark,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'best light.',
                                      style: GoogleFonts.playfairDisplay(
                                        fontSize: isHighScale ? 24 : 32,
                                        fontWeight: FontWeight.w700,
                                        fontStyle: FontStyle.italic,
                                        height: 1.1,
                                        letterSpacing: -0.5,
                                        color: cDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: isHighScale ? 6 : 12 * sy),
                            Container(
                              padding: isDark
                                  ? const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 4,
                                    )
                                  : EdgeInsets.zero,
                              decoration: isDark
                                  ? BoxDecoration(
                                      color: const Color(
                                        0xFF0C1E1B,
                                      ).withValues(alpha: 0.72),
                                      borderRadius: BorderRadius.circular(8),
                                    )
                                  : null,
                              child: Text(
                                'A thoughtful read of your natural complexion, unlocking curated shades made to bring you forward.',
                                style: GoogleFonts.inter(
                                  fontSize: isHighScale ? 11 : 12.5,
                                  fontWeight: FontWeight.w400,
                                  height: 1.35,
                                  color: cBody,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 6. Main Card Content Area (Action Card)
                      Positioned(
                        left: 48 * sx,
                        right: 48 * sx,
                        top: 630 * sy,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Semantics(
                              container: true,
                              header: true,
                              child: Text(
                                'Start with a simple selfie',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: isHighScale ? 14 : 17,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                  color: cCardHead,
                                ),
                              ),
                            ),
                            SizedBox(height: 6 * sy),
                            Text(
                              'Natural light and your lovely, unedited face are all\nyou need for an accurate reading.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: isHighScale ? 10.5 : 12.5,
                                fontWeight: FontWeight.w400,
                                height: 1.28,
                                color: cCardBody,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Interactive "Choose a photo" Button (>= 48dp height, focusable, solid fill for contrast)
                      Positioned(
                        left: 105 * sx,
                        top: 753 * sy,
                        width: 642 * sx,
                        height: math.max(48.0, 86 * sy),
                        child: _AnimatedPillButton(
                          semanticLabel:
                              'Choose a photo from gallery or camera',
                          focusColor: isDark
                              ? AppColors.marigold
                              : AppColors.ink,
                          onTap: () => _showUploadOptions(context),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF133E32),
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                            ),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        LucideIcons.camera,
                                        color: cButtonText,
                                        size: 19,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Choose a photo',
                                        style: GoogleFonts.inter(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w500,
                                          color: cButtonText,
                                          letterSpacing: 0.3,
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

                      // "Processed privately on this device" note
                      Positioned(
                        left: 48 * sx,
                        right: 48 * sx,
                        top: (isHighScale ? 865 : 852) * sy,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.lock,
                                  color: cPrivacy,
                                  size: 13,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Processed privately on this device',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: 0.2,
                                    color: cPrivacy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // 8. Preparation Guide Section Header
                      Positioned(
                        left: 48 * sx,
                        top: (isDark ? 918 : 922) * sy,
                        child: Semantics(
                          container: true,
                          header: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    LucideIcons.lightbulb,
                                    color: cDark,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Preparation Guide',
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: isHighScale ? 18 : 22,
                                      fontWeight: FontWeight.w700,
                                      color: cDark,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'A clear selfie makes an accurate palette.',
                                style: GoogleFonts.inter(
                                  fontSize: isHighScale ? 10.5 : 12.5,
                                  fontWeight: FontWeight.w400,
                                  color: cBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // 9. Guide Card 1: Find gentle daylight
                      _GuideCardSlot(
                        left: 48 * sx,
                        top: (isDark ? 1062 : 1072) * sy,
                        width: 757 * sx,
                        sy: sy,
                        sx: sx,
                        title: 'Find gentle daylight',
                        description:
                            'Face a window with soft, natural morning or\nafternoon light. Avoid harsh overhead bulbs.',
                        semanticLabel:
                            'Guide: Find gentle daylight. Face a window with soft, natural morning or afternoon light.',
                        cCardTitle: cCardTitle,
                        cCardSub: cCardSub,
                        focusColor: isDark
                            ? AppColors.marigold
                            : AppColors.forestDeep,
                        compactScale: isHighScale,
                        onTap: () => _showTipDialog(
                          context,
                          title: 'Find Gentle Daylight',
                          description:
                              'Face a window with soft, natural morning or afternoon light. Direct sunlight creates harsh specular glare, while artificial yellow/blue bulbs shift skin undertones.',
                          icon: LucideIcons.sun,
                        ),
                      ),

                      // 10. Guide Card 2: Keep your face clear
                      _GuideCardSlot(
                        left: 48 * sx,
                        top: (isDark ? 1210 : 1218) * sy,
                        width: 757 * sx,
                        sy: sy,
                        sx: sx,
                        title: 'Keep your face clear',
                        description:
                            'Remove hats or heavy accessories and look\ndirectly into the camera with an even expression.',
                        semanticLabel:
                            'Guide: Keep your face clear. Remove hats or heavy accessories and look directly into the camera.',
                        cCardTitle: cCardTitle,
                        cCardSub: cCardSub,
                        focusColor: isDark
                            ? AppColors.marigold
                            : AppColors.forestDeep,
                        compactScale: isHighScale,
                        onTap: () => _showTipDialog(
                          context,
                          title: 'Keep Your Face Clear',
                          description:
                              'Tuck your hair behind your ears and remove hats, glasses, or heavy jewelry. Keep an unforced, neutral facial expression looking straight into the lens.',
                          icon: LucideIcons.scanFace,
                        ),
                      ),

                      // 11. Guide Card 3: Skip beauty filters
                      _GuideCardSlot(
                        left: 48 * sx,
                        top: (isDark ? 1356 : 1358) * sy,
                        width: 757 * sx,
                        sy: sy,
                        sx: sx,
                        title: 'Skip beauty filters',
                        description:
                            'Use an unedited, natural photo so the skin\npixel sampler measures your genuine undertone.',
                        semanticLabel:
                            'Guide: Skip beauty filters. Use an unedited, natural photo for accurate undertone measurement.',
                        cCardTitle: cCardTitle,
                        cCardSub: cCardSub,
                        focusColor: isDark
                            ? AppColors.marigold
                            : AppColors.forestDeep,
                        compactScale: isHighScale,
                        onTap: () => _showTipDialog(
                          context,
                          title: 'Skip Beauty Filters',
                          description:
                              'Camera beautifiers, smoothing algorithms, and colour saturation filters distort your natural undertone math. An unedited photo guarantees precision recommendations.',
                          icon: LucideIcons.wand2,
                        ),
                      ),

                      // 12. Bottom Card: "How Vistone sees colour" (opaque emerald text plate preserves >=7:1 contrast over wave)
                      Positioned(
                        left: 48 * sx,
                        top: 1540 * sy,
                        width: 757 * sx,
                        child: _AccessibleOverlayControl(
                          semanticLabel:
                              'How Vistone sees colour. A guide to Monk Scale AI, undertone math and styling.',
                          focusColor: AppColors.marigold,
                          borderRadius: AppRadii.uploadCard,
                          onTap: () => _showGuideBottomSheet(context),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8 * sy),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(width: (218 - 48) * sx),
                                  Expanded(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0E3529),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 4,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'How Vistone sees colour',
                                              style:
                                                  GoogleFonts.playfairDisplay(
                                                    fontSize: isHighScale
                                                        ? 14
                                                        : 17,
                                                    fontWeight: FontWeight.w600,
                                                    letterSpacing: 0.2,
                                                    color: Colors.white,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'A guide to Monk Scale AI, undertone math & styling.',
                                              style: GoogleFonts.inter(
                                                fontSize: isHighScale
                                                    ? 10
                                                    : 11.5,
                                                fontWeight: FontWeight.w400,
                                                height: 1.25,
                                                color: const Color(0xFFE2EBE5),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: (805 - 740) * sx),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // 13. Fixed Bottom Footer Status Line
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: math.max(
                          24.0,
                          MediaQuery.paddingOf(context).bottom + 12,
                        ),
                        child: Semantics(
                          container: true,
                          excludeSemantics: true,
                          label: 'Vistone AI, on-device inference engine',
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: cFooterDot,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    'VISTONE AI  •  ON-DEVICE INFERENCE ENGINE',
                                    style: GoogleFonts.inter(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 1.5,
                                      color: cFooter,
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
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AccessibleOverlayControl extends StatefulWidget {
  final String semanticLabel;
  final Color focusColor;
  final double borderRadius;
  final VoidCallback onTap;
  final Widget child;

  const _AccessibleOverlayControl({
    required this.semanticLabel,
    required this.focusColor,
    required this.borderRadius,
    required this.onTap,
    required this.child,
  });

  @override
  State<_AccessibleOverlayControl> createState() =>
      _AccessibleOverlayControlState();
}

class _AccessibleOverlayControlState extends State<_AccessibleOverlayControl> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (focused) => setState(() => _focused = focused),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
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
        onTap: widget.onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: _focused
                  ? Border.all(color: widget.focusColor, width: 2.5)
                  : null,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _GuideCardSlot extends StatelessWidget {
  final double left;
  final double top;
  final double width;
  final double sx;
  final double sy;
  final String title;
  final String description;
  final String semanticLabel;
  final Color cCardTitle;
  final Color cCardSub;
  final Color focusColor;
  final bool compactScale;
  final VoidCallback onTap;

  const _GuideCardSlot({
    required this.left,
    required this.top,
    required this.width,
    required this.sx,
    required this.sy,
    required this.title,
    required this.description,
    required this.semanticLabel,
    required this.cCardTitle,
    required this.cCardSub,
    required this.focusColor,
    required this.compactScale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      child: _AccessibleOverlayControl(
        semanticLabel: semanticLabel,
        focusColor: focusColor,
        borderRadius: AppRadii.md,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 4 * sy),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: (200 - 48) * sx),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: compactScale ? 11.5 : 13.5,
                          fontWeight: FontWeight.w500,
                          color: cCardTitle,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: GoogleFonts.inter(
                          fontSize: compactScale ? 9.5 : 10.5,
                          fontWeight: FontWeight.w400,
                          height: 1.25,
                          color: cCardSub,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: (805 - 755) * sx),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tactile button with animated scale feedback and full keyboard + screen-reader semantics.
class _AnimatedPillButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final String semanticLabel;
  final Color focusColor;

  const _AnimatedPillButton({
    required this.child,
    required this.onTap,
    required this.semanticLabel,
    required this.focusColor,
  });

  @override
  State<_AnimatedPillButton> createState() => _AnimatedPillButtonState();
}

class _AnimatedPillButtonState extends State<_AnimatedPillButton> {
  bool _isPressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (focused) => setState(() => _focused = focused),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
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
        onTap: widget.onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedScale(
            scale: (_isPressed && !reduceMotion) ? 0.97 : 1.0,
            duration: reduceMotion ? Duration.zero : AppMotion.micro,
            curve: Curves.easeOutCubic,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.pill),
                border: _focused
                    ? Border.all(color: widget.focusColor, width: 2.5)
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GUIDE BOTTOM SHEET WITH DRAG HANDLE
// ─────────────────────────────────────────────────────────────────────────────
class _GuideBottomSheet extends StatelessWidget {
  const _GuideBottomSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.nightSurface : AppColors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadii.sheet),
        ),
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.nightLine : AppColors.line,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              ExcludeSemantics(
                child: Center(
                  child: Container(
                    height: 4,
                    width: 42,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.nightLine
                          : AppColors.lineStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.sageBadgeDark
                            : AppColors.sageBadgeLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        LucideIcons.bookOpen,
                        size: 18,
                        color: isDark
                            ? AppColors.sageSoft
                            : AppColors.forestDeep,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Semantics(
                      container: true,
                      header: true,
                      child: Text(
                        'How Vistone Sees Colour',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.nightText : AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Text(
                'Personal colour is grounded in biological light reflectance. Rather than rigid seasonal rules, Vistone calculates your skin tone using three objective metrics:',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppColors.nightMuted
                      : AppColors.textSecondary,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 16),

              const _GuidePoint(
                number: '01',
                title: 'Harvard Monk Skin Tone Scale (MST 1–10)',
                description:
                    'An inclusive 10-tier skin spectrum that supersedes legacy 6-tone Fitzpatrick charts.',
              ),
              const SizedBox(height: 10),
              const _GuidePoint(
                number: '02',
                title: 'CIELAB Undertone Sampling',
                description:
                    'We isolate skin pixels across cheeks and forehead, filtering out highlights and shadows.',
              ),
              const SizedBox(height: 10),
              const _GuidePoint(
                number: '03',
                title: '100% On-Device Neural Processing',
                description:
                    'Your photo is analyzed entirely in memory and never stored or uploaded anywhere.',
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: AppPrimaryButton(
                  label: 'Explore full methodology',
                  icon: LucideIcons.arrowRight,
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push('/about');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidePoint extends StatelessWidget {
  final String number;
  final String title;
  final String description;

  const _GuidePoint({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: GoogleFonts.playfairDisplay(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.marigold : AppColors.forestDeep,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.nightMuted
                      : AppColors.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
