// today_page.dart — Layar "Today": tugas jatuh tempo hari ini + yang terlambat.
// Diurutkan berdasar urgensi tertinggi. View membaca ViewModel via Consumer.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/course_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';
import 'task_detail_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<TaskViewModel, CourseViewModel>(
      builder: (context, taskVm, courseVm, _) {
        if (taskVm.status == LoadStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (taskVm.status == LoadStatus.error) {
          return EmptyState(
            icon: Icons.error_outline,
            title: 'Gagal memuat tugas',
            subtitle: taskVm.error ?? 'Terjadi kesalahan.',
          );
        }

        final tasks = taskVm.todayTasks;
        if (tasks.isEmpty) {
          return EmptyState(
            icon: Icons.celebration_outlined,
            title: 'Tidak ada tugas untuk hari ini',
            subtitle:
                'Nikmati harimu, atau cek Upcoming untuk merencanakan '
                'tugas mendatang.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount: tasks.length,
          itemBuilder: (context, i) {
            final task = tasks[i];
            final course = courseVm.findById(task.courseId);
            return TaskCard(
              task: task,
              courseColor: course?.color ?? Theme.of(context).colorScheme.primary,
              courseName: course?.name ?? 'Tanpa mata kuliah',
              onTap: () => Navigator.pushNamed(
                context,
                TaskDetailPage.route,
                arguments: task.id,
              ),
              onCheckboxChanged: (_) => taskVm.toggleCompleted(task.id),
            );
          },
        );
      },
    );
  }
}
