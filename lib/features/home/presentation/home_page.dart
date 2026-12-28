import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/time/date_utils.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../assessments/domain/assessment.dart';
import '../../assessments/presentation/providers/assessment_providers.dart';
import '../../breaks/domain/period_break.dart';
import '../../breaks/presentation/providers/break_providers.dart';
import '../../focus/domain/focus_session.dart';
import '../../focus/presentation/providers/focus_providers.dart';
import '../../periods/domain/academic_period.dart';
import '../../periods/presentation/period_actions.dart';
import '../../periods/presentation/period_localizations.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../schedule/domain/class_block.dart';
import '../../schedule/presentation/providers/schedule_providers.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/presentation/providers/subject_providers.dart';

/// Home dashboard: greeting, today's hero, week/upcoming summaries, key stats,
/// and the academic rhythm panel, all driven by the active term's live data.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final activeAsync = ref.watch(activePeriodProvider);
    final subjectById = ref.watch(subjectByIdProvider);
    final blocks = ref.watch(classBlocksProvider).value ?? const <ClassBlock>[];
    final items = ref.watch(assessmentsProvider).value ?? const <Assessment>[];
    final reminders =
        ref.watch(remindersProvider).value ?? const <AssessmentReminder>[];
    final focusSessions =
        ref.watch(focusSessionsProvider).value ?? const <FocusSession>[];
    final breaks = ref.watch(breaksProvider).value ?? const <PeriodBreak>[];
    final now = DateTime.now();
    final today = dateOnly(now);
    final todayBreak = findBreakOn(breaks, today);
    final todayBlocks = todayBreak != null
        ? <ClassBlock>[]
        : (blocks.where((block) => block.weekday == now.weekday).toList()
            ..sort((a, b) => a.startMinute.compareTo(b.startMinute)));
    bool isOverdue(Assessment item) =>
        item.isPending &&
        (item.isAllDay
            ? item.localDate.isBefore(today)
            : item.dueAt.isBefore(now.toUtc()));
    final upcoming =
        items.where((item) => item.isPending && !isOverdue(item)).toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    final pendingTasks = items
        .where((item) => item.isPending && item.kind == AssessmentKind.task)
        .length;
    final remindersToday = reminders
        .where((reminder) => dateOnly(reminder.remindAt) == today)
        .length;
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    final completedThisWeek = items.where((item) {
      final completedAt = item.completedAt?.toLocal();
      if (!item.isDone || completedAt == null) return false;
      final day = dateOnly(completedAt);
      return !day.isBefore(monday) && !day.isAfter(sunday);
    }).length;
    final greeting = now.hour < 12
        ? l10n.greetingMorning
        : now.hour < 19
        ? l10n.greetingAfternoon
        : l10n.greetingEvening;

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
                  LayoutBuilder(
                    builder: (context, headerConstraints) {
                      final active = activeAsync.value;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  greeting,
                                  style: context.textTheme.headlineLarge,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  formatFullDate(context, now),
                                  style: context.textTheme.bodyLarge?.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (active != null &&
                              headerConstraints.maxWidth >= 560) ...[
                            const SizedBox(width: 16),
                            _PeriodPill(
                              period: active,
                              onTap: () => context.go('/settings/periods'),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  activeAsync.when(
                    loading: () => const SizedBox(
                      height: 180,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (activePeriod) => _HomeHero(
                      period: activePeriod,
                      todayBlocks: todayBlocks,
                      subjectById: subjectById,
                      now: now,
                      breakName: todayBreak?.name,
                    ),
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, cardsConstraints) {
                      final week = _WeekSummaryCard(
                        completedThisWeek: completedThisWeek,
                      );
                      final upcomingCard = _UpcomingSummaryCard(
                        upcoming: upcoming,
                      );
                      if (cardsConstraints.maxWidth < 650) {
                        return Column(
                          children: [
                            week,
                            const SizedBox(height: 14),
                            upcomingCard,
                          ],
                        );
                      }
                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: week),
                            const SizedBox(width: 16),
                            Expanded(child: upcomingCard),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, statsConstraints) {
                      final columns = statsConstraints.maxWidth >= 740
                          ? 4
                          : statsConstraints.maxWidth >= 440
                          ? 2
                          : 1;
                      const spacing = 14.0;
                      final cardWidth =
                          (statsConstraints.maxWidth -
                              spacing * (columns - 1)) /
                          columns;
                      final stats = [
                        _StatData(
                          key: const Key('stat-classes-today'),
                          label: l10n.statClassesToday,
                          value: '${todayBlocks.length}',
                          icon: AppIconsRegular.clock,
                        ),
                        _StatData(
                          key: const Key('stat-upcoming-deadlines'),
                          label: l10n.statUpcomingDeadlines,
                          value: '${upcoming.length}',
                          icon: AppIconsRegular.exam,
                        ),
                        _StatData(
                          key: const Key('stat-pending-tasks'),
                          label: l10n.statPendingTasks,
                          value: '$pendingTasks',
                          icon: AppIconsRegular.listChecks,
                        ),
                        _StatData(
                          key: const Key('stat-reminders-today'),
                          label: l10n.statRemindersToday,
                          value: '$remindersToday',
                          icon: AppIconsRegular.bellSimple,
                        ),
                      ];
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final stat in stats)
                            SizedBox(
                              width: cardWidth,
                              child: _StatCard(key: stat.key, data: stat),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  _RhythmCard(
                    items: items,
                    focusSessions: focusSessions,
                    today: today,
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

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({required this.period, required this.onTap});

  final AcademicPeriod period;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final shape = BorderRadius.circular(999);
    return Material(
      color: Colors.transparent,
      borderRadius: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
          decoration: BoxDecoration(
            color: c.bg,
            borderRadius: shape,
            border: Border.all(color: c.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                AppIconsRegular.graduationCap,
                size: 16,
                color: c.primaryBright,
              ),
              const SizedBox(width: 7),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: Text(
                  period.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                periodKindLabel(l10n, period.kind),
                style: context.textTheme.bodySmall?.copyWith(
                  color: c.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHero extends ConsumerWidget {
  const _HomeHero({
    required this.period,
    required this.todayBlocks,
    required this.subjectById,
    required this.now,
    this.breakName,
  });

  final AcademicPeriod? period;
  final List<ClassBlock> todayBlocks;
  final Map<String, Subject> subjectById;
  final DateTime now;
  final String? breakName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final hasPeriod = period != null;
    final nowMinutes = now.hour * 60 + now.minute;
    final nextBlock = todayBlocks
        .where((block) => block.endMinute > nowMinutes)
        .firstOrNull;
    final String title;
    final String body;
    if (!hasPeriod) {
      title = l10n.homeNoPeriodTitle;
      body = l10n.homeNoPeriodBody;
    } else if (breakName != null) {
      title = l10n.breaksActiveToday(breakName!);
      body = l10n.homeClassesTodayBody;
    } else if (todayBlocks.isEmpty) {
      title = l10n.homeClassesTodayTitle(0);
      body = l10n.homeClassesTodayBody;
    } else if (nextBlock != null) {
      title = l10n.homeClassesTodayTitle(todayBlocks.length);
      final subject = subjectById[nextBlock.subjectId];
      body = l10n.homeNextClass(
        subject?.name ?? l10n.agendaNoSubject,
        formatMinutesOfDay(context, nextBlock.startMinute),
      );
    } else {
      title = l10n.homeClassesTodayTitle(todayBlocks.length);
      body = l10n.homeClassesDoneBody;
    }
    final buttonLabel = hasPeriod
        ? l10n.homeViewSchedule
        : l10n.homeCreatePeriod;
    final onPressed = hasPeriod
        ? () => context.go('/schedule')
        : () => showPeriodForm(context, ref);
    final heroBodyColor = context.isDark
        ? c.textMuted
        : const Color(0xFF42557F);

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        final icon = IconTile(
          icon: AppIconsRegular.graduationCap,
          size: 52,
          radius: 14,
          background: c.primary.withValues(alpha: context.isDark ? 0.28 : 0.16),
          foreground: context.isDark ? c.accent : c.primary,
          borderColor: c.heroBorder.withValues(alpha: 0.6),
          iconSize: 26,
        );
        final texts = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (period != null) ...[
              Text(
                periodKindLabel(l10n, period!.kind).toUpperCase(),
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.isDark ? c.accent : c.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  fontSize: 10.5,
                ),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              title,
              key: const Key('home-hero-title'),
              style: context.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: c.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              style: context.textTheme.bodyMedium?.copyWith(
                color: heroBodyColor,
              ),
            ),
          ],
        );
        final button = FilledButton(
          key: const Key('home-hero-button'),
          onPressed: onPressed,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(buttonLabel),
              const SizedBox(width: 8),
              const Icon(AppIconsRegular.arrowRight, size: 16),
            ],
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              icon,
              const SizedBox(height: 16),
              texts,
              const SizedBox(height: 18),
              button,
            ],
          );
        }
        return Row(
          children: [
            icon,
            const SizedBox(width: 18),
            Expanded(child: texts),
            const SizedBox(width: 18),
            button,
          ],
        );
      },
    );

    return BoardCard(
      radius: 20,
      padding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [c.heroStart, c.heroEnd],
      ),
      borderColor: c.heroBorder.withValues(alpha: context.isDark ? 0.85 : 0.7),
      boxShadow: context.isDark
          ? [
              BoxShadow(
                color: c.primary.withValues(alpha: 0.16),
                blurRadius: 34,
                offset: const Offset(0, 12),
              ),
            ]
          : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -70,
            top: -90,
            child: _GlowOrb(
              size: 210,
              color: c.primaryBright.withValues(
                alpha: context.isDark ? 0.20 : 0.16,
              ),
            ),
          ),
          Positioned(
            right: 96,
            bottom: -110,
            child: _GlowOrb(
              size: 180,
              color: c.secondary.withValues(
                alpha: context.isDark ? 0.18 : 0.10,
              ),
            ),
          ),
          content,
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({required this.completedThisWeek});

  final int completedThisWeek;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return BoardCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(
            icon: AppIconsRegular.calendarDots,
            size: 44,
            foreground: c.accent,
            background: c.surface,
            borderColor: c.heroBorder.withValues(alpha: 0.4),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeThisWeek,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  l10n.homeWeekDone(completedThisWeek),
                  key: const Key('home-week-summary'),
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

class _UpcomingSummaryCard extends StatelessWidget {
  const _UpcomingSummaryCard({required this.upcoming});

  final List<Assessment> upcoming;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final next = upcoming.isEmpty ? null : upcoming.first;
    return BoardCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(
            icon: AppIconsRegular.listChecks,
            size: 44,
            foreground: c.accent,
            background: c.surface,
            borderColor: c.heroBorder.withValues(alpha: 0.4),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeUpcomingTitle,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  upcoming.isEmpty
                      ? l10n.homeUpcomingEmpty
                      : l10n.homeUpcomingSummary(upcoming.length),
                  key: const Key('home-upcoming-summary'),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                    height: 1.45,
                  ),
                ),
                if (next != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.homeNextDue(
                      next.title,
                      formatMediumDate(context, next.localDate),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: c.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatData {
  const _StatData({
    required this.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final Key key;
  final String label;
  final String value;
  final IconData icon;
}

class _StatCard extends StatelessWidget {
  const _StatCard({super.key, required this.data});

  final _StatData data;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BoardCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(data.icon, size: 18, color: c.primaryBright),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            data.value,
            key: Key('${(data.key as ValueKey<String>).value}-value'),
            style: context.textTheme.headlineMedium?.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1.05,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _RhythmCard extends StatelessWidget {
  const _RhythmCard({
    required this.items,
    required this.focusSessions,
    required this.today,
  });

  final List<Assessment> items;
  final List<FocusSession> focusSessions;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final days = [
      for (var i = 6; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i),
    ];
    final values = <double>[];
    for (final day in days) {
      final completed = items.where((item) {
        final completedAt = item.completedAt?.toLocal();
        return item.isDone &&
            completedAt != null &&
            dateOnly(completedAt) == day;
      }).length;
      final daySessions = focusSessions
          .where((session) => dateOnly(session.startedAt) == day)
          .toList(growable: false);
      final focusMinutes =
          daySessions.fold<int>(
            0,
            (sum, session) => sum + session.durationSeconds,
          ) /
          60;
      values.add(completed + focusMinutes / 25);
    }
    final maxValue = values.fold<double>(
      0,
      (max, value) => value > max ? value : max,
    );
    final hasActivity = maxValue > 0;
    final weekCompleted = items.where((item) {
      final completedAt = item.completedAt?.toLocal();
      if (!item.isDone || completedAt == null) return false;
      return !dateOnly(completedAt).isBefore(days.first);
    }).length;
    final weekFocus = focusSessions
        .where((session) => !dateOnly(session.startedAt).isBefore(days.first))
        .length;

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hasActivity ? l10n.rhythmFocus(weekFocus) : l10n.rhythmEmptyTitle,
          key: const Key('rhythm-title'),
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          hasActivity
              ? l10n.rhythmWeekDone(weekCompleted)
              : l10n.rhythmEmptyBody,
          key: const Key('rhythm-body'),
          style: context.textTheme.bodySmall?.copyWith(
            color: c.textMuted,
            height: 1.5,
          ),
        ),
      ],
    );

    return BoardCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.rhythmTitle,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.rhythmSubtitle,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              IconTile(
                icon: AppIconsRegular.chartLineUp,
                size: 42,
                foreground: c.accent,
                background: c.surface,
                borderColor: c.heroBorder.withValues(alpha: 0.4),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final chart = _RhythmChart(
                values: hasActivity
                    ? [for (final value in values) value / maxValue]
                    : null,
              );
              if (constraints.maxWidth < 540) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 76, child: chart),
                    const SizedBox(height: 18),
                    copy,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: copy),
                  const SizedBox(width: 28),
                  SizedBox(width: 240, height: 76, child: chart),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RhythmChart extends StatelessWidget {
  const _RhythmChart({required this.values});

  /// Normalized bar heights (0–1), or null to show the idle placeholder.
  final List<double>? values;

  static const _placeholder = <double>[
    0.26,
    0.44,
    0.34,
    0.60,
    0.48,
    0.74,
    0.56,
    0.86,
    0.66,
    0.95,
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bars = values ?? _placeholder;
    final active = values != null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < bars.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: FractionallySizedBox(
              heightFactor: bars[i].clamp(0.08, 1.0),
              alignment: Alignment.bottomCenter,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: active
                      ? c.accent.withValues(
                          alpha: 0.35 + (i / bars.length) * 0.55,
                        )
                      : c.primary.withValues(
                          alpha: 0.18 + (_placeholder.length - 1 - i) * 0.015,
                        ),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
