import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/sheet_container.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../domain/note.dart';
import '../domain/note_repository.dart';
import 'providers/note_providers.dart';

/// Modal form to create or edit a note. Pops with `true` after saving.
class NoteFormSheet extends ConsumerStatefulWidget {
  const NoteFormSheet({super.key, this.note});

  final Note? note;

  @override
  ConsumerState<NoteFormSheet> createState() => _NoteFormSheetState();
}

class _NoteFormSheetState extends ConsumerState<NoteFormSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  String _subjectId = '';
  bool _saving = false;
  String? _titleError;
  String? _submitError;

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _bodyController = TextEditingController(text: widget.note?.body ?? '');
    _subjectId = widget.note?.subjectId ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = l10n.notesTitleRequired);
      return;
    }
    if (title.length > 160) {
      setState(() => _titleError = l10n.notesTitleTooLong);
      return;
    }
    final active = ref.read(activePeriodProvider).value;
    final periodId = widget.note?.periodId ?? active?.id;
    if (periodId == null) {
      setState(() => _submitError = l10n.periodEmptyTitle);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _submitError = null;
    });
    final repository = ref.read(noteRepositoryProvider);
    final subjectId = _subjectId.isEmpty ? null : _subjectId;
    try {
      if (_isEditing) {
        await repository.updateNote(
          id: widget.note!.id,
          subjectId: subjectId,
          title: title,
          body: _bodyController.text,
        );
      } else {
        await repository.createNote(
          periodId: periodId,
          subjectId: subjectId,
          title: title,
          body: _bodyController.text,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on NoteValidationException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _titleError = switch (error.error) {
          NoteValidationError.emptyTitle => l10n.notesTitleRequired,
          NoteValidationError.titleTooLong => l10n.notesTitleTooLong,
        };
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submitError = l10n.genericError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
    final hasSelected =
        _subjectId.isEmpty ||
        subjects.any((subject) => subject.id == _subjectId);

    return SheetContainer(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Text(
              _isEditing ? l10n.notesFormEditTitle : l10n.notesFormCreateTitle,
              style: context.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.notesFormSubtitle,
              style: context.textTheme.bodyMedium?.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: 20),
            TextField(
              key: const Key('note-title-field'),
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.notesTitleLabel,
                errorText: _titleError,
              ),
              onChanged: (_) {
                if (_titleError != null) setState(() => _titleError = null);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              key: const Key('note-subject-field'),
              initialValue: hasSelected ? _subjectId : '',
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.notesSubjectLabel),
              items: [
                DropdownMenuItem<String>(
                  value: '',
                  child: Text(l10n.notesNoSubject),
                ),
                for (final subject in subjects)
                  DropdownMenuItem<String>(
                    value: subject.id,
                    child: Text(
                      subject.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _subjectId = value ?? ''),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('note-body-field'),
              controller: _bodyController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 4,
              maxLines: 10,
              decoration: InputDecoration(
                labelText: l10n.notesBodyLabel,
                hintText: l10n.notesBodyHint,
                alignLabelWithHint: true,
              ),
            ),
            if (_submitError != null) ...[
              const SizedBox(height: 12),
              Text(
                _submitError!,
                style: context.textTheme.bodySmall?.copyWith(color: c.danger),
              ),
            ],
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(false),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('note-save-button'),
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
