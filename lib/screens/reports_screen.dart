import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../providers/leave_provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/subject_provider.dart';
import '../models/leave_entry.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterType = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaveProvider = context.watch<LeaveProvider>();
    final attendanceProvider = context.watch<AttendanceProvider>();
    final subjectProvider = context.watch<SubjectProvider>();
    final stats = attendanceProvider.getStats();
    final subjects = subjectProvider.subjects;
    final subjectStats = stats['subjectStats'] as Map<String, Map<String, int>>? ?? {};
    final totalClasses = stats['totalClasses'] as int? ?? 0;
    final hasData = totalClasses > 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        physics: const ClampingScrollPhysics(),
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            pinned: true,
            floating: true,
            backgroundColor: AppColors.background,
            title: Text(
              'Reports',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white),
            ),
            bottom: PreferredSize(
              // A TabBar needs a full 48dp height; include vertical padding so
              // it cannot overflow the SliverAppBar's bottom slot.
              preferredSize: const Size.fromHeight(56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1C22),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.06)),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.onSurfaceVariant,
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.violetCore,
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    tabs: const [
                      Tab(text: 'Analytics'),
                      Tab(text: 'History'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            // ─── Analytics Tab ─────────────────────────────────
            ListView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                // Attendance Gauge
                GlassContainer(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Overall Attendance',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  hasData
                                      ? '${stats['totalAttended']} of ${stats['totalClasses']} classes'
                                      : 'No data yet — mark attendance to track',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      if (hasData) ...[
                        SizedBox(
                          width: 200,
                          height: 110,
                          child: CustomPaint(
                            painter: _GaugePainter(
                              percentage: (stats['attendancePercent'] as int? ?? 0) / 100.0,
                            ),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Text(
                                '${stats['attendancePercent'] ?? 0}%',
                                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                  color: Colors.white,
                                  fontSize: 38,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStatBox(
                                icon: Icons.check_circle,
                                iconColor: AppColors.mintCore,
                                label: 'ATTENDED',
                                value: '${stats['totalAttended'] ?? 0}',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MiniStatBox(
                                icon: Icons.cancel,
                                iconColor: AppColors.error,
                                label: 'MISSED',
                                value: '${stats['totalMissed'] ?? 0}',
                              ),
                            ),
                          ],
                        ),
                      ] else
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Column(
                            children: [
                              const Icon(Icons.bar_chart, color: AppColors.outlineVariant, size: 48),
                              const SizedBox(height: 8),
                              Text(
                                'Start marking attendance\nto see your stats here',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Subject Breakdown
                if (subjects.isNotEmpty && hasData)
                  GlassContainer(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subject Breakdown',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...subjects.map((subject) {
                          final sStats = subjectStats[subject.id];
                          final total = sStats?['total'] ?? 0;
                          final attended = sStats?['attended'] ?? 0;
                          final pct = total > 0 ? ((attended / total) * 100).round() : 0;
                          final isLow = total > 0 && pct < 75;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Color(subject.colorValue),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              subject.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: AppColors.onSurface,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Flexible(
                                      child: Text(
                                        total > 0
                                            ? '$attended/$total ($pct%)'
                                            : 'No data',
                                        textAlign: TextAlign.end,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: isLow
                                                  ? AppColors.error
                                                  : AppColors.onSurfaceVariant,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                if (total > 0)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: pct / 100,
                                      minHeight: 6,
                                      backgroundColor: AppColors.surfaceContainerHighest,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        isLow ? AppColors.error : Color(subject.colorValue),
                                      ),
                                    ),
                                  ),
                                if (isLow)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '⚠ Below 75% — attendance at risk',
                                      style: TextStyle(
                                        color: AppColors.error.withOpacity(0.9),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                const SizedBox(height: 80),
              ],
            ),

            // ─── History Tab ────────────────────────────────────
            _HistoryTab(
              leaveProvider: leaveProvider,
              attendanceProvider: attendanceProvider,
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTab extends StatefulWidget {
  final LeaveProvider leaveProvider;
  final AttendanceProvider attendanceProvider;

  const _HistoryTab({
    required this.leaveProvider,
    required this.attendanceProvider,
  });

  @override
  State<_HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<_HistoryTab> {
  String _mode = 'leaves'; // 'leaves' or 'attendance'

  @override
  Widget build(BuildContext context) {
    final leaves = widget.leaveProvider.leaves;
    final attendanceList = widget.attendanceProvider.getAll()
      ..sort((a, b) => b.date.compareTo(a.date));

    return ListView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        // Toggle
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1C22),
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              _ToggleBtn(
                label: 'Leave Records',
                isSelected: _mode == 'leaves',
                onTap: () => setState(() => _mode = 'leaves'),
              ),
              _ToggleBtn(
                label: 'Attendance Records',
                isSelected: _mode == 'attendance',
                onTap: () => setState(() => _mode = 'attendance'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (_mode == 'leaves') ...[
          if (leaves.isEmpty)
            _EmptyState(message: 'No leave records yet')
          else
            ...leaves.map((leave) => _LeaveCard(
                  leave: leave,
                  onDelete: () async {
                    final confirm = await _confirmDelete(context, 'Delete this leave record?');
                    if (confirm == true) {
                      widget.leaveProvider.deleteLeave(leave.id);
                    }
                  },
                )),
        ] else ...[
          if (attendanceList.isEmpty)
            _EmptyState(message: 'No attendance records yet')
          else
            ...attendanceList.map((att) => _AttendanceCard(
                  entry: att,
                  onDelete: () async {
                    final confirm = await _confirmDelete(context, 'Delete this attendance record?');
                    if (confirm == true) {
                      widget.attendanceProvider.deleteAttendance(att.id);
                    }
                  },
                )),
        ],
        const SizedBox(height: 80),
      ],
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, String message) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(message, style: const TextStyle(color: AppColors.onSurface, fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.onSurfaceVariant)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _LeaveCard extends StatelessWidget {
  final LeaveEntry leave;
  final VoidCallback onDelete;

  const _LeaveCard({required this.leave, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isDuty = leave.leaveType == 'duty';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1C22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('MMM').format(leave.date).toUpperCase(),
                  style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 9),
                ),
                Text(
                  '${leave.date.day}',
                  style: const TextStyle(color: AppColors.onSurface, fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  leave.note ?? (isDuty ? 'Duty Leave' : 'General Leave'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${leave.periodIndices.length} period(s) missed',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              color: isDuty ? AppColors.mintCore.withOpacity(0.1) : AppColors.violetCore.withOpacity(0.1),
              border: Border.all(
                color: isDuty ? AppColors.mintCore.withOpacity(0.3) : AppColors.violetCore.withOpacity(0.3),
              ),
            ),
            child: Text(
              isDuty ? 'DUTY' : 'LEAVE',
              style: TextStyle(
                color: isDuty ? AppColors.mintCore : AppColors.violetCore,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.delete_outline, color: AppColors.outlineVariant, size: 20),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  final dynamic entry;
  final VoidCallback onDelete;

  const _AttendanceCard({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1C22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.mintCore.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('MMM').format(entry.date).toUpperCase(),
                  style: const TextStyle(color: AppColors.mintCore, fontSize: 9),
                ),
                Text(
                  '${entry.date.day}',
                  style: const TextStyle(color: AppColors.mintCore, fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Attended',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${(entry.attendedPeriodIndices as List).length} period(s) marked present',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.delete_outline, color: AppColors.outlineVariant, size: 20),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _ToggleBtn extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleBtn({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: isSelected ? AppColors.violetCore : Colors.transparent,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double percentage;

  _GaugePainter({required this.percentage});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2 - 12;

    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), pi, pi, false, bgPaint);

    if (percentage > 0) {
      final valuePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [AppColors.violetCore, AppColors.primary],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), pi, pi * percentage, false, valuePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) => old.percentage != percentage;
}

class _MiniStatBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _MiniStatBox({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 14),
              const SizedBox(width: 4),
              Text(label, style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 9, letterSpacing: 1)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(color: AppColors.onSurface),
          ),
        ],
      ),
    );
  }
}
