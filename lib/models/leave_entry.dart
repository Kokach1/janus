import 'package:hive/hive.dart';

part 'leave_entry.g.dart';

@HiveType(typeId: 2)
class LeaveEntry extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  List<int> periodIndices; // which periods were missed (0-5)

  @HiveField(3)
  String leaveType; // 'general' or 'duty'

  @HiveField(4)
  String? note;

  LeaveEntry({
    required this.id,
    required this.date,
    required this.periodIndices,
    required this.leaveType,
    this.note,
  });
}
