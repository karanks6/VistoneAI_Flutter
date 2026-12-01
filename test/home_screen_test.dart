import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vistone_app/core/theme/app_colors.dart';
import 'package:vistone_app/core/theme/app_theme.dart';
import 'package:vistone_app/providers/analysis_provider.dart';
import 'package:vistone_app/providers/theme_provider.dart';
import 'package:vistone_app/screens/home_screen.dart';
import 'package:vistone_app/screens/upload_bottom_sheet.dart';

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
      displaySmall: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w400,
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
    ),
  );
}

class _FakeAnalysisNotifier extends AnalysisNotifier {
  int analyzeCalls = 0;

  @override
  Future<void> analyze(imageFile) async {
    analyzeCalls++;
    state = const AnalysisLoading(stage: 'Detecting face landmarks...');
  }
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Widget createHomeScreenTestWidget({
    Brightness brightness = Brightness.light,
    Size size = const Size(450, 1000),
    double textScale = 1.0,
    bool boldText = false,
    bool disableAnimations = false,
    ImagePickCallback? onPickImage,
  }) {
    return ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          boldText: boldText,
          disableAnimations: disableAnimations,
        ),
        child: MaterialApp(
          theme: _testTheme(brightness),
          home: HomeScreen(onPickImage: onPickImage),
        ),
      ),
    );
  }

  testWidgets('HomeScreen renders all text overlays and template elements', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(450, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(createHomeScreenTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('VISTONE AI'), findsOneWidget);
    expect(find.text('Colour Studio'), findsOneWidget);
    expect(find.textContaining('Dress in your'), findsOneWidget);
    expect(find.textContaining('best light.'), findsOneWidget);
    expect(
      find.textContaining('A thoughtful read of your natural complexion'),
      findsOneWidget,
    );
    expect(find.text('Start with a simple selfie'), findsOneWidget);
    expect(
      find.textContaining('Natural light and your lovely, unedited face'),
      findsOneWidget,
    );
    expect(find.text('Choose a photo'), findsOneWidget);
    expect(find.text('Processed privately on this device'), findsOneWidget);
    expect(find.text('Preparation Guide'), findsOneWidget);
    expect(
      find.text('A clear selfie makes an accurate palette.'),
      findsOneWidget,
    );
    expect(find.text('Find gentle daylight'), findsOneWidget);
    expect(find.text('Keep your face clear'), findsOneWidget);
    expect(find.text('Skip beauty filters'), findsOneWidget);
    expect(find.text('How Vistone sees colour'), findsOneWidget);
    expect(
      find.text('A guide to Monk Scale AI, undertone math & styling.'),
      findsOneWidget,
    );
    expect(
      find.text('VISTONE AI  •  ON-DEVICE INFERENCE ENGINE'),
      findsOneWidget,
    );
  });

  testWidgets(
    'HomeScreen passes WCAG tap targets and contrast guidelines in Light and Dark modes',
    (WidgetTester tester) async {
      final handle = tester.ensureSemantics();
      for (final brightness in [Brightness.light, Brightness.dark]) {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          createHomeScreenTestWidget(
            brightness: brightness,
            size: const Size(412, 915),
          ),
        );
        await tester.pumpAndSettle();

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
    'HomeScreen and modal sheets handle compact 360x640 with 2.0x bold text without overflow',
    (WidgetTester tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        createHomeScreenTestWidget(
          size: const Size(360, 640),
          textScale: 2.0,
          boldText: true,
          disableAnimations: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Open Guide Bottom Sheet on 360x640 at 2.0x
      await tester.tap(find.bySemanticsLabel('How Vistone sees colour guide'));
      await tester.pumpAndSettle();
      expect(find.text('How Vistone Sees Colour'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      Navigator.of(tester.element(find.text('How Vistone Sees Colour'))).pop();
      await tester.pumpAndSettle();

      // Scroll down slightly if needed and open Upload Bottom Sheet on 360x640 at 2.0x
      final choosePhotoFinder = find.text('Choose a photo');
      await tester.ensureVisible(choosePhotoFinder);
      await tester.pumpAndSettle();
      await tester.tap(choosePhotoFinder);
      await tester.pumpAndSettle();
      expect(find.text('Take a photo'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    },
  );

  testWidgets(
    'UploadBottomSheet handles cancel, error snackbar, and successful pick -> /analyzing',
    (WidgetTester tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(450, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final fakeNotifier = _FakeAnalysisNotifier();
      var pickMode = 'null';

      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => HomeScreen(
              onPickImage: (source) async {
                if (pickMode == 'error') {
                  throw Exception('Camera unavailable');
                }
                if (pickMode == 'valid') {
                  return XFile('sample_selfie.jpg');
                }
                return null;
              },
            ),
          ),
          GoRoute(
            path: '/analyzing',
            builder: (_, __) => const Scaffold(body: Text('Analyzing Route')),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            analysisProvider.overrideWith((_) => fakeNotifier),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(450, 1000),
              disableAnimations: true,
            ),
            child: MaterialApp.router(
              theme: _testTheme(Brightness.dark),
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Choose a photo'));
      await tester.pumpAndSettle();

      // Dark mode a11y guidelines on UploadBottomSheet
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      // 1. User cancels picker (returns null): sheet stays open
      pickMode = 'null';
      await tester.tap(find.text('Take a photo'));
      await tester.pumpAndSettle();
      expect(find.text('Choose from library'), findsOneWidget);

      // 2. Picker throws error: SnackBar displays cleanly
      pickMode = 'error';
      await tester.tap(find.text('Choose from library'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not load image:'), findsOneWidget);

      // 3. Valid XFile selected: navigates to /analyzing and triggers analysis
      pickMode = 'valid';
      await tester.tap(find.text('Take a photo'));
      await tester.pumpAndSettle();
      expect(find.text('Analyzing Route'), findsOneWidget);
      expect(fakeNotifier.analyzeCalls, equals(1));
      handle.dispose();
    },
  );

  testWidgets(
    'Tapping all guide items opens specific tip sheets and dismisses cleanly',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(450, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createHomeScreenTestWidget());
      await tester.pumpAndSettle();

      final items = [
        ('Find gentle daylight', 'Find Gentle Daylight'),
        ('Keep your face clear', 'Keep Your Face Clear'),
        ('Skip beauty filters', 'Skip Beauty Filters'),
      ];

      for (final (cardTitle, sheetTitle) in items) {
        await tester.tap(find.text(cardTitle));
        await tester.pumpAndSettle();
        expect(find.text(sheetTitle), findsOneWidget);
        await tester.tap(find.text('Understood'));
        await tester.pumpAndSettle();
        expect(find.text(sheetTitle), findsNothing);
      }
    },
  );

  testWidgets('HomeScreen renders correctly in dark theme', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(450, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      createHomeScreenTestWidget(brightness: Brightness.dark),
    );
    await tester.pumpAndSettle();

    expect(find.text('VISTONE AI'), findsOneWidget);
    expect(find.text('Colour Studio'), findsOneWidget);
    expect(find.textContaining('Dress in your'), findsOneWidget);
    expect(find.text('Start with a simple selfie'), findsOneWidget);
    expect(find.text('Choose a photo'), findsOneWidget);
    expect(find.text('Preparation Guide'), findsOneWidget);
    expect(find.text('How Vistone sees colour'), findsOneWidget);
  });
}
