import '../../domain/entities/note.dart';

class NoteModel extends Note {
  const NoteModel({
    required super.id,
    required super.userId,
    required super.title,
    super.description,
    required super.date,
    super.alarmTime,
    super.alarmEnabled,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      description: json['description'],
      date: DateTime.fromMillisecondsSinceEpoch(json['date']),
      alarmTime: json['alarmTime'],
      alarmEnabled: json['alarmEnabled'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'date': date.millisecondsSinceEpoch,
      'alarmTime': alarmTime,
      'alarmEnabled': alarmEnabled ? 1 : 0,
    };
  }

  factory NoteModel.fromNote(Note note) {
    return NoteModel(
      id: note.id,
      userId: note.userId,
      title: note.title,
      description: note.description,
      date: note.date,
      alarmTime: note.alarmTime,
      alarmEnabled: note.alarmEnabled,
    );
  }

  Note toNote() {
    return Note(
      id: id,
      userId: userId,
      title: title,
      description: description,
      date: date,
      alarmTime: alarmTime,
      alarmEnabled: alarmEnabled,
    );
  }
}