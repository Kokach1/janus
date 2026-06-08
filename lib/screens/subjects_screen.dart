import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../providers/subject_provider.dart';
import '../models/subject.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final subjectProvider = context.watch<SubjectProvider>();
    final subjects = subjectProvider.subjects;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: AppColors.background,
            title: Text(
              'Subjects',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: Colors.white,
              ),
            ),
          ),
          if (subjects.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.menu_book,
                      size: 64,
                      color: AppColors.outlineVariant.withOpacity(0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No subjects yet',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppColors.onSurfaceVariant.withOpacity(0.5),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap + to add your first subject',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final subject = subjects[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SubjectCard(subject: subject),
                    );
                  },
                  childCount: subjects.length,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 72),
        child: FloatingActionButton(
          onPressed: () => _showAddEditDialog(context),
          backgroundColor: AppColors.violetCore,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  static void _showAddEditDialog(BuildContext context, {Subject? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final shortCtrl = TextEditingController(text: existing?.shortName ?? '');
    final teacherCtrl = TextEditingController(text: existing?.teacherName ?? '');
    int selectedColor = existing?.colorValue ?? _subjectColors[0];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existing != null ? 'Edit Subject' : 'Add Subject',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),

                    _buildField(context, 'Subject Name', nameCtrl, 'e.g. Advanced Physics'),
                    const SizedBox(height: 12),
                    _buildField(context, 'Short Name', shortCtrl, 'e.g. PHY'),
                    const SizedBox(height: 12),
                    _buildField(context, 'Teacher (optional)', teacherCtrl, 'e.g. Dr. Smith'),
                    const SizedBox(height: 16),

                    Text(
                      'Color',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _subjectColors.map((colorVal) {
                        final isSelected = colorVal == selectedColor;
                        return GestureDetector(
                          onTap: () => setModalState(() => selectedColor = colorVal),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(colorVal),
                              border: isSelected
                                  ? Border.all(color: Colors.white, width: 2.5)
                                  : null,
                            ),
                            child: isSelected
                                ? const Icon(Icons.check, color: Colors.white, size: 18)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          if (nameCtrl.text.isEmpty || shortCtrl.text.isEmpty) return;
                          final provider = context.read<SubjectProvider>();
                          if (existing != null) {
                            provider.updateSubject(existing.copyWith(
                              name: nameCtrl.text,
                              shortName: shortCtrl.text,
                              teacherName: teacherCtrl.text.isNotEmpty
                                  ? teacherCtrl.text
                                  : null,
                              colorValue: selectedColor,
                            ));
                          } else {
                            provider.addSubject(
                              name: nameCtrl.text,
                              shortName: shortCtrl.text,
                              teacherName: teacherCtrl.text.isNotEmpty
                                  ? teacherCtrl.text
                                  : null,
                              colorValue: selectedColor,
                            );
                          }
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.violetCore,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(existing != null ? 'Save Changes' : 'Add Subject'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static Widget _buildField(
      BuildContext context, String label, TextEditingController ctrl, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: TextField(
            controller: ctrl,
            style: const TextStyle(color: AppColors.onSurface),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: AppColors.onSurfaceVariant.withOpacity(0.3),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  static const List<int> _subjectColors = [
    0xFFCE3FFF, // Violet
    0xFF6750A4, // Deep Purple
    0xFF00FFA3, // Mint
    0xFFE7C365, // Gold
    0xFF4FC3F7, // Light Blue
    0xFFEF5350, // Red
    0xFF66BB6A, // Green
    0xFFFF7043, // Deep Orange
    0xFFAB47BC, // Purple
    0xFF26C6DA, // Cyan
    0xFFFFCA28, // Amber
    0xFF8D6E63, // Brown
  ];
}

class _SubjectCard extends StatelessWidget {
  final Subject subject;

  const _SubjectCard({required this.subject});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 16,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Color(subject.colorValue).withOpacity(0.15),
              border: Border.all(
                color: Color(subject.colorValue).withOpacity(0.3),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              subject.shortName,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Color(subject.colorValue),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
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
                    color: AppColors.onSurface,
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
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.outlineVariant, size: 20),
            color: AppColors.surfaceContainerHigh,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            onSelected: (value) {
              if (value == 'edit') {
                SubjectsScreen._showAddEditDialog(context, existing: subject);
              } else if (value == 'delete') {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppColors.surfaceContainerHigh,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    title: const Text('Delete Subject?',
                        style: TextStyle(color: AppColors.onSurface)),
                    content: Text(
                      'This will also remove "${subject.name}" from all timetable slots.',
                      style: const TextStyle(color: AppColors.onSurfaceVariant),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel',
                            style: TextStyle(color: AppColors.onSurfaceVariant)),
                      ),
                      TextButton(
                        onPressed: () {
                          context.read<SubjectProvider>().deleteSubject(subject.id);
                          Navigator.pop(ctx);
                        },
                        child:
                            const Text('Delete', style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}
