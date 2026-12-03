// courses_page.dart — Kelola mata kuliah: daftar, tambah, edit, hapus.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course_model.dart';
import '../repositories/course_repository.dart';
import '../viewmodels/course_viewmodel.dart';
import '../widgets/empty_state.dart';

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CourseViewModel>(
      builder: (context, vm, _) {
        if (vm.isEmpty) {
          return const EmptyState(
            icon: Icons.school_outlined,
            title: 'Belum ada mata kuliah',
            subtitle: 'Tambahkan mata kuliah agar tugas bisa dikelompokkan.',
          );
        }
        return Stack(
          children: [
            ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: vm.courses.length,
              itemBuilder: (context, i) {
                final course = vm.courses[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: course.color,
                      radius: 14,
                      child: Text(
                        course.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(course.name),
                    subtitle: course.lecturer.isEmpty
                        ? null
                        : Text(course.lecturer),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () =>
                              _openCourseForm(context, vm, existing: course),
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: () => _confirmDelete(context, vm, course),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            // FAB tambah mata kuliah
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton.extended(
                icon: const Icon(Icons.add),
                label: const Text('Mata kuliah'),
                onPressed: () => _openCourseForm(context, vm),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, CourseViewModel vm, CourseModel course) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus "${course.name}"?'),
        content: const Text(
            'Tugas yang terkait tidak ikut terhapus, tetapi tidak lagi '
            'terhubung ke mata kuliah ini.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) vm.deleteCourse(course.id);
  }

  Future<void> _openCourseForm(
      BuildContext context, CourseViewModel vm,
      {CourseModel? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final lecturerCtrl = TextEditingController(text: existing?.lecturer ?? '');
    var selectedColor =
        existing?.colorValue ?? CourseRepository.palette.first.toARGB32();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(existing == null ? 'Mata kuliah baru' : 'Edit mata kuliah',
                    style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                      labelText: 'Nama mata kuliah *',
                      border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: lecturerCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Dosen (opsional)',
                      border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                Text('Warna', style: Theme.of(ctx).textTheme.bodySmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CourseRepository.palette.map((c) {
                    final value = c.toARGB32();
                    final selected = value == selectedColor;
                    return InkWell(
                      onTap: () => setSheet(() => selectedColor = value),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? Theme.of(ctx).colorScheme.onSurface
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: selected
                            ? const Icon(Icons.check,
                                size: 18, color: Colors.white)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true) {
      if (existing == null) {
        vm.addCourse(
          name: nameCtrl.text,
          lecturer: lecturerCtrl.text,
          colorValue: selectedColor,
        );
      } else {
        vm.updateCourse(existing.copyWith(
          name: nameCtrl.text.trim(),
          lecturer: lecturerCtrl.text.trim(),
          colorValue: selectedColor,
        ));
      }
    }
    nameCtrl.dispose();
    lecturerCtrl.dispose();
  }
}
