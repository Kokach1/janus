import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../providers/leave_provider.dart';
import '../providers/timetable_provider.dart';
import '../providers/subject_provider.dart';
import '../providers/attendance_provider.dart';
import '../models/period.dart';
import 'mark_leave_screen.dart';
import 'mark_attendance_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  }

  @override
  Widget build(BuildContext context) {
    final leaveProvider = context.watch<LeaveProvider>();
    final ttProvider = context.watch<TimetableProvider>();
    final subjectProvider = context.watch<SubjectProvider>();
    final attendanceProvider = context.watch<AttendanceProvider>();
    final now = DateTime.now();
    final todayDow = now.weekday;
    final activePeriodIdx = Period.currentActivePeriodIndex();
    final nextPeriodIdx = Period.nextPeriodIndex();
    final stats = attendanceProvider.getStats();
    final todayAttendanceMarked = attendanceProvider.isTodayMarked();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        // #3 Fix: ClampingScrollPhysics removes overscroll bounce/glow
        physics: const ClampingScrollPhysics(),
        slivers: [
          // App Bar — logo removed from left (#7 fix)
          SliverAppBar(
            floating: true,
            backgroundColor: AppColors.background,
            title: Text(
              'Dashboard',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  DateFormat('EEE, d MMM').format(now),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([

                // ─── Attendance Warning Banner ──────────────────
                if (todayDow <= 5 && !todayAttendanceMarked)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: GlassContainer(
                      padding: const EdgeInsets.all(14),
                      borderRadius: 16,
                      isActive: true,
                      activeColor: AppColors.mintCore,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MarkAttendanceScreen(date: now),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          const Icon(Icons.notifications_active, color: AppColors.mintCore, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Today's attendance not marked yet — Tap to mark",
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.mintCore,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: AppColors.mintCore, size: 18),
                        ],
                      ),
                    ),
                  ),

                // ─── Action Buttons ─────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: GlassContainer(
                        padding: const EdgeInsets.all(20),
                        borderRadius: 20,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const MarkLeaveScreen()),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.violetCore.withOpacity(0.15),
                              ),
                              child: const Icon(Icons.event_busy, color: AppColors.violetCore, size: 24),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Mark Leave',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GlassContainer(
                        padding: const EdgeInsets.all(20),
                        borderRadius: 20,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MarkAttendanceScreen(date: now),
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.mintCore.withOpacity(0.1),
                              ),
                              child: const Icon(Icons.fact_check_outlined, color: AppColors.mintCore, size: 24),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Mark Present',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // ─── Stats Row ─────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.cancel_outlined,
                        iconColor: AppColors.violetCore,
                        iconBgColor: AppColors.violetCore.withOpacity(0.12),
                        value: '${stats['totalMissed'] ?? 0}',
                        label: 'PERIODS MISSED',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.verified,
                        iconColor: AppColors.mintCore,
                        iconBgColor: AppColors.mintCore.withOpacity(0.1),
                        value: (stats['totalClasses'] as int? ?? 0) > 0
                            ? '${stats['attendancePercent'] ?? 0}%'
                            : 'N/A',
                        label: 'ATTENDANCE',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ─── Today's Timetable ─────────────────────────
                Text(
                  "Today's Schedule",
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),

                if (todayDow > 5)
                  GlassContainer(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'No classes today — enjoy your weekend! 🎉',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  ...List.generate(Period.defaultPeriods.length, (i) {
                    final period = Period.defaultPeriods[i];
                    final entry = ttProvider.getEntry(todayDow, i);
                    final subject = entry?.subjectId != null
                        ? subjectProvider.getSubject(entry!.subjectId!)
                        : null;
                    final isActive = i == activePeriodIdx;
                    final isNext = i == nextPeriodIdx;
                    final isPast = activePeriodIdx >= 0 && i < activePeriodIdx;

                    if (subject == null) return const SizedBox.shrink();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GlassContainer(
                        borderRadius: 16,
                        isActive: isActive,
                        padding: const EdgeInsets.all(14),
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
                                      color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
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
                                    subject.name,
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: isPast
                                          ? AppColors.onSurfaceVariant.withOpacity(0.5)
                                          : AppColors.onSurface,
                                    ),
                                  ),
                                  if (subject.teacherName != null)
                                    Text(
                                      subject.teacherName!,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (isActive)
                              _StatusBadge(label: 'NOW', color: AppColors.violetCore)
                            else if (isNext)
                              _StatusBadge(label: 'NEXT', color: AppColors.mintCore)
                            else
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(subject.colorValue),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),

                const SizedBox(height: 24),

                // ─── Leave Calendar ────────────────────────────
                Text(
                  'Leave Calendar',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),

                _MiniCalendar(
                  selectedMonth: _selectedMonth,
                  leaveDates: leaveProvider.leaveDates,
                  onPreviousMonth: () => setState(() {
                    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
                  }),
                  onNextMonth: () => setState(() {
                    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                  }),
                ),

                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withOpacity(0.15),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          fontSize: 10,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1C22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontSize: 22,
                  ),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurfaceVariant.withOpacity(0.6),
                    fontSize: 9,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCalendar extends StatelessWidget {
  final DateTime selectedMonth;
  final Set<DateTime> leaveDates;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  const _MiniCalendar({
    required this.selectedMonth,
    required this.leaveDates,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final daysInMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
    final startWeekday = firstDay.weekday;

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMMM yyyy').format(selectedMonth),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: AppColors.onSurfaceVariant),
                    onPressed: onPreviousMonth,
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(maxWidth: 32, maxHeight: 32),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
                    onPressed: onNextMonth,
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(maxWidth: 32, maxHeight: 32),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map((d) => SizedBox(
                      width: 32,
                      child: Text(
                        d,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.onSurfaceVariant.withOpacity(0.5),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          ...List.generate(6, (week) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (dow) {
                  final dayNum = week * 7 + dow + 1 - (startWeekday - 1);
                  if (dayNum < 1 || dayNum > daysInMonth) {
                    return const SizedBox(width: 32, height: 32);
                  }

                  final date = DateTime(selectedMonth.year, selectedMonth.month, dayNum);
                  final isToday = date.year == DateTime.now().year &&
                      date.month == DateTime.now().month &&
                      date.day == DateTime.now().day;
                  final hasLeave = leaveDates.contains(date);

                  return Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hasLeave
                          ? AppColors.violetCore
                          : isToday
                              ? AppColors.primary.withOpacity(0.15)
                              : Colors.transparent,
                      border: isToday && !hasLeave
                          ? Border.all(color: AppColors.primary.withOpacity(0.4))
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$dayNum',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: hasLeave
                            ? Colors.white
                            : (dow >= 5)
                                ? AppColors.onSurfaceVariant.withOpacity(0.3)
                                : AppColors.onSurface,
                        fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                        fontSize: 12,
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }
}
