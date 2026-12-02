// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

Future<void> _pumpPortraitCalculator(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const CalculadoraApp());
}

void main() {
  testWidgets('calculator performs an addition', (WidgetTester tester) async {
    await _pumpPortraitCalculator(tester);

    await tester.tap(find.text('1').last);
    await tester.tap(find.text('2').last);
    await tester.tap(find.text('+').last);
    await tester.tap(find.text('3').last);
    await tester.tap(find.text('=').last);
    await tester.pumpAndSettle();

    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('calculator reports division by zero', (
    WidgetTester tester,
  ) async {
    await _pumpPortraitCalculator(tester);

    await tester.tap(find.text('8').last);
    await tester.tap(find.text('÷').last);
    await tester.tap(find.text('0').last);
    await tester.tap(find.text('=').last);
    await tester.pumpAndSettle();

    expect(find.text('Error'), findsOneWidget);
    expect(find.text('No se puede dividir entre cero'), findsOneWidget);
  });

  testWidgets('calculator respects mathematical precedence', (
    WidgetTester tester,
  ) async {
    await _pumpPortraitCalculator(tester);

    await tester.tap(find.text('2').last);
    await tester.tap(find.text('+').last);
    await tester.tap(find.text('3').last);
    await tester.tap(find.text('×').last);
    await tester.tap(find.text('4').last);
    await tester.tap(find.text('=').last);
    await tester.pumpAndSettle();

    expect(find.text('14'), findsOneWidget);
  });

  testWidgets('calculator can continue after clearing a division error', (
    WidgetTester tester,
  ) async {
    await _pumpPortraitCalculator(tester);

    await tester.tap(find.text('8').last);
    await tester.tap(find.text('÷').last);
    await tester.tap(find.text('0').last);
    await tester.tap(find.text('=').last);
    await tester.tap(find.text('AC').last);
    await tester.tap(find.text('6').last);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('calculator-display')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('calculator-display')))
          .data,
      '6',
    );
    expect(find.text('Error'), findsNothing);
  });

  testWidgets('scientific panel opens from the standard layout', (
    WidgetTester tester,
  ) async {
    await _pumpPortraitCalculator(tester);

    await tester.tap(find.text('Científica'));
    await tester.pumpAndSettle();

    expect(find.text('sin'), findsOneWidget);
    expect(find.text('2nd'), findsOneWidget);
  });

  testWidgets('landscape layout shows the scientific panel without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(840, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CalculadoraApp());
    await tester.pumpAndSettle();

    expect(find.text('2nd'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact portrait layout keeps buttons within the screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CalculadoraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Científica'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('2nd'), findsOneWidget);
  });

  testWidgets('toggles Liquid Glass mode and light/dark palettes cleanly', (
    WidgetTester tester,
  ) async {
    await _pumpPortraitCalculator(tester);

    // Liquid Glass starts active ("Cristal")
    expect(find.text('Cristal'), findsOneWidget);
    await tester.tap(find.text('Cristal'));
    await tester.pumpAndSettle();
    expect(find.text('Clásico'), findsOneWidget);

    // Switch back to Liquid Glass and cycle through Obsidiana -> Aurora -> Perla.
    await tester.tap(find.text('Clásico'));
    await tester.pumpAndSettle();
    expect(find.text('Cristal'), findsOneWidget);
    expect(find.text('Obsidiana'), findsOneWidget);

    await tester.tap(find.text('Obsidiana'));
    await tester.pumpAndSettle();
    expect(find.text('Aurora'), findsOneWidget);

    await tester.tap(find.text('Aurora'));
    await tester.pumpAndSettle();
    expect(find.text('Perla'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
