import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String title;
  final String contentJson; // Delta de flutter_quill serializado como JSON string
  final DateTime? linkedDate;
  final List<String> attachmentUrls;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.contentJson,
    this.linkedDate,
    this.attachmentUrls = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory NoteModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NoteModel(
      id: doc.id,
      title: data['title'] ?? '',
      contentJson: data['contentJson'] ?? '',
      linkedDate: data['linkedDate'] != null ? (data['linkedDate'] as Timestamp).toDate() : null,
      attachmentUrls: List<String>.from(data['attachmentUrls'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'contentJson': contentJson,
      'linkedDate': linkedDate != null ? Timestamp.fromDate(linkedDate!) : null,
      'attachmentUrls': attachmentUrls,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}