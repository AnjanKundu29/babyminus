import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../utils/constants.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _keySaveHistory = keySaveScoreHistory;
  static const String _prefixBest = 'best_';

  Box<dynamic>? _settingsBox;

  Future<void> ensureOpen() async {
    _settingsBox ??= await Hive.openBox<dynamic>(settingsBoxName);
  }

  bool get saveScoreHistory {
    if (_settingsBox == null) return true;
    return _settingsBox!.get(_keySaveHistory, defaultValue: true) as bool;
  }

  Future<void> setSaveScoreHistory(bool value) async {
    await ensureOpen();
    await _settingsBox!.put(_keySaveHistory, value);
    notifyListeners();
  }

  int getBestScore(String mode) {
    if (_settingsBox == null) return 0;
    return _settingsBox!.get(_prefixBest + mode, defaultValue: 0) as int;
  }

  /// Returns the best score across all modes for display on home.
  int get globalBestScore {
    if (_settingsBox == null) return 0;
    int best = 0;
    for (final mode in [modeAddition, modeSubtraction, modeMultiplication, modeDivision, modeMixed]) {
      final v = _settingsBox!.get(_prefixBest + mode, defaultValue: 0) as int;
      if (v > best) best = v;
    }
    return best;
  }

  Future<void> setBestScoreIfHigher(String mode, int score) async {
    await ensureOpen();
    final key = _prefixBest + mode;
    final current = _settingsBox!.get(key, defaultValue: 0) as int;
    if (score > current) {
      await _settingsBox!.put(key, score);
      notifyListeners();
    }
  }
}
