import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/helpers.dart';
import '../../models/note_model.dart';
import '../../services/notes_provider.dart';
import '../../services/auth_provider.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotesProvider>();
    final notes = provider.notes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: provider.search,
              decoration: const InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
              ),
            ),
          ),

          // Notes list
          Expanded(
            child: notes.isEmpty
                ? _EmptyNotes(onAdd: () => _showAddSheet(context))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: notes.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _NoteTile(
                        note: notes[i],
                        onDelete: () =>
                            provider.deleteNote(notes[i].id),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddNoteSheet(),
    );
  }
}

class _NoteTile extends StatelessWidget {
  final NoteModel note;
  final VoidCallback onDelete;

  const _NoteTile({required this.note, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final typeIcon = note.type == NoteType.pdf
        ? Icons.picture_as_pdf_rounded
        : Icons.article_rounded;
    final typeColor = note.type == NoteType.pdf
        ? const Color(0xFFEF4444)
        : const Color(0xFF2563EB);

    return GestureDetector(
      onTap: () => _showNoteDetail(context, note),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: typeColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(typeIcon, color: typeColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(note.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(note.subject,
                            style: const TextStyle(
                                color: Color(0xFF2563EB),
                                fontSize: 11,
                                fontWeight: FontWeight.w500)),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        Helpers.formatDate(note.createdAt),
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF94A3B8)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'By ${note.uploadedBy}',
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
            PopupMenuButton(
              icon: const Icon(Icons.more_vert_rounded, size: 20),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'view', child: Text('View')),
                const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete',
                        style: TextStyle(color: Color(0xFFEF4444)))),
              ],
              onSelected: (v) {
                if (v == 'view') _showNoteDetail(context, note);
                if (v == 'delete') onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showNoteDetail(BuildContext context, NoteModel note) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteDetailScreen(note: note)),
    );
  }
}

class NoteDetailScreen extends StatelessWidget {
  final NoteModel note;
  const NoteDetailScreen({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(note.subject),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(note.title,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontSize: 22)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.person_outline,
                    size: 16, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
                Text(note.uploadedBy,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF94A3B8))),
                const SizedBox(width: 16),
                const Icon(Icons.calendar_today_outlined,
                    size: 16, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
                Text(Helpers.formatDate(note.createdAt),
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF94A3B8))),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            Text(note.content,
                style: const TextStyle(fontSize: 15, height: 1.8)),
          ],
        ),
      ),
    );
  }
}

class _EmptyNotes extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyNotes({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📝', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('No notes yet',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Add your first note',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Note'),
          ),
        ],
      ),
    );
  }
}

class _AddNoteSheet extends StatefulWidget {
  const _AddNoteSheet();

  @override
  State<_AddNoteSheet> createState() => _AddNoteSheetState();
}

class _AddNoteSheetState extends State<_AddNoteSheet> {
  final _titleCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subjectCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Add Note', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),

            _label(context, 'Title'),
            const SizedBox(height: 8),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(hintText: 'Note title'),
            ),
            const SizedBox(height: 12),

            _label(context, 'Subject'),
            const SizedBox(height: 8),
            TextField(
              controller: _subjectCtrl,
              decoration:
                  const InputDecoration(hintText: 'e.g. Computer Science'),
            ),
            const SizedBox(height: 12),

            _label(context, 'Content'),
            const SizedBox(height: 8),
            TextField(
              controller: _contentCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Write your note here...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Save Note'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Text(text,
      style:
          Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14));

  void _save() {
    if (_titleCtrl.text.trim().isEmpty) return;
    final user = context.read<AuthProvider>().user;
    final note = NoteModel(
      id: const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      subject: _subjectCtrl.text.trim().isEmpty
          ? 'General'
          : _subjectCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      type: NoteType.text,
      createdAt: DateTime.now(),
      uploadedBy: user?.name ?? 'You',
    );
    context.read<NotesProvider>().addNote(note);
    Navigator.pop(context);
  }
}
