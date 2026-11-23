import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modern_digital_library/main.dart';

void main() {
  testWidgets(
    'missing cloud setup fails closed without exposing login actions',
    (tester) async {
      await tester.pumpWidget(
        const LibraryApp(setupError: 'Firebase সংযোগ প্রস্তুত নয়।'),
      );
      expect(find.text('Firebase সংযোগ প্রস্তুত নয়।'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
