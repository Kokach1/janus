import 'package:hive_flutter/hive_flutter.dart';
import '../models/subject.dart';
import '../models/timetable_entry.dart';
import '../models/leave_entry.dart';
import '../models/attendance_entry.dart';

class DatabaseService {
  static const String _subjectsBox = 'subjects';
  static const String _timetableBox = 'timetable';
  static const String _leavesBox = 'leaves';
  static const String _attendanceBox = 'attendance';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SubjectAdapter());
    Hive.registerAdapter(TimetableEntryAdapter());
    Hive.registerAdapter(LeaveEntryAdapter());
    Hive.registerAdapter(AttendanceEntryAdapter());

    await Hive.openBox<Subject>(_subjectsBox);
    await Hive.openBox<TimetableEntry>(_timetableBox);
    await Hive.openBox<LeaveEntry>(_leavesBox);
    await Hive.openBox<AttendanceEntry>(_attendanceBox);
  }

  // ─── Subjects ───────────────────────────────────────────

  Box<Subject> get subjectsBox => Hive.box<Subject>(_subjectsBox);

  List<Subject> getAllSubjects() => subjectsBox.values.toList();

  Subject? getSubject(String id) {
    try {
      return subjectsBox.values.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addSubject(Subject subject) async {
    await subjectsBox.put(subject.id, subject);
  }

  Future<void> updateSubject(Subject subject) async {
    await subjectsBox.put(subject.id, subject);
  }

  Future<void> deleteSubject(String id) async {
    await subjectsBox.delete(id);
    final entriesToUpdate = timetableBox.values.where((e) => e.subjectId == id).toList();
    for (final entry in entriesToUpdate) {
      entry.subjectId = null;
      await timetableBox.put(entry.id, entry);
    }
  }

  // ─── Timetable ──────────────────────────────────────────

  Box<TimetableEntry> get timetableBox => Hive.box<TimetableEntry>(_timetableBox);

  List<TimetableEntry> getAllTimetableEntries() => timetableBox.values.toList();

  List<TimetableEntry> getEntriesForDay(int dayOfWeek) {
    return timetableBox.values.where((e) => e.dayOfWeek == dayOfWeek).toList()
      ..sort((a, b) => a.periodIndex.compareTo(b.periodIndex));
  }

  TimetableEntry? getEntry(int dayOfWeek, int periodIndex) {
    try {
      return timetableBox.values.firstWhere(
        (e) => e.dayOfWeek == dayOfWeek && e.periodIndex == periodIndex,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> setTimetableEntry(int dayOfWeek, int periodIndex, String? subjectId) async {
    final existing = getEntry(dayOfWeek, periodIndex);
    if (existing != null) {
      existing.subjectId = subjectId;
      await timetableBox.put(existing.id, existing);
    } else {
      final entry = TimetableEntry(
        id: '${dayOfWeek}_$periodIndex',
        dayOfWeek: dayOfWeek,
        periodIndex: periodIndex,
        subjectId: subjectId,
      );
      await timetableBox.put(entry.id, entry);
    }
  }

  Future<void> copyDayTimetable(int fromDay, int toDay) async {
    final fromEntries = getEntriesForDay(fromDay);
    for (final entry in fromEntries) {
      await setTimetableEntry(toDay, entry.periodIndex, entry.subjectId);
    }
  }

  Future<void> resetDayTimetable(int dayOfWeek) async {
    final entries = getEntriesForDay(dayOfWeek);
    for (final entry in entries) {
      await timetableBox.delete(entry.id);
    }
  }

  Future<void> resetAllTimetable() async {
    await timetableBox.clear();
  }

  // ─── Leaves ─────────────────────────────────────────────

  Box<LeaveEntry> get leavesBox => Hive.box<LeaveEntry>(_leavesBox);

  List<LeaveEntry> getAllLeaves() {
    final leaves = leavesBox.values.toList();
    leaves.sort((a, b) => b.date.compareTo(a.date));
    return leaves;
  }

  List<LeaveEntry> getLeavesForDate(DateTime date) {
    return leavesBox.values.where((l) =>
      l.date.year == date.year &&
      l.date.month == date.month &&
      l.date.day == date.day
    ).toList();
  }

  List<LeaveEntry> getLeavesForMonth(int year, int month) {
    return leavesBox.values.where((l) =>
      l.date.year == year && l.date.month == month
    ).toList();
  }

  Future<void> addLeave(LeaveEntry leave) async {
    await leavesBox.put(leave.id, leave);
  }

  Future<void> deleteLeave(String id) async {
    await leavesBox.delete(id);
  }

  // ─── Attendance (Manual Class Marking) ──────────────────

  Box<AttendanceEntry> get attendanceBox => Hive.box<AttendanceEntry>(_attendanceBox);

  List<AttendanceEntry> getAllAttendance() => attendanceBox.values.toList();

  AttendanceEntry? getAttendanceForDate(DateTime date) {
    try {
      return attendanceBox.values.firstWhere((a) =>
        a.date.year == date.year &&
        a.date.month == date.month &&
        a.date.day == date.day,
      );
    } catch (_) {
      return null;
    }
  }

  /// Returns true if today's attendance has been marked
  bool isTodayAttendanceMarked() {
    final today = DateTime.now();
    return getAttendanceForDate(today) != null;
  }

  Future<void> saveAttendance(AttendanceEntry entry) async {
    await attendanceBox.put(entry.id, entry);
  }

  Future<void> deleteAttendance(String id) async {
    await attendanceBox.delete(id);
  }

  // ─── Analytics (Accurate, based on actual records) ──────

  /// Get per-subject and overall attendance stats based on actual recorded data
  Map<String, dynamic> getAttendanceStats() {
    final subjects = getAllSubjects();
    final allLeaves = getAllLeaves();
    final allAttendance = getAllAttendance();

    // Count attended periods per subject
    final Map<String, int> attendedPerSubject = {};
    final Map<String, int> missedPerSubject = {};

    for (final subject in subjects) {
      attendedPerSubject[subject.id] = 0;
      missedPerSubject[subject.id] = 0;
    }

    // Count attended periods
    for (final att in allAttendance) {
      final dayOfWeek = att.date.weekday;
      for (final periodIdx in att.attendedPeriodIndices) {
        final entry = getEntry(dayOfWeek, periodIdx);
        if (entry?.subjectId != null) {
          final sid = entry!.subjectId!;
          attendedPerSubject[sid] = (attendedPerSubject[sid] ?? 0) + 1;
        }
      }
    }

    // Count missed periods
    for (final leave in allLeaves) {
      final dayOfWeek = leave.date.weekday;
      for (final periodIdx in leave.periodIndices) {
        final entry = getEntry(dayOfWeek, periodIdx);
        if (entry?.subjectId != null) {
          final sid = entry!.subjectId!;
          missedPerSubject[sid] = (missedPerSubject[sid] ?? 0) + 1;
        }
      }
    }

    final Map<String, Map<String, int>> subjectStats = {};
    int totalAttended = 0;
    int totalMissed = 0;

    for (final subject in subjects) {
      final attended = attendedPerSubject[subject.id] ?? 0;
      final missed = missedPerSubject[subject.id] ?? 0;
      final total = attended + missed;
      subjectStats[subject.id] = {
        'total': total,
        'attended': attended,
        'missed': missed,
        'percent': total > 0 ? ((attended / total) * 100).round() : 0,
      };
      totalAttended += attended;
      totalMissed += missed;
    }

    final totalClasses = totalAttended + totalMissed;
    final overallPercent = totalClasses > 0
        ? ((totalAttended / totalClasses) * 100).round()
        : 0;

    return {
      'totalClasses': totalClasses,
      'totalAttended': totalAttended,
      'totalMissed': totalMissed,
      'attendancePercent': overallPercent,
      'subjectStats': subjectStats,
      'totalGeneralLeaves': allLeaves.where((l) => l.leaveType == 'general').length,
      'totalDutyLeaves': allLeaves.where((l) => l.leaveType == 'duty').length,
    };
  }
}
