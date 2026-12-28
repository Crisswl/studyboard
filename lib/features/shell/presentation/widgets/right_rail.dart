import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_icons.dart';

import '../../../../core/extensions/build_context_x.dart';
import '../../../../core/time/date_formatting.dart';
import '../../../../core/time/date_utils.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../assessments/domain/assessment.dart';
import '../../../assessments/presentation/providers/assessment_providers.dart';
import '../../../breaks/domain/period_break.dart';
import '../../../breaks/presentation/providers/break_providers.dart';
import '../../../periods/domain/academic_period.dart';
import '../../../periods/presentation/period_localizations.dart';
import '../../../periods/presentation/providers/period_providers.dart';
import '../../../schedule/domain/class_block.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';
import '../../../subjects/domain/subject.dart';
import '../../../subjects/presentation/providers/subject_providers.dart';

/// Contextual right rail: compact month calendar with period markers plus a
/// summary of the selected day.
class RightRail extends ConsumerStatefulWidget {
  const RightRail({super.key});

  @override
  ConsumerState<RightRail> createState() => _RightRailState();
}

class _RightRailState extends ConsumerState<RightRail> {
  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = dateOnly(DateTime.now());
    _visibleMonth = DateTime(now.year, now.month);
    _selectedDate = now;
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  void _goToToday() {
    final now = dateOnly(DateTime.now());
    setState(() {
      _visibleMonth = DateTime(now.year, now.month);
      _selectedDate = now;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final periods =
        ref.watch(allPeriodsProvider).value ?? const <AcademicPeriod>[];
    final subjectById = ref.watch(subjectByIdProvider);
    final blocks = ref.watch(classBlocksProvider).value ?? const <ClassBlock>[];
    final assessments =
        ref.watch(assessmentsProvider).value ?? const <Assessment>[];
    final breaks = ref.watch(breaksProvider).value ?? const <PeriodBreak>[];
    final today = dateOnly(DateTime.now());
    final isTodaySelected = _selectedDate == today;

    // Period boundaries are the events already available in this increment.
    final dotPalette = context.isDark
        ? [c.primaryBright, c.accent, c.secondary]
        : [c.primary, c.secondary, c.warning];
    final eventDots = <String, Color>{};
    for (var i = 0; i < periods.length; i++) {
      final color = dotPalette[i % dotPalette.length];
      eventDots.putIfAbsent(toIsoDate(periods[i].startDate), () => color);
      eventDots.putIfAbsent(toIsoDate(periods[i].endDate), () => color);
    }
    for (final item in assessments) {
      if (!item.isPending) continue;
      eventDots.putIfAbsent(
        toIsoDate(item.localDate),
        () => context.isDark ? c.accent : c.primary,
      );
    }
    final selectedOnBreak = findBreakOn(breaks, _selectedDate) != null;
    final dayBlocks = selectedOnBreak
        ? const <ClassBlock>[]
        : (blocks
              .where((block) => block.weekday == _selectedDate.weekday)
              .toList()
            ..sort((a, b) => a.startMinute.compareTo(b.startMinute)));
    final dayItems =
        assessments.where((item) => item.localDate == _selectedDate).toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt));

    final covering = periods
        .where(
          (period) =>
              !_selectedDate.isBefore(period.startDate) &&
              !_selectedDate.isAfter(period.endDate),
        )
        .toList(growable: false);

    return Container(
      width: 332,
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: c.outline.withValues(alpha: 0.55)),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _MiniCalendar(
              visibleMonth: _visibleMonth,
              selectedDate: _selectedDate,
              today: today,
              eventDots: eventDots,
              onPreviousMonth: () => _changeMonth(-1),
              onNextMonth: () => _changeMonth(1),
              onSelectDate: (date) => setState(() => _selectedDate = date),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: Text(
                    isTodaySelected
                        ? l10n.railToday
                        : '${formatShortWeekday(context, _selectedDate)}, '
                              '${formatDayMonth(context, _selectedDate)}',
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (!isTodaySelected)
                  TextButton(
                    key: const Key('rail-go-today'),
                    onPressed: _goToToday,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: Text(l10n.railToday),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (covering.isEmpty)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconTile(
                    icon: AppIconsRegular.calendarBlank,
                    size: 42,
                    background: c.inputFill.withValues(alpha: 0.55),
                    foreground: c.textMuted,
                    borderColor: c.outline.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.railNothingTitle,
                          style: context.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.railNothingBody,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            else
              for (var i = 0; i < covering.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _PeriodRailItem(
                  period: covering[i],
                  color: dotPalette[i % dotPalette.length],
                ),
              ],
            if (dayBlocks.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text(
                l10n.navSchedule,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < dayBlocks.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _RailClassItem(
                  block: dayBlocks[i],
                  subject: subjectById[dayBlocks[i].subjectId],
                ),
              ],
            ],
            if (dayItems.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text(
                l10n.navAgenda,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < dayItems.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _RailAssessmentItem(
                  assessment: dayItems[i],
                  subject: subjectById[dayItems[i].subjectId],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _PeriodRailItem extends StatelessWidget {
  const _PeriodRailItem({required this.period, required this.color});

  final AcademicPeriod period;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 9,
            height: 9,
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        period.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall,
                      ),
                    ),
                    if (period.isActive)
                      Icon(
                        AppIconsFill.checkCircle,
                        size: 15,
                        color: c.primaryBright,
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  periodKindLabel(l10n, period.kind),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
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

class _MiniCalendar extends StatelessWidget {
  const _MiniCalendar({
    required this.visibleMonth,
    required this.selectedDate,
    required this.today,
    required this.eventDots,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  final DateTime visibleMonth;
  final DateTime selectedDate;
  final DateTime today;
  final Map<String, Color> eventDots;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final firstOfMonth = DateTime(visibleMonth.year, visibleMonth.month, 1);
    final leadingEmpty = firstOfMonth.weekday - 1; // Monday-first grid.
    final gridStart = firstOfMonth.subtract(Duration(days: leadingEmpty));

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                formatMonthYear(context, visibleMonth),
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            BoardIconButton(
              icon: AppIconsRegular.caretLeft,
              tooltip: l10n.railPreviousMonth,
              size: 30,
              iconSize: 14,
              onPressed: onPreviousMonth,
            ),
            const SizedBox(width: 6),
            BoardIconButton(
              icon: AppIconsRegular.caretRight,
              tooltip: l10n.railNextMonth,
              size: 30,
              iconSize: 14,
              onPressed: onNextMonth,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (
              var weekday = DateTime.monday;
              weekday <= DateTime.sunday;
              weekday++
            )
              Expanded(
                child: Center(
                  child: Text(
                    formatNarrowWeekday(context, weekday),
                    style: context.textTheme.labelSmall?.copyWith(
                      color: c.textMuted,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var row = 0; row < 6; row++)
          Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(
                  child: _buildDayCell(
                    context,
                    gridStart.add(Duration(days: row * 7 + column)),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildDayCell(BuildContext context, DateTime date) {
    final c = context.colors;
    final isCurrentMonth = date.month == visibleMonth.month;
    final isToday = date == today;
    final isSelected = date == selectedDate;
    final dotColor = eventDots[toIsoDate(date)];

    Color textColor;
    if (isToday) {
      textColor = c.onPrimary;
    } else if (!isCurrentMonth) {
      textColor = c.textMuted.withValues(alpha: 0.42);
    } else if (isSelected) {
      textColor = c.text;
    } else {
      textColor = c.text;
    }

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${date.day} ${formatMonthYear(context, date)}',
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          key: Key('rail-day-${toIsoDate(date)}'),
          onTap: () => onSelectDate(date),
          radius: 22,
          containedInkWell: true,
          highlightShape: BoxShape.circle,
          child: SizedBox(
            height: 40,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isToday ? c.primary : Colors.transparent,
                    border: isSelected && !isToday
                        ? Border.all(color: c.primaryBright, width: 1.3)
                        : null,
                    boxShadow: isToday
                        ? [
                            BoxShadow(
                              color: c.primary.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    '${date.day}',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: textColor,
                      fontSize: 12.5,
                      fontWeight: isToday || isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor ?? Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RailClassItem extends StatelessWidget {
  const _RailClassItem({required this.block, required this.subject});

  final ClassBlock block;
  final Subject? subject;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final color = subject == null ? c.primaryBright : Color(subject!.color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 30,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject?.name ?? l10n.agendaNoSubject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatMinutesOfDay(context, block.startMinute)} – '
                  '${formatMinutesOfDay(context, block.endMinute)}'
                  '${block.room == null ? '' : ' · ${block.room}'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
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

class _RailAssessmentItem extends StatelessWidget {
  const _RailAssessmentItem({required this.assessment, required this.subject});

  final Assessment assessment;
  final Subject? subject;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final color = assessment.isDone
        ? c.success
        : assessment.kind == AssessmentKind.exam
        ? c.danger
        : c.warning;
    final kindLabel = switch (assessment.kind) {
      AssessmentKind.task => l10n.kindTask,
      AssessmentKind.exam => l10n.kindExam,
      AssessmentKind.other => l10n.kindOther,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assessment.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    decoration: assessment.isDone
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$kindLabel · ${subject?.name ?? l10n.agendaNoSubject}'
                  '${assessment.isTimed ? ' · ${formatTimeOfDayValue(context, TimeOfDay.fromDateTime(assessment.dueAt.toLocal()))}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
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
