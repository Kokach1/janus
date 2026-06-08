import 'package:hive/hive.dart';

part 'subject.g.dart';

@HiveType(typeId: 0)
class Subject extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String shortName;

  @HiveField(3)
  String? teacherName;

  @HiveField(4)
  int colorValue; // Color stored as int (e.g., 0xFFCE3FFF)

  Subject({
    required this.id,
    required this.name,
    required this.shortName,
    this.teacherName,
    required this.colorValue,
  });

  Subject copyWith({
    String? id,
    String? name,
    String? shortName,
    String? teacherName,
    int? colorValue,
  }) {
    return Subject(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      teacherName: teacherName ?? this.teacherName,
      colorValue: colorValue ?? this.colorValue,
    );
  }
}
