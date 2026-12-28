import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/snackbars.dart';
import '../domain/period_break.dart';
import 'break_form_sheet.dart';
import 'providers/break_providers.dart';

/// Opens the create/edit break form and reports the result.
Future<void> showBreakForm(
  BuildContext context,
  WidgetRef ref, {
  PeriodBreak? breakItem,
}) async {
  final l10n = context.l10n;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => BreakFormSheet(breakItem: breakItem),
  );
  if (saved == true && context.mounted) {
    showAppSnackBar(context, l10n.breaksSaved);
  }
}

/// Confirms and soft-deletes a break.
Future<void> confirmDeleteBreak(
  BuildContext context,
  WidgetRef ref,
  PeriodBreak breakItem,
) async {
  final l10n = context.l10n;
  final c = context.colors;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.breaksDeleteTitle(breakItem.name)),
      content: Text(l10n.breaksDeleteBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('break-delete-confirm'),
          style: FilledButton.styleFrom(backgroundColor: c.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await ref.read(breakRepositoryProvider).deleteBreak(breakItem.id);
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.breaksDeleted);
  } catch (_) {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  }
}
