import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/calendar_provider.dart';
import '../../providers/notes_provider.dart';
import '../../models/event_model.dart';
import '../../models/note_model.dart';
import 'event_form_screen.dart';
import '../notes/note_editor_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  List<EventModel> _eventsForDay(List<EventModel> allEvents, DateTime day) {
    return allEvents.where((e) => isSameDay(e.date, day)).toList();
  }

  List<NoteModel> _notesForDay(List<NoteModel> allNotes, DateTime day) {
    return allNotes
        .where((n) => n.linkedDate != null && isSameDay(n.linkedDate!, day))
        .toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsStreamProvider);
    final notesAsync = ref.watch(notesStreamProvider);
    final selectedDay = ref.watch(selectedDayProvider);
    final focusedDay = ref.watch(focusedDayProvider);

    final allNotesForMarkers = notesAsync.valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Planeador'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authServiceProvider).signOut(),
          ),
        ],
      ),
      body: eventsAsync.when(
        data: (events) {
          final dayEvents = _eventsForDay(events, selectedDay);
          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2035, 12, 31),
                focusedDay: focusedDay,
                selectedDayPredicate: (day) => isSameDay(day, selectedDay),
                eventLoader: (day) => _eventsForDay(events, day),
                onDaySelected: (selected, focused) {
                  ref.read(selectedDayProvider.notifier).state = selected;
                  ref.read(focusedDayProvider.notifier).state = focused;
                },
                calendarStyle: const CalendarStyle(
                  markersMaxCount:
                      0, // apagamos los marcadores por defecto, usamos los nuestros
                  selectedDecoration: BoxDecoration(
                    color: Colors.indigo,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: Colors.indigoAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, day, _) {
                    final hasEvent = _eventsForDay(events, day).isNotEmpty;
                    final hasNote =
                        _notesForDay(allNotesForMarkers, day).isNotEmpty;

                    if (!hasEvent && !hasNote) return null;

                    return Positioned(
                      bottom: 4,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hasEvent)
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: const BoxDecoration(
                                color: Colors.indigo,
                                shape: BoxShape.circle,
                              ),
                            ),
                          if (hasNote)
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: const BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: notesAsync.when(
                  data: (allNotes) {
                    final dayNotes = _notesForDay(allNotes, selectedDay);
                    if (dayEvents.isEmpty && dayNotes.isEmpty) {
                      return const Center(child: Text('No hay nada este día'));
                    }
                    return ListView(
                      children: [
                        if (dayEvents.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                            child: Text(
                              'Eventos',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo,
                              ),
                            ),
                          ),
                          ...dayEvents.map(
                            (event) => Dismissible(
                              key: Key(event.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              onDismissed:
                                  (_) => ref
                                      .read(firestoreServiceProvider)
                                      .deleteEvent(event.id),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.event,
                                  color: Colors.indigo,
                                ),
                                title: Text(event.title),
                                subtitle:
                                    event.description.isNotEmpty
                                        ? Text(event.description)
                                        : null,
                                onTap:
                                    () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => EventFormScreen(
                                              existingEvent: event,
                                              day: selectedDay,
                                            ),
                                      ),
                                    ),
                              ),
                            ),
                          ),
                        ],
                        if (dayNotes.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                            child: Text(
                              'Notas',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo,
                              ),
                            ),
                          ),
                          ...dayNotes.map(
                            (note) => ListTile(
                              leading: const Icon(
                                Icons.note,
                                color: Colors.indigo,
                              ),
                              title: Text(
                                note.title.isEmpty
                                    ? '(Sin título)'
                                    : note.title,
                              ),
                              onTap:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => NoteEditorScreen(
                                            existingNote: note,
                                          ),
                                    ),
                                  ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                  loading:
                      () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error: $err')),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EventFormScreen(day: selectedDay),
              ),
            ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
