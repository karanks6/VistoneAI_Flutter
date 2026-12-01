import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:vistone_app/widgets/botanical_background.dart';
import 'package:vistone_app/widgets/buttons.dart';
import 'package:vistone_app/widgets/confidence_bar.dart';
import 'package:vistone_app/widgets/design_system.dart';

ThemeData _testTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final displayColor = isDark ? AppColors.nightText : AppColors.ink;
  final bodyColor = isDark ? AppColors.nightMuted : AppColors.textSecondary;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: isDark ? AppColors.night : AppColors.canvas,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: isDark ? AppColors.sage : AppColors.forest,
      onPrimary: isDark ? AppColors.ink : AppColors.textInverse,
      secondary: isDark ? const Color(0xFFE58C72) : const Color(0xFFB34D32),
      onSecondary: isDark ? AppColors.ink : AppColors.textInverse,
      error: AppColors.error,
      onError: AppColors.textInverse,
      surface: isDark ? AppColors.nightSurface : AppColors.surface,
      onSurface: displayColor,
    ),
    extensions: [isDark ? VistoneThemeTokens.dark : VistoneThemeTokens.light],
    textTheme: TextTheme(
      headlineMedium: TextStyle(fontSize: 24, color: displayColor),
      titleLarge: TextStyle(fontSize: 18, color: displayColor),
      titleMedium: TextStyle(fontSize: 15, color: displayColor),
      titleSmall: TextStyle(fontSize: 13, color: displayColor),
      bodyLarge: TextStyle(fontSize: 15, color: bodyColor),
      bodyMedium: TextStyle(fontSize: 13.5, color: bodyColor),
      bodySmall: TextStyle(fontSize: 12, color: bodyColor),
      labelLarge: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: bodyColor,
      ),
      labelMedium: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: bodyColor,
      ),
      labelSmall: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: bodyColor,
      ),
    ),
  );
}

