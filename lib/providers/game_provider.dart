import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/score_record.dart';
import '../utils/constants.dart';
import '../utils/question_generator.dart';
import 'score_history_provider.dart';
import 'settings_provider.dart';

class GameProvider extends ChangeNotifier {
  GameProvider({
    required this.settingsProvider,
    required this.scoreHistoryProvider,
  });

  final SettingsProvider settingsProvider;
  final ScoreHistoryProvider scoreHistoryProvider;

  String _operationMode = modeMixed;
  int _num1 = 0;
  int _num2 = 0;
  String _operationSymbol = '+';
  int _correctAnswer = 0;
  List<int> _options = [];
  int _score = 0;
  int _streak = 0;
  double _timeProgress = 1.0;
  Timer? _timer;
  bool _gameOver = false;
  int? _finalScore;

  String get operationMode => _operationMode;
  int get num1 => _num1;
  int get num2 => _num2;
  String get operationSymbol => _operationSymbol;
  int get correctAnswer => _correctAnswer;
  List<int> get options => List.unmodifiable(_options);
  int get score => _score;
  int get streak => _streak;
  double get timeProgress => _timeProgress;
  bool get isGameOver => _gameOver;
  int? get finalScore => _finalScore;

  int get _difficultyLevel => (_score ~/ 5).clamp(0, 5);

  void startNewGame(String mode) {
    _operationMode = mode;
    _gameOver = false;
    _finalScore = null;
    _score = 0;
    _streak = 0;
    _generateQuestion();
    _startTimer();
    notifyListeners();
  }

  void _generateQuestion() {
    final result = QuestionGenerator.generate(
      operationMode: _operationMode,
      level: _difficultyLevel,
    );
    _num1 = result.num1;
    _num2 = result.num2;
    _operationSymbol = result.operation;
    _correctAnswer = result.correctAnswer;
    _options = result.options;
  }

  void _startTimer() {
    _timer?.cancel();
    _timeProgress = 1.0;
    _timer = Timer.periodic(const Duration(milliseconds: timerTickMs), (_) {
      _timeProgress -= timerDecrementPerTick;
      if (_timeProgress <= 0) {
        _endGame();
        return;
      }
      notifyListeners();
    });
  }

  void selectAnswer(int value) {
    if (_gameOver) return;
    if (value == _correctAnswer) {
      _score++;
      _streak++;
      _generateQuestion();
      _startTimer();
    } else {
      _endGame();
    }
    notifyListeners();
  }

  void _endGame() {
    _timer?.cancel();
    _timer = null;
    _gameOver = true;
    _finalScore = _score;

    settingsProvider.setBestScoreIfHigher(_operationMode, _score);

    if (settingsProvider.saveScoreHistory) {
      scoreHistoryProvider.addRecord(ScoreRecord(
        score: _score,
        dateTime: DateTime.now(),
        operationMode: _operationMode,
      ));
    }

    notifyListeners();
  }

  void clearGameOverState() {
    _gameOver = false;
    _finalScore = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
