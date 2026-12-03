// subtask_model.dart — Model data subtugas (langkah kecil di dalam tugas).

class SubtaskModel {
  String id;
  String title;
  bool isDone;

  SubtaskModel({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  /// Salin objek dengan nilai yang mungkin diubah.
  SubtaskModel copyWith({String? id, String? title, bool? isDone}) =>
      SubtaskModel(
        id: id ?? this.id,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
      );

  factory SubtaskModel.fromJson(Map<String, dynamic> json) => SubtaskModel(
        id: json['id'] as String,
        title: json['title'] as String,
        isDone: json['isDone'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isDone': isDone,
      };
}
