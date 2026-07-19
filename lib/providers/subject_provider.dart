import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/subject.dart';
import '../services/database_service.dart';
import '../services/widget_service.dart';

class SubjectProvider extends ChangeNotifier {
  final DatabaseService _db;
  List<Subject> _subjects = [];

  SubjectProvider(this._db) {
    _loadSubjects();
  }

  List<Subject> get subjects => _subjects;

  void _loadSubjects() {
    _subjects = _db.getAllSubjects();
    notifyListeners();
  }

  Subject? getSubject(String id) => _db.getSubject(id);

  Future<void> addSubject({
    required String name,
    required String shortName,
    String? teacherName,
    required int colorValue,
  }) async {
    final subject = Subject(
      id: const Uuid().v4(),
      name: name,
      shortName: shortName,
      teacherName: teacherName,
      colorValue: colorValue,
    );
    await _db.addSubject(subject);
    _loadSubjects();
    WidgetService.updateWidget(_db);
  }

  Future<void> updateSubject(Subject subject) async {
    await _db.updateSubject(subject);
    _loadSubjects();
    WidgetService.updateWidget(_db);
  }

  Future<void> deleteSubject(String id) async {
    await _db.deleteSubject(id);
    _loadSubjects();
    WidgetService.updateWidget(_db);
  }
}
