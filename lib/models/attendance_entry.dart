import 'package:hive/hive.dart';

part 'attendance_entry.g.dart';

@HiveType(typeId: 3)
class AttendanceEntry extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  List<int> attendedPeriodIndices; // which periods were marked PRESENT

  AttendanceEntry({
    required this.id,
    required this.date,
    required this.attendedPeriodIndices,
  });
}
