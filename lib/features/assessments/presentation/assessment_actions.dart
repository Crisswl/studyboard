import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/snackbars.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../domain/assessment.dart';
import 'assessment_form_sheet.dart';
import 'providers/assessment_providers.dart';

Future<void> showAssessmentForm(
  BuildContext context,
  WidgetRef ref, {
  Assessment? assessment,
  AssessmentKind? initialKind,
}) async {
  final l10n = context.l10n;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) =>
        AssessmentFormSheet(assessment: assessment, initialKind: initialKind),
  );
  if (saved == true && context.mounted) {
    showAppSnackBar(context, l10n.assessmentSaved);
  }
}

Future<void> toggleAssessmentDone(
  BuildContext context,
  WidgetRef ref,
  Assessment assessment,
) async {
  final l10n = context.l10n;
  final next = assessment.isDone
      ? AssessmentStatus.pending
      : AssessmentStatus.done;
  try {
    await ref.read(assessmentRepositoryProvider).setStatus(assessment.id, next);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      next == AssessmentStatus.done
          ? l10n.assessmentDone
          : l10n.assessmentPending,
    );
  } catch (_) {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  }
}

Future<void> confirmDeleteAssessment(
  BuildContext context,
  WidgetRef ref,
  Assessment assessment,
) async {
  final l10n = context.l10n;
  final c = context.colors;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.assessmentDeleteTitle(assessment.title)),
      content: Text(l10n.assessmentDeleteBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('assessment-delete-confirm'),
          style: FilledButton.styleFrom(backgroundColor: c.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await ref
        .read(assessmentRepositoryProvider)
        .deleteAssessment(assessment.id);
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.assessmentDeleted);
  } catch (_) {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  }
}

Future<void> openAssessmentFromQuickAdd(
  BuildContext context,
  WidgetRef ref,
  AssessmentKind kind,
) async {
  final subjects = ref.read(subjectsProvider).value ?? const [];
  if (subjects.isEmpty) {
    showAppSnackBar(context, context.l10n.classNoSubjects, isError: true);
    return;
  }
  await showAssessmentForm(context, ref, initialKind: kind);
}
