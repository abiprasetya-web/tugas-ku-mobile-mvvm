// course_model.dart — Model mata kuliah beserta warna identitasnya.

import 'dart:ui';

class CourseModel {
  String id;
  String name;
  String lecturer;
  // Warna disimpan sebagai nilai ARGB int agar mudah diserialisasi ke JSON.
  int colorValue;

  CourseModel({
    required this.id,
    required this.name,
    this.lecturer = '',
    required this.colorValue,
  });

  Color get color => Color(colorValue);

  CourseModel copyWith({String? id, String? name, String? lecturer, int? colorValue}) =>
      CourseModel(
        id: id ?? this.id,
        name: name ?? this.name,
        lecturer: lecturer ?? this.lecturer,
        colorValue: colorValue ?? this.colorValue,
      );

  factory CourseModel.fromJson(Map<String, dynamic> json) => CourseModel(
        id: json['id'] as String,
        name: json['name'] as String,
        lecturer: json['lecturer'] as String? ?? '',
        colorValue: json['colorValue'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'lecturer': lecturer,
        'colorValue': colorValue,
      };
}
