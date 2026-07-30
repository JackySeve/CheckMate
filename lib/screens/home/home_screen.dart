import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/calendar_provider.dart';
import '../../models/event_model.dart';
import 'event_form_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  List<EventModel> _eventsForDay(List<EventModel> allEvents, DateTime day) {
    return allEvents.where((e) => isSameDay(e.date, day)).toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsStreamProvider);
    final selectedDay = ref.watch(selectedDayProvider);
    final focusedDay = ref.watch(focusedDayProvider);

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
                  markerDecoration: BoxDecoration(color: Colors.indigo, shape: BoxShape.circle),
                  selectedDecoration: BoxDecoration(color: Colors.indigo, shape: BoxShape.circle),
                  todayDecoration: BoxDecoration(color: Colors.indigoAccent, shape: BoxShape.circle),
                ),
                headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
              ),
              const Divider(height: 1),
              Expanded(
                child: dayEvents.isEmpty
                    ? const Center(child: Text('No hay eventos este día'))
                    : ListView.builder(
                        itemCount: dayEvents.length,
                        itemBuilder: (context, index) {
                          final event = dayEvents[index];
                          return Dismissible(
                            key: Key(event.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (_) =>
                                ref.read(firestoreServiceProvider).deleteEvent(event.id),
                            child: ListTile(
                              title: Text(event.title),
                              subtitle: event.description.isNotEmpty ? Text(event.description) : null,
                              trailing: event.linkedNoteIds.isNotEmpty
                                  ? const Icon(Icons.note, size: 18, color: Colors.indigo)
                                  : null,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EventFormScreen(existingEvent: event, day: selectedDay),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventFormScreen(day: selectedDay)),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}