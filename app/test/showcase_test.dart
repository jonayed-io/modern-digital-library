import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modern_digital_library/core/book_classifier.dart';
import 'package:modern_digital_library/core/design.dart';
import 'package:modern_digital_library/showcase_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'offline model predicts bilingual topics and rejects unknown input',
    () async {
      final model = await BookClassifier.load();
      expect(model.predict('physics chemistry biology').category, 'Science');
      expect(
        model.predict('programming computer software').category,
        'Technology',
      );
      expect(model.predict('ইতিহাস রাজা সভ্যতা').category, 'History');
      final unknown = model.predict('12345 qzxv');
      expect(unknown.category, 'Unknown');
      expect(unknown.knownWords, 0);
      expect(
        model.predict('physics').probability.values.reduce((a, b) => a + b),
        closeTo(1, .00001),
      );
    },
  );
  testWidgets(
    'reading space fits a small mobile screen and prediction updates without submit',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(theme: LibraryDesign.theme(), home: const FeatureHub()),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(find.text('বইয়ের বিষয় অনুমান'), 200);
      final model = await tester.runAsync(BookClassifier.load);
      await tester.pumpWidget(
        MaterialApp(
          theme: LibraryDesign.theme(),
          home: PredictionScreen(classifier: Future.value(model!)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'physics chemistry biology',
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Science'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}
