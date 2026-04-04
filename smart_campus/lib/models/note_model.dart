import 'dart:convert';

enum NoteType { text, pdf, image }

class NoteModel {
  final String id;
  final String title;
  final String subject;
  final String content; // text content or file path
  final NoteType type;
  final DateTime createdAt;
  final String uploadedBy;
  final int? fileSizeKb;

  NoteModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.content,
    required this.type,
    required this.createdAt,
    required this.uploadedBy,
    this.fileSizeKb,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'subject': subject,
        'content': content,
        'type': type.name,
        'createdAt': createdAt.toIso8601String(),
        'uploadedBy': uploadedBy,
        'fileSizeKb': fileSizeKb,
      };

  factory NoteModel.fromMap(Map<String, dynamic> map) => NoteModel(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        subject: map['subject'] ?? '',
        content: map['content'] ?? '',
        type: NoteType.values.firstWhere(
          (e) => e.name == map['type'],
          orElse: () => NoteType.text,
        ),
        createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
        uploadedBy: map['uploadedBy'] ?? '',
        fileSizeKb: map['fileSizeKb'],
      );

  String toJson() => jsonEncode(toMap());
  factory NoteModel.fromJson(String source) =>
      NoteModel.fromMap(jsonDecode(source));
}
