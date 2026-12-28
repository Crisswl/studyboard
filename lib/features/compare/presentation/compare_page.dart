import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/empty_state_panel.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../periods/presentation/period_actions.dart';
import '../data/period_comparison_service.dart';
import '../domain/period_comparison.dart';
import 'providers/compare_providers.dart';

/// Compares overall and per-subject averages across every academic period.
class ComparePage extends ConsumerWidget {
  const ComparePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final summaries = ref.watch(periodComparisonProvider);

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
                    title: l10n.compareTitle,
                    subtitle: l10n.compareSubtitle,
                    leading: BoardIconButton(
                      icon: AppIconsRegular.arrowLeft,
                      tooltip: l10n.backTooltip,
                      onPressed: () => context.go('/explore'),
                    ),
                    trailing: OutlinedButton.icon(
                      key: const Key('compare-refresh-button'),
                      onPressed: () => ref.invalidate(periodComparisonProvider),
                      icon: const Icon(
                        AppIconsRegular.arrowClockwise,
                        size: 16,
                      ),
                      label: Text(l10n.compareRefresh),
                    ),
                  ),
                  const SizedBox(height: 24),
                  summaries.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 64),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, stackTrace) => EmptyStatePanel(
                      icon: AppIconsRegular.warningCircle,
                      title: l10n.compareLoadErrorTitle,
                      body: l10n.compareLoadErrorBody,
                      action: FilledButton.icon(
                        onPressed: () =>
                            ref.invalidate(periodComparisonProvider),
                        icon: const Icon(
                          AppIconsRegular.arrowClockwise,
                          size: 17,
                        ),
                        label: Text(l10n.compareRetry),
                      ),
                    ),
                    data: (items) => _CompareBody(summaries: items),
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

class _CompareBody extends ConsumerWidget {
  const _CompareBody({required this.summaries});

  final List<PeriodGradeSummary> summaries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    if (summaries.isEmpty) {
      return EmptyStatePanel(
        icon: AppIconsRegular.graduationCap,
        title: l10n.periodEmptyTitle,
        body: l10n.periodEmptyBody,
        action: FilledButton.icon(
          onPressed: () => showPeriodForm(context, ref),
          icon: const Icon(AppIconsRegular.plus, size: 17),
          label: Text(l10n.periodEmptyAction),
        ),
      );
    }

    final graded = summaries.where((summary) => summary.hasGrades).toList();
    if (graded.isEmpty) {
      return EmptyStatePanel(
        icon: AppIconsRegular.scales,
        title: l10n.compareNoGradesTitle,
        body: l10n.compareNoGradesBody,
        action: FilledButton.icon(
          onPressed: () => context.go('/grades'),
          icon: const Icon(AppIconsRegular.chartLineUp, size: 17),
          label: Text(l10n.compareGoToGrades),
        ),
      );
    }

