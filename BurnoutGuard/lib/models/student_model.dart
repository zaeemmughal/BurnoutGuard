// lib/models/student_model.dart

class StudentModel {
  final String id;
  final String name;
  final String email;
  final String? university;
  final int? semester;
  final String? major;
  final DateTime? createdAt;

  const StudentModel({
    required this.id,
    required this.name,
    required this.email,
    this.university,
    this.semester,
    this.major,
    this.createdAt,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) => StudentModel(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        university: json['university'] as String?,
        semester: json['semester'] != null
            ? int.tryParse(json['semester'].toString())
            : null,
        major: json['major'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString())
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        if (university != null) 'university': university,
        if (semester != null) 'semester': semester,
        if (major != null) 'major': major,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      };

  StudentModel copyWith({
    String? id,
    String? name,
    String? email,
    String? university,
    int? semester,
    String? major,
    DateTime? createdAt,
  }) =>
      StudentModel(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        university: university ?? this.university,
        semester: semester ?? this.semester,
        major: major ?? this.major,
        createdAt: createdAt ?? this.createdAt,
      );

  /// Returns the first word of the name (used for greetings).
  String get firstName => name.split(' ').first;

  /// Returns initials (up to 2 chars) for avatar display.
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}
