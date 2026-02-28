import 'dart:math';

import '../utils/constants.dart';

/// Result of generating one question: operands, correct answer, and wrong options.
class QuestionResult {
  final int num1;
  final int num2;
  final String operation; // '+', '-', '*', '/'
  final int correctAnswer;
  final List<int> options;

  QuestionResult({
    required this.num1,
    required this.num2,
    required this.operation,
    required this.correctAnswer,
    required this.options,
  });
}

/// Generates math questions for a given operation mode and difficulty level.
/// Level 0-5: higher = larger numbers / harder.
class QuestionGenerator {
  static const int _maxLevel = 5;
  static final Random _random = Random();

  /// level: 0..5 (e.g. from score: min(5, score ~/ 5))
  static QuestionResult generate({
    required String operationMode,
    required int level,
  }) {
    final int safeLevel = level.clamp(0, _maxLevel);
    switch (operationMode) {
      case modeAddition:
        return _generateAddition(safeLevel);
      case modeSubtraction:
        return _generateSubtraction(safeLevel);
      case modeMultiplication:
        return _generateMultiplication(safeLevel);
      case modeDivision:
        return _generateDivision(safeLevel);
      case modeMixed:
        final modes = [modeAddition, modeSubtraction, modeMultiplication, modeDivision];
        return generate(operationMode: modes[_random.nextInt(modes.length)], level: safeLevel);
      default:
        return _generateAddition(safeLevel);
    }
  }

  static int _maxForLevel(int level) {
    // easy 1-20, then 1-50, 1-100, 1-200, 1-500, 1-999
    const limits = [20, 50, 100, 200, 500, 999];
    return limits[level.clamp(0, limits.length - 1)];
  }

  static QuestionResult _generateAddition(int level) {
    final maxVal = _maxForLevel(level);
    final num1 = _random.nextInt(maxVal) + 1;
    final num2 = _random.nextInt(maxVal) + 1;
    final correct = num1 + num2;
    final options = _wrongOptions(correct, 3, allowNegative: false);
    return QuestionResult(num1: num1, num2: num2, operation: '+', correctAnswer: correct, options: options);
  }

  static QuestionResult _generateSubtraction(int level) {
    final maxVal = _maxForLevel(level);
    final num1 = _random.nextInt(maxVal) + 1;
    final num2 = _random.nextInt(num1) + 1;
    final correct = num1 - num2;
    final options = _wrongOptions(correct, 3, allowNegative: false);
    return QuestionResult(num1: num1, num2: num2, operation: '-', correctAnswer: correct, options: options);
  }

  static QuestionResult _generateMultiplication(int level) {
    // Level 0: up to 5x5, then 12x12, then larger
    final maxFactor = level <= 1 ? 5 : (level <= 2 ? 12 : 15 + level * 2);
    final num1 = _random.nextInt(maxFactor) + 1;
    final num2 = _random.nextInt(maxFactor) + 1;
    final correct = num1 * num2;
    final options = _wrongOptions(correct, 3, allowNegative: false);
    return QuestionResult(num1: num1, num2: num2, operation: '*', correctAnswer: correct, options: options);
  }

  static QuestionResult _generateDivision(int level) {
    final maxFactor = level <= 1 ? 5 : (level <= 2 ? 12 : 15);
    final divisor = _random.nextInt(maxFactor) + 1;
    final quotient = _random.nextInt(maxFactor) + 1;
    final num1 = divisor * quotient;
    final num2 = divisor;
    final correct = quotient;
    final options = _wrongOptions(correct, 3, allowNegative: false);
    return QuestionResult(num1: num1, num2: num2, operation: '/', correctAnswer: correct, options: options);
  }

  static List<int> _wrongOptions(int correct, int count, {bool allowNegative = false, bool multiplicative = false}) {
    final Set<int> used = {correct};
    final List<int> wrong = [];
    final int delta = multiplicative ? (correct.clamp(1, 20)) : 10;
    while (wrong.length < count) {
      final int offset = correct + _random.nextInt(delta * 2 + 1) - delta;
      if (offset == correct) continue;
      if (!allowNegative && offset < 0) continue;
      if (used.add(offset)) wrong.add(offset);
    }
    wrong.add(correct);
    wrong.shuffle(_random);
    return wrong;
  }
}
