import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/attendance_entry.dart';
import '../services/database_service.dart';

class AttendanceProvider extends ChangeNotifier {
  final DatabaseService _db;

  AttendanceProvider(this._db);

  bool isTodayMarked() => _db.isTodayAttendanceMarked();

  AttendanceEntry? getForDate(DateTime date) => _db.getAttendanceForDate(date);

  List<AttendanceEntry> getAll() => _db.getAllAttendance();

  Future<void> markAttendance({
    required DateTime date,
    required List<int> attendedPeriodIndices,
  }) async {
    // Remove existing entry for this date if any
    final existing = _db.getAttendanceForDate(date);
    if (existing != null) {
      await _db.deleteAttendance(existing.id);
    }

    if (attendedPeriodIndices.isEmpty) {
      notifyListeners();
      return;
    }

    final entry = AttendanceEntry(
      id: const Uuid().v4(),
      date: DateTime(date.year, date.month, date.day),
      attendedPeriodIndices: attendedPeriodIndices,
    );
    await _db.saveAttendance(entry);
    notifyListeners();
  }

  Future<void> deleteAttendance(String id) async {
    await _db.deleteAttendance(id);
    notifyListeners();
  }

  Map<String, dynamic> getStats() => _db.getAttendanceStats();
}
