// course_repository.dart — Repository mata kuliah (CRUD + persistensi).

import 'package:flutter/material.dart';

import '../models/course_model.dart';
import '../services/local_storage_service.dart';

class CourseRepository {
  final LocalStorageService _storage;
  List<CourseModel>? _cache;

  CourseRepository({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  Future<List<CourseModel>> loadCourses() async {
    final jsonList = await _storage.readList(_storage.coursesKey);
    _cache = jsonList.map((j) => CourseModel.fromJson(j)).toList();
    return List.unmodifiable(_cache!);
  }

  List<CourseModel> getCourses() => List.unmodifiable(_cache ?? []);

  CourseModel? findById(String id) {
    for (final c in _cache ?? const <CourseModel>[]) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> addCourse(CourseModel course) async {
    _ensureLoaded();
    _cache!.add(course);
    await _persist();
  }

  Future<void> updateCourse(CourseModel updated) async {
    _ensureLoaded();
    final idx = _cache!.indexWhere((c) => c.id == updated.id);
    if (idx == -1) throw Exception('Mata kuliah tidak ditemukan: ${updated.id}');
    _cache![idx] = updated;
    await _persist();
  }

  Future<void> deleteCourse(String id) async {
    _ensureLoaded();
    _cache!.removeWhere((c) => c.id == id);
    await _persist();
  }

  Future<void> _persist() async {
    await _storage
        .writeList(_storage.coursesKey, _cache!.map((c) => c.toJson()).toList());
  }

  void _ensureLoaded() {
    if (_cache == null) {
      throw StateError('loadCourses() harus dipanggil sebelum operasi lain.');
    }
  }

  /// Palet warna yang bisa dipilih pengguna untuk mata kuliah.
  static const List<Color> palette = [
    Color(0xFFE53935), // merah
    Color(0xFFD81B60), // pink
    Color(0xFF8E24AA), // ungu
    Color(0xFF3949AB), // indigo
    Color(0xFF1E88E5), // biru
    Color(0xFF00ACC1), // cyan
    Color(0xFF43A047), // hijau
    Color(0xFFFDD835), // kuning
    Color(0xFFFB8C00), // oranye
    Color(0xFF6D4C41), // cokelat
  ];
}
