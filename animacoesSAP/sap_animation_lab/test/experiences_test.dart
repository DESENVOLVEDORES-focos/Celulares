import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sap_animation_lab/lab/animation_registry.dart';
import 'package:sap_animation_lab/main.dart';

/// Teste "monkey": abre cada experiência em tamanhos diferentes e executa toques e
/// arrastos aleatórios. Qualquer exceção (inclusive overflow de layout) reprova o teste.
Future<void> _loadFonts() async {
  const fonts = {
    'SpaceGrotesk': ['SpaceGrotesk_400Regular', 'SpaceGrotesk_500Medium', 'SpaceGrotesk_700Bold'],
    'Unbounded': ['Unbounded_500Medium', 'Unbounded_700Bold', 'Unbounded_800ExtraBold'],
    'BebasNeue': ['BebasNeue_400Regular'],
    'PlayfairDisplay': ['PlayfairDisplay_700Bold', 'PlayfairDisplay_400Regular_Italic'],
    'SpaceMono': ['SpaceMono_400Regular', 'SpaceMono_700Bold'],
  };
  for (final e in fonts.entries) {
    final loader = FontLoader(e.key);
    for (final f in e.value) {
      loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await loader.load();
  }
}

Widget _host(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      scrollBehavior: const LabScrollBehavior(),
      theme: ThemeData(brightness: Brightness.dark, fontFamily: 'SpaceGrotesk'),
      home: Scaffold(
        backgroundColor: const Color(0xFF0B0B10),
        body: Material(type: MaterialType.transparency, child: child),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  test('registro possui ao menos 20 experiências distintas', () {
    expect(kExperiences.length, greaterThanOrEqualTo(20));
    expect({for (final e in kExperiences) e.title}.length, kExperiences.length);
  });

  testWidgets('laboratório abre galeria e visualizador', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SapAnimationLabApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('SAP Animation Lab'), findsOneWidget);
    await tester.tap(find.text('Começar pela 01'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('EXPERIÊNCIA 01'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('EXPERIÊNCIA 02'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('visualizador do laboratório em ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SapAnimationLabApp());
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Comparar 01 × 02'));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Reiniciar (R)'));
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.byTooltip('Moldura de celular'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byTooltip('Próxima (→)'));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      if (size.width < 980) {
        await tester.tap(find.byTooltip('Informações'));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.byTooltip('Voltar à galeria (Esc)'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('SAP Animation Lab'), findsOneWidget);
    });
  }

  const sizes = [Size(330, 640), Size(240, 420), Size(560, 720)];
  for (final e in kExperiences) {
    for (final size in sizes) {
      testWidgets('experiência ${e.code} em ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_host(Builder(builder: e.builder)));
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull, reason: 'falha ao montar');
        final rnd = Random(e.number * 31 + size.width.toInt());
        for (var i = 0; i < 32; i++) {
          await tester.pump(const Duration(milliseconds: 120));
          final p = Offset(size.width * (.08 + .84 * rnd.nextDouble()), size.height * (.06 + .88 * rnd.nextDouble()));
          if (i % 4 == 3) {
            final d = Offset((rnd.nextDouble() - .5) * size.width * .8, (rnd.nextDouble() - .5) * size.height * .5);
            await tester.dragFrom(p, d);
          } else {
            await tester.tapAt(p);
          }
          await tester.pump(const Duration(milliseconds: 1100));
          final ex = tester.takeException();
          expect(ex is FlutterError ? ex.toStringDeep().split('\n').take(40).join('\n') : ex, isNull, reason: 'exceção após a interação $i em ${p.dx.toInt()},${p.dy.toInt()}');
        }
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
