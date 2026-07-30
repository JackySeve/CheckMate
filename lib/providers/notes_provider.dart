import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/note_model.dart';
import '../services/notes_service.dart';

final notesServiceProvider = Provider<NotesService>((ref) => NotesService());

final notesStreamProvider = StreamProvider<List<NoteModel>>((ref) {
  return ref.watch(notesServiceProvider).watchNotes();
});