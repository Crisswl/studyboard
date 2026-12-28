import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/empty_state_panel.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/subject_avatar.dart';
import '../../assessments/presentation/providers/assessment_providers.dart';
import '../../periods/presentation/period_actions.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../schedule/presentation/providers/schedule_providers.dart';
import '../domain/subject.dart';
import 'providers/subject_providers.dart';
import 'subject_actions.dart';

enum _SubjectMenuAction { edit, delete }

/// Lists and manages the subjects of the active term.
class SubjectsPage extends ConsumerWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final subjectsAsync = ref.watch(subjectsProvider);
    final subjects = subjectsAsync.value ?? const <Subject>[];
    final assessments = ref.watch(assessmentsProvider).value ?? const [];
    final blocks = ref.watch(classBlocksProvider).value ?? const [];

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 720 ? 32.0 : 20.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 112),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: l10n.subjectsTitle,
                    subtitle: l10n.subjectsSubtitle,
                    leading: BoardIconButton(
                      icon: AppIconsRegular.arrowLeft,
                      tooltip: l10n.backTooltip,
                      onPressed: () => context.go('/'),
                    ),
                    trailing: FilledButton.icon(
                      key: const Key('subject-new-button'),
                      onPressed: active == null
                          ? null
                          : () => showSubjectForm(context, ref),
                      icon: const Icon(AppIconsRegular.plus, size: 17),
                      label: Text(l10n.subjectNewButton),
                    ),
                  ),
                  const SizedBox(height: 26),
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
                  else if (subjects.isEmpty)
                    EmptyStatePanel(
                      icon: AppIconsRegular.bookOpen,
                      title: l10n.subjectEmptyTitle,
                      body: l10n.subjectEmptyBody,
                      action: FilledButton.icon(
                        key: const Key('subject-empty-action'),
                        onPressed: () => showSubjectForm(context, ref),
                        icon: const Icon(AppIconsRegular.plus, size: 17),
                        label: Text(l10n.subjectEmptyAction),
                      ),
                    )
                  else ...[
                    LayoutBuilder(
                      builder: (context, grid) {
                        final columns = grid.maxWidth >= 940
                            ? 3
                            : grid.maxWidth >= 620
                            ? 2
                            : 1;
                        const spacing = 14.0;
                        final width =
                            (grid.maxWidth - spacing * (columns - 1)) / columns;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final subject in subjects)
                              SizedBox(
                                width: width,
                                child: _SubjectCard(
                                  subject: subject,
                                  classCount: blocks
                                      .where(
                                        (block) =>
                                            block.subjectId == subject.id,
                                      )
                                      .length,
                                  pendingCount: assessments
                                      .where(
                                        (item) =>
                                            item.subjectId == subject.id &&
                                            item.isPending,
                                      )
                                      .length,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          AppIconsRegular.shieldCheck,
                          size: 15,
                          color: c.textMuted,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            l10n.subjectDeleteBody,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SubjectCard extends ConsumerWidget {
  const _SubjectCard({
    required this.subject,
    required this.classCount,
    required this.pendingCount,
  });

  final Subject subject;
  final int classCount;
  final int pendingCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final color = Color(subject.color);

    return BoardCard(
      key: Key('subject-card-${subject.id}'),
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      onTap: () => showSubjectForm(context, ref, subject: subject),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SubjectAvatar(subject: subject, size: 48, radius: 14),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subject.teacherName ?? l10n.subjectNoTeacher,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<_SubjectMenuAction>(
                key: Key('subject-menu-${subject.id}'),
                tooltip: l10n.subjectOptionsTooltip,
                padding: EdgeInsets.zero,
                icon: Icon(
                  AppIconsRegular.dotsThreeVertical,
                  color: c.textMuted,
                  size: 20,
                ),
                onSelected: (action) {
                  switch (action) {
                    case _SubjectMenuAction.edit:
                      showSubjectForm(context, ref, subject: subject);
                    case _SubjectMenuAction.delete:
                      confirmDeleteSubject(context, ref, subject);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _SubjectMenuAction.edit,
                    child: _MenuRow(
                      icon: AppIconsRegular.pencilSimple,
                      label: l10n.edit,
                    ),
                  ),
                  PopupMenuItem(
                    value: _SubjectMenuAction.delete,
                    child: _MenuRow(
                      icon: AppIconsRegular.trash,
                      label: l10n.delete,
                      color: c.danger,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _MetaChip(
                icon: AppIconsRegular.clock,
                label: l10n.subjectCardClasses(classCount),
                color: color,
              ),
              const SizedBox(width: 8),
              _MetaChip(
                icon: AppIconsRegular.listChecks,
                label: l10n.subjectCardPending(pendingCount),
                color: color,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: c.inputFill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: c.textMuted,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final effective = color ?? c.text;
    return Row(
      children: [
        Icon(icon, size: 17, color: effective),
        const SizedBox(width: 10),
        Text(
          label,
          style: context.textTheme.bodyMedium?.copyWith(color: effective),
        ),
      ],
    );
  }
}
