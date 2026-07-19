import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../providers/timetable_provider.dart';
import '../providers/subject_provider.dart';
import '../models/period.dart';
import '../models/subject.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  final List<String> _dayShort = ['MON', 'TUE', 'WED', 'THU', 'FRI'];

  @override
  void initState() {
    super.initState();
    // Default to today's tab, or Monday if weekend
    final todayIdx = DateTime.now().weekday - 1;
    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: todayIdx.clamp(0, 4),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showCopyDialog(BuildContext context) {
    final currentDay = _tabController.index + 1;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Copy ${_dayNames[currentDay - 1]} to...',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 16),
              ...List.generate(5, (i) {
                if (i == currentDay - 1) return const SizedBox.shrink();
                return ListTile(
                  leading: const Icon(Icons.content_copy, color: AppColors.primary),
                  title: Text(_dayNames[i], style: const TextStyle(color: AppColors.onSurface)),
                  onTap: () {
                    context.read<TimetableProvider>().copyDay(currentDay, i + 1);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Copied to ${_dayNames[i]}'),
                        backgroundColor: AppColors.primaryContainer,
                      ),
                    );
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showResetDialog(BuildContext context) {
    final currentDay = _tabController.index + 1;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Reset ${_dayNames[currentDay - 1]}?',
          style: const TextStyle(color: AppColors.onSurface),
        ),
        content: const Text(
          'This will clear all subjects for this day.',
          style: TextStyle(color: AppColors.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.onSurfaceVariant)),
          ),
          TextButton(
            onPressed: () {
              context.read<TimetableProvider>().resetDay(currentDay);
              Navigator.pop(ctx);
            },
            child: const Text('Reset', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjectProvider = context.watch<SubjectProvider>();
    final ttProvider = context.watch<TimetableProvider>();
    final subjects = subjectProvider.subjects;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            pinned: true,
            backgroundColor: AppColors.background,
            title: Text(
              'Weekly Timetable',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: Colors.white,
              ),
            ),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: AppColors.onSurfaceVariant),
                color: AppColors.surfaceContainerHigh,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onSelected: (value) {
                  if (value == 'copy') _showCopyDialog(context);
                  if (value == 'reset') _showResetDialog(context);
                  if (value == 'reset_all') {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.surfaceContainerHigh,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        title: const Text(
                          'Reset Entire Timetable?',
                          style: TextStyle(color: AppColors.onSurface),
                        ),
                        content: const Text(
                          'This will clear all subjects from every day.',
                          style: TextStyle(color: AppColors.onSurfaceVariant),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel',
                                style: TextStyle(color: AppColors.onSurfaceVariant)),
                          ),
                          TextButton(
                            onPressed: () {
                              context.read<TimetableProvider>().resetAll();
                              Navigator.pop(ctx);
                            },
                            child:
                                const Text('Reset All', style: TextStyle(color: AppColors.error)),
                          ),
                        ],
                      ),
                    );
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'copy', child: Text('Copy day to...')),
                  const PopupMenuItem(value: 'reset', child: Text('Reset this day')),
                  const PopupMenuItem(value: 'reset_all', child: Text('Reset all')),
                ],
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: TabBar(
                  controller: _tabController,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.onSurfaceVariant,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: AppColors.violetCore,
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                  unselectedLabelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
                    letterSpacing: 1,
                  ),
                  tabs: _dayShort.map((d) => Tab(text: d)).toList(),
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: List.generate(5, (dayIdx) {
            final dayOfWeek = dayIdx + 1;
            return _buildDayView(context, dayOfWeek, ttProvider, subjects);
          }),
        ),
      ),
    );
  }

  Widget _buildDayView(BuildContext context, int dayOfWeek,
      TimetableProvider ttProvider, List<Subject> subjects) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: Period.defaultPeriods.length,
      itemBuilder: (context, periodIdx) {
        final period = Period.defaultPeriods[periodIdx];
        final entry = ttProvider.getEntry(dayOfWeek, periodIdx);
        final subject = entry?.subjectId != null
            ? subjects.where((s) => s.id == entry!.subjectId).firstOrNull
            : null;

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GlassContainer(
            borderRadius: 16,
            padding: const EdgeInsets.all(16),
            onTap: () => _showSubjectPicker(context, dayOfWeek, periodIdx, subjects),
            child: Row(
              children: [
                // Period time
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: AppColors.surfaceContainer,
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        period.startTime,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        period.endTime,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.onSurfaceVariant.withOpacity(0.5),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),

                // Subject info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Period ${periodIdx + 1}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.onSurfaceVariant.withOpacity(0.6),
                          fontSize: 10,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subject?.name ?? 'Tap to assign',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: subject != null
                              ? AppColors.onSurface
                              : AppColors.onSurfaceVariant.withOpacity(0.4),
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

                // Subject color dot
                if (subject != null)
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(subject.colorValue),
                      boxShadow: [
                        BoxShadow(
                          color: Color(subject.colorValue).withOpacity(0.4),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  )
                else
                  const Icon(
                    Icons.add_circle_outline,
                    color: AppColors.outlineVariant,
                    size: 20,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSubjectPicker(
      BuildContext context, int dayOfWeek, int periodIdx, List<Subject> subjects) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: FractionallySizedBox(
            heightFactor: 0.85,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                24 + MediaQuery.of(ctx).padding.bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Assign Subject',
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Period ${periodIdx + 1} • ${Period.defaultPeriods[periodIdx].label}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const Icon(
                      Icons.block,
                      color: AppColors.outlineVariant,
                    ),
                    title: const Text(
                      'Free Period',
                      style: TextStyle(color: AppColors.onSurfaceVariant),
                    ),
                    onTap: () {
                      context
                          .read<TimetableProvider>()
                          .setEntry(dayOfWeek, periodIdx, null);
                      Navigator.pop(ctx);
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  Expanded(
                    child: subjects.isEmpty
                        ? Center(
                            child: Text(
                              'No subjects added yet.\nGo to Subjects tab to add some.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(top: 8),
                            itemCount: subjects.length,
                            itemBuilder: (context, index) {
                              final subject = subjects[index];
                              return ListTile(
                                leading: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(subject.colorValue),
                                  ),
                                ),
                                title: Text(
                                  subject.name,
                                  style: const TextStyle(
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                subtitle: subject.teacherName != null
                                    ? Text(
                                        subject.teacherName!,
                                        style: const TextStyle(
                                          color: AppColors.onSurfaceVariant,
                                          fontSize: 12,
                                        ),
                                      )
                                    : null,
                                trailing: Text(
                                  subject.shortName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: Color(subject.colorValue),
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                onTap: () {
                                  context
                                      .read<TimetableProvider>()
                                      .setEntry(
                                        dayOfWeek,
                                        periodIdx,
                                        subject.id,
                                      );
                                  Navigator.pop(ctx);
                                },
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
