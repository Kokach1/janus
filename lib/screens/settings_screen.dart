import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = true;
  bool _classReminder = true;
  bool _dayStartNotif = true;
  bool _lowAttendanceWarn = true;
  bool _unmarkedLeaveReminder = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: AppColors.background,
            title: Text(
              'Settings',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: Colors.white,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([


                // ─── Notifications ─────────────────────────────
                _SectionHeader(title: 'Notifications'),
                const SizedBox(height: 10),
                GlassContainer(
                  padding: const EdgeInsets.all(4),
                  borderRadius: 20,
                  child: Column(
                    children: [
                      _ToggleTile(
                        icon: Icons.notifications_active,
                        title: 'Upcoming Class Reminder',
                        subtitle: '5 minutes before each class',
                        value: _classReminder,
                        onChanged: (v) => setState(() => _classReminder = v),
                      ),
                      Divider(
                        color: Colors.white.withOpacity(0.05),
                        height: 1,
                        indent: 56,
                      ),
                      _ToggleTile(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Day Start Notification',
                        subtitle: "Today's timetable at 8:30 AM",
                        value: _dayStartNotif,
                        onChanged: (v) => setState(() => _dayStartNotif = v),
                      ),
                      Divider(
                        color: Colors.white.withOpacity(0.05),
                        height: 1,
                        indent: 56,
                      ),
                      _ToggleTile(
                        icon: Icons.warning_amber_rounded,
                        title: 'Low Attendance Warning',
                        subtitle: 'Alert when below 75%',
                        value: _lowAttendanceWarn,
                        onChanged: (v) => setState(() => _lowAttendanceWarn = v),
                      ),
                      Divider(
                        color: Colors.white.withOpacity(0.05),
                        height: 1,
                        indent: 56,
                      ),
                      _ToggleTile(
                        icon: Icons.event_note,
                        title: 'Unmarked Leave Reminder',
                        subtitle: 'Remind if leave was not marked',
                        value: _unmarkedLeaveReminder,
                        onChanged: (v) => setState(() => _unmarkedLeaveReminder = v),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),



                // ─── About ─────────────────────────────────────
                _SectionHeader(title: 'About'),
                const SizedBox(height: 10),
                GlassContainer(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 20,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 48,
                              height: 48,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Janus',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'v1.0.0',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Smart timetable and leave tracking for college students. Power to see the past and the future.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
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

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: AppColors.violetCore,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
        fontSize: 11,
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary, size: 22),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.onSurfaceVariant,
          fontSize: 12,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.violetCore,
        activeTrackColor: AppColors.violetCore.withOpacity(0.3),
        inactiveThumbColor: AppColors.outline,
        inactiveTrackColor: AppColors.surfaceContainerHighest,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary, size: 22),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.onSurfaceVariant,
          fontSize: 12,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.outlineVariant, size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
    );
  }
}
