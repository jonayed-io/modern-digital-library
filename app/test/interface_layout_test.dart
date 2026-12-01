import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modern_digital_library/core/design.dart';
import 'package:modern_digital_library/showcase_screen.dart';

void main() {
  for (final scale in [1.5, 2.0]) {
    testWidgets(
      'reading space keeps every feature accessible on narrow screen at $scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: LibraryDesign.theme(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: const FeatureHub(),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(find.text('AI পাঠ সহকারী'), 400);
        expect(find.text('AI পাঠ সহকারী'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
