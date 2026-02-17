import '../entities/note.dart';

abstract class NotesRepository {
  Future<List<Note>> getAllNotes();
  Future<List<Note>> getNotesByUserId(int userId);
  Future<List<Note>> getNotesByDate(DateTime date);
  Future<Note?> getNoteById(int id);
  Future<Note> addNote({
    required int userId,
    required String title,
    String? description,
    required DateTime date,
    String? alarmTime,
    bool alarmEnabled = false,
  });
  Future<Note> updateNote(Note note);
  Future<void> deleteNote(int id);
}