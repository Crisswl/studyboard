import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/snackbars.dart';
import '../domain/study_group.dart';
import 'group_form_sheet.dart';
import 'member_form_sheet.dart';
import 'providers/group_providers.dart';

/// Opens the create/edit group form and reports the result.
Future<void> showGroupForm(
  BuildContext context,
  WidgetRef ref, {
  StudyGroup? group,
}) async {
  final l10n = context.l10n;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => GroupFormSheet(group: group),
  );
  if (saved == true && context.mounted) {
    showAppSnackBar(context, l10n.groupsSaved);
  }
}

/// Confirms and soft-deletes a study group together with its members.
Future<void> confirmDeleteGroup(
  BuildContext context,
  WidgetRef ref,
  StudyGroup group,
) async {
  final l10n = context.l10n;
  final c = context.colors;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.groupsDeleteTitle(group.name)),
      content: Text(l10n.groupsDeleteBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('group-delete-confirm'),
          style: FilledButton.styleFrom(backgroundColor: c.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await ref.read(studyGroupRepositoryProvider).deleteGroup(group.id);
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.groupsDeleted);
  } catch (_) {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  }
}

/// Opens the add-member sheet for a group.
Future<void> showMemberForm(
  BuildContext context,
  WidgetRef ref,
  StudyGroup group,
) async {
  final l10n = context.l10n;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => MemberFormSheet(groupId: group.id),
  );
  if (saved == true && context.mounted) {
    showAppSnackBar(context, l10n.groupsMemberSaved);
  }
}

/// Confirms and removes a member from a group.
Future<void> confirmRemoveMember(
  BuildContext context,
  WidgetRef ref,
  StudyGroupMember member,
) async {
  final l10n = context.l10n;
  final c = context.colors;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.groupsRemoveMemberTitle(member.name)),
      content: Text(l10n.groupsRemoveMemberBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('member-remove-confirm'),
          style: FilledButton.styleFrom(backgroundColor: c.danger),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await ref.read(studyGroupRepositoryProvider).removeMember(member.id);
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.groupsMemberRemoved);
  } catch (_) {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.periodActionError, isError: true);
  }
}
