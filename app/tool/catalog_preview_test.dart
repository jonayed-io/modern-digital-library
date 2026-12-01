// Render the actual Flutter widgets without launching an emulator.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modern_digital_library/core/design.dart';
import 'package:modern_digital_library/core/catalog_card.dart';

void main() {
  testWidgets('render actual reading space and offline prediction', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    final loader = FontLoader('PreviewBangla');
    loader.addFont(
      Future.value(
        ByteData.sublistView(
          File('/System/Library/Fonts/KohinoorBangla.ttc').readAsBytesSync(),
        ),
      ),
    );
    await loader.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File(
              '../.tools/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
            ).readAsBytesSync(),
          ),
        ),
      );
    await icons.load();
    final theme = LibraryDesign.theme();
    final key = GlobalKey();
    Future<void> capture(Widget screen, String name) async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme.copyWith(
              appBarTheme: theme.appBarTheme.copyWith(
                titleTextStyle: theme.appBarTheme.titleTextStyle!.copyWith(
                  fontFamily: 'PreviewBangla',
                ),
              ),
              textTheme: theme.textTheme.apply(fontFamily: 'PreviewBangla'),
            ),
            home: screen,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '../artifacts/$name.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    await capture(
      Scaffold(
        appBar: AppBar(title: const Text('বইয়ের লাইব্রেরি')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final row in [
              ('Small Poems', 'Literature'),
              ('Local History Notebook', 'History'),
              ('Computer Basics', 'Technology'),
              ('Light and Shadows', 'Science'),
            ])
              CatalogCard(
                book: {
                  'title': row.$1,
                  'author': 'Modern Library Learning Series',
                  'category': row.$2,
                  'likes': 0,
                  'dislikes': 0,
                  'cover_path': null,
                },
                onTap: () {},
                loadCover: (_) async => '',
              ),
          ],
        ),
      ),
      'catalog-covers-preview',
    );
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
