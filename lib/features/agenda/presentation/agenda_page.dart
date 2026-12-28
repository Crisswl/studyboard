import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/time/date_utils.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/empty_state_panel.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/subject_avatar.dart';
import '../../periods/presentation/period_actions.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../../subjects/presentation/subject_actions.dart';
import '../../assessments/domain/assessment.dart';
import '../../assessments/presentation/assessment_actions.dart';
import '../../assessments/presentation/providers/assessment_providers.dart';

enum _AgendaFilter { all, tasks, exams, done }

enum _AssessmentAction { edit, delete }

/// Agenda grouped by day, with a dedicated overdue column and filters.
class AgendaPage extends ConsumerStatefulWidget {
  const AgendaPage({super.key});

  @override
  ConsumerState<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends ConsumerState<AgendaPage> {
  _AgendaFilter _filter = _AgendaFilter.all;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
    final subjectById = ref.watch(subjectByIdProvider);
    final items = ref.watch(assessmentsProvider).value ?? const <Assessment>[];
    final reminders = ref.watch(remindersProvider).value ?? const [];
    final now = DateTime.now();
    final today = dateOnly(now);

    final visible = switch (_filter) {
      _AgendaFilter.all => items.where((item) => item.isPending).toList(),
      _AgendaFilter.tasks =>
        items
            .where((item) => item.isPending && item.kind == AssessmentKind.task)
            .toList(),
      _AgendaFilter.exams =>
        items
            .where((item) => item.isPending && item.kind == AssessmentKind.exam)
            .toList(),
      _AgendaFilter.done =>
        items.where((item) => !item.isPending).toList(growable: false),
    };

    bool isOverdue(Assessment item) {
      if (!item.isPending) return false;
      return item.isAllDay
          ? item.localDate.isBefore(today)
          : item.dueAt.isBefore(now.toUtc());
    }

    final overdue = visible.where(isOverdue).toList(growable: false);
    final upcoming = visible
        .where((item) => _filter == _AgendaFilter.done || !isOverdue(item))
        .toList(growable: false);

    final groups = <DateTime, List<Assessment>>{};
    for (final item in upcoming) {
      groups.putIfAbsent(item.localDate, () => []).add(item);
    }
    final sortedDates = groups.keys.toList()..sort();

    String dateLabel(DateTime date) {
      if (date == today) return l10n.agendaToday;
      if (date == today.add(const Duration(days: 1))) {
        return l10n.agendaTomorrow;
      }
      return formatFullDate(context, date);
    }

    final canAdd = active != null && subjects.isNotEmpty;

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
                    title: l10n.navAgenda,
                    subtitle: l10n.agendaSubtitle,
                    trailing: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          key: const Key('agenda-add-task'),
                          onPressed: canAdd
                              ? () => showAssessmentForm(
                                  context,
                                  ref,
                                  initialKind: AssessmentKind.task,
                                )
                              : null,
                          icon: const Icon(
                            AppIconsRegular.listChecks,
                            size: 17,
                          ),
                          label: Text(l10n.quickAddTask),
                        ),
                        FilledButton.icon(
                          key: const Key('agenda-add-exam'),
                          onPressed: canAdd
                              ? () => showAssessmentForm(
                                  context,
                                  ref,
                                  initialKind: AssessmentKind.exam,
                                )
                              : null,
                          icon: const Icon(AppIconsRegular.exam, size: 17),
                          label: Text(l10n.quickAddExam),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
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
                      title: l10n.classNoSubjects,
                      body: l10n.subjectEmptyBody,
                      action: FilledButton.icon(
                        onPressed: () => showSubjectForm(context, ref),
                        icon: const Icon(AppIconsRegular.plus, size: 17),
                        label: Text(l10n.subjectNewButton),
                      ),
                    )
                  else if (items.isEmpty)
                    EmptyStatePanel(
                      icon: AppIconsRegular.calendarDots,
                      title: l10n.agendaEmptyTitle,
                      body: l10n.agendaEmptyBody,
                      action: FilledButton.icon(
                        key: const Key('agenda-empty-action'),
                        onPressed: () => showAssessmentForm(
                          context,
                          ref,
                          initialKind: AssessmentKind.task,
                        ),
                        icon: const Icon(AppIconsRegular.plus, size: 17),
                        label: Text(l10n.agendaEmptyAction),
                      ),
                    )
                  else ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoicePill(
                          key: const Key('agenda-filter-all'),
                          label: l10n.agendaFiltersAll,
                          selected: _filter == _AgendaFilter.all,
                          onTap: () =>
                              setState(() => _filter = _AgendaFilter.all),
                        ),
                        ChoicePill(
                          key: const Key('agenda-filter-tasks'),
                          label: l10n.agendaFilterTasks,
                          selected: _filter == _AgendaFilter.tasks,
                          onTap: () =>
                              setState(() => _filter = _AgendaFilter.tasks),
                        ),
                        ChoicePill(
                          key: const Key('agenda-filter-exams'),
                          label: l10n.agendaFilterExams,
                          selected: _filter == _AgendaFilter.exams,
                          onTap: () =>
                              setState(() => _filter = _AgendaFilter.exams),
                        ),
                        ChoicePill(
                          key: const Key('agenda-filter-done'),
                          label: l10n.agendaFilterDone,
                          selected: _filter == _AgendaFilter.done,
                          onTap: () =>
                              setState(() => _filter = _AgendaFilter.done),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder: (context, layout) {
                        final timeline = _Timeline(
                          dates: sortedDates,
                          groups: groups,
                          dateLabel: dateLabel,
                          now: now,
                          subjectById: subjectById,
                          onToggle: (item) =>
                              toggleAssessmentDone(context, ref, item),
                          onEdit: (item) => showAssessmentForm(
                            context,
                            ref,
                            assessment: item,
                          ),
                          onDelete: (item) =>
                              confirmDeleteAssessment(context, ref, item),
                        );
                        final sidebar = _AgendaSidebar(
                          overdue: overdue,
                          reminders: reminders,
                          subjectById: subjectById,
                          onToggle: (item) =>
                              toggleAssessmentDone(context, ref, item),
                          onEdit: (item) => showAssessmentForm(
                            context,
                            ref,
                            assessment: item,
                          ),
                          onDelete: (item) =>
                              confirmDeleteAssessment(context, ref, item),
                        );
                        if (layout.maxWidth < 900) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (overdue.isNotEmpty ||
                                  reminders.isNotEmpty) ...[
                                sidebar,
                                const SizedBox(height: 18),
                              ],
                              timeline,
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: timeline),
                            const SizedBox(width: 18),
                            SizedBox(width: 320, child: sidebar),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(
                          AppIconsRegular.info,
                          size: 15,
                          color: c.textMuted,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            l10n.agendaReminderHint,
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

class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.dates,
    required this.groups,
    required this.dateLabel,
    required this.now,
    required this.subjectById,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final List<DateTime> dates;
  final Map<DateTime, List<Assessment>> groups;
  final String Function(DateTime) dateLabel;
  final DateTime now;
  final Map<String, Subject> subjectById;
  final ValueChanged<Assessment> onToggle;
  final ValueChanged<Assessment> onEdit;
  final ValueChanged<Assessment> onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    if (dates.isEmpty) {
      return BoardCard(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: Text(
            l10n.agendaNoMatches,
            style: context.textTheme.bodyMedium?.copyWith(color: c.textMuted),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < dates.length; i++) ...[
          if (i > 0) const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    dateLabel(dates[i]),
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.inputFill,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: c.outline),
                  ),
                  child: Text(
                    '${groups[dates[i]]!.length}',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: c.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          BoardCard(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                for (var j = 0; j < groups[dates[i]]!.length; j++) ...[
                  if (j > 0) Divider(height: 1, color: c.outline),
                  _AssessmentRow(
                    assessment: groups[dates[i]]![j],
                    subject: subjectById[groups[dates[i]]![j].subjectId],
                    now: now,
                    showOverdue: false,
                    onToggle: () => onToggle(groups[dates[i]]![j]),
                    onEdit: () => onEdit(groups[dates[i]]![j]),
                    onDelete: () => onDelete(groups[dates[i]]![j]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AgendaSidebar extends StatelessWidget {
  const _AgendaSidebar({
    required this.overdue,
    required this.reminders,
    required this.subjectById,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Assessment> overdue;
  final List<AssessmentReminder> reminders;
  final Map<String, Subject> subjectById;
  final ValueChanged<Assessment> onToggle;
  final ValueChanged<Assessment> onEdit;
  final ValueChanged<Assessment> onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final now = DateTime.now();
    final activeReminders = reminders
        .where(
          (reminder) =>
              !reminder.isDismissed &&
              reminder.remindAt.isAfter(now.subtract(const Duration(days: 1))),
        )
        .take(4)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BoardCard(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 8),
          borderColor: overdue.isEmpty
              ? c.outline
              : c.dangerBorder.withValues(alpha: 0.7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    Icon(
                      AppIconsRegular.warningCircle,
                      size: 18,
                      color: overdue.isEmpty ? c.textMuted : c.danger,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.agendaOverdueTitle,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: overdue.isEmpty ? c.inputFill : c.dangerSurface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: overdue.isEmpty ? c.outline : c.dangerBorder,
                        ),
                      ),
                      child: Text(
                        '${overdue.length}',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: overdue.isEmpty ? c.textMuted : c.danger,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (overdue.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
                  child: Text(
                    l10n.agendaOverdueEmpty,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                )
              else
                for (final item in overdue)
                  _AssessmentRow(
                    assessment: item,
                    subject: subjectById[item.subjectId],
                    now: now,
                    showOverdue: true,
                    onToggle: () => onToggle(item),
                    onEdit: () => onEdit(item),
                    onDelete: () => onDelete(item),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        BoardCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    AppIconsRegular.bellSimple,
                    size: 17,
                    color: c.primaryBright,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.agendaRemindersTitle,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (activeReminders.isEmpty)
                Text(
                  l10n.agendaNoReminders,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                  ),
                )
              else
                for (var i = 0; i < activeReminders.length; i++) ...[
                  if (i > 0) const SizedBox(height: 9),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: SubjectDot(color: c.accent, size: 7),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activeReminders[i].title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${formatMediumDate(context, activeReminders[i].remindAt)} · '
                              '${formatTimeOfDayValue(context, TimeOfDay.fromDateTime(activeReminders[i].remindAt))}',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: c.textMuted,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AssessmentRow extends StatelessWidget {
  const _AssessmentRow({
    required this.assessment,
    required this.subject,
    required this.now,
    required this.showOverdue,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Assessment assessment;
  final Subject? subject;
  final DateTime now;
  final bool showOverdue;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final done = !assessment.isPending;
    final overdue =
        assessment.isPending &&
        (assessment.isAllDay
            ? assessment.localDate.isBefore(dateOnly(now))
            : assessment.dueAt.isBefore(now.toUtc()));
    final kindLabel = switch (assessment.kind) {
      AssessmentKind.task => l10n.kindTask,
      AssessmentKind.exam => l10n.kindExam,
      AssessmentKind.other => l10n.kindOther,
    };
    final priorityColor = switch (assessment.priority) {
      AssessmentPriority.high => c.danger,
      AssessmentPriority.medium => c.warning,
      AssessmentPriority.low => c.primaryBright,
      AssessmentPriority.none => c.textMuted,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Tooltip(
            message: done ? l10n.markPending : l10n.markDone,
            child: InkWell(
              key: Key('assessment-toggle-${assessment.id}'),
              onTap: onToggle,
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? c.success : Colors.transparent,
                    border: Border.all(
                      color: done ? c.success : c.outline,
                      width: 1.6,
                    ),
                  ),
                  child: done
                      ? Icon(
                          AppIconsRegular.check,
                          size: 14,
                          color: context.isDark ? c.bg : Colors.white,
                        )
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          if (subject != null)
            SubjectAvatar(subject: subject!, size: 38, radius: 11)
          else
            IconTilePlaceholder(color: priorityColor),
          const SizedBox(width: 11),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    assessment.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? c.textMuted : c.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        subject?.name ?? l10n.agendaNoSubject,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                      Text(
                        '· $kindLabel',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                      if (assessment.isTimed)
                        Text(
                          '· ${formatTimeOfDayValue(context, TimeOfDay.fromDateTime(assessment.dueAt.toLocal()))}',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: overdue ? c.danger : c.textMuted,
                            fontWeight: overdue
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      if (showOverdue)
                        Text(
                          '· ${formatMediumDate(context, assessment.localDate)}',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: c.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (assessment.hasGrade)
                        Text(
                          '· ${assessment.score!.toStringAsFixed(assessment.score! == assessment.score!.roundToDouble() ? 0 : 1)}/${assessment.maxScore.toStringAsFixed(assessment.maxScore == assessment.maxScore.roundToDouble() ? 0 : 1)}',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: c.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  if (assessment.description != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        assessment.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: c.textMuted.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (assessment.priority != AssessmentPriority.none)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Tooltip(
                message: l10n.assessmentPriority,
                child: Icon(
                  AppIconsRegular.warningCircle,
                  size: 14,
                  color: priorityColor,
                ),
              ),
            ),
          PopupMenuButton<_AssessmentAction>(
            key: Key('assessment-menu-${assessment.id}'),
            tooltip: l10n.assessmentOptionsTooltip,
            padding: EdgeInsets.zero,
            icon: Icon(
              AppIconsRegular.dotsThreeVertical,
              size: 18,
              color: c.textMuted,
            ),
            onSelected: (action) {
              switch (action) {
                case _AssessmentAction.edit:
                  onEdit();
                case _AssessmentAction.delete:
                  onDelete();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _AssessmentAction.edit,
                child: Row(
                  children: [
                    Icon(AppIconsRegular.pencilSimple, size: 17, color: c.text),
                    const SizedBox(width: 10),
                    Text(l10n.edit),
                  ],
                ),
              ),
              PopupMenuItem(
                value: _AssessmentAction.delete,
                child: Row(
                  children: [
                    Icon(AppIconsRegular.trash, size: 17, color: c.danger),
                    const SizedBox(width: 10),
                    Text(
                      l10n.delete,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: c.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IconTilePlaceholder extends StatelessWidget {
  const IconTilePlaceholder({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: c.iconTile,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Icon(AppIconsRegular.bookOpen, size: 18, color: color),
    );
  }
}
