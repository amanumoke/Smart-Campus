import 'dart:convert';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String? studentId;
  final String? department;
  final String? year;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.studentId,
    this.department,
    this.year,
  });

  UserModel copyWith({
    String? name,
    String? email,
    String? avatarUrl,
    String? studentId,
    String? department,
    String? year,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      studentId: studentId ?? this.studentId,
      department: department ?? this.department,
      year: year ?? this.year,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'avatarUrl': avatarUrl,
        'studentId': studentId,
        'department': department,
        'year': year,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        avatarUrl: map['avatarUrl'],
        studentId: map['studentId'],
        department: map['department'],
        year: map['year'],
      );

  String toJson() => jsonEncode(toMap());
  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(jsonDecode(source));
}
