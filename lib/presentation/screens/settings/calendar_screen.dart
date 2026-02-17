import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/note.dart';
import '../../blocs/notes/notes_bloc.dart';
import '../../widgets/common_widgets.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    context.read<NotesBloc>().add(LoadNotesByDate(_selectedDay));
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });
    context.read<NotesBloc>().add(LoadNotesByDate(selectedDay));
  }

  void _onFormatChanged(CalendarFormat format) {
    setState(() {
      _calendarFormat = format;
    });
  }

  void _onPageChanged(DateTime focusedDay) {
    setState(() {
      _focusedDay = focusedDay;
    });
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  String _getDayLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = DateTime(date.year, date.month, date.day);

    if (selectedDate == today) {
      return 'Сегодня';
    } else if (selectedDate == today.add(const Duration(days: 1))) {
      return 'Завтра';
    } else if (selectedDate == today.subtract(const Duration(days: 1))) {
      return 'Вчера';
    }
    return _formatDate(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Календарь'),
      ),
      body: BlocBuilder<NotesBloc, NotesState>(
        builder: (context, state) {
          Map<DateTime, List<Note>> events = {};

          if (state is NotesLoaded) {
            events = {
              for (var note in state.allNotes)
                DateTime(
                  note.date.year,
                  note.date.month,
                  note.date.day,
                ): [note]
            };
          }

          return Column(
            children: [
              // Calendar
              TableCalendar<Note>(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                eventLoader: (day) {
                  final normalizedDay = DateTime(day.year, day.month, day.day);
                  return events[normalizedDay] ?? [];
                },
                onDaySelected: _onDaySelected,
                onFormatChanged: _onFormatChanged,
                onPageChanged: _onPageChanged,
                locale: 'ru_RU',
                calendarStyle: CalendarStyle(
                  selectedDecoration: const BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: AppTheme.secondaryColor.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppTheme.accentColor,
                    shape: BoxShape.circle,
                  ),
                  markersMaxCount: 3,
                  outsideDaysVisible: false,
                  weekendTextStyle: const TextStyle(
                    color: AppTheme.errorColor,
                  ),
                  selectedTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  todayTextStyle: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: true,
                  titleCentered: true,
                  formatButtonShowsNext: false,
                  formatButtonTextStyle: TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 14,
                  ),
                  formatButtonDecoration: BoxDecoration(
                    border: Border.fromBorderSide(
                      BorderSide(color: AppTheme.primaryColor),
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  titleTextStyle: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                  leftChevronIcon: Icon(
                    Icons.chevron_left,
                    color: AppTheme.primaryColor,
                  ),
                  rightChevronIcon: Icon(
                    Icons.chevron_right,
                    color: AppTheme.primaryColor,
                  ),
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle: TextStyle(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                  weekendStyle: TextStyle(
                    color: AppTheme.errorColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Divider(),

              // Selected day header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _getDayLabel(_selectedDay),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      _formatDate(_selectedDay),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),

              // Notes list
              Expanded(
                child: state is NotesLoaded
                    ? state.filteredNotes.isEmpty
                        ? EmptyState(
                            icon: Icons.event_note,
                            title: 'Нет заметок',
                            subtitle: 'Нажмите + чтобы добавить заметку на этот день',
                            action: CustomButton(
                              text: 'Добавить заметку',
                              icon: Icons.add,
                              onPressed: () => context.push(
                                '/calendar/note/add?date=${_selectedDay.toIso8601String()}',
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            itemCount: state.filteredNotes.length,
                            itemBuilder: (context, index) {
                              final note = state.filteredNotes[index];
                              return _buildNoteCard(note);
                            },
                          )
                    : const LoadingIndicator(),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(
          '/calendar/note/add?date=${_selectedDay.toIso8601String()}',
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildNoteCard(Note note) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: () => context.push('/calendar/note/${note.id}/edit'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Time/Alarm indicator
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: note.alarmEnabled
                      ? AppTheme.accentColor.withOpacity(0.1)
                      : AppTheme.secondaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  note.alarmEnabled
                      ? Icons.notifications_active
                      : Icons.event_note,
                  color: note.alarmEnabled
                      ? AppTheme.accentColor
                      : AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),

              // Note info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (note.description != null &&
                        note.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        note.description!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (note.alarmEnabled && note.alarmTime != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: AppTheme.accentColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            note.alarmTime!,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.accentColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Delete button
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppTheme.textSecondary,
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Удалить заметку?'),
                      content: const Text(
                        'Это действие нельзя отменить.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => dialogContext.pop(),
                          child: const Text('Отмена'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            dialogContext.pop();
                            context.read<NotesBloc>().add(
                                  DeleteNote(note.id),
                                );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.errorColor,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Удалить'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}