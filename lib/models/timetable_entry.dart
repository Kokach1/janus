import 'package:hive/hive.dart';

part 'timetable_entry.g.dart';

@HiveType(typeId: 1)
class TimetableEntry extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  int dayOfWeek; // 1=Mon, 2=Tue, ... 5=Fri

  @HiveField(2)
  int periodIndex; // 0-5

  @HiveField(3)
  String? subjectId; // null = free period

  TimetableEntry({
    required this.id,
    required this.dayOfWeek,
    required this.periodIndex,
    this.subjectId,
  });
}
