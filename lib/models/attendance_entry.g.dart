// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_entry.dart';

class AttendanceEntryAdapter extends TypeAdapter<AttendanceEntry> {
  @override
  final int typeId = 3;

  @override
  AttendanceEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AttendanceEntry(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      attendedPeriodIndices: (fields[2] as List).cast<int>(),
    );
  }

  @override
  void write(BinaryWriter writer, AttendanceEntry obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.attendedPeriodIndices);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttendanceEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
