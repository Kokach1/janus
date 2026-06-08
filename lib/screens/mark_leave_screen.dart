import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../providers/timetable_provider.dart';
import '../providers/subject_provider.dart';
import '../providers/leave_provider.dart';
import '../models/period.dart';

class MarkLeaveScreen extends StatefulWidget {
  const MarkLeaveScreen({super.key});

  @override
  State<MarkLeaveScreen> createState() => _MarkLeaveScreenState();
}

class _MarkLeaveScreenState extends State<MarkLeaveScreen> {
  late DateTime _selectedDate;
  String _leaveType = 'general';
  final Set<int> _selectedPeriods = {};
  final TextEditingController _noteController = TextEditingController();

  // Generate dates for the current week (Mon-Fri)
  late List<DateTime> _weekDates;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _generateWeekDates();
  }

  void _generateWeekDates() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    _weekDates = List.generate(5, (i) => monday.add(Duration(days: i)));
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ttProvider = context.watch<TimetableProvider>();
    final subjectProvider = context.watch<SubjectProvider>();
    final dayOfWeek = _selectedDate.weekday;
    final dayNames = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.6),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.violetCore),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Mark Leave',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: AppColors.violetCore,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── Date Picker ─────────────────────────────
                  Text(
                    'Select Date',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _weekDates.length,
                      itemBuilder: (context, idx) {
                        final date = _weekDates[idx];
                        final isSelected = date.day == _selectedDate.day &&
                            date.month == _selectedDate.month &&
                            date.year == _selectedDate.year;

                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: GlassContainer(
                            borderRadius: 14,
                            isActive: isSelected,
                            activeColor: AppColors.violetCore,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            onTap: () {
                              setState(() {
                                _selectedDate = date;
                                _selectedPeriods.clear();
                              });
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  dayNames[date.weekday - 1],
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${date.day}',
                                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                    color: isSelected ? AppColors.primary : AppColors.onSurface,
                                    fontSize: 22,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ─── Leave Type Selector ─────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                          blurStyle: BlurStyle.inner,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        _LeaveTypeButton(
                          label: 'General Leave',
                          isSelected: _leaveType == 'general',
                          onTap: () => setState(() => _leaveType = 'general'),
                        ),
                        _LeaveTypeButton(
                          label: 'Duty Leave',
                          isSelected: _leaveType == 'duty',
                          onTap: () => setState(() => _leaveType = 'duty'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ─── Classes List ────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Scheduled Classes',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        '${_selectedPeriods.length} Selected',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 1,
                    color: Colors.white.withOpacity(0.05),
                  ),
                  const SizedBox(height: 12),

                  if (dayOfWeek > 5)
                    GlassContainer(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No classes on weekends',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    ...List.generate(Period.defaultPeriods.length, (i) {
                      final period = Period.defaultPeriods[i];
                      final entry = ttProvider.getEntry(dayOfWeek, i);
                      final subject = entry?.subjectId != null
                          ? subjectProvider.getSubject(entry!.subjectId!)
                          : null;
                      final isSelected = _selectedPeriods.contains(i);

                      if (subject == null) return const SizedBox.shrink();

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassContainer(
                          borderRadius: 16,
                          isActive: isSelected,
                          activeColor: AppColors.violetCore,
                          padding: const EdgeInsets.all(14),
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedPeriods.remove(i);
                              } else {
                                _selectedPeriods.add(i);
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
                                  color: AppColors.surfaceContainer,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.05),
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      period.startTime,
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.onSurface,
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
                                      style:
                                          Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: isSelected
                                            ? AppColors.onSurface
                                            : AppColors.onSurface.withOpacity(0.7),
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
                              // Checkbox
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? AppColors.violetCore
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.violetCore
                                        : AppColors.outlineVariant,
                                    width: 2,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: Colors.white.withOpacity(0.3),
                                            blurRadius: 2,
                                            offset: const Offset(0, 1),
                                            blurStyle: BlurStyle.inner,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        color: AppColors.mintCore,
                                        size: 16,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                  const SizedBox(height: 16),

                  // ─── Notes Field ─────────────────────────────
                  Text(
                    'Note (optional)',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: TextField(
                      controller: _noteController,
                      style: const TextStyle(color: AppColors.onSurface),
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'e.g. Seminar Participation',
                        hintStyle: TextStyle(
                          color: AppColors.onSurfaceVariant.withOpacity(0.4),
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),

          // ─── Submit Button ─────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  AppColors.background,
                  AppColors.background.withOpacity(0.9),
                  Colors.transparent,
                ],
              ),
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _selectedPeriods.isEmpty
                      ? null
                      : () async {
                          await context.read<LeaveProvider>().addLeave(
                            date: _selectedDate,
                            periodIndices: _selectedPeriods.toList()..sort(),
                            leaveType: _leaveType,
                            note: _noteController.text.isNotEmpty
                                ? _noteController.text
                                : null,
                          );
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Leave recorded successfully'),
                                backgroundColor: AppColors.primaryContainer,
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
                    backgroundColor: AppColors.violetCore,
                    disabledBackgroundColor: AppColors.violetCore.withOpacity(0.3),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                    textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Submit Leave Request'),
                      SizedBox(width: 8),
                      Icon(Icons.send, size: 18),
                    ],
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

class _LeaveTypeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LeaveTypeButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: isSelected ? AppColors.violetCore : Colors.transparent,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.violetCore.withOpacity(0.3),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
