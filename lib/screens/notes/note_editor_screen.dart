import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:intl/intl.dart';
import '../../models/note_model.dart';
import '../../providers/notes_provider.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final NoteModel? existingNote;

  const NoteEditorScreen({super.key, this.existingNote});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late TextEditingController _titleController;
  late quill.QuillController _quillController;
  DateTime? _linkedDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existingNote?.title ?? '',
    );
    _linkedDate = widget.existingNote?.linkedDate;

    if (widget.existingNote != null &&
        widget.existingNote!.contentJson.isNotEmpty) {
      final doc = quill.Document.fromJson(
        jsonDecode(widget.existingNote!.contentJson),
      );
      _quillController = quill.QuillController(
        document: doc,
        selection: const TextSelection.collapsed(offset: 0),
      );
    } else {
      _quillController = quill.QuillController.basic();
    }
  }

  Future<void> _pickLinkedDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _linkedDate ?? DateTime.now(),
      firstDate: DateTime.utc(2020, 1, 1),
      lastDate: DateTime.utc(2035, 12, 31),
    );
    if (picked != null) {
      setState(() => _linkedDate = picked);
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final contentJson = jsonEncode(
      _quillController.document.toDelta().toJson(),
    );
    final now = DateTime.now();

    final service = ref.read(notesServiceProvider);
    if (widget.existingNote != null) {
      final updated = NoteModel(
        id: widget.existingNote!.id,
        title: _titleController.text.trim(),
        contentJson: contentJson,
        linkedDate: _linkedDate,
        attachmentUrls: widget.existingNote!.attachmentUrls,
        createdAt: widget.existingNote!.createdAt,
        updatedAt: now,
      );
      await service.updateNote(updated);
    } else {
      final newNote = NoteModel(
        id: '',
        title: _titleController.text.trim(),
        contentJson: contentJson,
        linkedDate: _linkedDate,
        createdAt: now,
        updatedAt: now,
      );
      await service.addNote(newNote);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _quillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            hintText: 'Título de la nota',
            border: InputBorder.none,
          ),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        actions: [
          IconButton(
            icon:
                _isSaving
                    ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Icon(Icons.check),
            onPressed: _isSaving ? null : _save,
          ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.calendar_today, color: Colors.indigo),
            title: Text(
              _linkedDate != null
                  ? 'Vinculada al ${DateFormat('d MMM yyyy', 'es').format(_linkedDate!)}'
                  : 'Sin vincular a un día',
            ),
            trailing:
                _linkedDate != null
                    ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _linkedDate = null),
                    )
                    : null,
            onTap: _pickLinkedDate,
          ),
          const Divider(height: 1),
          quill.QuillSimpleToolbar(
            controller: _quillController,
            configurations: const quill.QuillSimpleToolbarConfigurations(),
          ),
          const Divider(height: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: quill.QuillEditor.basic(
                controller: _quillController,
                configurations: const quill.QuillEditorConfigurations(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
