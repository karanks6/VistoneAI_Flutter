import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vistone_app/models/analysis_result.dart';
import 'package:vistone_app/models/color_swatch.dart' as models;
import 'package:vistone_app/providers/analysis_provider.dart';
import 'package:vistone_app/providers/theme_provider.dart';
import 'package:vistone_app/services/analysis_service.dart';
import 'package:vistone_app/services/color_database.dart';

Map<String, dynamic> _syntheticFaceMeshPayload({
  int width = 300,
  int height = 300,
}) {
  final points = List<Map<String, dynamic>>.generate(
    468,
    (index) => {
      'index': index,
      'x': (width / 2).toDouble(),
      'y': (height / 2).toDouble(),
      'z': 0.0,
    },
  );

  void setPoly(List<int> indices, List<(double, double)> coords) {
    for (var i = 0; i < indices.length && i < coords.length; i++) {
      final idx = indices[i];
      points[idx] = {
        'index': idx,
        'x': coords[i].$1,
        'y': coords[i].$2,
        'z': 0.0,
      };
    }
  }

  setPoly(
    [234, 93, 132, 116, 117, 118, 119, 120, 121, 128],
    const [
      (70, 145),
      (75, 175),
      (95, 195),
      (125, 190),
      (130, 165),
      (125, 145),
      (110, 140),
      (95, 140),
      (85, 142),
      (75, 144),
    ],
  );
  setPoly(
    [454, 323, 361, 345, 346, 347, 348, 349, 350, 357],
    const [
      (170, 145),
      (175, 175),
      (195, 195),
      (225, 190),
      (230, 165),
      (225, 145),
      (210, 140),
      (195, 140),
      (185, 142),
      (175, 144),
    ],
  );
  setPoly(
    [10, 338, 297, 332, 284, 251, 389],
    const [
      (110, 45),
      (150, 40),
      (190, 45),
      (205, 75),
      (190, 95),
      (150, 100),
      (100, 75),
    ],
  );

  return {
    'rect': {'left': 60, 'top': 30, 'right': 240, 'bottom': 260},
    'points': points,
    'triangles': const [],
    'contours': const {},
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Models & Exceptions', () {
    test(
      'ColorSwatch.fromJson parses valid JSON and uses defaults on null',
      () {
        final valid = models.ColorSwatch.fromJson({
          'name': 'Olive Silk',
          'hex': '#6E7F5E',
        });
        expect(valid.name, equals('Olive Silk'));
        expect(valid.hex, equals('#6E7F5E'));

        final fallback = models.ColorSwatch.fromJson({});
        expect(fallback.name, equals(''));
        expect(fallback.hex, equals('#000000'));
      },
    );

    test(
      'AnalysisResult computes emojis, confidence tiers, and parses JSON',
      () {
        final warmResult = AnalysisResult.fromJson({
          'tone': 4,
          'undertone': 'Warm',
          'tone_confidence': 0.88,
          'ut_confidence': 0.85,
          'best_colors': [
            {'name': 'Terracotta', 'hex': '#D66B4D'},
          ],
          'avoid_colors': [
            {'name': 'Icy Cyan', 'hex': '#9CEAEF'},
          ],
          'monk_colors': ['#f6ede4', '#f3e7db'],
        });

        expect(warmResult.tone, equals(4));
        expect(warmResult.undertoneEmoji, equals('🔥'));
        expect(warmResult.isHighConfidence, isTrue);
        expect(warmResult.isMediumConfidence, isFalse);
        expect(warmResult.bestColors.single.name, equals('Terracotta'));
        expect(warmResult.avoidColors.single.hex, equals('#9CEAEF'));

        const cool = AnalysisResult(
          tone: 2,
          undertone: 'Cool',
          toneConfidence: 0.60,
          utConfidence: 0.80,
          bestColors: [],
          avoidColors: [],
          monkColors: [],
        );
        expect(cool.undertoneEmoji, equals('❄️'));
        expect(cool.isHighConfidence, isFalse);
        expect(cool.isMediumConfidence, isTrue);

        const neutral = AnalysisResult(
          tone: 6,
          undertone: 'Neutral',
          toneConfidence: 0.30,
          utConfidence: 0.80,
          bestColors: [],
          avoidColors: [],
          monkColors: [],
        );
        expect(neutral.undertoneEmoji, equals('🌿'));
        expect(neutral.isHighConfidence, isFalse);
        expect(neutral.isMediumConfidence, isFalse);
      },
    );

    test('Exception classes format readable messages', () {
      const noFace = NoFaceDetectedException('Custom no face');
      const imgErr = ImageProcessingException('Bad image');
      expect(noFace.toString(), equals('Custom no face'));
      expect(imgErr.toString(), equals('Bad image'));
    });
  });

  group('ColorDatabase', () {
    test(
      'loads real JSON asset and returns 6 best + 6 avoid swatches for all 30 Monk combinations',
      () async {
        await colorDatabase.load();

        final hexPattern = RegExp(r'^#[0-9A-Fa-f]{6}$');
        for (var tone = 1; tone <= 10; tone++) {
          for (final undertone in ['warm', 'cool', 'neutral']) {
            final recs = colorDatabase.getRecommendations(tone, undertone);
            final best = recs['best'] ?? [];
            final avoid = recs['avoid'] ?? [];

            expect(
              best.length,
              equals(6),
              reason:
                  'Expected 6 best colors for tone=$tone undertone=$undertone',
            );
            expect(
              avoid.length,
              equals(6),
              reason:
                  'Expected 6 avoid colors for tone=$tone undertone=$undertone',
            );

            for (final swatch in [...best, ...avoid]) {
              expect(swatch.name.trim(), isNotEmpty);
              expect(hexPattern.hasMatch(swatch.hex), isTrue);
            }

            final uniqueNames = [
              ...best,
              ...avoid,
            ].map((s) => s.name.toLowerCase()).toSet();
            final uniqueHexes = [
              ...best,
              ...avoid,
            ].map((s) => s.hex.toUpperCase()).toSet();
            expect(uniqueNames.length, equals(12));
            expect(uniqueHexes.length, equals(12));

            final season = colorDatabase.getSeason(tone, undertone);
            expect(season, isNotNull);
            expect(season!.trim(), isNotEmpty);
          }
        }
      },
    );

    test(
      'aligns seasonal labels and deep-tone luminous contrast accurately',
      () async {
        await colorDatabase.load();

        expect(colorDatabase.getSeason(1, 'cool'), equals('Light Summer'));
        expect(colorDatabase.getSeason(3, 'warm'), equals('Warm Spring'));
        expect(colorDatabase.getSeason(5, 'warm'), equals('True Autumn'));
        expect(colorDatabase.getSeason(7, 'cool'), equals('Deep Winter'));

        final mst9Cool = colorDatabase.getRecommendations(9, 'cool')['best']!;
        final icySwatch = mst9Cool.firstWhere(
          (s) => s.name.toLowerCase().contains('icy'),
        );
        final icyRgb = int.parse(icySwatch.hex.substring(1), radix: 16);
        final icyColor = Color(0xFF000000 | icyRgb);
        expect(HSLColor.fromColor(icyColor).lightness, greaterThan(0.75));

        for (final tone in [8, 9, 10]) {
          for (final ut in ['warm', 'cool', 'neutral']) {
            final best = colorDatabase.getRecommendations(tone, ut)['best']!;
            final maxLightness = best
                .map(
                  (s) => HSLColor.fromColor(
                    Color(
                      0xFF000000 | int.parse(s.hex.substring(1), radix: 16),
                    ),
                  ).lightness,
                )
                .reduce((a, b) => a > b ? a : b);
            expect(maxLightness, greaterThan(0.75));
          }
        }
      },
    );

    test(
      'handles uppercase undertones and falls back cleanly on unknown values',
      () async {
        await colorDatabase.load();

        final upper = colorDatabase.getRecommendations(3, 'WARM');
        expect(upper['best'], hasLength(6));

        final unknownUt = colorDatabase.getRecommendations(3, 'OliveUnknown');
        expect(unknownUt['best'], hasLength(6));

        final invalidTone = colorDatabase.getRecommendations(99, 'warm');
        expect(invalidTone['best'], isEmpty);
        expect(invalidTone['avoid'], isEmpty);
      },
    );
  });

  group('AnalysisService Pipeline (Mocked ML Kit Channel)', () {
    const mlkitChannel = MethodChannel('google_mlkit_face_mesh_detector');

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mlkitChannel, null);
    });

    test('checkHealth returns true', () async {
      expect(await AnalysisService.checkHealth(), isTrue);
    });

    test(
      'throws NoFaceDetectedException when ML Kit returns empty list',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              mlkitChannel,
              (call) async => <dynamic>[],
            );

        await expectLater(
          AnalysisService.analyze(File('dummy_selfie.png')),
          throwsA(isA<NoFaceDetectedException>()),
        );
      },
    );

    test(
      'throws ImageProcessingException when image file bytes cannot decode',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'vistone_bad_img_',
        );
        addTearDown(() => tempDir.delete(recursive: true));
        final badFile = File('${tempDir.path}/corrupt.jpg');
        await badFile.writeAsBytes(Uint8List.fromList([0, 1, 2, 3, 4]));

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              mlkitChannel,
              (call) async => [_syntheticFaceMeshPayload()],
            );

        await expectLater(
          AnalysisService.analyze(badFile),
          throwsA(isA<ImageProcessingException>()),
        );
      },
    );

    test(
      'runs full isolate decode + SkinClassifier + ColorDatabase flow on valid portrait PNG',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'vistone_good_img_',
        );
        addTearDown(() => tempDir.delete(recursive: true));

        final image = img.Image(width: 300, height: 300);
        for (var y = 0; y < 300; y++) {
          for (var x = 0; x < 300; x++) {
            if (x > 55 && x < 245 && y > 35 && y < 260) {
              image.setPixelRgb(x, y, 224, 178, 138);
            } else {
              image.setPixelRgb(x, y, 200, 200, 200);
            }
          }
        }
        final pngFile = File('${tempDir.path}/portrait.png');
        await pngFile.writeAsBytes(img.encodePng(image));

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              mlkitChannel,
              (call) async => [_syntheticFaceMeshPayload()],
            );

        final result = await AnalysisService.analyze(pngFile);
        expect(result.tone, inInclusiveRange(1, 10));
        expect(['Warm', 'Cool', 'Neutral'], contains(result.undertone));
        expect(result.bestColors, hasLength(6));
        expect(result.avoidColors, hasLength(6));
        expect(result.monkColors, hasLength(10));
      },
    );
  });

  group('ThemeNotifier', () {
    test(
      'defaults to light, restores saved preference, toggles, and persists',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        expect(container.read(themeProvider), equals(ThemeMode.light));

        await container.read(themeProvider.notifier).toggleTheme();
        expect(container.read(themeProvider), equals(ThemeMode.dark));
        expect(prefs.getString('theme_preference'), equals('dark'));

        await container.read(themeProvider.notifier).toggleTheme();
        expect(container.read(themeProvider), equals(ThemeMode.light));
        expect(prefs.getString('theme_preference'), equals('light'));

        await container.read(themeProvider.notifier).setMode(ThemeMode.dark);
        expect(container.read(themeProvider), equals(ThemeMode.dark));

        final container2 = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container2.dispose);
        expect(container2.read(themeProvider), equals(ThemeMode.dark));
      },
    );
  });

  group('AnalysisNotifier', () {
    test(
      'starts idle, transitions through loading stages, handles errors, and resets',
      () async {
        final notifier = AnalysisNotifier();
        addTearDown(notifier.dispose);

        expect(notifier.state, isA<AnalysisIdle>());

        final future = notifier.analyze(File('non_existent_selfie_test.jpg'));
        expect(notifier.state, isA<AnalysisLoading>());
        await future;

        expect(notifier.state, isA<AnalysisError>());
        expect((notifier.state as AnalysisError).message, isNotEmpty);

        notifier.reset();
        expect(notifier.state, isA<AnalysisIdle>());
      },
    );
  });
}
