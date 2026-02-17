import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/entities/note.dart';
import '../../blocs/notes/notes_bloc.dart';
import '../../widgets/common_widgets.dart';

class NoteFormScreen extends StatefulWidget {
  final DateTime? selectedDate;
  final int? noteId;

  const NoteFormScreen({
    super.key,
    this.selectedDate,
    this.noteId,
  });

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _timeController = TextEditingController();

  DateTime _selectedDate;
  bool _alarmEnabled = false;
  bool _isLoading = false;

  Note? _editingNote;

  _NoteFormScreenState()
      : _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.selectedDate != null) {
      _selectedDate = widget.selectedDate!;
    }
    if (widget.noteId != null) {
      _loadNoteForEditing();
    }
  }

  void _loadNoteForEditing() {
    final state = context.read<NotesBloc>().state;
    if (state is NotesLoaded) {
      _editingNote = state.allNotes.firstWhere(
        (n) => n.id == widget.noteId,
        orElse: () => throw Exception('Note not found'),
      );
      _populateForm();
    }
  }

  void _populateForm() {
    if (_editingNote != null) {
      _titleController.text = _editingNote!.title;
      _descriptionController.text = _editingNote!.description ?? '';
      _timeController.text = _editingNote!.alarmTime ?? '';
      _alarmEnabled = _editingNote!.alarmEnabled;
      _selectedDate = _editingNote!.date;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('ru', 'RU'),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _selectedDate.add(const Duration(hours: 9)),
      ),
    );

    if (picked != null) {
      setState(() {
        _timeController.text = picked.format(context);
      });
    }
  }

  void _onSave() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final dateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _alarmEnabled && _timeController.text.isNotEmpty
            ? int.parse(_timeController.text.split(':')[0])
            : 0,
        _alarmEnabled && _timeController.text.isNotEmpty
            ? int.parse(_timeController.text.split(':')[1])
            : 0,
      );

      if (widget.noteId == null) {
        context.read<NotesBloc>().add(
              AddNote(
                title: _titleController.text.trim(),
                description: _descriptionController.text.trim().isNotEmpty
                    ? _descriptionController.text.trim()
                    : null,
                date: dateTime,
                alarmTime: _alarmEnabled && _timeController.text.isNotEmpty
                    ? _timeController.text
                    : null,
                alarmEnabled: _alarmEnabled,
              ),
            );
      } else {
        final updatedNote = _editingNote!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isNotEmpty
              ? _descriptionController.text.trim()
              : null,
          date: dateTime,
          alarmTime: _alarmEnabled && _timeController.text.isNotEmpty
              ? _timeController.text
              : null,
          alarmEnabled: _alarmEnabled,
        );

        context.read<NotesBloc>().add(
              UpdateNote(updatedNote),
            );
      }

      context.go('/calendar');
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.noteId == null ? 'Новая заметка' : 'Редактировать',
        ),
        actions: [
          TextButton(
            onPressed: _onSave,
            child: const Text('Сохранить'),
          ),
        ],
      ),
      body: BlocListener<NotesBloc, NotesState>(
        listener: (context, state) {
          if (state is NotesError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorColor,
              ),
            );
            setState(() {
              _isLoading = false;
            });
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title field
                CustomTextField(
                  controller: _titleController,
                  labelText: 'Заголовок',
                  hintText: 'Название заметки',
                  prefixIcon: Icons.title,
                  validator: (value) => Validators.validateRequired(value, 'Заголовок'),
                ),
                const SizedBox(height: 16),

                // Description field (optional)
                CustomTextField(
                  controller: _descriptionController,
                  labelText: 'Описание (необязательно)',
                  hintText: 'Подробное описание заметки',
                  prefixIcon: Icons.description,
                  maxLines: 4,
                ),
                const SizedBox(height: 16),

                // Date picker
                CustomCard(
                  onTap: _selectDate,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Дата',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              _formatDate(_selectedDate),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppTheme.textSecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Alarm toggle
                CustomCard(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notifications,
                            color: _alarmEnabled
                                ? AppTheme.accentColor
                                : AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Будильник',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  'Получить уведомление о заметке',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppTheme.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _alarmEnabled,
                            onChanged: (value) {
                              setState(() {
                                _alarmEnabled = value;
                              });
                            },
                            activeColor: AppTheme.accentColor,
                          ),
                        ],
                      ),
                      if (_alarmEnabled) ...[
                        const Divider(),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: _timeController,
                                labelText: 'Время напоминания',
                                hintText: 'Выберите время',
                                readOnly: true,
                                onTap: _selectTime,
                                prefixIcon: Icons.access_time,
                                validator: _alarmEnabled
                                    ? (value) => Validators.validateRequired(
                                          value,
                                          'Время',
                                        )
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            CustomButton(
                              text: 'Выбрать',
                              isOutlined: true,
                              onPressed: _selectTime,
                              width: 120,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Save button
                CustomButton(
                  text: widget.noteId == null ? 'Создать заметку' : 'Сохранить',
                  onPressed: _onSave,
                  isLoading: _isLoading,
                  icon: widget.noteId == null ? Icons.add : Icons.save,
                ),

                const SizedBox(height: 16),

                // Info text
                Text(
                  'Заметки помогут вам не забыть важные задачи по экологии и уведомят о них в нужное время.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}