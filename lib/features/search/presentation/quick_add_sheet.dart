import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/sheet_container.dart';
import '../../assessments/domain/assessment.dart';
import '../../assessments/presentation/assessment_actions.dart';
import '../../periods/presentation/period_actions.dart';
import '../../schedule/presentation/schedule_actions.dart';
import '../../subjects/presentation/subject_actions.dart';

enum QuickAddAction { period, subject, task, exam, reminder, classBlock }

/// Opens the global "Add" sheet with every quick-add action available.
Future<void> showQuickAddSheet(BuildContext context, WidgetRef ref) async {
  final result = await showModalBottomSheet<QuickAddAction>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => const QuickAddSheet(),
  );
  if (!context.mounted || result == null) return;
  switch (result) {
    case QuickAddAction.period:
      await showPeriodForm(context, ref);
    case QuickAddAction.subject:
      await showSubjectForm(context, ref);
    case QuickAddAction.task:
      await openAssessmentFromQuickAdd(context, ref, AssessmentKind.task);
    case QuickAddAction.exam:
      await openAssessmentFromQuickAdd(context, ref, AssessmentKind.exam);
    case QuickAddAction.reminder:
      await openAssessmentFromQuickAdd(context, ref, AssessmentKind.task);
    case QuickAddAction.classBlock:
      await showClassForm(context, ref);
  }
}

class QuickAddSheet extends StatelessWidget {
  const QuickAddSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final items = <_QuickAddItem>[
      _QuickAddItem(
        key: const Key('quick-add-period'),
        icon: AppIconsRegular.graduationCap,
        title: l10n.quickAddPeriod,
        subtitle: l10n.quickAddPeriodSubtitle,
        onTap: () => Navigator.of(context).pop(QuickAddAction.period),
      ),
      _QuickAddItem(
        key: const Key('quick-add-subject'),
        icon: AppIconsRegular.bookOpen,
        title: l10n.quickAddSubject,
        subtitle: l10n.quickAddSubjectSubtitle,
        onTap: () => Navigator.of(context).pop(QuickAddAction.subject),
      ),
      _QuickAddItem(
        key: const Key('quick-add-task'),
        icon: AppIconsRegular.listChecks,
        title: l10n.quickAddTask,
        subtitle: l10n.quickAddTaskSubtitle,
        onTap: () => Navigator.of(context).pop(QuickAddAction.task),
      ),
      _QuickAddItem(
        key: const Key('quick-add-exam'),
        icon: AppIconsRegular.exam,
        title: l10n.quickAddExam,
        subtitle: l10n.quickAddExamSubtitle,
        onTap: () => Navigator.of(context).pop(QuickAddAction.exam),
      ),
      _QuickAddItem(
        key: const Key('quick-add-reminder'),
        icon: AppIconsRegular.bellSimple,
        title: l10n.quickAddReminder,
        subtitle: l10n.quickAddReminderSubtitle,
        onTap: () => Navigator.of(context).pop(QuickAddAction.reminder),
      ),
      _QuickAddItem(
        key: const Key('quick-add-class'),
        icon: AppIconsRegular.clock,
        title: l10n.quickAddClass,
        subtitle: l10n.quickAddClassSubtitle,
        onTap: () => Navigator.of(context).pop(QuickAddAction.classBlock),
      ),
    ];

    return SheetContainer(
      maxHeightFactor: 0.88,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.quickAddTitle,
                    style: context.textTheme.headlineSmall,
                  ),
                ),
                BoardCloser(onTap: () => Navigator.of(context).pop()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            items[i],
          ],
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Icon(AppIconsRegular.info, size: 15, color: c.textMuted),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    l10n.quickAddFooter,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAddItem extends StatelessWidget {
  const _QuickAddItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(16);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: shape,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: c.surface.withValues(alpha: context.isDark ? 0.85 : 1),
            borderRadius: shape,
            border: Border.all(color: c.heroBorder.withValues(alpha: 0.75)),
          ),
          child: Row(
            children: [
              IconTile(
                icon: icon,
                foreground: c.accent,
                background: c.primary.withValues(alpha: 0.22),
                size: 44,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.textTheme.titleSmall?.copyWith(
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(AppIconsRegular.caretRight, size: 16, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
