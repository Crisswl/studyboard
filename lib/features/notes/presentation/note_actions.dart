import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/snackbars.dart';
import '../domain/note.dart';
import 'note_form_sheet.dart';
import 'providers/note_providers.dart';

/// Opens the create/edit note form and reports the result.
Future<void> showNoteForm(
  BuildContext context,
  WidgetRef ref, {
  Note? note,
}) async {
  final l10n = context.l10n;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => NoteFormSheet(note: note),
  );
  if (saved == true && context.mounted) {
    showAppSnackBar(context, l10n.notesSaved);
  }
}

/// Confirms and soft-deletes a note together with its attachments.
Future<void> confirmDeleteNote(
  BuildContext context,
  WidgetRef ref,
  Note note,
) async {
  final l10n = context.l10n;
  final c = context.colors;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.notesDeleteTitle(note.title)),
      content: Text(l10n.notesDeleteBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('note-delete-confirm'),
          style: FilledButton.styleFrom(backgroundColor: c.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await ref.read(noteRepositoryProvider).deleteNote(note.id);
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.notesDeleted);
  } catch (_) {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  }
}
