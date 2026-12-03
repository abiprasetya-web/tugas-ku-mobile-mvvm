// upcoming_page.dart — Layar "Upcoming": tugas dengan tenggat setelah hari ini.
// Diurutkan urgensi, lalu tenggat terdekat.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/course_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';
import 'task_detail_page.dart';

class UpcomingPage extends StatelessWidget {
  const UpcomingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<TaskViewModel, CourseViewModel>(
      builder: (context, taskVm, courseVm, _) {
        if (taskVm.status == LoadStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        final tasks = taskVm.upcomingTasks;
        if (tasks.isEmpty) {
          return const EmptyState(
            icon: Icons.event_available,
            title: 'Belum ada tugas mendatang',
            subtitle: 'Tugas baru akan muncul di sini begitu ditambahkan.',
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
