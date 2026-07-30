import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/event_model.dart';
import '../../providers/calendar_provider.dart';

class EventFormScreen extends ConsumerStatefulWidget {
  final EventModel? existingEvent;
  final DateTime day;

  const EventFormScreen({super.key, this.existingEvent, required this.day});

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existingEvent?.title ?? '');
    _descController = TextEditingController(text: widget.existingEvent?.description ?? '');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final service = ref.read(firestoreServiceProvider);
    if (widget.existingEvent != null) {
      final updated = EventModel(
        id: widget.existingEvent!.id,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        date: widget.existingEvent!.date,
        linkedNoteIds: widget.existingEvent!.linkedNoteIds,
      );
      await service.updateEvent(updated);
    } else {
      final newEvent = EventModel(
        id: '',
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        date: widget.day,
      );
      await service.addEvent(newEvent);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (widget.existingEvent == null) return;
    await ref.read(firestoreServiceProvider).deleteEvent(widget.existingEvent!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingEvent != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar evento' : 'Nuevo evento'),
        actions: [
          if (isEditing)
            IconButton(icon: const Icon(Icons.delete), onPressed: _delete),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa un título' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Guardar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}