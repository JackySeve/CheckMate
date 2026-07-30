import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/note_model.dart';

class NotesService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  CollectionReference get _notesRef =>
      _db.collection('users').doc(_uid).collection('notes');

  Stream<List<NoteModel>> watchNotes() {
    return _notesRef.orderBy('updatedAt', descending: true).snapshots().map(
          (snap) => snap.docs.map((d) => NoteModel.fromFirestore(d)).toList(),
        );
  }

  Future<String> addNote(NoteModel note) async {
    final doc = await _notesRef.add(note.toMap());
    return doc.id;
  }

  Future<void> updateNote(NoteModel note) {
    return _notesRef.doc(note.id).update(note.toMap());
  }

  Future<void> deleteNote(String noteId) {
    return _notesRef.doc(noteId).delete();
  }
}