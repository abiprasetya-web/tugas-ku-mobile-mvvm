// Test untuk TaskViewModel: CRUD, validasi, Today/Upcoming, dan notifikasi listener.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tugas_ku_mobile/viewmodels/task_viewmodel.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('TaskViewModel — validasi', () {
    final vm = TaskViewModel();

    test('judul kosong → error', () {
      final errors = vm.validate(
          title: '   ',
          deadline: DateTime.now().add(const Duration(days: 1)),
          estimatedHours: '2');
      expect(errors.containsKey('title'), true);
    });

    test('tenggat di masa lalu → error', () {
      final errors = vm.validate(
          title: 'Tugas',
          deadline: DateTime(2020, 1, 1),
          estimatedHours: '2');
      expect(errors.containsKey('deadline'), true);
    });

    test('estimasi bukan angka → error', () {
      final errors = vm.validate(
          title: 'Tugas',
          deadline: DateTime.now().add(const Duration(days: 1)),
          estimatedHours: 'abc');
      expect(errors.containsKey('estimatedHours'), true);
    });

    test('input benar semua → tidak ada error', () {
      final errors = vm.validate(
          title: 'Tugas Flutter',
          deadline: DateTime.now().add(const Duration(days: 2)),
          estimatedHours: '3.5');
      expect(errors.isEmpty, true);
    });
  });

  group('TaskViewModel — CRUD + notifyListeners', () {
    test('addTask menambah state dan memanggil listener', () async {
      final vm = TaskViewModel();
      await vm.load();

      var notified = 0;
      vm.addListener(() => notified++);

      final ok = await vm.addTask(
        title: 'Tugas Mobile',
        courseId: 'c1',
        deadline: DateTime.now().add(const Duration(days: 1)),
        estimatedHours: 4,
      );

      expect(ok, true);
      expect(notified, greaterThan(0));
      expect(vm.allTasks.length, 1);
      expect(vm.allTasks.first.title, 'Tugas Mobile');
    });

    test('toggleCompleted mengubah status selesai', () async {
      final vm = TaskViewModel();
      await vm.load();
      await vm.addTask(
        title: 'Tugas A',
        courseId: 'c1',
        deadline: DateTime.now().add(const Duration(days: 1)),
        estimatedHours: 2,
      );
      final id = vm.allTasks.first.id;

      await vm.toggleCompleted(id);
      expect(vm.findById(id)!.isCompleted, true);

      await vm.toggleCompleted(id);
      expect(vm.findById(id)!.isCompleted, false);
    });

    test('setProgress 100% otomatis menandai selesai', () async {
      final vm = TaskViewModel();
      await vm.load();
      await vm.addTask(
        title: 'Tugas B',
        courseId: 'c1',
        deadline: DateTime.now().add(const Duration(days: 1)),
        estimatedHours: 2,
      );
      final id = vm.allTasks.first.id;

      await vm.setProgress(id, 1.0);
      expect(vm.findById(id)!.isCompleted, true);
    });

    test('updateTask mengubah judul', () async {
      final vm = TaskViewModel();
      await vm.load();
      await vm.addTask(
        title: 'Sebelum',
        courseId: 'c1',
        deadline: DateTime.now().add(const Duration(days: 1)),
        estimatedHours: 2,
      );
      final old = vm.allTasks.first;

      final ok = await vm.updateTask(old.copyWith(title: 'Sesudah'));

      expect(ok, true);
      expect(vm.allTasks.first.title, 'Sesudah');
    });

    test('deleteTask menghapus dari state', () async {
      final vm = TaskViewModel();
      await vm.load();
      await vm.addTask(
        title: 'Hapus aku',
        courseId: 'c1',
        deadline: DateTime.now().add(const Duration(days: 1)),
        estimatedHours: 1,
      );
      final id = vm.allTasks.first.id;

      await vm.deleteTask(id);

      expect(vm.allTasks.isEmpty, true);
      expect(vm.findById(id), isNull);
    });
  });

  group('TaskViewModel — Today & Upcoming', () {
    test('tugas hari ini & terlambat masuk ke todayTasks', () async {
      final vm = TaskViewModel();
      await vm.load();

      final now = DateTime.now();
      await vm.addTask(
        title: 'Hari ini',
        courseId: 'c1',
        deadline: DateTime(now.year, now.month, now.day, 20),
        estimatedHours: 2,
      );
      await vm.addTask(
        title: 'Terlambat',
        courseId: 'c1',
        deadline: now.subtract(const Duration(days: 2)),
        estimatedHours: 2,
      );

      expect(vm.todayTasks.length, 2);
      expect(vm.upcomingTasks.isEmpty, true);
    });

    test('tugas besok masuk ke upcomingTasks', () async {
      final vm = TaskViewModel();
      await vm.load();

      await vm.addTask(
        title: 'Besok',
        courseId: 'c1',
        deadline: DateTime.now().add(const Duration(days: 1, hours: 2)),
        estimatedHours: 2,
      );

      expect(vm.todayTasks.isEmpty, true);
      expect(vm.upcomingTasks.length, 1);
    });

    test('urutan todayTasks berdasar urgensi tertinggi', () async {
      final vm = TaskViewModel();
      await vm.load();

      final now = DateTime.now();
      // A: 10 jam sisa, tenggat 2 jam lagi → urgensi tinggi
      await vm.addTask(
        title: 'Mendesak',
        courseId: 'c1',
        deadline: DateTime(now.year, now.month, now.day, now.hour + 2),
        estimatedHours: 10,
      );
      // B: 1 jam sisa, tenggat 8 jam lagi → urgensi rendah
      await vm.addTask(
        title: 'Santai',
        courseId: 'c1',
        deadline: DateTime(now.year, now.month, now.day, now.hour + 8),
        estimatedHours: 1,
      );

      expect(vm.todayTasks.first.title, 'Mendesak');
    });
  });

  group('TaskViewModel — subtugas', () {
    test('addSubtask + toggleSubtask + deleteSubtask', () async {
      final vm = TaskViewModel();
      await vm.load();
      await vm.addTask(
        title: 'Tugas utama',
        courseId: 'c1',
        deadline: DateTime.now().add(const Duration(days: 1)),
        estimatedHours: 3,
      );
      final taskId = vm.allTasks.first.id;

      await vm.addSubtask(taskId, 'Langkah 1');
      expect(vm.findById(taskId)!.subtasks.length, 1);

      final subId = vm.findById(taskId)!.subtasks.first.id;
      await vm.toggleSubtask(taskId, subId);
      expect(vm.findById(taskId)!.subtasks.first.isDone, true);

      await vm.deleteSubtask(taskId, subId);
      expect(vm.findById(taskId)!.subtasks.isEmpty, true);
    });
  });
}
