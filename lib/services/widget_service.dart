import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';

/// Handles syncing timetable data from Hive to SharedPreferences so the
/// native Android App Widget can read it.
///
/// KEY CONTRACT (must match JanusWidget.kt):
///   Flutter writes:  "widget_day{1-5}_period{0-5}"
///   Flutter plugin stores as: "flutter.widget_day{1-5}_period{0-5}"
///   Kotlin reads:    prefs.getString("flutter.widget_day{1-5}_period{0-5}", null)
///
/// Day indices:  1=Mon, 2=Tue, 3=Wed, 4=Thu, 5=Fri
/// Period indices: 0-based (0=09:00, 1=10:00, 2=11:05, 3=13:00, 4=14:00, 5=15:05)
class WidgetService {
  static const MethodChannel _channel =
      MethodChannel('com.janus.app/widget');

  static Future<void> initialize() async {
    // No-op — reserved for future setup
  }

  /// Push timetable data to SharedPreferences so the Android widget can read it.
  /// Call this any time the timetable changes.
  static Future<void> updateWidget(DatabaseService db) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final subjects = db.getAllSubjects();
      final subjectMap = {for (final s in subjects) s.id: s.name};

      for (int day = 1; day <= 5; day++) {
        final entries = db.getEntriesForDay(day);
        for (int period = 0; period < 6; period++) {
          // Find the entry for this specific period slot
          final entry = entries.where((e) => e.periodIndex == period).firstOrNull;
          final subjectName = (entry?.subjectId != null)
              ? (subjectMap[entry!.subjectId] ?? 'Free')
              : 'Free';
          // Key written WITHOUT "flutter." — the shared_preferences plugin adds it automatically.
          // Kotlin reads it WITH "flutter." prefix from FlutterSharedPreferences.
          await prefs.setString('widget_day${day}_period$period', subjectName);
        }
      }

      // Ask Android to redraw the widget immediately
      await _requestWidgetUpdate();
    } catch (e, st) {
      // Widget update errors must never crash the app
      if (kDebugMode) {
        debugPrint('[WidgetService] updateWidget failed: $e\n$st');
      }
    }
  }

  /// Sends a broadcast to Android to trigger AppWidgetManager.ACTION_APPWIDGET_UPDATE.
  /// This forces the home screen to re-call onUpdate() immediately.
  static Future<void> _requestWidgetUpdate() async {
    try {
      await _channel.invokeMethod('updateWidget');
    } on MissingPluginException {
      // Not on Android or channel not registered — safe to ignore
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[WidgetService] _requestWidgetUpdate failed: $e');
      }
    }
  }
}
