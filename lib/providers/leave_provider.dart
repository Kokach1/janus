import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/leave_entry.dart';
import '../services/database_service.dart';

class LeaveProvider extends ChangeNotifier {
  final DatabaseService _db;
  List<LeaveEntry> _leaves = [];

  LeaveProvider(this._db) {
    _loadLeaves();
  }

  List<LeaveEntry> get leaves => _leaves;

  void _loadLeaves() {
    _leaves = _db.getAllLeaves();
    notifyListeners();
  }

  List<LeaveEntry> getLeavesForDate(DateTime date) => _db.getLeavesForDate(date);

  List<LeaveEntry> getLeavesForMonth(int year, int month) =>
      _db.getLeavesForMonth(year, month);

  Future<void> addLeave({
    required DateTime date,
    required List<int> periodIndices,
    required String leaveType,
    String? note,
  }) async {
    final leave = LeaveEntry(
      id: const Uuid().v4(),
      date: DateTime(date.year, date.month, date.day),
      periodIndices: periodIndices,
      leaveType: leaveType,
      note: note,
    );
    await _db.addLeave(leave);
    _loadLeaves();
  }

  Future<void> deleteLeave(String id) async {
    await _db.deleteLeave(id);
    _loadLeaves();
  }

  Map<String, dynamic> getAttendanceStats() => _db.getAttendanceStats();

  /// Dates that have leave entries (for calendar marking)
  Set<DateTime> get leaveDates {
    return _leaves.map((l) => DateTime(l.date.year, l.date.month, l.date.day)).toSet();
  }
}
