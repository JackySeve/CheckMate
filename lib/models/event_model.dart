import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final DateTime? reminderTime;
  final List<String> linkedNoteIds;

  EventModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.date,
    this.reminderTime,
    this.linkedNoteIds = const [],
  });

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      reminderTime: data['reminderTime'] != null
          ? (data['reminderTime'] as Timestamp).toDate()
          : null,
      linkedNoteIds: List<String>.from(data['linkedNoteIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': Timestamp.fromDate(date),
      'reminderTime': reminderTime != null ? Timestamp.fromDate(reminderTime!) : null,
      'linkedNoteIds': linkedNoteIds,
    };
  }
}