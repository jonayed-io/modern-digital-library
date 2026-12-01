import 'package:flutter/material.dart';
import 'design.dart';

typedef CoverLoader = Future<String> Function(String path);

class CatalogCard extends StatelessWidget {
  const CatalogCard({
    super.key,
    required this.book,
    required this.onTap,
    required this.loadCover,
  });
  final Map<String, dynamic> book;
  final VoidCallback onTap;
  final CoverLoader loadCover;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CatalogCover(
              path: book['cover_path'] as String?,
              category: book['category'] as String? ?? 'General',
              loadCover: loadCover,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    book['title'] as String,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    book['author'] as String,
                    style: const TextStyle(
                      color: Color(0xff64756d),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xffedf2ed),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          book['category'] as String,
                          style: const TextStyle(
                            fontSize: 11,
                            color: LibraryDesign.ink,
                          ),
                        ),
                      ),
                      Text(
                        '👍 ${book['likes']}   👎 ${book['dislikes']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            const Icon(Icons.chevron_right, size: 20, color: LibraryDesign.ink),
          ],
        ),
      ),
    ),
  );
}

class CatalogCover extends StatefulWidget {
  const CatalogCover({
    super.key,
    required this.path,
    required this.category,
    required this.loadCover,
  });
  final String? path;
  final String category;
  final CoverLoader loadCover;
  @override
  State<CatalogCover> createState() => _CatalogCoverState();
}

class _CatalogCoverState extends State<CatalogCover> {
  Future<String>? url;
  void resolve() {
    url = widget.path == null || widget.path!.isEmpty
        ? null
        : Future.sync(() => widget.loadCover(widget.path!));
  }

  @override
  void initState() {
    super.initState();
    resolve();
  }

  @override
  void didUpdateWidget(CatalogCover old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) resolve();
  }

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Semantics(
      label: '${widget.category} বিষয়ের আঁকা বিকল্প প্রচ্ছদ',
      child: CustomPaint(painter: CategoryArt(widget.category)),
    );
    return SizedBox(
      width: 76,
      height: 108,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: url == null
            ? fallback()
            : FutureBuilder<String>(
                future: url,
                builder: (context, s) {
                  if (!s.hasData) return fallback();
                  return Image.network(
                    s.data!,
                    fit: BoxFit.cover,
                    semanticLabel: 'বইয়ের প্রচ্ছদ',
                    errorBuilder: (_, error, stack) => fallback(),
                    loadingBuilder: (context, child, progress) =>
                        progress == null ? child : fallback(),
                  );
                },
              ),
      ),
    );
  }
}

