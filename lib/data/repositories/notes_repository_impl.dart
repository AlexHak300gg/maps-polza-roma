import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../database/app_database.dart';

class NotesRepositoryImpl implements NotesRepository {
  final AppDatabase _database;

  NotesRepositoryImpl({required AppDatabase database})
      : _database = database;

  Note _mapNoteFromData(Map<String, dynamic> data) {
    return Note(
      id: data['id'],
      userId: data['user_id'],
      title: data['title'],
      description: data['description'],
      date: DateTime.fromMillisecondsSinceEpoch(data['date']),
      alarmTime: data['alarm_time'],
      alarmEnabled: data['alarm_enabled'] == 1,
    );
  }

  @override
  Future<List<Note>> getAllNotes() async {
    final notesData = await _database.getAllNotes();
    return notesData.map(_mapNoteFromData).toList();
  }

  @override
  Future<List<Note>> getNotesByUserId(int userId) async {
    final notesData = await _database.getNotesByUserId(userId);
    return notesData.map(_mapNoteFromData).toList();
  }

  @override
  Future<List<Note>> getNotesByDate(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day).millisecondsSinceEpoch;
    final endOfDay = startOfDay + (24 * 60 * 60 * 1000) - 1;

    final allNotes = await _database.getAllNotes();
    return allNotes
        .where((note) => 
            note['date'] >= startOfDay && 
            note['date'] <= endOfDay)
        .map(_mapNoteFromData)
        .toList();
  }

  @override
  Future<Note?> getNoteById(int id) async {
    final noteData = await _database.getNoteById(id);
    if (noteData == null) return null;
    return _mapNoteFromData(noteData);
  }

  @override
  Future<Note> addNote({
    required int userId,
    required String title,
    String? description,
    required DateTime date,
    String? alarmTime,
    bool alarmEnabled = false,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    final noteData = {
      'user_id': userId,
      'title': title,
      'description': description,
      'date': date.millisecondsSinceEpoch,
      'alarm_time': alarmTime,
      'alarm_enabled': alarmEnabled ? 1 : 0,
      'created_at': now,
    };

    final id = await _database.insertNote(noteData);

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

  @override
  Future<Note> updateNote(Note note) async {
    final noteData = {
      'user_id': note.userId,
      'title': note.title,
      'description': note.description,
      'date': note.date.millisecondsSinceEpoch,
      'alarm_time': note.alarmTime,
      'alarm_enabled': note.alarmEnabled ? 1 : 0,
    };

    await _database.updateNote(note.id, noteData);

    return note;
  }

  @override
  Future<void> deleteNote(int id) async {
    await _database.deleteNote(id);
  }
}