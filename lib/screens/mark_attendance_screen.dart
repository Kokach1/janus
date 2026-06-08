import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../providers/timetable_provider.dart';
import '../providers/subject_provider.dart';
import '../providers/attendance_provider.dart';
import '../models/period.dart';

class MarkAttendanceScreen extends StatefulWidget {
  final DateTime date;
  const MarkAttendanceScreen({super.key, required this.date});

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  final Set<int> _presentPeriods = {};
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      // Pre-populate from existing record if any
      final existing = context.read<AttendanceProvider>().getForDate(widget.date);
      if (existing != null) {
        _presentPeriods.addAll(existing.attendedPeriodIndices);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ttProvider = context.watch<TimetableProvider>();
    final subjectProvider = context.watch<SubjectProvider>();
    final dayOfWeek = widget.date.weekday;
    final dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
    final dayLabel = dayOfWeek <= 5 ? dayNames[dayOfWeek - 1] : 'Weekend';

    final scheduledPeriods = <int>[];
    for (int i = 0; i < Period.defaultPeriods.length; i++) {
      final entry = ttProvider.getEntry(dayOfWeek, i);
      if (entry?.subjectId != null) scheduledPeriods.add(i);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.mintCore),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mark Attendance',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.mintCore,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '$dayLabel, ${widget.date.day}/${widget.date.month}/${widget.date.year}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: scheduledPeriods.isEmpty
                ? Center(
                    child: Text(
                      'No classes scheduled for $dayLabel',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    physics: const ClampingScrollPhysics(),
                    children: [
                      // Select All row
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_presentPeriods.length}/${scheduledPeriods.length} marked present',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  if (_presentPeriods.length == scheduledPeriods.length) {
                                    _presentPeriods.clear();
                                  } else {
                                    _presentPeriods.addAll(scheduledPeriods);
                                  }
                                });
                              },
                              child: Text(
                                _presentPeriods.length == scheduledPeriods.length
                                    ? 'Deselect All'
                                    : 'Select All',
                                style: const TextStyle(color: AppColors.mintCore),
                              ),
                            ),
                          ],
                        ),
                      ),

                      ...scheduledPeriods.map((periodIdx) {
                        final period = Period.defaultPeriods[periodIdx];
                        final entry = ttProvider.getEntry(dayOfWeek, periodIdx);
                        final subject = entry?.subjectId != null
                            ? subjectProvider.getSubject(entry!.subjectId!)
                            : null;
                        final isPresent = _presentPeriods.contains(periodIdx);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassContainer(
                            borderRadius: 16,
                            isActive: isPresent,
                            activeColor: AppColors.mintCore,
                            padding: const EdgeInsets.all(14),
                            onTap: () {
                              setState(() {
                                if (isPresent) {
                                  _presentPeriods.remove(periodIdx);
                                } else {
                                  _presentPeriods.add(periodIdx);
                                }
                              });
                            },
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: AppColors.surfaceContainerHigh,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        period.startTime,
                                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                          color: isPresent ? AppColors.mintCore : AppColors.onSurface,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        subject?.name ?? 'Unknown',
                                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.onSurface,
                                        ),
                                      ),
                                      if (subject?.teacherName != null)
                                        Text(
                                          subject!.teacherName!,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isPresent ? AppColors.mintCore : Colors.transparent,
                                    border: Border.all(
                                      color: isPresent ? AppColors.mintCore : AppColors.outlineVariant,
                                      width: 2,
                                    ),
                                  ),
                                  child: isPresent
                                      ? const Icon(Icons.check, color: Colors.black, size: 16)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
          ),
          // Submit button
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    await context.read<AttendanceProvider>().markAttendance(
                      date: widget.date,
                      attendedPeriodIndices: _presentPeriods.toList()..sort(),
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Attendance saved — ${_presentPeriods.length} classes marked present',
                          ),
                          backgroundColor: AppColors.mintCore.withOpacity(0.8),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mintCore,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Save Attendance',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
