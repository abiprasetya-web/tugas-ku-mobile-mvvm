// local_storage_service.dart — Lapisan penyimpanan lokal.
//
// Satu-satunya file yang tahu cara memakai SharedPreferences.
// Repository memakai service ini, sehingga ViewModel dan View
// tidak pernah menyentuh API penyimpanan secara langsung.

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const _tasksKey = 'tugasku_tasks';
  static const _coursesKey = 'tugasku_courses';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  /// Membaca daftar mentah JSON dari storage (per kunci).
  Future<List<Map<String, dynamic>>> readList(String key) async {
    try {
      final prefs = await _prefs;
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (e) {
      // Data korup sebaiknya tidak membuat aplikasi meledak.
      return [];
    }
  }

  /// Menyimpan daftar JSON ke storage.
  Future<bool> writeList(String key, List<Map<String, dynamic>> data) async {
    try {
      final prefs = await _prefs;
      return prefs.setString(key, jsonEncode(data));
    } catch (e) {
      return false;
    }
  }

  // Kunci publik agar repository dapat memanggil secara konsisten.
  String get tasksKey => _tasksKey;
  String get coursesKey => _coursesKey;
}
