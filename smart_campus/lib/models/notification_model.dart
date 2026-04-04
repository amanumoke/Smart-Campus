import 'dart:convert';

enum NotificationCategory { academic, system }

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final NotificationCategory category;
  final DateTime createdAt;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.createdAt,
    this.isRead = false,
  });

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        title: title,
        body: body,
        category: category,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'category': category.name,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };

  factory NotificationModel.fromMap(Map<String, dynamic> map) =>
      NotificationModel(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        body: map['body'] ?? '',
        category: NotificationCategory.values.firstWhere(
          (e) => e.name == map['category'],
          orElse: () => NotificationCategory.system,
        ),
        createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
        isRead: map['isRead'] ?? false,
      );

  String toJson() => jsonEncode(toMap());
  factory NotificationModel.fromJson(String source) =>
      NotificationModel.fromMap(jsonDecode(source));
}
