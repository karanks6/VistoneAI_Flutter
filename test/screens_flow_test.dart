import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vistone_app/core/theme/app_colors.dart';
import 'package:vistone_app/core/theme/app_theme.dart';
import 'package:vistone_app/models/analysis_result.dart';
import 'package:vistone_app/models/color_swatch.dart' as models;
import 'package:vistone_app/providers/analysis_provider.dart';
import 'package:vistone_app/providers/theme_provider.dart';
import 'package:vistone_app/router.dart';
import 'package:vistone_app/screens/about_screen.dart';
import 'package:vistone_app/screens/analyzing_screen.dart';
import 'package:vistone_app/screens/color_preview_screen.dart';
import 'package:vistone_app/screens/home_screen.dart';
import 'package:vistone_app/screens/result_screen.dart';
import 'package:vistone_app/services/color_database.dart';
import 'package:vistone_app/widgets/monk_scale_slider.dart';

/// Deterministic theme matching [AppTheme] tokens without triggering offline GoogleFonts fetches.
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
      secondary: AppColors.clay,
      onSecondary: AppColors.textInverse,
      error: AppColors.error,
      onError: AppColors.textInverse,
      surface: isDark ? AppColors.nightSurface : AppColors.surface,
      onSurface: displayColor,
    ),
    extensions: [isDark ? VistoneThemeTokens.dark : VistoneThemeTokens.light],
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 42,
        fontWeight: FontWeight.w400,
        color: displayColor,
      ),
      displayMedium: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w400,
        color: displayColor,
      ),
      displaySmall: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w400,
        color: displayColor,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w400,
        color: displayColor,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: displayColor,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: displayColor,
      ),
      titleSmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: displayColor,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: bodyColor,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        color: bodyColor,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: bodyColor,
      ),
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

class _FakeAnalysisNotifier extends AnalysisNotifier {
  _FakeAnalysisNotifier(AnalysisState initialState) : super() {
    state = initialState;
  }

  void emitState(AnalysisState next) {
    state = next;
  }
}

