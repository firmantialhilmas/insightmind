import 'package:hive/hive.dart';

part 'screening_record.g.dart';

@HiveType(typeId: 0)
class ScreeningRecord extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime timestamp;

  @HiveField(2)
  num score;

  @HiveField(3)
  String category;

  @HiveField(4)
  Map<String, dynamic> answers;

  ScreeningRecord({
    required this.id,
    required this.timestamp,
    required this.score,
    required this.category,
    required this.answers,
  });
}
