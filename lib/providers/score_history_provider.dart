import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/score_record.dart';
import '../utils/constants.dart';

class ScoreHistoryProvider extends ChangeNotifier {
  Box<ScoreRecord>? _box;
  List<ScoreRecord> _records = [];

  List<ScoreRecord> get records => List.unmodifiable(_records);

  Future<void> ensureOpen() async {
    if (_box != null) return;
    _box = await Hive.openBox<ScoreRecord>(scoreHistoryBoxName);
    _load();
  }

  void _load() {
    _records = _box?.values.toList() ?? [];
    _records.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    notifyListeners();
  }

  Future<void> addRecord(ScoreRecord record) async {
    await ensureOpen();
    await _box!.add(record);
    _records.insert(0, record);
    notifyListeners();
  }

  Future<void> clear() async {
    await ensureOpen();
    await _box!.clear();
    _records = [];
    notifyListeners();
  }
}
