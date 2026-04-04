import 'dart:convert';

class ScheduleModel {
  final String id;
  final String subject;
  final String instructor;
  final String room;
  final String startTime;
  final String endTime;
  final int dayIndex; // 0=Mon, 6=Sun
  final int colorIndex;

  ScheduleModel({
    required this.id,
    required this.subject,
    required this.instructor,
    required this.room,
    required this.startTime,
    required this.endTime,
    required this.dayIndex,
    required this.colorIndex,
  });

  ScheduleModel copyWith({
    String? subject,
    String? instructor,
    String? room,
    String? startTime,
    String? endTime,
    int? dayIndex,
    int? colorIndex,
  }) {
    return ScheduleModel(
      id: id,
      subject: subject ?? this.subject,
      instructor: instructor ?? this.instructor,
      room: room ?? this.room,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      dayIndex: dayIndex ?? this.dayIndex,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'subject': subject,
        'instructor': instructor,
        'room': room,
        'startTime': startTime,
        'endTime': endTime,
        'dayIndex': dayIndex,
        'colorIndex': colorIndex,
      };

  factory ScheduleModel.fromMap(Map<String, dynamic> map) => ScheduleModel(
        id: map['id'] ?? '',
        subject: map['subject'] ?? '',
        instructor: map['instructor'] ?? '',
        room: map['room'] ?? '',
        startTime: map['startTime'] ?? '',
        endTime: map['endTime'] ?? '',
        dayIndex: map['dayIndex'] ?? 0,
        colorIndex: map['colorIndex'] ?? 0,
      );

  String toJson() => jsonEncode(toMap());
  factory ScheduleModel.fromJson(String source) =>
      ScheduleModel.fromMap(jsonDecode(source));
}
