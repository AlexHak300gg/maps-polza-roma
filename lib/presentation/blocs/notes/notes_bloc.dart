import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../../domain/entities/note.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/repositories/notes_repository.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../database/app_database.dart';

// Events
abstract class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotes extends NotesEvent {
  const LoadNotes();
}

class AddNote extends NotesEvent {
  final String title;
  final String? description;
  final DateTime date;
  final String? alarmTime;
  final bool alarmEnabled;

  const AddNote({
    required this.title,
    this.description,
    required this.date,
    this.alarmTime,
    this.alarmEnabled = false,
  });

  @override
  List<Object?> get props => [
        title,
        description,
        date,
        alarmTime,
        alarmEnabled,
      ];
}

class UpdateNote extends NotesEvent {
  final Note note;

  const UpdateNote(this.note);

  @override
  List<Object?> get props => [note];
}

class DeleteNote extends NotesEvent {
  final int id;

  const DeleteNote(this.id);

  @override
  List<Object?> get props => [id];
}

class LoadNotesByDate extends NotesEvent {
  final DateTime date;

  const LoadNotesByDate(this.date);

  @override
  List<Object?> get props => [date];
}

// States
abstract class NotesState extends Equatable {
  const NotesState();

  @override
  List<Object?> get props => [];
}

class NotesInitial extends NotesState {
  const NotesInitial();
}

class NotesLoading extends NotesState {
  const NotesLoading();
}

class NotesLoaded extends NotesState {
  final List<Note> allNotes;
  final List<Note> filteredNotes;
  final DateTime selectedDate;

  const NotesLoaded({
    required this.allNotes,
    required this.filteredNotes,
    required this.selectedDate,
  });

  @override
  List<Object?> get props => [allNotes, filteredNotes, selectedDate];

  NotesLoaded copyWith({
    List<Note>? allNotes,
    List<Note>? filteredNotes,
    DateTime? selectedDate,
  }) {
    return NotesLoaded(
      allNotes: allNotes ?? this.allNotes,
      filteredNotes: filteredNotes ?? this.filteredNotes,
      selectedDate: selectedDate ?? this.selectedDate,
    );
  }
}

class NotesError extends NotesState {
  final String message;

  const NotesError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class NotesBloc extends Bloc<NotesEvent, NotesState> {
  final NotesRepository _notesRepository;
  final AuthRepository _authRepository;
  final NotificationService _notificationService;
  
  List<Note> _allNotes = [];
  DateTime _selectedDate = DateTime.now();

  NotesBloc({
    required NotesRepository notesRepository,
    required AuthRepository authRepository,
  })  : _notesRepository = notesRepository,
        _authRepository = authRepository,
        _notificationService = NotificationService(),
        super(const NotesInitial()) {
    on<LoadNotes>(_onLoadNotes);
    on<AddNote>(_onAddNote);
    on<UpdateNote>(_onUpdateNote);
    on<DeleteNote>(_onDeleteNote);
    on<LoadNotesByDate>(_onLoadNotesByDate);
  }

  Future<void> _onLoadNotes(
    LoadNotes event,
    Emitter<NotesState> emit,
  ) async {
    emit(const NotesLoading());
    try {
      final currentUser = await _authRepository.getCurrentUser();
      if (currentUser == null) {
        emit(const NotesError('Пользователь не авторизован'));
        return;
      }

      _allNotes = await _notesRepository.getNotesByUserId(currentUser.id);
      _filterNotesByDate(emit);
    } catch (e) {
      emit(NotesError('Ошибка загрузки заметок: ${e.toString()}'));
    }
  }

  Future<void> _onAddNote(
    AddNote event,
    Emitter<NotesState> emit,
  ) async {
    emit(const NotesLoading());
    try {
      final currentUser = await _authRepository.getCurrentUser();
      if (currentUser == null) {
        emit(const NotesError('Пользователь не авторизован'));
        return;
      }

      await _notesRepository.addNote(
        userId: currentUser.id,
        title: event.title,
        description: event.description,
        date: event.date,
        alarmTime: event.alarmTime,
        alarmEnabled: event.alarmEnabled,
      );

      _allNotes = await _notesRepository.getNotesByUserId(currentUser.id);
      
      // Schedule notification if alarm is enabled
      if (event.alarmEnabled && event.alarmTime != null) {
        await _scheduleNotification(
          event.title,
          event.description ?? '',
          event.date,
          event.alarmTime!,
        );
      }

      _filterNotesByDate(emit);
    } catch (e) {
      emit(NotesError('Ошибка добавления заметки: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateNote(
    UpdateNote event,
    Emitter<NotesState> emit,
  ) async {
    emit(const NotesLoading());
    try {
      await _notesRepository.updateNote(event.note);

      final index = _allNotes.indexWhere((note) => note.id == event.note.id);
      if (index != -1) {
        _allNotes[index] = event.note;
      }

      _filterNotesByDate(emit);
    } catch (e) {
      emit(NotesError('Ошибка обновления заметки: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteNote(
    DeleteNote event,
    Emitter<NotesState> emit,
  ) async {
    emit(const NotesLoading());
    try {
      await _notesRepository.deleteNote(event.id);

      _allNotes.removeWhere((note) => note.id == event.id);
      _filterNotesByDate(emit);
    } catch (e) {
      emit(NotesError('Ошибка удаления заметки: ${e.toString()}'));
    }
  }

  Future<void> _onLoadNotesByDate(
    LoadNotesByDate event,
    Emitter<NotesState> emit,
  ) async {
    _selectedDate = event.date;
    _filterNotesByDate(emit);
  }

  void _filterNotesByDate(Emitter<NotesState> emit) {
    final filteredNotes = _allNotes
        .where((note) =>
            note.date.year == _selectedDate.year &&
            note.date.month == _selectedDate.month &&
            note.date.day == _selectedDate.day)
        .toList();

    emit(NotesLoaded(
      allNotes: _allNotes,
      filteredNotes: filteredNotes,
      selectedDate: _selectedDate,
    ));
  }

  Future<void> _scheduleNotification(
    String title,
    String description,
    DateTime date,
    String alarmTime,
  ) async {
    try {
      final timeParts = alarmTime.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);

      final scheduledDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        hour,
        minute,
      );

      if (scheduledDateTime.isAfter(DateTime.now())) {
        await _notificationService.scheduleNoteReminder(
          id: DateTime.now().millisecondsSinceEpoch,
          title: title,
          body: description.isNotEmpty ? description : 'Напоминание: $title',
          scheduledDate: scheduledDateTime,
        );
      }
    } catch (e) {
      // Silently handle notification scheduling errors
    }
  }

  DateTime get selectedDate => _selectedDate;
}