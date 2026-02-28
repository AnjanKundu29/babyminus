import 'package:hive/hive.dart';

class ScoreRecord extends HiveObject {
  final int score;
  final DateTime dateTime;
  final String operationMode;

  ScoreRecord({
    required this.score,
    required this.dateTime,
    required this.operationMode,
  });
}

class ScoreRecordAdapter extends TypeAdapter<ScoreRecord> {
  @override
  final int typeId = 0;

  @override
  ScoreRecord read(BinaryReader reader) {
    return ScoreRecord(
      score: reader.readInt(),
      dateTime: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      operationMode: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, ScoreRecord obj) {
    writer.writeInt(obj.score);
    writer.writeInt(obj.dateTime.millisecondsSinceEpoch);
    writer.writeString(obj.operationMode);
  }
}