void main() {
  group('Theme & Design Tokens', () {
    test(
      'AppColors, AppSpacing, AppRadii, AppMotion, and AppShadows constants',
      () {
        expect(AppSpacing.section, equals(44));
        expect(AppRadii.uploadCard, equals(24));
        expect(AppMotion.micro, equals(const Duration(milliseconds: 120)));
        expect(AppShadows.card, hasLength(1));
        expect(AppShadows.cardActive, hasLength(1));
        expect(AppShadows.raisedAction, hasLength(1));
      },
    );

    test('VistoneThemeTokens copyWith and lerp interpolate cleanly', () {
      const light = VistoneThemeTokens.light;
      const dark = VistoneThemeTokens.dark;

      final copied = light.copyWith(accentGold: AppColors.marigold);
      expect(copied.accentGold, equals(AppColors.marigold));
      expect(copied.studioCanvas, equals(light.studioCanvas));

      final mid = light.lerp(dark, 0.5);
      expect(mid.studioCanvas, isNot(equals(light.studioCanvas)));
      expect(light.lerp(null, 0.5), equals(light));
    });

    testWidgets(
      'AppTheme.light and AppTheme.dark expose expected ColorSchemes',
      (tester) async {
        await tester.pumpWidget(const SizedBox.shrink());
        expect(AppTheme.light.brightness, equals(Brightness.light));
        expect(AppTheme.dark.brightness, equals(Brightness.dark));
        expect(
          AppTheme.dark.extension<VistoneThemeTokens>(),
          equals(VistoneThemeTokens.dark),
        );
        await tester.pump(const Duration(milliseconds: 10));
      },
    );
  });

  group('Shared UI Components & Accessibility', () {
    testWidgets(
      'ConfidenceBar renders clamped percentages in Light/Dark mode and 2.0x scale',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final brightness in [Brightness.light, Brightness.dark]) {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 640),
                textScaler: TextScaler.linear(2.0),
                disableAnimations: true,
              ),
              child: MaterialApp(
                theme: _testTheme(brightness),
                home: const Scaffold(
                  body: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        ConfidenceBar(label: 'Tone Accuracy', value: 0.87),
                        SizedBox(height: 12),
                        ConfidenceBar(label: 'Clamped Low', value: -0.4),
                        SizedBox(height: 12),
                        ConfidenceBar(label: 'Clamped High', value: 1.5),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('87%'), findsOneWidget);
          expect(find.text('0%'), findsOneWidget);
          expect(find.text('100%'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets(
      'AppButton variants, loading, disabled, keyboard activation, and WCAG guidelines',
      (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;

        for (final brightness in [Brightness.light, Brightness.dark]) {
          taps = 0;
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 640),
                textScaler: TextScaler.linear(1.6),
                disableAnimations: true,
              ),
              child: MaterialApp(
                theme: _testTheme(brightness),
                home: Scaffold(
                  body: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        AppButton(
                          label: 'Filled Action',
                          icon: LucideIcons.sparkles,
                          onPressed: () => taps++,
                        ),
                        const SizedBox(height: 10),
                        AppButton.tonal(
                          label: 'Tonal Action',
                          onPressed: () => taps++,
                        ),
                        const SizedBox(height: 10),
                        AppButton.outlined(
                          label: 'Outlined Action',
                          isExpanded: true,
                          onPressed: () => taps++,
                        ),
                        const SizedBox(height: 10),
                        AppButton.text(
                          label: 'Text Action',
                          onPressed: () => taps++,
                        ),
                        const SizedBox(height: 10),
                        const AppButton(
                          label: 'Loading Action',
                          isLoading: true,
                          onPressed: null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          await tester.tap(find.text('Filled Action'));
          await tester.tap(find.text('Tonal Action'));
          await tester.tap(find.text('Outlined Action'));
          await tester.tap(find.text('Text Action'));
          await tester.pump();
          expect(taps, equals(4));

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
          expect(taps, equals(5));

          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets(
      'AppPrimaryButton, AppCard, VistoneMark, BotanicalBackground, AppPageBackdrop, and StudioChrome render cleanly',
      (tester) async {
        final handle = tester.ensureSemantics();
        var cardTaps = 0;
        var primaryTaps = 0;

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(400, 850),
              textScaler: TextScaler.linear(2.0),
              disableAnimations: true,
            ),
            child: MaterialApp(
              theme: _testTheme(Brightness.light),
              home: Scaffold(
                body: AppPageBackdrop(
                  child: BotanicalBackground(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          StudioHeaderBar(
                            palette: _lightFallbackPalette,
                            eyebrow: 'VISTONE AI',
                            title: 'Component Test',
                            backSemanticLabel: 'Back',
                            onBack: () {},
                          ),
                          const SizedBox(height: 16),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              VistoneMark(size: 44),
                              SizedBox(width: 12),
                              VistoneMark(size: 44, inverted: true),
                            ],
                          ),
                          const SizedBox(height: 16),
                          AppCard(
                            onTap: () => cardTaps++,
                            child: const Text('Interactive Studio Card'),
                          ),
                          const SizedBox(height: 16),
                          AppPrimaryButton(
                            label: 'Continue Analysis',
                            icon: LucideIcons.arrowRight,
                            onPressed: () => primaryTaps++,
                          ),
                          const SizedBox(height: 12),
                          const AppPrimaryButton(
                            label: 'Saving',
                            isLoading: true,
                            onPressed: null,
                          ),
                          const SizedBox(height: 16),
                          const StudioFooterLockup(
                            palette: _lightFallbackPalette,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Interactive Studio Card'));
        await tester.tap(find.text('Continue Analysis'));
        await tester.pump();

        expect(cardTaps, equals(1));
        expect(primaryTaps, equals(1));
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );
  });
}

const _lightFallbackPalette = VistoneStudioPalette(
  isDark: false,
  canvas: AppColors.silkCanvas,
  heroInk: AppColors.forestInk,
  bodyInk: AppColors.inkSoft,
  mutedInk: AppColors.forest,
  accentForest: AppColors.forest,
  goldAccent: AppColors.warning,
  cardFill: AppColors.silkCard,
  cardBorder: AppColors.line,
  cardShadow: Color(0x101C2925),
  badgeFill: AppColors.sageBadgeLight,
  badgeForeground: AppColors.forestDeep,
  bannerStart: AppColors.emeraldBannerStart,
  bannerEnd: AppColors.emeraldBannerEnd,
  onBannerText: AppColors.textInverse,
  onBannerMuted: AppColors.bannerMutedMint,
  discOuter: Color(0x94E4EEE0),
  discMid: Color(0x52B8CBB6),
  discInner: Color(0x1A24564D),
  leafTint: Color(0x38B8CBB6),
  dividerColor: AppColors.line,
  swatchBorder: Color(0xB334433E),
  focusRing: AppColors.forestDeep,
  fanStem: AppColors.forestInk,
  fanHairline: Color(0x3D24564D),
  bladeStepPalettes: [
    [Color(0xFFE7E2D9), Color(0xFFDDD3C7), Color(0xFFF6EFE4)],
    [Color(0xFF5D7068), Color(0xFF7D9087), Color(0xFFA0B1A7)],
    [Color(0xFF152934), Color(0xFF284352), Color(0xFF506775)],
  ],
);