    final best = PeriodComparisonService.bestSummary(summaries);
    final rows = buildSubjectComparison(summaries);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (graded.length == 1) ...[
          BoardCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(AppIconsRegular.info, size: 18, color: c.primaryBright),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.compareOnePeriodHint,
                    key: const Key('compare-one-period-hint'),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: c.textMuted,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        BoardCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(
                icon: AppIconsRegular.scales,
                title: l10n.compareOverallTitle,
              ),
              const SizedBox(height: 18),
              for (var i = 0; i < summaries.length; i++) ...[
                if (i > 0) const SizedBox(height: 18),
                _PeriodAverageRow(
                  key: Key('compare-period-${summaries[i].period.id}'),
                  summary: summaries[i],
                  isBest:
                      best != null &&
                      best.period.id == summaries[i].period.id &&
                      graded.length > 1,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        BoardCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(
                icon: AppIconsRegular.bookOpen,
                title: l10n.compareSubjectsTitle,
                subtitle: l10n.compareSubjectsSubtitle,
              ),
              const SizedBox(height: 16),
              if (rows.isEmpty)
                Text(
                  l10n.compareNoSubjects,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                  ),
                )
              else
                _SubjectComparisonTable(summaries: summaries, rows: rows),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(icon: icon, size: 40, radius: 11, foreground: c.primaryBright),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PeriodAverageRow extends StatelessWidget {
  const _PeriodAverageRow({
    super.key,
    required this.summary,
    required this.isBest,
  });

  final PeriodGradeSummary summary;
  final bool isBest;

  String _format(double value) => value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final average = summary.overallAverage;
    final period = summary.period;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        period.name,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (period.isActive)
                        _Pill(
                          key: Key('compare-active-${period.id}'),
                          label: l10n.compareActiveBadge,
                          foreground: context.isDark ? c.accent : c.primary,
                          background: context.isDark
                              ? c.primary.withValues(alpha: 0.16)
                              : c.surface,
                          border: c.heroBorder.withValues(alpha: 0.45),
                        ),
                      if (isBest)
                        _Pill(
                          key: Key('compare-best-${period.id}'),
                          label: l10n.compareBestBadge,
                          foreground: c.accent,
                          background: c.primary.withValues(alpha: 0.2),
                          border: c.accent.withValues(alpha: 0.5),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${formatMediumDate(context, period.startDate)} – '
                    '${formatMediumDate(context, period.endDate)}',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  average == null ? '—' : _format(average),
                  key: Key('compare-average-${period.id}'),
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isBest ? c.accent : c.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.gradesGradedItems(summary.gradedCount),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: average == null ? 0 : (average / 100).clamp(0.0, 1.0),
            minHeight: 10,
            backgroundColor: c.outline,
            color: average == null
                ? c.outline
                : (isBest ? c.accent : c.primaryBright),
          ),
        ),
      ],
    );
  }
}

class _SubjectComparisonTable extends StatelessWidget {
  const _SubjectComparisonTable({required this.summaries, required this.rows});

  final List<PeriodGradeSummary> summaries;
  final List<SubjectComparisonRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    const periodWidth = 136.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = math.max(
          constraints.maxWidth,
          220.0 + periodWidth * summaries.length,
        );
        final subjectWidth = tableWidth - periodWidth * summaries.length;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: tableWidth,
            child: Column(
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: subjectWidth,
                      child: Text(
                        l10n.compareSubjectColumn,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: c.textMuted,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    for (final summary in summaries)
                      SizedBox(
                        width: periodWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              summary.period.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: context.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (summary.period.isActive)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  l10n.compareActiveBadge,
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: c.primaryBright,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: c.outline),
                for (final row in rows) ...[
                  _SubjectComparisonRow(
                    key: Key('compare-subject-${row.normalizedName}'),
                    row: row,
                    summaries: summaries,
                    subjectWidth: subjectWidth,
                    periodWidth: periodWidth,
                  ),
                  Divider(height: 1, color: c.outline),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SubjectComparisonRow extends StatelessWidget {
  const _SubjectComparisonRow({
    super.key,
    required this.row,
    required this.summaries,
    required this.subjectWidth,
    required this.periodWidth,
  });

  final SubjectComparisonRow row;
  final List<PeriodGradeSummary> summaries;
  final double subjectWidth;
  final double periodWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final values = row.averageByPeriodId.values.whereType<double>().toList();
    final best = values.isEmpty ? null : values.reduce((a, b) => a > b ? a : b);
    final color = Color(row.color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: subjectWidth,
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    row.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final summary in summaries)
            SizedBox(
              width: periodWidth,
              child: Builder(
                builder: (context) {
                  final average = row.averageByPeriodId[summary.period.id];
                  final isBest =
                      average != null && values.length > 1 && average == best;
                  return Text(
                    average == null ? '—' : average.toStringAsFixed(1),
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: average == null
                          ? c.textMuted
                          : (isBest ? c.accent : c.text),
                      fontWeight: isBest ? FontWeight.w800 : FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    required this.border,
  });

  final String label;
  final Color foreground;
  final Color background;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: context.textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
      ),
    );
  }
}
