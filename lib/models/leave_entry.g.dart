// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leave_entry.dart';

class LeaveEntryAdapter extends TypeAdapter<LeaveEntry> {
  @override
  final int typeId = 2;

  @override
  LeaveEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LeaveEntry(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      periodIndices: (fields[2] as List).cast<int>(),
      leaveType: fields[3] as String,
      note: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, LeaveEntry obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.periodIndices)
      ..writeByte(3)
      ..write(obj.leaveType)
      ..writeByte(4)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeaveEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
