import 'package:flutter/material.dart';

abstract final class LibraryDesign {
  static const ink = Color(0xff173f35);
  static const gold = Color(0xffc28b40);
  static const paper = Color(0xfff6f5ef);
  static ThemeData theme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: ink,
      primary: ink,
      secondary: gold,
      surface: paper,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xffe7ece6)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xffd9e4de)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xffd9e4de)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: ink,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
      dividerTheme: const DividerThemeData(color: Color(0xffe0e7df), space: 28),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xffedf3ed),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color(0xffe3eee8),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.w800, color: ink),
        headlineSmall: TextStyle(fontWeight: FontWeight.w800, color: ink),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, color: ink),
      ),
    );
  }
}

class ReadingHero extends StatelessWidget {
  const ReadingHero({
    super.key,
    this.title = 'একটি বই,\nএকটি নতুন পৃথিবী।',
    this.subtitle = 'আপনার শেখার যাত্রা এখান থেকেই শুরু।',
  });
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact =
          constraints.maxWidth < 330 ||
          MediaQuery.textScalerOf(context).scale(1) > 1.3;
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            colors: [Color(0xff103b32), Color(0xff326453)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x18173f35),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -24,
              top: -35,
              child: Container(
                width: 155,
                height: 155,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .045),
                ),
              ),
            ),
            Positioned(
              right: 15,
              bottom: -65,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .035),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'MODERN LIBRARY',
                            style: TextStyle(
                              color: Color(0xffefdbac),
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 23 : 26,
                            fontWeight: FontWeight.w800,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: Color(0xffd6e7dd),
                            height: 1.6,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 15),
                    const SizedBox(
                      width: 76,
                      height: 110,
                      child: CustomPaint(painter: ReadingBooksArt()),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class ReadingBooksArt extends CustomPainter {
  const ReadingBooksArt();
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint();
    canvas.drawCircle(
      const Offset(45, 36),
      31,
      p..color = const Color(0x1aefdbac),
    );
    for (final book in [
      (10.0, 66.0, 58.0, const Color(0xffdab776)),
      (5.0, 51.0, 60.0, const Color(0xffa5beb0)),
      (14.0, 36.0, 54.0, const Color(0xffeee0b9)),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(book.$1, book.$2, book.$3, 13),
          const Radius.circular(3),
        ),
        p..color = book.$4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(book.$1 + 8, book.$2 + 3, book.$3 - 10, 7),
          const Radius.circular(2),
        ),
        p..color = const Color(0xfffffae9),
      );
    }
    canvas.drawLine(
      const Offset(52, 18),
      const Offset(52, 28),
      p
        ..color = const Color(0xffedcf8f)
        ..strokeWidth = 2,
    );
    canvas.drawLine(const Offset(47, 23), const Offset(57, 23), p);
    canvas.drawCircle(
      const Offset(20, 21),
      2,
      p..color = const Color(0xffedcf8f),
    );
  }

  @override
  bool shouldRepaint(ReadingBooksArt old) => false;
}

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.title,
    this.category = 'General',
    this.width = 62,
    this.height = 82,
  });
  final String title, category;
  final double width, height;
  @override
  Widget build(BuildContext context) {
    final colors = {
      'Science': const Color(0xff355b70),
      'Technology': const Color(0xff72593d),
      'History': const Color(0xff8a5044),
      'Literature': const Color(0xff695577),
      'Islamic': const Color(0xff23715c),
      'Grammar': const Color(0xff3c6092),
      'Health': const Color(0xffa35367),
      'Education': const Color(0xff8c6b32),
    };
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors[category] ?? LibraryDesign.ink,
        borderRadius: BorderRadius.circular(9),
        boxShadow: const [
          BoxShadow(
            color: Color(0x16000000),
            blurRadius: 8,
            offset: Offset(2, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: width - 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  color: Color(0xffe7c991),
                  size: 20,
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
