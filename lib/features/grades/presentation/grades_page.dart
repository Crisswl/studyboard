import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/empty_state_panel.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/subject_avatar.dart';
import '../../assessments/domain/assessment.dart';
import '../../assessments/presentation/providers/assessment_providers.dart';
import '../../periods/presentation/period_actions.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../../subjects/presentation/subject_actions.dart';
import '../domain/grade_math.dart';

/// Weighted averages per subject, overall average, and a quick calculator.
class GradesPage extends ConsumerStatefulWidget {
  const GradesPage({super.key});

  @override
  ConsumerState<GradesPage> createState() => _GradesPageState();
}

class _CalcRow {
  _CalcRow({String score = '', String max = '100', String weight = '1'})
    : score = TextEditingController(text: score),
      max = TextEditingController(text: max),
      weight = TextEditingController(text: weight);

  final TextEditingController score;
  final TextEditingController max;
  final TextEditingController weight;

  void dispose() {
    score.dispose();
    max.dispose();
    weight.dispose();
  }
}

class _GradesPageState extends ConsumerState<GradesPage> {
  final List<_CalcRow> _rows = [_CalcRow()];

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  double? _parse(String text) {
    final normalized = text.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  double? _calcAverage() {
    var weighted = 0.0;
    var totalWeight = 0.0;
    for (final row in _rows) {
      final score = _parse(row.score.text);
      final max = _parse(row.max.text);
      final weight = _parse(row.weight.text);
      if (score == null || max == null || max <= 0 || score < 0) continue;
      final w = (weight == null || weight <= 0) ? 1.0 : weight;
      weighted += (score / max) * 100 * w;
      totalWeight += w;
    }
    if (totalWeight <= 0) return null;
    return weighted / totalWeight;
  }

  String _formatAverage(double value) => value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
    final assessments =
        ref.watch(assessmentsProvider).value ?? const <Assessment>[];
    final calculatorAverage = _calcAverage();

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
                    title: l10n.gradesTitle,
                    subtitle: l10n.gradesSubtitle,
                    leading: BoardIconButton(
                      icon: AppIconsRegular.arrowLeft,
                      tooltip: l10n.backTooltip,
                      onPressed: () => context.go('/explore'),
                    ),
                    trailing: OutlinedButton.icon(
                      key: const Key('grades-compare-button'),
                      onPressed: () => context.go('/compare'),
                      icon: const Icon(AppIconsRegular.scales, size: 17),
                      label: Text(l10n.gradesCompareButton),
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
                  else ...[
                    _buildAverages(context, subjects, assessments),
                    const SizedBox(height: 24),
                    _buildCalculator(context, calculatorAverage),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAverages(
    BuildContext context,
    List<Subject> subjects,
    List<Assessment> assessments,
  ) {
    final c = context.colors;
    final l10n = context.l10n;
    final rows = <({Subject subject, double? average, int graded})>[];
    for (final subject in subjects) {
      final items = assessments.where((item) => item.subjectId == subject.id);
      rows.add((
        subject: subject,
        average: weightedAverage(items),
        graded: items.where((item) => item.hasGrade).length,
      ));
    }
    final overall = overallAverage(rows.map((row) => row.average));
    final gradedTotal = rows.fold<int>(0, (sum, row) => sum + row.graded);

    final header = BoardCard(
      radius: 20,
      padding: const EdgeInsets.all(22),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [c.heroStart, c.heroEnd],
      ),
      borderColor: c.heroBorder.withValues(alpha: 0.75),
      child: Row(
        children: [
          IconTile(
            icon: AppIconsRegular.chartLineUp,
            size: 52,
            radius: 14,
            background: c.primary.withValues(alpha: 0.28),
            foreground: context.isDark ? c.accent : c.primary,
            borderColor: c.heroBorder.withValues(alpha: 0.6),
            iconSize: 25,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.gradesOverall,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.isDark ? c.accent : c.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  overall == null ? '—' : _formatAverage(overall),
                  style: context.textTheme.headlineLarge?.copyWith(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.gradesGradedItems(gradedTotal),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (overall != null)
            SizedBox(
              width: 92,
              height: 92,
              child: CircularProgressIndicator(
                value: (overall / 100).clamp(0.0, 1.0),
                strokeWidth: 8,
                backgroundColor: c.outline,
                color: c.accent,
              ),
            ),
        ],
      ),
    );

    if (overall == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          const SizedBox(height: 16),
          EmptyStatePanel(
            icon: AppIconsRegular.chartLineUp,
            title: l10n.gradesNoGradesTitle,
            body: l10n.gradesNoGradesBody,
            compact: true,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: 24),
        Text(
          l10n.gradesPerSubject,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, grid) {
            final columns = grid.maxWidth >= 760 ? 2 : 1;
            const spacing = 14.0;
            final width = (grid.maxWidth - spacing * (columns - 1)) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final row in rows)
                  SizedBox(
                    width: width,
                    child: _SubjectGradeCard(
                      subject: row.subject,
                      average: row.average,
                      graded: row.graded,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildCalculator(BuildContext context, double? average) {
    final c = context.colors;
    final l10n = context.l10n;
    return BoardCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                icon: AppIconsRegular.calculator,
                size: 42,
                foreground: c.accent,
                background: c.surface,
                borderColor: c.heroBorder.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.gradesCalculatorTitle,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.gradesCalculatorSubtitle,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < _rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    key: Key('grade-calc-score-$i'),
                    controller: _rows[i].score,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.gradesScore,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: Key('grade-calc-max-$i'),
                    controller: _rows[i].max,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.gradesMax,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: Key('grade-calc-weight-$i'),
                    controller: _rows[i].weight,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.gradesWeightLabel,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  key: Key('grade-calc-remove-$i'),
                  tooltip: l10n.gradesRemoveComponent,
                  onPressed: _rows.length == 1
                      ? null
                      : () => setState(() => _rows.removeAt(i).dispose()),
                  icon: Icon(AppIconsRegular.x, size: 20, color: c.textMuted),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                key: const Key('grade-calc-add'),
                onPressed: () => setState(() => _rows.add(_CalcRow())),
                icon: const Icon(AppIconsRegular.plus, size: 16),
                label: Text(l10n.gradesAddComponent),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: c.inputFill,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${l10n.gradesResult}: ',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                    Text(
                      average == null ? '—' : _formatAverage(average),
                      key: const Key('grade-calc-result'),
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: average == null ? c.textMuted : c.accent,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (average == null) ...[
            const SizedBox(height: 8),
            Text(
              l10n.gradesNoResult,
              style: context.textTheme.bodySmall?.copyWith(color: c.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubjectGradeCard extends StatelessWidget {
  const _SubjectGradeCard({
    required this.subject,
    required this.average,
    required this.graded,
  });

  final Subject subject;
  final double? average;
  final int graded;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final color = Color(subject.color);
    return BoardCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SubjectAvatar(subject: subject, size: 42, radius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.gradesGradedItems(graded),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                average == null ? '—' : average!.toStringAsFixed(1),
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: average == null ? 0 : (average! / 100).clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: c.outline,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
