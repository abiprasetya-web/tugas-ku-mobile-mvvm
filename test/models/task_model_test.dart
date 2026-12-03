// Test untuk TaskModel: serialisasi JSON, rumus urgensi, dan flag waktu.

import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_ku_mobile/models/subtask_model.dart';
import 'package:tugas_ku_mobile/models/task_model.dart';

void main() {
  group('TaskModel — serialisasi', () {
    test('toJson lalu fromJson menghasilkan data yang sama', () {
      final task = TaskModel(
        id: 't1',
        title: 'Tugas 2 — MVVM',
        courseId: 'c1',
        deadline: DateTime(2026, 12, 10, 23, 59),
        notes: 'Buat aplikasi Flutter',
        estimatedHours: 5,
        progress: 0.4,
        subtasks: [SubtaskModel(id: 's1', title: 'Setup proyek', isDone: true)],
        createdAt: DateTime(2026, 12, 1),
      );

      final restored = TaskModel.fromJson(task.toJson());

      expect(restored.id, task.id);
      expect(restored.title, task.title);
      expect(restored.courseId, task.courseId);
      expect(restored.deadline, task.deadline);
      expect(restored.notes, task.notes);
      expect(restored.estimatedHours, task.estimatedHours);
      expect(restored.progress, task.progress);
      expect(restored.subtasks.length, 1);
      expect(restored.subtasks.first.title, 'Setup proyek');
      expect(restored.subtasks.first.isDone, true);
      expect(restored.createdAt, task.createdAt);
    });
  });

  group('TaskModel — rumus urgensi proposal', () {
    test('remainingEffortHours = estimatedHours * (1 - progress)', () {
      final task = TaskModel(
        id: 't2',
        title: 'Tugas',
        courseId: 'c1',
        deadline: DateTime.now().add(const Duration(days: 2)),
        estimatedHours: 8,
        progress: 0.5,
      );
      expect(task.remainingEffortHours, closeTo(4.0, 0.0001));
    });

    test('urgency = remainingEffort / max(hoursUntilDeadline, 1)', () {
      final task = TaskModel(
        id: 't3',
        title: 'Tugas',
        courseId: 'c1',
        deadline: DateTime.now().add(const Duration(days: 2)),
        estimatedHours: 8,
        progress: 0.5,
      );
      // sisa 4 jam kerja / 48 jam menuju tenggat
      expect(task.urgency, closeTo(4 / 48, 0.02));
    });

    test('tenggat sudah lewat → hoursUntilDeadline dibatasi 1', () {
      final task = TaskModel(
        id: 't4',
        title: 'Tugas terlambat',
        courseId: 'c1',
        deadline: DateTime.now().subtract(const Duration(days: 3)),
        estimatedHours: 10,
        progress: 0.2,
      );
      expect(task.isOverdue, true);
      expect(task.hoursUntilDeadline, 1);
      expect(task.urgency, closeTo(10 * 0.8, 0.0001)); // 8 / 1
    });
  });

  group('TaskModel — progres efektif & copyWith', () {
    test('progres efektif menggabungkan slider dan subtugas', () {
      final task = TaskModel(
        id: 't5',
        title: 'Tugas',
        courseId: 'c1',
        deadline: DateTime.now().add(const Duration(days: 1)),
        estimatedHours: 4,
        progress: 0.5,
        subtasks: [
          SubtaskModel(id: 's1', title: 'A', isDone: true),
          SubtaskModel(id: 's2', title: 'B', isDone: false),
        ],
      );
      // (0.5 + 0.5) / 2 = 0.5
      expect(task.effectiveProgress, closeTo(0.5, 0.0001));
    });

    test('copyWith hanya mengubah field yang disebut', () {
      final task = TaskModel(
        id: 't6',
        title: 'Judul lama',
        courseId: 'c1',
        deadline: DateTime(2026, 12, 20),
        estimatedHours: 3,
      );
      final edited = task.copyWith(title: 'Judul baru');
      expect(edited.title, 'Judul baru');
      expect(edited.id, 't6');
      expect(edited.deadline, task.deadline);
      expect(edited.estimatedHours, 3);
    });
  });
}
