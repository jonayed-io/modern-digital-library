import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modern_digital_library/core/catalog_card.dart';
import 'package:modern_digital_library/core/design.dart';

void main() {
  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('catalog cover and long title fit at text scale $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: LibraryDesign.theme(),
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Scaffold(
              body: ListView(
                children: [
                  CatalogCard(
                    book: {
                      'title':
                          'A very long book title about local history and learning',
                      'author': 'An author with a long name',
                      'category': 'History',
                      'likes': 10,
                      'dislikes': 0,
                      'cover_path': null,
                    },
                    onTap: () => tapped = true,
                    loadCover: (_) async =>
                        throw StateError('must not load absent cover'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.text('A very long book title about local history and learning'),
      );
      expect(tapped, isTrue);
    });
  }
  testWidgets('failed cover signing keeps a category illustration', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CatalogCover(
            path: 'cover.jpg',
            category: 'Science',
            loadCover: (_) async => throw StateError('offline'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomPaint), findsWidgets);
  });
  testWidgets('legacy compact book cover tolerates constrained height', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListTile(
            leading: BookCover(title: 'Window Seat story with a long title'),
            title: const Text('Book'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
