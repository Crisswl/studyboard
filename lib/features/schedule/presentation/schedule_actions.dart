import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/snackbars.dart';
import '../domain/class_block.dart';
import 'class_form_sheet.dart';
import 'providers/schedule_providers.dart';

Future<void> showClassForm(
  BuildContext context,
  WidgetRef ref, {
  ClassBlock? block,
}) async {
  final l10n = context.l10n;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => ClassFormSheet(block: block),
  );
  if (saved == true && context.mounted) {
    showAppSnackBar(context, l10n.classSaved);
  }
}

Future<void> confirmDeleteClass(
  BuildContext context,
  WidgetRef ref,
  ClassBlock block,
) async {
  final l10n = context.l10n;
  final c = context.colors;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.classDeleteTitle),
      content: Text(l10n.classDeleteBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('class-delete-confirm'),
          style: FilledButton.styleFrom(backgroundColor: c.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await ref.read(scheduleRepositoryProvider).deleteBlock(block.id);
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.classDeleted);
  } catch (_) {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  }
}
