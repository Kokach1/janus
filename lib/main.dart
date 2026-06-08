import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'theme/app_theme.dart';
import 'services/database_service.dart';
import 'services/widget_service.dart';
import 'providers/subject_provider.dart';
import 'providers/timetable_provider.dart';
import 'providers/leave_provider.dart';
import 'providers/attendance_provider.dart';
import 'screens/splash_screen.dart';

final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0F0D13),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  await DatabaseService.initialize();
  final db = DatabaseService();

  await WidgetService.initialize();
  await WidgetService.updateWidget(db);

  // We will initialize notifications AFTER runApp so we don't block the native splash screen
  // or crash when requesting permissions without an active Activity.
  runApp(JanusApp(db: db));
}

Future<void> setupNotifications() async {
  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const settings = InitializationSettings(android: androidSettings);
  await notificationsPlugin.initialize(settings);

  // Request permissions on Android 13+
  final androidPlugin = notificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  await androidPlugin?.requestNotificationsPermission();

  // Cancel any previous reminders
  await notificationsPlugin.cancel(42);

  const androidDetails = AndroidNotificationDetails(
    'attendance_reminder',
    'Attendance Reminder',
    channelDescription: 'Reminds you to mark your attendance before 5 PM',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
  );

  // Schedule a repeating daily notification
  await notificationsPlugin.periodicallyShow(
    42,
    "📚 Mark Today's Attendance",
    "Don't forget to mark your class attendance before 5:00 PM!",
    RepeatInterval.daily,
    const NotificationDetails(android: androidDetails),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );
}

class JanusApp extends StatelessWidget {
  final DatabaseService db;

  const JanusApp({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SubjectProvider(db)),
        ChangeNotifierProvider(create: (_) => TimetableProvider(db)),
        ChangeNotifierProvider(create: (_) => LeaveProvider(db)),
        ChangeNotifierProvider(create: (_) => AttendanceProvider(db)),
      ],
      child: MaterialApp(
        title: 'Janus',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        // #3 Fix: Remove the overscroll glow effect globally
        scrollBehavior: const _NoGlowScrollBehavior(),
        home: const SplashScreen(),
      ),
    );
  }
}

/// Removes the blue overscroll glow effect on all scrollable widgets
class _NoGlowScrollBehavior extends ScrollBehavior {
  const _NoGlowScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
      BuildContext context, Widget child, ScrollableDetails details) {
    return child; // Return child without any glow indicator
  }
}
