// task_viewmodel.dart — ViewModel tugas.
//
// Jantung pola MVVM: menyimpan state aplikasi + aturan bisnis
// (validasi, rumus urgensi, pemilahan Today/Upcoming),
// lalu memberi tahu View lewat notifyListeners().
// View tidak memegang state apa pun di sini.

import 'package:flutter/foundation.dart';

import '../models/task_model.dart';
import '../models/subtask_model.dart';
import '../repositories/task_repository.dart';

enum LoadStatus { loading, ready, error }

class TaskViewModel extends ChangeNotifier {
  final TaskRepository _repository;

  TaskViewModel({TaskRepository? repository})
      : _repository = repository ?? TaskRepository();

  // ---------- State ----------
  List<TaskModel> _allTasks = [];
  LoadStatus _status = LoadStatus.loading;
  String? _error;

  // ---------- Getter (dibaca oleh View lewat Consumer) ----------
  List<TaskModel> get allTasks => List.unmodifiable(_allTasks);
  LoadStatus get status => _status;
  String? get error => _error;

  /// Tugas hari ini: jatuh tempo hari ini ATAU lewat — tetap tampil.
  List<TaskModel> get todayTasks {
    final list = _allTasks
        .where((t) => t.isToday || t.isOverdue)
        .toList()
      ..sort((a, b) => b.urgency.compareTo(a.urgency)); // urgensi tertinggi dulu
    return List.unmodifiable(list);
  }

  /// Tugas mendatang: tenggat setelah hari ini, diurutkan per tenggat.
  List<TaskModel> get upcomingTasks {
    final now = DateTime.now();
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final list = _allTasks.where((t) => t.deadline.isAfter(todayEnd)).toList()
      ..sort((a, b) {
        final byUrgency = b.urgency.compareTo(a.urgency);
        return byUrgency != 0 ? byUrgency : a.deadline.compareTo(b.deadline);
      });
    return List.unmodifiable(list);
  }

  TaskModel? findById(String id) {
    for (final t in _allTasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  // ---------- Memuat data ----------
  Future<void> load() async {
    _status = LoadStatus.loading;
    notifyListeners();
    try {
      _allTasks = await _repository.loadTasks();
      _status = LoadStatus.ready;
      _error = null;
    } catch (e) {
      _status = LoadStatus.error;
      _error = e.toString();
    }
    notifyListeners();
  }

  // ---------- Validasi input (aturan bisnis) ----------
  /// Mengembalikan pesan error per field, atau map kosong bila valid.
  Map<String, String> validate({
    required String title,
    required DateTime? deadline,
    required String? estimatedHours,
  }) {
    final errors = <String, String>{};

    if (title.trim().isEmpty) {
      errors['title'] = 'Judul tugas tidak boleh kosong.';
    }

    if (deadline == null) {
      errors['deadline'] = 'Tenggat wajib dipilih.';
    } else {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      if (deadline.isBefore(todayStart)) {
        errors['deadline'] = 'Tenggat tidak boleh di masa lalu.';
      }
    }

    final hours = double.tryParse(estimatedHours ?? '');
    if (hours == null || hours <= 0) {
      errors['estimatedHours'] = 'Estimasi jam kerja harus angka > 0.';
    } else if (hours > 100) {
      errors['estimatedHours'] = 'Estimasi maksimal 100 jam.';
    }

    return errors;
  }

  // ---------- CRUD ----------
  Future<bool> addTask({
    required String title,
    required String courseId,
    required DateTime deadline,
    String notes = '',
    required double estimatedHours,
  }) async {
    final task = TaskModel(
      id: _newId(),
      title: title.trim(),
      courseId: courseId,
      deadline: deadline,
      notes: notes,
      estimatedHours: estimatedHours,
    );
    _allTasks = [..._allTasks, task];
    notifyListeners();
    try {
      await _repository.addTask(task);
      return true;
    } catch (e) {
      _error = 'Gagal menyimpan: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTask(TaskModel updated) async {
    final idx = _allTasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return false;
    _allTasks = [..._allTasks]..[idx] = updated;
    notifyListeners();
    try {
      await _repository.updateTask(updated);
      return true;
    } catch (e) {
      _error = 'Gagal memperbarui: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTask(String id) async {
    _allTasks = _allTasks.where((t) => t.id != id).toList();
    notifyListeners();
    try {
      await _repository.deleteTask(id);
      return true;
    } catch (e) {
      _error = 'Gagal menghapus: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleCompleted(String id) async {
    final task = findById(id);
    if (task == null) return false;
    return updateTask(
      task.copyWith(isCompleted: !task.isCompleted, progress: task.isCompleted ? 0 : 1),
    );
  }

  Future<bool> setProgress(String id, double value) async {
    final task = findById(id);
    if (task == null) return false;
    final clamped = value.clamp(0.0, 1.0);
    return updateTask(task.copyWith(
      progress: clamped,
      isCompleted: clamped >= 1.0, // progres penuh = otomatis selesai
    ));
  }

  Future<bool> toggleSubtask(String taskId, String subtaskId) async {
    final task = findById(taskId);
    if (task == null) return false;
    final subtasks = task.subtasks
        .map((s) => s.id == subtaskId ? s.copyWith(isDone: !s.isDone) : s)
        .toList();
    return updateTask(task.copyWith(subtasks: subtasks));
  }

  Future<bool> addSubtask(String taskId, String title) async {
    final task = findById(taskId);
    if (task == null || title.trim().isEmpty) return false;
    final subtasks = [
      ...task.subtasks,
      SubtaskModel(id: _newId(), title: title.trim()),
    ];
    return updateTask(task.copyWith(subtasks: subtasks));
  }

  Future<bool> deleteSubtask(String taskId, String subtaskId) async {
    final task = findById(taskId);
    if (task == null) return false;
    final subtasks =
        task.subtasks.where((s) => s.id != subtaskId).toList();
    return updateTask(task.copyWith(subtasks: subtasks));
  }

  // ---------- Helper ----------
  String _newId() =>
      DateTime.now().millisecondsSinceEpoch.toString() +
      (_allTasks.length.toString());
}
