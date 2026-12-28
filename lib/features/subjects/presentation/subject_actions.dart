import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database_exceptions.dart';
import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/snackbars.dart';
import '../domain/subject.dart';
import 'providers/subject_providers.dart';
import 'subject_form_sheet.dart';

/// Opens the create/edit subject form and reports the result.
Future<void> showSubjectForm(
  BuildContext context,
  WidgetRef ref, {
  Subject? subject,
}) async {
  final l10n = context.l10n;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => SubjectFormSheet(subject: subject),
  );
  if (saved == true && context.mounted) {
    showAppSnackBar(context, l10n.subjectSaved);
  }
}

/// Confirms and soft-deletes a subject.
Future<void> confirmDeleteSubject(
  BuildContext context,
  WidgetRef ref,
  Subject subject,
) async {
  final l10n = context.l10n;
  final c = context.colors;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.subjectDeleteTitle(subject.name)),
      content: Text(l10n.subjectDeleteBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('subject-delete-confirm'),
          style: FilledButton.styleFrom(backgroundColor: c.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  try {
    await ref.read(subjectRepositoryProvider).deleteSubject(subject.id);
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.subjectDeleted);
  } on SubjectInUseException {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.subjectInUse, isError: true);
  } catch (_) {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  }
}