// Original vector cover artwork. It is a category illustration, not a claimed publisher cover.
class CategoryArt extends CustomPainter {
  CategoryArt(this.category);
  final String category;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 76, size.height / 108);
    final colors = {
      'Literature': const Color(0xff695477),
      'Islamic': const Color(0xff23715c),
      'Grammar': const Color(0xff3c6092),
      'Health': const Color(0xffa35367),
      'Education': const Color(0xff8c6b32),
      'Science': const Color(0xff245d70),
      'Technology': const Color(0xff325f5a),
      'History': const Color(0xff985947),
    };
    final base = colors[category] ?? LibraryDesign.ink;
    canvas.drawRect(const Rect.fromLTWH(0, 0, 76, 108), Paint()..color = base);
    canvas.drawCircle(
      const Offset(59, 22),
      21,
      Paint()..color = const Color(0xffe6cb8d).withValues(alpha: .22),
    );
    canvas.drawCircle(
      const Offset(21, 47),
      30,
      Paint()..color = Colors.white.withValues(alpha: .05),
    );
    final gold = Paint()..color = const Color(0xffefd6a0);
    if (category == 'Islamic') {
      canvas.drawCircle(const Offset(36, 35), 19, gold);
      canvas.drawCircle(const Offset(44, 29), 17, Paint()..color = base);
      canvas.drawCircle(const Offset(56, 43), 3, gold);
    } else if (category == 'Health') {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(31, 16, 14, 42),
          const Radius.circular(3),
        ),
        gold,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(17, 30, 42, 14),
          const Radius.circular(3),
        ),
        gold,
      );
    } else if (category == 'Grammar') {
      final text = TextPainter(
        text: const TextSpan(
          text: 'Aa',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xffefd6a0),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset((76 - text.width) / 2, 16));
      canvas.drawLine(
        const Offset(20, 57),
        const Offset(56, 57),
        gold..strokeWidth = 2,
      );
    } else if (category == 'Education') {
      final cap = Path()
        ..moveTo(9, 30)
        ..lineTo(38, 15)
        ..lineTo(67, 30)
        ..lineTo(38, 45)
        ..close();
      canvas.drawPath(cap, gold);
      canvas.drawRect(const Rect.fromLTWH(23, 42, 30, 10), gold);
      canvas.drawLine(
        const Offset(64, 31),
        const Offset(64, 55),
        gold..strokeWidth = 2,
      );
    } else if (category == 'Science') {
      canvas.drawCircle(const Offset(38, 36), 5, gold);
      for (final angle in [0.0, 1.05, -1.05]) {
        canvas.save();
        canvas.translate(38, 36);
        canvas.rotate(angle);
        canvas.drawOval(
          const Rect.fromLTWH(-24, -9, 48, 18),
          Paint()
            ..color = const Color(0xffefd6a0)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        canvas.restore();
      }
    } else if (category == 'Technology') {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(18, 20, 40, 30),
          const Radius.circular(4),
        ),
        gold,
      );
      canvas.drawRect(
        const Rect.fromLTWH(22, 24, 32, 21),
        Paint()..color = base,
      );
      canvas.drawLine(
        const Offset(13, 55),
        const Offset(63, 55),
        gold..strokeWidth = 3,
      );
      canvas.drawLine(
        const Offset(29, 32),
        const Offset(25, 35),
        gold..strokeWidth = 2,
      );
      canvas.drawLine(const Offset(25, 35), const Offset(29, 38), gold);
      canvas.drawLine(const Offset(47, 32), const Offset(51, 35), gold);
      canvas.drawLine(const Offset(51, 35), const Offset(47, 38), gold);
    } else if (category == 'History') {
      final roof = Path()
        ..moveTo(10, 29)
        ..lineTo(38, 13)
        ..lineTo(66, 29)
        ..close();
      canvas.drawPath(roof, gold);
      for (final x in [18.0, 34.0, 50.0]) {
        canvas.drawRect(Rect.fromLTWH(x, 33, 8, 25), gold);
      }
      canvas.drawRect(const Rect.fromLTWH(12, 61, 52, 4), gold);
    } else {
      canvas.drawCircle(const Offset(54, 25), 10, gold);
      final hills = Path()
        ..moveTo(0, 59)
        ..quadraticBezierTo(30, 22, 76, 61)
        ..lineTo(76, 72)
        ..lineTo(0, 72)
        ..close();
      canvas.drawPath(
        hills,
        Paint()..color = Colors.white.withValues(alpha: .15),
      );
    }
    final book = Path()
      ..moveTo(12, 78)
      ..quadraticBezierTo(25, 72, 38, 78)
      ..quadraticBezierTo(51, 72, 64, 78)
      ..lineTo(64, 95)
      ..quadraticBezierTo(50, 89, 38, 95)
      ..quadraticBezierTo(26, 89, 12, 95)
      ..close();
    canvas.drawPath(book, Paint()..color = const Color(0xfffff3d4));
    canvas.drawLine(
      const Offset(38, 78),
      const Offset(38, 95),
      Paint()
        ..color = base.withValues(alpha: .5)
        ..strokeWidth = 1,
    );
    for (final y in [81.0, 85.0, 89.0]) {
      canvas.drawLine(
        Offset(17, y),
        Offset(32, y - 1),
        Paint()..color = base.withValues(alpha: .3),
      );
      canvas.drawLine(
        Offset(44, y - 1),
        Offset(59, y),
        Paint()..color = base.withValues(alpha: .3),
      );
    }
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 5, 108),
      Paint()..color = Colors.black.withValues(alpha: .12),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(CategoryArt old) => old.category != category;
}
