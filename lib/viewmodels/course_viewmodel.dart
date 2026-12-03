// course_viewmodel.dart — ViewModel mata kuliah.

import 'package:flutter/foundation.dart';

import '../models/course_model.dart';
import '../repositories/course_repository.dart';

class CourseViewModel extends ChangeNotifier {
  final CourseRepository _repository;

  CourseViewModel({CourseRepository? repository})
      : _repository = repository ?? CourseRepository();

  List<CourseModel> _courses = [];
  String? _error;

  List<CourseModel> get courses => List.unmodifiable(_courses);
  String? get error => _error;
  bool get isEmpty => _courses.isEmpty;

  CourseModel? findById(String id) => _repository.findById(id);

  Future<void> load() async {
    try {
      _courses = await _repository.loadCourses();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    notifyListeners();
  }

  /// Seed awal beberapa mata kuliah contoh saat pertama kali dipakai,
  /// supaya pengguna baru tidak menghadapi daftar kosong total.
  Future<void> seedIfEmpty() async {
    await load();
    if (_courses.isNotEmpty) return;
    const defaults = [
      ('Pemrograman Mobile', 'Pak Budi'),
      ('Basis Data', 'Bu Sari'),
      ('Rekayasa Perangkat Lunak', 'Pak Andi'),
    ];
    for (var i = 0; i < defaults.length; i++) {
      final (name, lecturer) = defaults[i];
      await _repository.addCourse(CourseModel(
        id: 'course-seed-$i',
        name: name,
        lecturer: lecturer,
        colorValue: CourseRepository.palette[i].toARGB32(),
      ));
    }
    await load();
  }

  Future<bool> addCourse({
    required String name,
    required String lecturer,
    required int colorValue,
  }) async {
    if (name.trim().isEmpty) {
      _error = 'Nama mata kuliah tidak boleh kosong.';
      notifyListeners();
      return false;
    }
    final course = CourseModel(
      id: 'course-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      lecturer: lecturer.trim(),
      colorValue: colorValue,
    );
    _courses = [..._courses, course];
    notifyListeners();
    try {
      await _repository.addCourse(course);
      return true;
    } catch (e) {
      _error = 'Gagal menyimpan: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCourse(CourseModel updated) async {
    final idx = _courses.indexWhere((c) => c.id == updated.id);
    if (idx == -1) return false;
    _courses = [..._courses]..[idx] = updated;
    notifyListeners();
    try {
      await _repository.updateCourse(updated);
      return true;
    } catch (e) {
      _error = 'Gagal memperbarui: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCourse(String id) async {
    _courses = _courses.where((c) => c.id != id).toList();
    notifyListeners();
    try {
      await _repository.deleteCourse(id);
      return true;
    } catch (e) {
      _error = 'Gagal menghapus: $e';
      notifyListeners();
      return false;
    }
  }
}
