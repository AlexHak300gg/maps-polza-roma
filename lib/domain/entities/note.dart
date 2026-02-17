import 'package:equatable/equatable.dart';

class Note extends Equatable {
  final int id;
  final int userId;
  final String title;
  final String? description;
  final DateTime date;
  final String? alarmTime;
  final bool alarmEnabled;

  const Note({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.date,
    this.alarmTime,
    this.alarmEnabled = false,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        description,
        date,
        alarmTime,
        alarmEnabled,
      ];

  Note copyWith({
    int? id,
    int? userId,
    String? title,
    String? description,
    DateTime? date,
    String? alarmTime,
    bool? alarmEnabled,
  }) {
    return Note(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      alarmTime: alarmTime ?? this.alarmTime,
      alarmEnabled: alarmEnabled ?? this.alarmEnabled,
    );
  }

  String get dateString {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  String get timeString {
    return alarmTime ?? '';
  }

  bool get hasReminder {
    return alarmEnabled && alarmTime != null;
  }

  @override
  String toString() {
    return 'Note(id: $id, userId: $userId, title: $title, description: $description, date: $date, alarmTime: $alarmTime, alarmEnabled: $alarmEnabled)';
  }
}