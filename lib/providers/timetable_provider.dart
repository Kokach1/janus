import 'package:flutter/material.dart';
import '../models/timetable_entry.dart';
import '../services/database_service.dart';
import '../services/widget_service.dart';

class TimetableProvider extends ChangeNotifier {
  final DatabaseService _db;

  TimetableProvider(this._db);

  List<TimetableEntry> getEntriesForDay(int dayOfWeek) {
    return _db.getEntriesForDay(dayOfWeek);
  }

  TimetableEntry? getEntry(int dayOfWeek, int periodIndex) {
    return _db.getEntry(dayOfWeek, periodIndex);
  }

  Future<void> setEntry(int dayOfWeek, int periodIndex, String? subjectId) async {
    await _db.setTimetableEntry(dayOfWeek, periodIndex, subjectId);
    notifyListeners();
    WidgetService.updateWidget(_db);
  }

  Future<void> copyDay(int fromDay, int toDay) async {
    await _db.copyDayTimetable(fromDay, toDay);
    notifyListeners();
    WidgetService.updateWidget(_db);
  }

  Future<void> resetDay(int dayOfWeek) async {
    await _db.resetDayTimetable(dayOfWeek);
    notifyListeners();
    WidgetService.updateWidget(_db);
  }

  Future<void> resetAll() async {
    await _db.resetAllTimetable();
    notifyListeners();
    WidgetService.updateWidget(_db);
  }
}
