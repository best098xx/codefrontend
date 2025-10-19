import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/note.dart';
import '../services/api_service.dart';
import '../widgets/custom_widgets.dart';

class NoteFormPage extends StatefulWidget {
  final Note? note;
  const NoteFormPage({super.key, this.note});

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiService();
  final _storage = const FlutterSecureStorage();
  late TextEditingController _titleCtrl;
  late TextEditingController _contentCtrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note?.title ?? '');
    _contentCtrl = TextEditingController(text: widget.note?.content ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  void _save() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final token = await _storage.read(key: 'jwt_token');
      if (token == null) {
        setState(() => _isLoading = false);
        return;
      }

      final note = Note(title: _titleCtrl.text, content: _contentCtrl.text);

      try {
        if (widget.note == null) {
          await _api.addNote(note, token);
        } else {
          await _api.updateNote(widget.note!.id!, note, token);
        }
        if (mounted) Navigator.pop(context, true); // ส่ง true กลับไปเพื่อบอกว่ามีการเปลี่ยนแปลง
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.note == null ? "Add Note" : "Edit Note")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              CustomTextField(
                controller: _titleCtrl,
                labelText: "Title",
                prefixIcon: Icons.title,
                validator: (v) => v!.trim().isEmpty ? "Please enter a title" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentCtrl,
                decoration: InputDecoration(
                  labelText: 'Content',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2.0),
                  ),
                ),
                maxLines: 10,
                validator: (v) => v!.trim().isEmpty ? "Please enter content" : null,
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: 'Save Note',
                onPressed: _save,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}