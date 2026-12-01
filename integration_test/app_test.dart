import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vistone_app/main.dart';
import 'package:vistone_app/providers/analysis_provider.dart';
import 'package:vistone_app/providers/theme_provider.dart';
import 'package:vistone_app/router.dart';
import 'package:vistone_app/services/analysis_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('On-Device Android Runtime & ML Kit Integration Tests', () {
    testWidgets(
      'Real ML Kit face mesh pipeline analyzes portrait asset and rejects blank image',
      (tester) async {
        final tempDir = await Directory.systemTemp.createTemp(
          'vistone_it_mlkit_',
        );
        addTearDown(() => tempDir.delete(recursive: true));

        // 1. Real portrait photo bundled in assets -> on-device ML Kit FaceMeshDetector
        final portraitBytes = await rootBundle.load(
          'assets/images/hero_portrait_final.png',
        );
        final portraitFile = File('${tempDir.path}/hero_portrait_final.png');
        await portraitFile.writeAsBytes(
          portraitBytes.buffer.asUint8List(
            portraitBytes.offsetInBytes,
            portraitBytes.lengthInBytes,
          ),
        );

        final result = await AnalysisService.analyze(portraitFile);
        expect(result.tone, inInclusiveRange(1, 10));
        expect(['Warm', 'Cool', 'Neutral'], contains(result.undertone));
        expect(result.toneConfidence, inInclusiveRange(0.0, 1.0));
        expect(result.utConfidence, inInclusiveRange(0.0, 1.0));
        expect(result.bestColors, hasLength(6));
        expect(result.avoidColors, hasLength(6));
        expect(result.monkColors, hasLength(10));

        // 2. Solid non-face PNG -> real on-device ML Kit must throw NoFaceDetectedException
        final blankImg = img.Image(width: 240, height: 240);
        for (var y = 0; y < 240; y++) {
          for (var x = 0; x < 240; x++) {
            blankImg.setPixelRgb(x, y, 220, 220, 220);
          }
        }
        final blankFile = File('${tempDir.path}/blank.png');
        await blankFile.writeAsBytes(img.encodePng(blankImg));

        await expectLater(
          AnalysisService.analyze(blankFile),
          throwsA(isA<NoFaceDetectedException>()),
        );
      },
    );

    testWidgets(
      'Full end-to-end app UI navigation and live hardware analysis flow on device',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        appRouter.go('/splash');

        await tester.pumpWidget(
          ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: const VistoneApp(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        // 1. Splash -> Skip to Home
        expect(find.text('Skip'), findsOneWidget);
        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();
        expect(find.text('Choose a photo'), findsOneWidget);

        // 2. Toggle Light <-> Dark theme on Home
        await tester.tap(find.bySemanticsLabel('Switch to dark theme'));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Switch to light theme'), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('Switch to light theme'));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Switch to dark theme'), findsOneWidget);

        // 3. Open UploadBottomSheet and dismiss cleanly
        await tester.tap(find.text('Choose a photo'));
        await tester.pumpAndSettle();
        expect(find.text('Take a photo'), findsOneWidget);
        expect(find.text('Choose from library'), findsOneWidget);
        Navigator.of(tester.element(find.text('Take a photo'))).pop();
        await tester.pumpAndSettle();

        // 4. Open Guide bottom sheet -> navigate to AboutScreen -> step Monk tone -> return home
        await tester.tap(
          find.bySemanticsLabel('How Vistone sees colour guide'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Explore full methodology'));
        await tester.pumpAndSettle();
        expect(find.text('THE VISTONE METHOD'), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('Next Monk tone'));
        await tester.pumpAndSettle();
        expect(find.text('MST 06 · Olive Bronze · #A07E56'), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('Return home'));
        await tester.pumpAndSettle();
        expect(find.text('Choose a photo'), findsOneWidget);

        // 5. Write portrait asset and run live on-device analysis through Analyzing -> Result -> ColorPreview
        final tempDir = await Directory.systemTemp.createTemp(
          'vistone_it_flow_',
        );
        addTearDown(() => tempDir.delete(recursive: true));
        final portraitBytes = await rootBundle.load(
          'assets/images/hero_portrait_final.png',
        );
        final portraitFile = File('${tempDir.path}/hero_portrait_flow.png');
        await portraitFile.writeAsBytes(
          portraitBytes.buffer.asUint8List(
            portraitBytes.offsetInBytes,
            portraitBytes.lengthInBytes,
          ),
        );

        final homeContext = tester.element(find.text('Choose a photo'));
        final container = ProviderScope.containerOf(homeContext);
        container.read(selectedImageProvider.notifier).state = portraitFile;
        container.read(analysisProvider.notifier).reset();
        appRouter.push('/analyzing');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        final analyzeFuture = container
            .read(analysisProvider.notifier)
            .analyze(portraitFile);
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Reading your palette'), findsOneWidget);

        // Pump frames smoothly until hardware ML Kit analysis completes and auto-navigates to /result
        final deadline = DateTime.now().add(const Duration(seconds: 20));
        while (container.read(analysisProvider) is AnalysisLoading &&
            DateTime.now().isBefore(deadline)) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        await analyzeFuture;
        await tester.pump();
        await tester.pumpAndSettle();

        // Arrived on ResultScreen with real ML Kit tone & swatches
        final state = container.read(analysisProvider);
        expect(state, isA<AnalysisSuccess>());
        final res = (state as AnalysisSuccess).result;
        expect(find.text('Your Natural Palette'), findsOneWidget);
        expect(
          find.text('YOUR MATCH: MST ${res.tone.toString().padLeft(2, '0')}'),
          findsOneWidget,
        );

        // Interact with MonkScaleSlider (select tone 8)
        final tone8 = find.text('8');
        await tester.scrollUntilVisible(
          tone8,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(tone8);
        await tester.pumpAndSettle();
        expect(find.text('INSPECTING: MST 08'), findsOneWidget);

        // Open first recommended swatch in ColorPreviewScreen, toggle Virtual Drape, copy hex
        final firstSwatchName = res.bestColors.first.name;
        final swatchCard = find.text(firstSwatchName);
        await tester.scrollUntilVisible(
          swatchCard,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(swatchCard);
        await tester.pumpAndSettle();

        expect(find.text('HARMONIOUS SHADE'), findsOneWidget);
        expect(find.text(firstSwatchName), findsOneWidget);
        await tester.tap(find.text('VIRTUAL DRAPE'));
        await tester.pumpAndSettle();
        expect(find.text('SWATCH VIEW'), findsOneWidget);

        await tester.tap(find.text(res.bestColors.first.hex.toUpperCase()));
        await tester.pump();
        expect(find.text('COPIED'), findsOneWidget);

        // Navigate back to ResultScreen -> Analyse another photo -> back to HomeScreen
        await tester.tap(find.bySemanticsLabel('Back to palette results'));
        await tester.pumpAndSettle();
        final analyzeAgain = find.text('Analyse another photo');
        await tester.scrollUntilVisible(
          analyzeAgain,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(analyzeAgain);
        await tester.pumpAndSettle();
        expect(find.text('Choose a photo'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
