import 'dart:convert';

class TimeEntry {
  final String id;
  final String projectId;
  final String taskId;
  final double hours;
  final DateTime date;
  final String notes;

  TimeEntry({
    required this.id,
    required this.projectId,
    required this.taskId,
    required this.hours,
    required this.date,
    this.notes = '',
  });

  factory TimeEntry.fromJson(Map<String, dynamic> json) => TimeEntry(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        taskId: json['taskId'] as String,
        hours: (json['hours'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
        notes: json['notes'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'taskId': taskId,
        'hours': hours,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  @override
  String toString() => jsonEncode(toJson());
}
