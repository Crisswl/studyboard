import 'dart:math' as math;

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
import '../../breaks/domain/period_break.dart';
import '../../breaks/presentation/providers/break_providers.dart';
import '../../periods/presentation/period_actions.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../domain/class_block.dart';
import 'providers/schedule_providers.dart';
import 'schedule_actions.dart';

enum _ScheduleView { day, week, month }

const int _gridStartMinute = 6 * 60;
const int _gridEndMinute = 23 * 60;
const double _minuteHeight = 1.0;

class SchedulePage extends ConsumerStatefulWidget {
  const SchedulePage({super.key});

  @override
  ConsumerState<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends ConsumerState<SchedulePage> {
  _ScheduleView _view = _ScheduleView.week;
  late int _selectedWeekday;
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedWeekday = now.weekday;
    _visibleMonth = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final blocks = ref.watch(classBlocksProvider).value ?? const <ClassBlock>[];
    final subjectById = ref.watch(subjectByIdProvider);
    final breaks = ref.watch(breaksProvider).value ?? const <PeriodBreak>[];
    final todayBreak = findBreakOn(breaks, DateTime.now());

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 720 ? 32.0 : 20.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 112),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: l10n.navSchedule,
                    subtitle: l10n.scheduleSubtitle,
                    trailing: FilledButton.icon(
                      key: const Key('schedule-new-button'),
                      onPressed: active == null
                          ? null
                          : () => showClassForm(context, ref),
                      icon: const Icon(AppIconsRegular.plus, size: 17),
                      label: Text(l10n.scheduleNewButton),
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (todayBreak != null) ...[
                    BoardCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      borderColor: c.heroBorder.withValues(alpha: 0.6),
                      child: Row(
                        children: [
                          Icon(
                            AppIconsRegular.coffee,
                            size: 18,
                            color: c.accent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.breaksActiveToday(todayBreak.name),
                              key: const Key('schedule-break-banner'),
                              style: context.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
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
                  else if (blocks.isEmpty)
                    EmptyStatePanel(
                      icon: AppIconsRegular.calendarBlank,
                      title: l10n.classEmptyTitle,
                      body: l10n.classEmptyBody,
                      action: FilledButton.icon(
                        key: const Key('schedule-empty-action'),
                        onPressed: () => showClassForm(context, ref),
                        icon: const Icon(AppIconsRegular.plus, size: 17),
                        label: Text(l10n.classEmptyAction),
                      ),
                    )
                  else ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoicePill(
                          key: const Key('schedule-view-day'),
                          label: l10n.scheduleViewDay,
                          selected: _view == _ScheduleView.day,
                          onTap: () =>
                              setState(() => _view = _ScheduleView.day),
                        ),
                        ChoicePill(
                          key: const Key('schedule-view-week'),
                          label: l10n.scheduleViewWeek,
                          selected: _view == _ScheduleView.week,
                          onTap: () =>
                              setState(() => _view = _ScheduleView.week),
                        ),
                        ChoicePill(
                          key: const Key('schedule-view-month'),
                          label: l10n.scheduleViewMonth,
                          selected: _view == _ScheduleView.month,
                          onTap: () =>
                              setState(() => _view = _ScheduleView.month),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    switch (_view) {
                      _ScheduleView.day => _DayView(
                        weekday: _selectedWeekday,
                        blocks: blocks,
                        subjectById: subjectById,
                        onSelectWeekday: (day) =>
                            setState(() => _selectedWeekday = day),
                        onOpenBlock: (block) =>
                            showClassForm(context, ref, block: block),
                      ),
                      _ScheduleView.week => _WeekView(
                        blocks: blocks,
                        subjectById: subjectById,
                        onOpenBlock: (block) =>
                            showClassForm(context, ref, block: block),
                      ),
                      _ScheduleView.month => _MonthView(
                        visibleMonth: _visibleMonth,
                        blocks: blocks,
                        subjectById: subjectById,
                        onChangeMonth: (delta) => setState(() {
                          _visibleMonth = DateTime(
                            _visibleMonth.year,
                            _visibleMonth.month + delta,
                          );
                        }),
                        onOpenDay: (date) => setState(() {
                          _selectedWeekday = date.weekday;
                          _view = _ScheduleView.day;
                        }),
                      ),
                    },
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
                            l10n.scheduleEditHint,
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

class _WeekView extends StatelessWidget {
  const _WeekView({
    required this.blocks,
    required this.subjectById,
    required this.onOpenBlock,
  });

  final List<ClassBlock> blocks;
  final Map<String, Subject> subjectById;
  final ValueChanged<ClassBlock> onOpenBlock;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final today = dateOnly(DateTime.now());
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final gridHeight = (_gridEndMinute - _gridStartMinute) * _minuteHeight;

    return BoardCard(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gutter = 48.0;
          final columnWidth = math.max(
            104.0,
            (constraints.maxWidth - gutter - 8) / 7,
          );
          return SizedBox(
            height: 600,
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: gutter + columnWidth * 7,
                  child: Column(
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 46),
                        child: Row(
                          children: [
                            const SizedBox(width: gutter),
                            for (var day = 1; day <= 7; day++)
                              SizedBox(
                                width: columnWidth,
                                child: _DayHeader(
                                  date: monday.add(Duration(days: day - 1)),
                                  isToday:
                                      monday
                                          .add(Duration(days: day - 1))
                                          .difference(today)
                                          .inDays ==
                                      0,
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: gridHeight,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: gutter,
                              child: Stack(
                                children: [
                                  for (
                                    var hour = _gridStartMinute ~/ 60;
                                    hour <= _gridEndMinute ~/ 60;
                                    hour++
                                  )
                                    Positioned(
                                      top:
                                          (hour * 60 - _gridStartMinute) *
                                              _minuteHeight -
                                          6,
                                      right: 6,
                                      child: Text(
                                        l10n.scheduleHourLabel(hour),
                                        style: context.textTheme.labelSmall
                                            ?.copyWith(
                                              color: c.textMuted,
                                              fontSize: 10,
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            for (var day = 1; day <= 7; day++)
                              _WeekColumn(
                                width: columnWidth,
                                weekday: day,
                                blocks: blocks
                                    .where((block) => block.weekday == day)
                                    .toList(growable: false),
                                subjectById: subjectById,
                                onOpenBlock: onOpenBlock,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.date, required this.isToday});

  final DateTime date;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          formatShortWeekday(context, date).toUpperCase(),
          style: context.textTheme.labelSmall?.copyWith(
            color: isToday ? c.accent : c.textMuted,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 27,
          height: 27,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isToday ? c.primary : Colors.transparent,
          ),
          child: Text(
            '${date.day}',
            style: context.textTheme.labelMedium?.copyWith(
              color: isToday ? c.onPrimary : c.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekColumn extends StatelessWidget {
  const _WeekColumn({
    required this.width,
    required this.weekday,
    required this.blocks,
    required this.subjectById,
    required this.onOpenBlock,
  });

  final double width;
  final int weekday;
  final List<ClassBlock> blocks;
  final Map<String, Subject> subjectById;
  final ValueChanged<ClassBlock> onOpenBlock;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: width,
      height: (_gridEndMinute - _gridStartMinute) * _minuteHeight,
      child: Stack(
        children: [
          for (
            var hour = _gridStartMinute ~/ 60;
            hour <= _gridEndMinute ~/ 60;
            hour++
          )
            Positioned(
              top: (hour * 60 - _gridStartMinute) * _minuteHeight,
              left: 0,
              right: 0,
              child: Divider(
                height: 1,
                thickness: 1,
                color: c.outline.withValues(alpha: 0.35),
              ),
            ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: c.outline.withValues(alpha: 0.22)),
                ),
              ),
            ),
          ),
          for (final block in blocks)
            Positioned(
              top: (block.startMinute - _gridStartMinute) * _minuteHeight + 2,
              left: 3,
              right: 3,
              height: math.max(
                (block.endMinute - block.startMinute) * _minuteHeight - 4,
                26,
              ),
              child: _ScheduleBlockChip(
                block: block,
                subject: subjectById[block.subjectId],
                onTap: () => onOpenBlock(block),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScheduleBlockChip extends StatelessWidget {
  const _ScheduleBlockChip({
    required this.block,
    required this.subject,
    required this.onTap,
  });

  final ClassBlock block;
  final Subject? subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final subjectValue = subject;
    final color = subjectValue == null
        ? c.primaryBright
        : Color(subjectValue.color);
    final subjectName = subjectValue?.name ?? l10n.agendaNoSubject;
    final tall = block.durationMinutes >= 50;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: EdgeInsets.fromLTRB(7, tall ? 6 : 3, 5, 3),
          decoration: BoxDecoration(
            color: color.withValues(alpha: context.isDark ? 0.22 : 0.16),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                subjectName,
                maxLines: tall ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelSmall?.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                  fontSize: 10.5,
                  height: 1.2,
                ),
              ),
              if (tall) ...[
                const SizedBox(height: 2),
                Text(
                  l10n.scheduleTimeRange(
                    formatMinutesOfDay(context, block.startMinute),
                    formatMinutesOfDay(context, block.endMinute),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: c.textMuted,
                    fontSize: 9.5,
                  ),
                ),
                if (block.room != null)
                  Text(
                    block.room!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: c.textMuted,
                      fontSize: 9.5,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DayView extends StatelessWidget {
  const _DayView({
    required this.weekday,
    required this.blocks,
    required this.subjectById,
    required this.onSelectWeekday,
    required this.onOpenBlock,
  });

  final int weekday;
  final List<ClassBlock> blocks;
  final Map<String, Subject> subjectById;
  final ValueChanged<int> onSelectWeekday;
  final ValueChanged<ClassBlock> onOpenBlock;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final today = dateOnly(DateTime.now());
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final dayBlocks =
        blocks
            .where((block) => block.weekday == weekday)
            .toList(growable: false)
          ..sort((a, b) => a.startMinute.compareTo(b.startMinute));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var day = 1; day <= 7; day++)
              ChoicePill(
                key: Key('schedule-day-$day'),
                label: formatShortWeekday(
                  context,
                  monday.add(Duration(days: day - 1)),
                ),
                selected: weekday == day,
                onTap: () => onSelectWeekday(day),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (dayBlocks.isEmpty)
          BoardCard(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Icon(
                  AppIconsRegular.calendarBlank,
                  size: 22,
                  color: c.textMuted,
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.scheduleNoClassesDay,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          )
        else
          BoardCard(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                for (var i = 0; i < dayBlocks.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: c.outline),
                  _DayClassRow(
                    block: dayBlocks[i],
                    subject: subjectById[dayBlocks[i].subjectId],
                    onTap: () => onOpenBlock(dayBlocks[i]),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _DayClassRow extends StatelessWidget {
  const _DayClassRow({
    required this.block,
    required this.subject,
    required this.onTap,
  });

  final ClassBlock block;
  final Subject? subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final subjectValue = subject;
    final color = subjectValue == null
        ? c.primaryBright
        : Color(subjectValue.color);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 92,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatMinutesOfDay(context, block.startMinute),
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      formatMinutesOfDay(context, block.endMinute),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 4,
                height: 38,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(width: 12),
              if (subjectValue != null)
                SubjectAvatar(subject: subjectValue, size: 38, radius: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subjectValue?.name ?? l10n.agendaNoSubject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall,
                    ),
                    if (block.room != null)
                      Text(
                        block.room!,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(AppIconsRegular.caretRight, size: 16, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthView extends StatelessWidget {
  const _MonthView({
    required this.visibleMonth,
    required this.blocks,
    required this.subjectById,
    required this.onChangeMonth,
    required this.onOpenDay,
  });

  final DateTime visibleMonth;
  final List<ClassBlock> blocks;
  final Map<String, Subject> subjectById;
  final ValueChanged<int> onChangeMonth;
  final ValueChanged<DateTime> onOpenDay;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final first = DateTime(visibleMonth.year, visibleMonth.month, 1);
    final daysInMonth = DateTime(
      visibleMonth.year,
      visibleMonth.month + 1,
      0,
    ).day;
    final leading = first.weekday - 1;
    final totalCells = leading + daysInMonth;
    final rows = (totalCells / 7).ceil();
    final today = dateOnly(DateTime.now());

    return BoardCard(
      padding: const EdgeInsets.all(16),
      child: Column(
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
              IconButton(
                tooltip: l10n.railPreviousMonth,
                onPressed: () => onChangeMonth(-1),
                icon: const Icon(AppIconsRegular.caretLeft, size: 18),
              ),
              IconButton(
                tooltip: l10n.railNextMonth,
                onPressed: () => onChangeMonth(1),
                icon: const Icon(AppIconsRegular.caretRight, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var day = 1; day <= 7; day++)
                Expanded(
                  child: Center(
                    child: Text(
                      weekdayLabel(context, day).toUpperCase(),
                      style: context.textTheme.labelSmall?.copyWith(
                        color: c.textMuted,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (var row = 0; row < rows; row++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: _MonthCell(
                      date: _cellDate(row, column, leading, first),
                      visibleMonth: visibleMonth,
                      blocks: blocks,
                      subjectById: subjectById,
                      today: today,
                      onTap: onOpenDay,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  DateTime _cellDate(int row, int column, int leading, DateTime first) {
    final day = row * 7 + column - leading + 1;
    return DateTime(first.year, first.month, day);
  }
}

class _MonthCell extends StatelessWidget {
  const _MonthCell({
    required this.date,
    required this.visibleMonth,
    required this.blocks,
    required this.subjectById,
    required this.today,
    required this.onTap,
  });

  final DateTime date;
  final DateTime visibleMonth;
  final List<ClassBlock> blocks;
  final Map<String, Subject> subjectById;
  final DateTime today;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inMonth = date.month == visibleMonth.month;
    final isToday = date == today;
    final dayBlocks = blocks
        .where((block) => block.weekday == date.weekday)
        .toList(growable: false);
    final colors = <Color>[];
    for (final block in dayBlocks) {
      final subject = subjectById[block.subjectId];
      if (subject == null) continue;
      final color = Color(subject.color);
      if (!colors.contains(color)) colors.add(color);
    }

    return InkWell(
      onTap: () => onTap(date),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 58,
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.fromLTRB(7, 5, 5, 4),
        decoration: BoxDecoration(
          color: isToday
              ? c.primary.withValues(alpha: context.isDark ? 0.24 : 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isToday
                ? c.primary.withValues(alpha: 0.6)
                : Colors.transparent,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${date.day}',
              style: context.textTheme.labelSmall?.copyWith(
                color: inMonth ? c.text : c.textMuted.withValues(alpha: 0.45),
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
            const Spacer(),
            if (inMonth && colors.isNotEmpty)
              Row(
                children: [
                  for (final color in colors.take(3))
                    Padding(
                      padding: const EdgeInsets.only(right: 3),
                      child: SubjectDot(color: color, size: 6),
                    ),
                  if (colors.length > 3)
                    Text(
                      '+${colors.length - 3}',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: c.textMuted,
                        fontSize: 8,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
