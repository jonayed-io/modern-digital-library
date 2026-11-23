import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';

class BookPrediction {
  const BookPrediction(this.category, this.probability, this.knownWords);
  final String category;
  final Map<String, double> probability;
  final int knownWords;
}

class BookClassifier {
  BookClassifier(this.model);
  final Map<String, dynamic> model;
  static Future<BookClassifier> load() async => BookClassifier(
    jsonDecode(await rootBundle.loadString('assets/ml/book_category.json'))
        as Map<String, dynamic>,
  );

  BookPrediction predict(String text) {
    final classes = (model['classes'] as List).cast<String>();
    final vocabulary = (model['vocabulary'] as List).cast<String>().toSet();
    final words = RegExp(r'[a-z]+|[\u0980-\u09ff]+')
        .allMatches(text.toLowerCase())
        .map((m) => m.group(0)!)
        .where(vocabulary.contains)
        .toList();
    final scores = <String, double>{};
    for (final category in classes) {
      scores[category] = (model['log_prior'][category] as num).toDouble();
      for (final word in words) {
        scores[category] =
            scores[category]! +
            (model['log_probability'][category][word] as num).toDouble();
      }
    }
    final maximum = scores.values.reduce(math.max);
    final exponent = scores.map((k, v) => MapEntry(k, math.exp(v - maximum)));
    final sum = exponent.values.reduce((a, b) => a + b);
    final probabilities = exponent.map((k, v) => MapEntry(k, v / sum));
    final best = classes.reduce(
      (a, b) => probabilities[a]! > probabilities[b]! ? a : b,
    );
    return BookPrediction(
      words.isEmpty ? 'Unknown' : best,
      probabilities,
      words.length,
    );
  }
}
