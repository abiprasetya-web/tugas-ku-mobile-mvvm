// task_repository.dart — Repository tugas.
//
// Bertanggung jawab atas CRUD dan persistensi data tugas.
// ViewModel hanya berbicara dengan repository ini, bukan dengan
// storage langsung (prinsip pemisahan lapisan MVVM).

import '../models/task_model.dart';
import '../services/local_storage_service.dart';

class TaskRepository {
  final LocalStorageService _storage;
  List<TaskModel>? _cache; // cache in-memory agar operasi sinkron cepat

  TaskRepository({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  /// Memuat seluruh tugas dari storage (dipanggil saat aplikasi mulai).
  Future<List<TaskModel>> loadTasks() async {
    final jsonList = await _storage.readList(_storage.tasksKey);
    _cache = jsonList.map((j) => TaskModel.fromJson(j)).toList();
    return List.unmodifiable(_cache!);
  }

  /// Mengembalikan salinan daftar tugas saat ini.
  List<TaskModel> getTasks() {
    return List.unmodifiable(_cache ?? []);
  }

  /// Menambahkan tugas baru dan menyimpan ke storage.
  Future<void> addTask(TaskModel task) async {
    _ensureLoaded();
    _cache!.add(task);
    await _persist();
  }

  /// Memperbarui tugas berdasarkan id (atribut lama diganti seluruhnya).
  Future<void> updateTask(TaskModel updated) async {
    _ensureLoaded();
    final idx = _cache!.indexWhere((t) => t.id == updated.id);
    if (idx == -1) throw Exception('Tugas tidak ditemukan: ${updated.id}');
    _cache![idx] = updated;
    await _persist();
  }

  /// Menghapus tugas berdasarkan id.
  Future<void> deleteTask(String id) async {
    _ensureLoaded();
    _cache!.removeWhere((t) => t.id == id);
    await _persist();
  }

  /// Menyimpan seluruh cache ke storage lokal.
  Future<void> _persist() async {
    await _storage
        .writeList(_storage.tasksKey, _cache!.map((t) => t.toJson()).toList());
  }

  void _ensureLoaded() {
    if (_cache == null) {
      throw StateError('loadTasks() harus dipanggil sebelum operasi lain.');
    }
  }
}
