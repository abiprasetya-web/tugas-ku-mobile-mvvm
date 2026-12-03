// task_detail_page.dart — Detail tugas: edit info, update progres,
// kelola subtugas, tandai selesai, dan hapus.
//
// Semua aksi memanggil TaskViewModel — halaman ini tidak menyentuh
// repository maupun storage.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/course_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/progress_indicator_widget.dart';
import 'task_form_page.dart';

class TaskDetailPage extends StatelessWidget {
  static const route = '/task-detail';

  final String taskId;

  const TaskDetailPage({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    return Consumer2<TaskViewModel, CourseViewModel>(
      builder: (context, taskVm, courseVm, _) {
        final task = taskVm.findById(taskId);
        if (task == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Tugas tidak ditemukan.')),
          );
        }

        final course = courseVm.findById(task.courseId);
        final courseColor = course?.color ?? Theme.of(context).colorScheme.primary;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Tugas'),
            actions: [
              IconButton(
                tooltip: 'Hapus tugas',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, taskVm),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ---- Header ----
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 80,
                    decoration: BoxDecoration(
                      color: courseColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${course?.name ?? "Tanpa mata kuliah"}'
                          '${(course?.lecturer ?? "").isNotEmpty ? " · ${course!.lecturer}" : ""}',
                          style: TextStyle(
                              color: courseColor, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ---- Info chip ----
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(
                    icon: Icons.schedule,
                    label: task.isOverdue
                        ? 'TERLAMBAT'
                        : _deadlineText(task.deadline),
                    foreground: task.isOverdue
                        ? Theme.of(context).colorScheme.onError
                        : null,
                    background: task.isOverdue
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.secondaryContainer,
                  ),
                  _InfoChip(
                    icon: Icons.timer_outlined,
                    label: 'Estimasi ${task.estimatedHours} jam',
                    background:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                  _InfoChip(
                    icon: Icons.bolt,
                    label: 'Urgensi ${task.urgency.toStringAsFixed(1)}',
                    background:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (task.notes.trim().isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Catatan',
                            style: Theme.of(context).textTheme.labelMedium),
                        const SizedBox(height: 4),
                        Text(task.notes),
                      ],
                    ),
                  ),
                ),

              // ---- Progres ----
              const SizedBox(height: 16),
              Text('Progres', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ProgressIndicatorWidget(
                progress: task.effectiveProgress,
                color: courseColor,
                remainingHours: task.remainingEffortHours,
              ),
              Slider(
                value: task.progress,
                divisions: 20,
                label: '${(task.progress * 100).round()}%',
                activeColor: courseColor,
                onChanged: (v) => taskVm.setProgress(task.id, v),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Belum dikerjakan'),
                  Text(
                    'Selesai',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),

              // ---- Subtugas ----
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('Subtugas', style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  Text('${task.subtasks.where((s) => s.isDone).length}/'
                      '${task.subtasks.length}'),
                ],
              ),
              const SizedBox(height: 4),
              ...task.subtasks.map(
                (s) => CheckboxListTile(
                  value: s.isDone,
                  onChanged: (_) => taskVm.toggleSubtask(task.id, s.id),
                  title: Text(
                    s.title,
                    style: TextStyle(
                      decoration: s.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  secondary: IconButton(
                    tooltip: 'Hapus subtugas',
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => taskVm.deleteSubtask(task.id, s.id),
                  ),
                ),
              ),
              _AddSubtaskField(taskId: task.id),

              // ---- Aksi ----
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: Icon(task.isCompleted
                    ? Icons.undo
                    : Icons.check_circle_outline),
                label: Text(task.isCompleted
                    ? 'Tandai belum selesai'
                    : 'Tandai selesai'),
                onPressed: () => taskVm.toggleCompleted(task.id),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.edit),
                label: const Text('Edit tugas'),
                onPressed: () => Navigator.pushNamed(
                  context,
                  TaskFormPage.detailRoute,
                  arguments: task.id,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _deadlineText(DateTime d) =>
      'Tenggat ${d.day}/${d.month}/${d.year} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  Future<void> _confirmDelete(
      BuildContext context, TaskViewModel taskVm) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: const Text('Tugas yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await taskVm.deleteTask(taskId);
    if (context.mounted) Navigator.pop(context);
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? background;
  final Color? foreground;

  const _InfoChip({
    required this.icon,
    required this.label,
    this.background,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background ?? Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddSubtaskField extends StatefulWidget {
  final String taskId;

  const _AddSubtaskField({required this.taskId});

  @override
  State<_AddSubtaskField> createState() => _AddSubtaskFieldState();
}

class _AddSubtaskFieldState extends State<_AddSubtaskField> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              decoration: const InputDecoration(
                hintText: 'Tambah subtugas...',
                isDense: true,
              ),
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  context.read<TaskViewModel>().addSubtask(widget.taskId, value);
                  _ctrl.clear();
                }
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              if (_ctrl.text.trim().isNotEmpty) {
                context
                    .read<TaskViewModel>()
                    .addSubtask(widget.taskId, _ctrl.text);
                _ctrl.clear();
              }
            },
          ),
        ],
      ),
    );
  }
}
