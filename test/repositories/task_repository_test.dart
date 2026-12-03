// Test untuk TaskRepository: CRUD + persistensi memakai mock SharedPreferences.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tugas_ku_mobile/models/task_model.dart';
import 'package:tugas_ku_mobile/repositories/task_repository.dart';

// Helper bikin tugas dummy.
TaskModel makeTask(String id, {String title = 'Tugas', DateTime? deadline}) =>
    TaskModel(
      id: id,
      title: title,
      courseId: 'c1',
      deadline: deadline ?? DateTime.now().add(const Duration(days: 1)),
      estimatedHours: 2,
    );

void main() {
  setUp(() {
    // Plugin test Flutter: SharedPreferences memakai data in-memory.
    SharedPreferences.setMockInitialValues({});
  });

  group('TaskRepository — CRUD', () {
    test('addTask lalu getTasks mengembalikan tugas', () async {
      final repo = TaskRepository();
      await repo.loadTasks();
      await repo.addTask(makeTask('a1', title: 'Tugas Mobile'));

      final tasks = repo.getTasks();
      expect(tasks.length, 1);
      expect(tasks.first.title, 'Tugas Mobile');
    });

    test('updateTask mengganti data lama', () async {
      final repo = TaskRepository();
      await repo.loadTasks();
      await repo.addTask(makeTask('a1', title: 'Judul awal'));

      await repo.updateTask(makeTask('a1', title: 'Judul baru'));

      expect(repo.getTasks().first.title, 'Judul baru');
    });

    test('updateTask dengan id tak dikenal melempar', () async {
      final repo = TaskRepository();
      await repo.loadTasks();
      expect(
        () => repo.updateTask(makeTask('nggak-ada')),
        throwsA(isA<Exception>()),
      );
    });

    test('deleteTask menghapus dari daftar', () async {
      final repo = TaskRepository();
      await repo.loadTasks();
      await repo.addTask(makeTask('a1'));
      await repo.addTask(makeTask('a2'));

      await repo.deleteTask('a1');

      final tasks = repo.getTasks();
      expect(tasks.length, 1);
      expect(tasks.first.id, 'a2');
    });

    test('data bertahan setelah "restart" (instance baru)', () async {
      final repo = TaskRepository();
      await repo.loadTasks();
      await repo.addTask(makeTask('a1', title: 'Tugas persisten'));

      // Simulasi restart aplikasi: repository + storage baru.
      final repo2 = TaskRepository();
      final tasks = await repo2.loadTasks();

      expect(tasks.length, 1);
      expect(tasks.first.title, 'Tugas persisten');
    });

    test('loadTasks tanpa data → daftar kosong', () async {
      final repo = TaskRepository();
      expect((await repo.loadTasks()).isEmpty, true);
    });
  });
}