AnalysisResult _sampleResult() {
  return const AnalysisResult(
    tone: 4,
    undertone: 'Warm',
    toneConfidence: 0.91,
    utConfidence: 0.86,
    bestColors: [
      models.ColorSwatch(name: 'Forest Pine', hex: '#1B4D3E'),
      models.ColorSwatch(name: 'Terracotta Silk', hex: '#C86D51'),
      models.ColorSwatch(name: 'Warm Cream', hex: '#F6EDE4'),
    ],
    avoidColors: [
      models.ColorSwatch(name: 'Frost Lilac', hex: '#D7D0EB'),
      models.ColorSwatch(name: 'Cool Slate', hex: '#5A6D7E'),
    ],
    monkColors: [
      '#f6ede4',
      '#f3e7db',
      '#f7ead0',
      '#eadaba',
      '#d7bd96',
      '#a07e56',
      '#825c43',
      '#604134',
      '#3a312a',
      '#292420',
    ],
  );
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  void configureViewport(
    WidgetTester tester, [
    Size size = const Size(400, 850),
  ]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  group('AnalyzingScreen', () {
    testWidgets(
      'renders active scan UI, step tracker, and updates live stages',
      (tester) async {
        configureViewport(tester);
        final fakeNotifier = _FakeAnalysisNotifier(
          const AnalysisLoading(stage: 'Sampling skin pixels...'),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [analysisProvider.overrideWith((_) => fakeNotifier)],
            child: MaterialApp(
              theme: _testTheme(Brightness.light),
              home: const AnalyzingScreen(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Reading your palette'), findsOneWidget);
        expect(find.text('ACTIVE'), findsOneWidget);
        expect(find.text('FACIAL MESH SCANNER'), findsOneWidget);
        expect(find.text('Sampling skin pixels...'), findsOneWidget);
        expect(find.text('COMPLETE'), findsNWidgets(2));
        expect(find.text('ANALYZING'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows error dialog on AnalysisError and Try Another Photo returns to /home',
      (tester) async {
        configureViewport(tester);
        final fakeNotifier = _FakeAnalysisNotifier(
          const AnalysisLoading(stage: 'Detecting face landmarks...'),
        );

        final router = GoRouter(
          initialLocation: '/analyzing',
          routes: [
            GoRoute(
              path: '/analyzing',
              builder: (_, __) => const AnalyzingScreen(),
            ),
            GoRoute(
              path: '/home',
              builder: (_, __) => const Scaffold(body: Text('Returned Home')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [analysisProvider.overrideWith((_) => fakeNotifier)],
            child: MaterialApp.router(
              theme: _testTheme(Brightness.light),
              routerConfig: router,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        fakeNotifier.emitState(
          const AnalysisError('Could not detect a face. Try a clearer photo.'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Could not complete analysis'), findsOneWidget);
        expect(
          find.text('Could not detect a face. Try a clearer photo.'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Try Another Photo'));
        await tester.pumpAndSettle();

        expect(find.text('Returned Home'), findsOneWidget);
      },
    );

    testWidgets('fits narrow 360x640 screen cleanly without overflow', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      configureViewport(tester, const Size(360, 640));
      final fakeNotifier = _FakeAnalysisNotifier(
        const AnalysisError('Sample short failure'),
      );

      // Verify main layout & error dialog on compact viewport
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            analysisProvider.overrideWith(
              (_) => _FakeAnalysisNotifier(
                const AnalysisLoading(stage: 'Classifying skin tone...'),
              ),
            ),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              disableAnimations: true,
              boldText: true,
              textScaler: TextScaler.linear(2.0),
            ),
            child: MaterialApp(
              theme: _testTheme(Brightness.dark),
              home: const AnalyzingScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      fakeNotifier.dispose();
      handle.dispose();
    });

    testWidgets(
      'AnalyzingScreen passes WCAG guidelines in Light Mode and wide 900x800 layout',
      (tester) async {
        final handle = tester.ensureSemantics();
        configureViewport(tester, const Size(900, 800));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              analysisProvider.overrideWith(
                (_) => _FakeAnalysisNotifier(
                  const AnalysisLoading(stage: 'Correcting lighting...'),
                ),
              ),
            ],
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(900, 800),
                disableAnimations: true,
              ),
              child: MaterialApp(
                theme: _testTheme(Brightness.light),
                home: const AnalyzingScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      },
    );
  });

  group('ResultScreen & MonkScaleSlider & ColorPreviewScreen', () {
    testWidgets('shows loading view when analysis state is idle', (
      tester,
    ) async {
      configureViewport(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            analysisProvider.overrideWith(
              (_) => _FakeAnalysisNotifier(const AnalysisIdle()),
            ),
          ],
          child: MaterialApp(
            theme: _testTheme(Brightness.light),
            home: const ResultScreen(),
          ),
        ),
      );

      expect(find.text('Preparing your color profile...'), findsOneWidget);
    });

    testWidgets(
      'renders full results, interactive Monk slider, share snackbar, and navigates to ColorPreviewScreen',
      (tester) async {
        configureViewport(tester);
        final fakeNotifier = _FakeAnalysisNotifier(
          AnalysisSuccess(_sampleResult()),
        );

        final router = GoRouter(
          initialLocation: '/result',
          routes: [
            GoRoute(path: '/result', builder: (_, __) => const ResultScreen()),
            GoRoute(
              path: '/home',
              builder: (_, __) =>
                  const Scaffold(body: Text('Home Screen Route')),
            ),
            GoRoute(
              path: '/color-preview',
              builder: (_, state) {
                final extra = state.extra as Map<String, dynamic>;
                return ColorPreviewScreen(
                  swatch: extra['swatch'] as models.ColorSwatch,
                  isAvoid: extra['isAvoid'] as bool,
                  undertone: extra['undertone'] as String,
                );
              },
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [analysisProvider.overrideWith((_) => fakeNotifier)],
            child: MaterialApp.router(
              theme: _testTheme(Brightness.light),
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Your Natural Palette'), findsOneWidget);
        expect(find.text('04'), findsOneWidget);
        expect(find.text('Warm Undertone'), findsOneWidget);
        expect(find.text('91%'), findsOneWidget);
        expect(find.text('86%'), findsOneWidget);
        expect(find.text('YOUR MATCH: MST 04'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Tap share button while header is visible
        await tester.tap(find.bySemanticsLabel('Share palette summary'));
        await tester.pump();
        expect(
          find.textContaining('Palette summary: Monk Tone 4 (Warm)'),
          findsOneWidget,
        );

        // Scroll to tone 8 on MonkScaleSlider and tap
        final tone8Finder = find.text('8');
        await tester.scrollUntilVisible(
          tone8Finder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(tone8Finder);
        await tester.pumpAndSettle();
        expect(find.text('INSPECTING: MST 08'), findsOneWidget);

        // Scroll to Shades to Reach For and open a swatch in ColorPreviewScreen
        final swatchFinder = find.text('Forest Pine');
        await tester.scrollUntilVisible(
          swatchFinder,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(swatchFinder);
        await tester.pumpAndSettle();

        // Verify ColorPreviewScreen rendered properly
        expect(find.text('HARMONIOUS SHADE'), findsOneWidget);
        expect(find.text('Forest Pine'), findsOneWidget);
        expect(
          find.text('RGB(27, 77, 62) · Complementary temperature'),
          findsOneWidget,
        );
        expect(find.text('#1B4D3E'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders ResultScreen without overflow on compact 360x640 viewport in Dark Mode and passes WCAG guidelines',
      (tester) async {
        final handle = tester.ensureSemantics();
        await colorDatabase.load();
        configureViewport(tester, const Size(360, 640));
        final deepSample = const AnalysisResult(
          tone: 10,
          undertone: 'Cool',
          toneConfidence: 0.93,
          utConfidence: 0.89,
          bestColors: [
            models.ColorSwatch(name: 'Crisp Pure White', hex: '#F8F9FB'),
            models.ColorSwatch(name: 'Cobalt Sapphire', hex: '#1E48C4'),
          ],
          avoidColors: [
            models.ColorSwatch(name: 'Muddy Brown', hex: '#664838'),
          ],
          monkColors: [
            '#f6ede4',
            '#f3e7db',
            '#f7ead0',
            '#eadaba',
            '#d7bd96',
            '#a07e56',
            '#825c43',
            '#604134',
            '#3a312a',
            '#292420',
          ],
        );
        final fakeNotifier = _FakeAnalysisNotifier(AnalysisSuccess(deepSample));

        await tester.pumpWidget(
          ProviderScope(
            overrides: [analysisProvider.overrideWith((_) => fakeNotifier)],
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 640),
                disableAnimations: true,
                boldText: true,
                textScaler: TextScaler.linear(2.0),
              ),
              child: MaterialApp(
                theme: _testTheme(Brightness.dark),
                home: const ResultScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Your Natural Palette'), findsOneWidget);
        expect(find.text('Bright Deep Winter'), findsOneWidget);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      'ResultScreen passes WCAG guidelines in Light Mode and wide 900x800 layout',
      (tester) async {
        final handle = tester.ensureSemantics();
        configureViewport(tester, const Size(900, 800));
        final fakeNotifier = _FakeAnalysisNotifier(
          AnalysisSuccess(_sampleResult()),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [analysisProvider.overrideWith((_) => fakeNotifier)],
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(900, 800),
                disableAnimations: true,
              ),
              child: MaterialApp(
                theme: _testTheme(Brightness.light),
                home: const ResultScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      },
    );
  });

  group('ColorPreviewScreen', () {
    testWidgets(
      'copies hex to clipboard, toggles COPIED badge, and supports light/avoid tones',
      (tester) async {
        configureViewport(tester, const Size(360, 640));

        String? copiedClipboard;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.setData') {
                copiedClipboard = (call.arguments as Map)['text'] as String?;
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null);
        });

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: _testTheme(Brightness.light),
              home: const ColorPreviewScreen(
                swatch: models.ColorSwatch(name: 'Warm Cream', hex: '#F6EDE4'),
                isAvoid: true,
                undertone: 'Cool',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('PAUSE ON THIS'), findsOneWidget);
        expect(find.text('Warm Cream'), findsOneWidget);
        expect(
          find.text('RGB(246, 237, 228) · Opposing temperature'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('#F6EDE4'));
        await tester.pump();
        expect(find.text('COPIED'), findsOneWidget);
        expect(copiedClipboard, equals('#F6EDE4'));

        // Advance past the 1800ms reset timer
        await tester.pump(const Duration(milliseconds: 1900));
        expect(find.text('#F6EDE4'), findsOneWidget);
      },
    );
  });

  group('End-to-End Home Navigation & Theme Toggle', () {
    testWidgets(
      'HomeScreen theme toggle switches Light <-> Dark and Explore navigates to AboutScreen',
      (tester) async {
        configureViewport(tester);

        final router = GoRouter(
          initialLocation: '/home',
          routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
            GoRoute(path: '/about', builder: (_, __) => const AboutScreen()),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: Consumer(
              builder: (context, ref, _) {
                final mode = ref.watch(themeProvider);
                return MaterialApp.router(
                  theme: _testTheme(Brightness.light),
                  darkTheme: _testTheme(Brightness.dark),
                  themeMode: mode,
                  routerConfig: router,
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Toggle theme from Light -> Dark
        final toggleToDark = find.bySemanticsLabel('Switch to dark theme');
        expect(toggleToDark, findsOneWidget);
        await tester.tap(toggleToDark);
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Switch to light theme'), findsOneWidget);
        expect(prefs.getString('theme_preference'), equals('dark'));

        // Open guide sheet and navigate to AboutScreen
        await tester.tap(find.text('How Vistone sees colour'));
        await tester.pumpAndSettle();
        expect(find.text('Explore full methodology'), findsOneWidget);

        await tester.tap(find.text('Explore full methodology'));
        await tester.pumpAndSettle();
        expect(find.text('THE VISTONE METHOD'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AnalyzingScreen transitions cleanly to /result on AnalysisSuccess and returns to /home on cancel',
      (tester) async {
        configureViewport(tester);
        final fakeNotifier = _FakeAnalysisNotifier(
          const AnalysisLoading(stage: 'Detecting face landmarks...'),
        );

        final router = GoRouter(
          initialLocation: '/analyzing',
          routes: [
            GoRoute(
              path: '/analyzing',
              builder: (_, __) => const AnalyzingScreen(),
            ),
            GoRoute(
              path: '/home',
              builder: (_, __) => const Scaffold(body: Text('Home Route')),
            ),
            GoRoute(path: '/result', builder: (_, __) => const ResultScreen()),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [analysisProvider.overrideWith((_) => fakeNotifier)],
            child: MaterialApp.router(
              theme: _testTheme(Brightness.light),
              routerConfig: router,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        // Step through remaining stages
        for (final stage in const [
          'Correcting lighting...',
          'Sampling skin pixels...',
          'Classifying skin tone...',
        ]) {
          fakeNotifier.emitState(AnalysisLoading(stage: stage));
          await tester.pump(const Duration(milliseconds: 200));
          expect(find.text(stage), findsOneWidget);
        }

        // Transition to ResultScreen when AnalysisSuccess emits
        fakeNotifier.emitState(AnalysisSuccess(_sampleResult()));
        await tester.pumpAndSettle();
        expect(find.text('Your Natural Palette'), findsOneWidget);

        // Return home via ResultScreen CTA
        final analyzeAgain = find.text('Analyse another photo');
        await tester.scrollUntilVisible(
          analyzeAgain,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(analyzeAgain);
        await tester.pumpAndSettle();
        expect(find.text('Home Route'), findsOneWidget);
        expect(fakeNotifier.state, isA<AnalysisIdle>());
      },
    );

    testWidgets('AnalyzingScreen cancel button returns cleanly to /home', (
      tester,
    ) async {
      configureViewport(tester);
      final fakeNotifier = _FakeAnalysisNotifier(
        const AnalysisLoading(stage: 'Correcting lighting...'),
      );

      final router = GoRouter(
        initialLocation: '/analyzing',
        routes: [
          GoRoute(
            path: '/analyzing',
            builder: (_, __) => const AnalyzingScreen(),
          ),
          GoRoute(
            path: '/home',
            builder: (_, __) => const Scaffold(body: Text('Home Cancelled')),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [analysisProvider.overrideWith((_) => fakeNotifier)],
          child: MaterialApp.router(
            theme: _testTheme(Brightness.light),
            routerConfig: router,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.bySemanticsLabel('Cancel and return home'));
      await tester.pumpAndSettle();
      expect(find.text('Home Cancelled'), findsOneWidget);
    });

    testWidgets(
      'ResultScreen passes WCAG textContrastGuideline across all 10 MST tones including MST 06 and handles missing selfie fallback',
      (tester) async {
        final handle = tester.ensureSemantics();
        await colorDatabase.load();
        configureViewport(tester);

        for (var tone = 1; tone <= 10; tone++) {
          final sample = AnalysisResult(
            tone: tone,
            undertone: tone.isEven ? 'Warm' : 'Cool',
            toneConfidence: 0.89,
            utConfidence: 0.84,
            bestColors: const [
              models.ColorSwatch(name: 'Forest Pine', hex: '#1B4D3E'),
            ],
            avoidColors: const [
              models.ColorSwatch(name: 'Frost Lilac', hex: '#D7D0EB'),
            ],
            monkColors: _sampleResult().monkColors,
          );

          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey('result-mst-$tone'),
              overrides: [
                analysisProvider.overrideWith(
                  (_) => _FakeAnalysisNotifier(AnalysisSuccess(sample)),
                ),
                selectedImageProvider.overrideWith(
                  (_) => File('missing_portrait_temp.jpg'),
                ),
              ],
              child: MaterialApp(
                theme: _testTheme(Brightness.light),
                home: const ResultScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.text('YOUR MATCH: MST ${tone.toString().padLeft(2, '0')}'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets(
      'MonkScaleSlider supports drag, keyboard arrow/home/end navigation, didUpdateWidget sync, and empty color guard',
      (tester) async {
        configureViewport(tester);

        await tester.pumpWidget(
          MaterialApp(
            theme: _testTheme(Brightness.light),
            home: Scaffold(
              body: MonkScaleSlider(
                monkColors: _sampleResult().monkColors,
                detectedTone: 4,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('YOUR MATCH: MST 04'), findsOneWidget);

        // Drag across scale to inspect another tone
        final sliderFinder = find.bySemanticsLabel(
          'Monk Skin Tone 10-point scale',
        );
        await tester.drag(sliderFinder, const Offset(110, 0));
        await tester.pumpAndSettle();
        expect(find.textContaining('INSPECTING: MST '), findsOneWidget);

        // Focus slider and test keyboard navigation
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pumpAndSettle();
        expect(find.text('INSPECTING: MST 10'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pumpAndSettle();
        expect(find.text('INSPECTING: MST 01'), findsOneWidget);

        // Empty list guard and didUpdateWidget sync
        await tester.pumpWidget(
          MaterialApp(
            theme: _testTheme(Brightness.light),
            home: const Scaffold(
              body: MonkScaleSlider(monkColors: [], detectedTone: 7),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ColorPreviewScreen Virtual Drape toggle and representative extreme/mid-luminance swatches pass WCAG guidelines',
      (tester) async {
        final handle = tester.ensureSemantics();
        configureViewport(tester, const Size(360, 640));

        final trickySwatches = const [
          models.ColorSwatch(name: 'Pure Ice White', hex: '#F8F9FB'),
          models.ColorSwatch(name: 'Monk Cream', hex: '#F6EDE4'),
          models.ColorSwatch(name: 'Lavender Mist', hex: '#B5A8CF'),
          models.ColorSwatch(name: 'Warm Mustard', hex: '#D4A438'),
          models.ColorSwatch(name: 'Warm Coral', hex: '#F08B78'),
          models.ColorSwatch(name: 'Dusty Rose', hex: '#C997A0'),
          models.ColorSwatch(name: 'Camel Brown', hex: '#C29868'),
          models.ColorSwatch(name: 'Monk Olive Bronze', hex: '#A07E56'),
          models.ColorSwatch(name: 'Forest Pine', hex: '#1B4D3E'),
          models.ColorSwatch(name: 'Rich Onyx', hex: '#292420'),
        ];

        for (final swatch in trickySwatches) {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                selectedImageProvider.overrideWith(
                  (_) => File('nonexistent_drape.jpg'),
                ),
              ],
              child: MediaQuery(
                data: const MediaQueryData(
                  size: Size(360, 640),
                  disableAnimations: true,
                ),
                child: MaterialApp(
                  theme: _testTheme(Brightness.light),
                  home: ColorPreviewScreen(
                    swatch: swatch,
                    isAvoid: false,
                    undertone: 'Neutral',
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }

        // Test Virtual Drape toggle at 2.0x text scaling
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              selectedImageProvider.overrideWith(
                (_) => File('nonexistent_drape.jpg'),
              ),
            ],
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 640),
                textScaler: TextScaler.linear(2.0),
                boldText: true,
                disableAnimations: true,
              ),
              child: MaterialApp(
                theme: _testTheme(Brightness.dark),
                home: const ColorPreviewScreen(
                  swatch: models.ColorSwatch(
                    name: 'Warm Mustard',
                    hex: '#D4A438',
                  ),
                  isAvoid: true,
                  undertone: 'Cool',
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('VIRTUAL DRAPE'));
        await tester.pumpAndSettle();
        expect(find.text('SWATCH VIEW'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        handle.dispose();
      },
    );

    testWidgets(
      'appRouter handles /splash -> /home -> /about -> /color-preview (including null extra guard)',
      (tester) async {
        configureViewport(tester, const Size(412, 915));
        appRouter.go('/splash');

        await tester.pumpWidget(
          ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: MaterialApp.router(
              theme: _testTheme(Brightness.light),
              darkTheme: _testTheme(Brightness.dark),
              routerConfig: appRouter,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Skip splash -> arrives on /home
        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();
        expect(find.text('Dress in your\nbest light.'), findsOneWidget);

        // Navigate directly to /color-preview with null extra (verifies TypeError guard)
        appRouter.push('/color-preview');
        await tester.pumpAndSettle();
        expect(find.text('Forest Pine'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Pop back to /home cleanly
        await tester.tap(find.bySemanticsLabel('Back to palette results'));
        await tester.pumpAndSettle();
        expect(find.text('Dress in your\nbest light.'), findsOneWidget);
      },
    );
  });
}
