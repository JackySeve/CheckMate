import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  CollectionReference get _eventsRef =>
      _db.collection('users').doc(_uid).collection('events');

  Stream<List<EventModel>> watchEvents() {
    return _eventsRef.orderBy('date').snapshots().map(
          (snap) => snap.docs.map((d) => EventModel.fromFirestore(d)).toList(),
        );
  }

  Future<void> addEvent(EventModel event) {
    return _eventsRef.add(event.toMap());
  }

  Future<void> updateEvent(EventModel event) {
    return _eventsRef.doc(event.id).update(event.toMap());
  }

  Future<void> deleteEvent(String eventId) {
    return _eventsRef.doc(eventId).delete();
  }
}