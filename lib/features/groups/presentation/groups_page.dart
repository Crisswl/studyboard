import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/empty_state_panel.dart';
import '../../../core/widgets/page_header.dart';
import '../../periods/presentation/period_actions.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../domain/study_group.dart';
import 'group_actions.dart';
import 'providers/group_providers.dart';

/// Local study groups: rosters, meeting notes, and an optional subject link.
class GroupsPage extends ConsumerWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final groups = ref.watch(studyGroupsProvider).value ?? const <StudyGroup>[];
    final subjectById = ref.watch(subjectByIdProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 720 ? 32.0 : 20.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 112),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: l10n.groupsTitle,
                    subtitle: l10n.groupsSubtitle,
                    leading: BoardIconButton(
                      icon: AppIconsRegular.arrowLeft,
                      tooltip: l10n.backTooltip,
                      onPressed: () => context.go('/explore'),
                    ),
                    trailing: FilledButton.icon(
                      key: const Key('groups-new-button'),
                      onPressed: active == null
                          ? null
                          : () => showGroupForm(context, ref),
                      icon: const Icon(AppIconsRegular.plus, size: 17),
                      label: Text(l10n.groupsNewButton),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (active == null)
                    EmptyStatePanel(
                      icon: AppIconsRegular.graduationCap,
                      title: l10n.periodEmptyTitle,
                      body: l10n.periodEmptyBody,
                      action: FilledButton.icon(
                        onPressed: () => showPeriodForm(context, ref),
                        icon: const Icon(AppIconsRegular.plus, size: 17),
                        label: Text(l10n.periodEmptyAction),
                      ),
                    )
                  else if (groups.isEmpty)
                    EmptyStatePanel(
                      icon: AppIconsRegular.users,
                      title: l10n.groupsEmptyTitle,
                      body: l10n.groupsEmptyBody,
                      action: FilledButton.icon(
                        key: const Key('groups-empty-action'),
                        onPressed: () => showGroupForm(context, ref),
                        icon: const Icon(AppIconsRegular.plus, size: 17),
                        label: Text(l10n.groupsNewButton),
                      ),
                    )
                  else
                    Column(
                      children: [
                        for (var i = 0; i < groups.length; i++) ...[
                          if (i > 0) const SizedBox(height: 14),
                          _GroupCard(
                            key: Key('group-card-${groups[i].id}'),
                            group: groups[i],
                            subject: groups[i].subjectId == null
                                ? null
                                : subjectById[groups[i].subjectId],
                            onEdit: () =>
                                showGroupForm(context, ref, group: groups[i]),
                            onDelete: () =>
                                confirmDeleteGroup(context, ref, groups[i]),
                            onAddMember: () =>
                                showMemberForm(context, ref, groups[i]),
                            onRemoveMember: (member) =>
                                confirmRemoveMember(context, ref, member),
                          ),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    super.key,
    required this.group,
    required this.subject,
    required this.onEdit,
    required this.onDelete,
    required this.onAddMember,
    required this.onRemoveMember,
  });

  final StudyGroup group;
  final Subject? subject;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAddMember;
  final ValueChanged<StudyGroupMember> onRemoveMember;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final color = Color(group.color);
    return BoardCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: context.isDark ? 0.24 : 0.18),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: color.withValues(alpha: 0.55)),
                ),
                alignment: Alignment.center,
                child: Text(
                  group.initials,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: context.isDark
                        ? color
                        : HSLColor.fromColor(color)
                              .withLightness(
                                (HSLColor.fromColor(color).lightness * 0.55)
                                    .clamp(0.0, 1.0),
                              )
                              .toColor(),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subject != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            AppIconsRegular.bookOpen,
                            size: 14,
                            color: c.textMuted,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              subject!.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: c.textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                key: Key('group-edit-${group.id}'),
                tooltip: l10n.edit,
                onPressed: onEdit,
                icon: const Icon(AppIconsRegular.pencilSimple, size: 18),
              ),
              IconButton(
                key: Key('group-delete-${group.id}'),
                tooltip: l10n.delete,
                onPressed: onDelete,
                icon: Icon(AppIconsRegular.trash, size: 18, color: c.danger),
              ),
            ],
          ),
          if (group.meetingNote != null) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(AppIconsRegular.clock, size: 16, color: c.accent),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    group.meetingNote!,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (group.description != null) ...[
            const SizedBox(height: 8),
            Text(
              group.description!,
              style: context.textTheme.bodyMedium?.copyWith(
                color: c.textMuted,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Divider(height: 1, color: c.outline),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(AppIconsRegular.users, size: 16, color: c.textMuted),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  l10n.groupsMembersTitle(group.members.length),
                  style: context.textTheme.labelMedium?.copyWith(
                    color: c.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton.icon(
                key: Key('group-add-member-${group.id}'),
                onPressed: onAddMember,
                icon: const Icon(AppIconsRegular.plus, size: 15),
                label: Text(l10n.groupsAddMember),
              ),
            ],
          ),
          if (group.members.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.groupsNoMembers,
                style: context.textTheme.bodySmall?.copyWith(
                  color: c.textMuted,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final member in group.members)
                    _MemberChip(
                      key: Key('member-chip-${member.id}'),
                      member: member,
                      onRemove: () => onRemoveMember(member),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MemberChip extends StatelessWidget {
  const _MemberChip({super.key, required this.member, required this.onRemove});

  final StudyGroupMember member;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 6, 4, 6),
      decoration: BoxDecoration(
        color: c.inputFill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                member.name,
                style: context.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (member.contact != null)
                Text(
                  member.contact!,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 2),
          IconButton(
            key: Key('member-remove-${member.id}'),
            tooltip: l10n.delete,
            onPressed: onRemove,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            padding: EdgeInsets.zero,
            icon: Icon(AppIconsRegular.x, size: 14, color: c.textMuted),
          ),
        ],
      ),
    );
  }
}
