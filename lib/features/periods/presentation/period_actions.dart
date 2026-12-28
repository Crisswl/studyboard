import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database_exceptions.dart';
import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/snackbars.dart';
import '../domain/academic_period.dart';
import 'period_form_sheet.dart';
import 'period_picker_sheet.dart';
import 'providers/period_providers.dart';

/// Opens the create/edit term form and reports the result with a snackbar.
Future<void> showPeriodForm(
  BuildContext context,
  WidgetRef ref, {
  AcademicPeriod? period,
}) async {
  final l10n = context.l10n;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => PeriodFormSheet(period: period),
  );
  if (saved == true && context.mounted) {
    showAppSnackBar(context, l10n.periodSaved);
  }
}

/// Opens the term picker. Handles activation, form opening, or navigation.
Future<void> showPeriodPicker(BuildContext context, WidgetRef ref) async {
  final result = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => const PeriodPickerSheet(),
  );
  if (!context.mounted || result == null) return;

  switch (result) {
    case periodPickerNewValue:
      await showPeriodForm(context, ref);
    case periodPickerManageValue:
      context.go('/settings/periods');
    default:
      await activatePeriod(context, ref, result);
  }
}

/// Marks [periodId] as the active term.
Future<void> activatePeriod(
  BuildContext context,
  WidgetRef ref,
  String periodId,
) async {
  final l10n = context.l10n;
  final repository = ref.read(periodRepositoryProvider);
  try {
    await repository.setActive(periodId);
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActivated);
  } on PeriodNotFoundException {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  } catch (_) {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  }
}

/// Asks for confirmation and soft-deletes [period].
Future<void> confirmDeletePeriod(
  BuildContext context,
  WidgetRef ref,
  AcademicPeriod period,
) async {
  final l10n = context.l10n;
  final c = context.colors;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(l10n.periodDeleteTitle(period.name)),
        content: Text(
          period.isActive ? l10n.periodDeleteActiveBody : l10n.periodDeleteBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('period-delete-confirm'),
            style: FilledButton.styleFrom(backgroundColor: c.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return;

  final repository = ref.read(periodRepositoryProvider);
  try {
    await repository.deletePeriod(period.id);
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodDeleted);
  } on PeriodHasSubjectsException {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodHasSubjects, isError: true);
  } on PeriodNotFoundException {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  } catch (_) {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  }
}
