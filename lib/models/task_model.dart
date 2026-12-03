// task_model.dart — Model tugas utama TugasKu Mobile.
//
// Memiliki semua atribut dari proposal: judul, mata kuliah, tenggat,
// catatan, status, estimasi jam kerja, progres, subtugas, dan tanggal dibuat.
// Juga menghitung "urgency" sesuai rumus proposal:
//   remainingEffortHours = estimatedHours * (1 - progress)
//   urgency = remainingEffortHours / max(hoursUntilDeadline, 1)

import 'subtask_model.dart';

class TaskModel {
  String id;
  String title;
  String courseId; // id mata kuliah terkait
  DateTime deadline;
  String notes;
  bool isCompleted;
  double estimatedHours;
  double progress; // 0.0 - 1.0
  List<SubtaskModel> subtasks;
  final DateTime createdAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.courseId,
    required this.deadline,
    this.notes = '',
    this.isCompleted = false,
    required this.estimatedHours,
    this.progress = 0.0,
    List<SubtaskModel>? subtasks,
    DateTime? createdAt,
  })  : subtasks = subtasks ?? [],
        createdAt = createdAt ?? DateTime.now();

  bool get isOverdue => !isCompleted && DateTime.now().isAfter(deadline);

  /// Apakah tugas jatuh pada hari ini?
  bool get isToday {
    final now = DateTime.now();
    return deadline.year == now.year &&
        deadline.month == now.month &&
        deadline.day == now.day;
  }

  /// Sisa jam menuju tenggat (minimum dibatasi 1 sesuai rumus proposal).
  double get hoursUntilDeadline {
    final diff = deadline.difference(DateTime.now()).inMinutes / 60.0;
    return diff < 1 ? 1 : diff;
  }

  /// Sisa jam kerja berdasarkan progres saat ini.
  double get remainingEffortHours => estimatedHours * (1 - progress);

  /// Skor urgensi: makin tinggi makin harus dikerjakan lebih dulu.
  double get urgency => remainingEffortHours / hoursUntilDeadline;

  /// Progres efektif menggabungkan progres manual dan subtugas yang selesai.
  double get effectiveProgress {
    if (subtasks.isNotEmpty) {
      final done = subtasks.where((s) => s.isDone).length;
      // Gabungkan: 50% dari rata-rata manual + 50% dari subtugas selesai.
      return (progress + done / subtasks.length) / 2;
    }
    return progress;
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? courseId,
    DateTime? deadline,
    String? notes,
    bool? isCompleted,
    double? estimatedHours,
    double? progress,
    List<SubtaskModel>? subtasks,
  }) =>
      TaskModel(
        id: id ?? this.id,
        title: title ?? this.title,
        courseId: courseId ?? this.courseId,
        deadline: deadline ?? this.deadline,
        notes: notes ?? this.notes,
        isCompleted: isCompleted ?? this.isCompleted,
        estimatedHours: estimatedHours ?? this.estimatedHours,
        progress: progress ?? this.progress,
        subtasks: subtasks ?? this.subtasks,
        createdAt: createdAt,
      );

  // ---------- Serialisasi (untuk penyimpanan lokal) ----------
  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'] as String,
        title: json['title'] as String,
        courseId: json['courseId'] as String,
        deadline: DateTime.parse(json['deadline'] as String),
        notes: json['notes'] as String? ?? '',
        isCompleted: json['isCompleted'] as bool? ?? false,
        estimatedHours: (json['estimatedHours'] as num).toDouble(),
        progress: (json['progress'] as num? ?? 0).toDouble(),
        subtasks: (json['subtasks'] as List<dynamic>? ?? [])
            .map((s) => SubtaskModel.fromJson(s as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'courseId': courseId,
        'deadline': deadline.toIso8601String(),
        'notes': notes,
        'isCompleted': isCompleted,
        'estimatedHours': estimatedHours,
        'progress': progress,
        'subtasks': subtasks.map((s) => s.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };
}
