// task_card.dart — Kartu tugas untuk daftar Today/Upcoming.
// Murni presentasi: menerima data dari ViewModel lewat parameter,
// melaporkan interaksi pengguna lewat callback.

import 'package:flutter/material.dart';

import '../models/task_model.dart';
import 'progress_indicator_widget.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final Color courseColor;
  final String courseName;
  final VoidCallback onTap;
  final ValueChanged<bool?> onCheckboxChanged;

  const TaskCard({
    super.key,
    required this.task,
    required this.courseColor,
    required this.courseName,
    required this.onTap,
    required this.onCheckboxChanged,
  });

  String _formatDeadline(DateTime d) {
    final now = DateTime.now();
    final diff = d.difference(now);
    String label;
    if (task.isOverdue) {
      final lateDays = DateTime.now().difference(d).inDays;
      label = 'Terlambat ${lateDays == 0 ? '' : '$lateDays hari '}· '
          '${d.day}/${d.month}/${d.year}';
    } else if (diff.inDays == 0) {
      label = 'Hari ini · ${_twoDigits(d.hour)}.${_twoDigits(d.minute)}';
    } else if (diff.inDays == 1) {
      label = 'Besok · ${_twoDigits(d.hour)}.${_twoDigits(d.minute)}';
    } else {
      label = '${diff.inDays} hari lagi · '
          '${d.day}/${d.month}/${d.year}';
    }
    return label;
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Indikator warna mata kuliah
              Container(
                width: 6,
                height: 64,
                decoration: BoxDecoration(
                  color: courseColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              // Checkbox selesai
              Checkbox(
                value: task.isCompleted,
                onChanged: onCheckboxChanged,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(width: 4),
              // Isi kartu
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        decoration:
                            task.isCompleted ? TextDecoration.lineThrough : null,
                        color: task.isCompleted
                            ? theme.colorScheme.outline
                            : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      courseName,
                      style: TextStyle(
                        fontSize: 12,
                        color: courseColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 14,
                          color: task.isOverdue
                              ? theme.colorScheme.error
                              : theme.colorScheme.outline,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _formatDeadline(task.deadline),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: task.isOverdue
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: task.isOverdue
                                  ? theme.colorScheme.error
                                  : theme.colorScheme.outline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (!task.isCompleted)
                      ProgressIndicatorWidget(
                        progress: task.effectiveProgress,
                        color: courseColor,
                        remainingHours: task.remainingEffortHours,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
