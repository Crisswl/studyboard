import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/time/date_utils.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/empty_state_panel.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/snackbars.dart';
import '../../../core/widgets/subject_avatar.dart';
import '../../periods/presentation/period_actions.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../../subjects/presentation/subject_actions.dart';
import '../domain/attendance_record.dart';
import 'providers/attendance_providers.dart';

/// Attendance tracker: mark each subject by day and review rates and history.
class AttendancePage extends ConsumerStatefulWidget {
  const AttendancePage({super.key});

  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = dateOnly(DateTime.now());
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: context.l10n.attendanceDate,
      cancelText: context.l10n.cancel,
      confirmText: context.l10n.save,
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDate = dateOnly(picked));
  }

  Future<void> _mark(
    Subject subject,
    AttendanceStatus status,
    AttendanceRecord? existing,
  ) async {
    final l10n = context.l10n;
    final repository = ref.read(attendanceRepositoryProvider);
    try {
      if (existing != null && existing.status == status) {
        await repository.clear(subjectId: subject.id, date: _selectedDate);
        if (!mounted) return;
        showAppSnackBar(context, l10n.attendanceCleared);
      } else {
        await repository.mark(
          subjectId: subject.id,
          date: _selectedDate,
          status: status,
        );
        if (!mounted) return;
        showAppSnackBar(context, l10n.attendanceSaved);
      }
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, l10n.periodActionError, isError: true);
    }
  }

  Future<void> _clearRecord(AttendanceRecord record) async {
    final l10n = context.l10n;
    try {
      await ref
          .read(attendanceRepositoryProvider)
          .clear(subjectId: record.subjectId, date: record.date);
      if (!mounted) return;
      showAppSnackBar(context, l10n.attendanceCleared);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, l10n.periodActionError, isError: true);
    }
  }

  String _rateText(int total, int present) {
    if (total == 0) return '—';
    return ((present / total) * 100).round().toString();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
    final records =
        ref.watch(attendanceProvider).value ?? const <AttendanceRecord>[];
    final subjectById = ref.watch(subjectByIdProvider);
    final today = dateOnly(DateTime.now());

    final selectedRecords = records
        .where((record) => record.date == _selectedDate)
        .toList(growable: false);
    final totalRecords = records.length;
    final presentRecords = records.where((r) => r.countsAsPresent).length;
    final overallPercent = totalRecords == 0
        ? 0
        : ((presentRecords / totalRecords) * 100).round();
    final history = records.take(14).toList(growable: false);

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
                    title: l10n.attendanceTitle,
                    subtitle: l10n.attendanceSubtitle,
                    leading: BoardIconButton(
                      icon: AppIconsRegular.arrowLeft,
                      tooltip: l10n.backTooltip,
                      onPressed: () => context.go('/explore'),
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
                      title: l10n.attendanceNoSubjectsTitle,
                      body: l10n.attendanceNoSubjectsBody,
                      action: FilledButton.icon(
                        onPressed: () => showSubjectForm(context, ref),
                        icon: const Icon(AppIconsRegular.plus, size: 17),
                        label: Text(l10n.subjectNewButton),
                      ),
                    )
                  else ...[
                    BoardCard(
                      radius: 20,
                      padding: const EdgeInsets.all(20),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [c.heroStart, c.heroEnd],
                      ),
                      borderColor: c.heroBorder.withValues(alpha: 0.75),
                      child: Row(
                        children: [
                          IconTile(
                            icon: AppIconsRegular.checkSquare,
                            size: 50,
                            radius: 14,
                            background: c.primary.withValues(alpha: 0.28),
                            foreground: context.isDark ? c.accent : c.primary,
                            borderColor: c.heroBorder.withValues(alpha: 0.6),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.attendanceOverall,
                                  style: context.textTheme.labelMedium
                                      ?.copyWith(
                                        color: context.isDark
                                            ? c.accent
                                            : c.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  totalRecords == 0 ? '—' : '$overallPercent%',
                                  key: const Key('attendance-overall'),
                                  style: context.textTheme.headlineMedium
                                      ?.copyWith(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                ),
                                Text(
                                  l10n.attendanceRecords(totalRecords),
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    BoardCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            key: const Key('attendance-prev-day'),
                            tooltip: l10n.attendancePrevDay,
                            onPressed: () => setState(() {
                              _selectedDate = _selectedDate.subtract(
                                const Duration(days: 1),
                              );
                            }),
                            icon: const Icon(AppIconsRegular.caretLeft),
                          ),
                          Expanded(
                            child: InkWell(
                              key: const Key('attendance-pick-date'),
                              onTap: _pickDate,
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      _selectedDate == today
                                          ? l10n.attendanceToday
                                          : formatFullDate(
                                              context,
                                              _selectedDate,
                                            ),
                                      textAlign: TextAlign.center,
                                      style: context.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    if (_selectedDate == today) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        formatFullDate(context, _selectedDate),
                                        style: context.textTheme.bodySmall
                                            ?.copyWith(color: c.textMuted),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (_selectedDate != today)
                            TextButton(
                              key: const Key('attendance-today'),
                              onPressed: () =>
                                  setState(() => _selectedDate = today),
                              child: Text(l10n.attendanceToday),
                            ),
                          IconButton(
                            key: const Key('attendance-next-day'),
                            tooltip: l10n.attendanceNextDay,
                            onPressed: () => setState(() {
                              _selectedDate = _selectedDate.add(
                                const Duration(days: 1),
                              );
                            }),
                            icon: const Icon(AppIconsRegular.caretRight),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    BoardCard(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          for (var i = 0; i < subjects.length; i++) ...[
                            if (i > 0) Divider(height: 1, color: c.outline),
                            _AttendanceSubjectRow(
                              subject: subjects[i],
                              selected: selectedRecords
                                  .where(
                                    (record) =>
                                        record.subjectId == subjects[i].id,
                                  )
                                  .firstOrNull,
                              rateText: (subject) {
                                final items = records
                                    .where(
                                      (record) =>
                                          record.subjectId == subject.id,
                                    )
                                    .toList(growable: false);
                                return _rateText(
                                  items.length,
                                  items.where((r) => r.countsAsPresent).length,
                                );
                              },
                              onMark: (status, existing) =>
                                  _mark(subjects[i], status, existing),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l10n.attendanceHistory,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (history.isEmpty)
                      BoardCard(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          l10n.attendanceNoHistory,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      )
                    else
                      BoardCard(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            for (var i = 0; i < history.length; i++) ...[
                              if (i > 0) Divider(height: 1, color: c.outline),
                              _HistoryRow(
                                record: history[i],
                                subject: subjectById[history[i].subjectId],
                                onClear: () => _clearRecord(history[i]),
                              ),
                            ],
                          ],
                        ),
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

class _AttendanceSubjectRow extends StatelessWidget {
  const _AttendanceSubjectRow({
    required this.subject,
    required this.selected,
    required this.rateText,
    required this.onMark,
  });

  final Subject subject;
  final AttendanceRecord? selected;
  final String Function(Subject) rateText;
  final void Function(AttendanceStatus, AttendanceRecord?) onMark;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final rate = rateText(subject);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SubjectAvatar(subject: subject, size: 38, radius: 11),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall,
                    ),
                    Text(
                      rate == '—'
                          ? l10n.attendanceNoRecords
                          : l10n.attendanceRate(rate),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final status in AttendanceStatus.values)
                _StatusChip(
                  key: Key('attendance-${subject.id}-${status.dbValue}'),
                  status: status,
                  selected: selected?.status == status,
                  onTap: () => onMark(status, selected),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    super.key,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final AttendanceStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final color = switch (status) {
      AttendanceStatus.present => c.success,
      AttendanceStatus.late => c.warning,
      AttendanceStatus.absent => c.danger,
      AttendanceStatus.excused => c.primaryBright,
    };
    final label = switch (status) {
      AttendanceStatus.present => l10n.attendancePresent,
      AttendanceStatus.late => l10n.attendanceLate,
      AttendanceStatus.absent => l10n.attendanceAbsent,
      AttendanceStatus.excused => l10n.attendanceExcused,
    };
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: context.isDark ? 0.26 : 0.18)
                : c.inputFill,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? color : c.outline,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? color : c.textMuted.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.textTheme.labelSmall?.copyWith(
                  color: selected ? c.text : c.textMuted,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.record,
    required this.subject,
    required this.onClear,
  });

  final AttendanceRecord record;
  final Subject? subject;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final color = switch (record.status) {
      AttendanceStatus.present => c.success,
      AttendanceStatus.late => c.warning,
      AttendanceStatus.absent => c.danger,
      AttendanceStatus.excused => c.primaryBright,
    };
    final label = switch (record.status) {
      AttendanceStatus.present => l10n.attendancePresent,
      AttendanceStatus.late => l10n.attendanceLate,
      AttendanceStatus.absent => l10n.attendanceAbsent,
      AttendanceStatus.excused => l10n.attendanceExcused,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          SubjectDot(color: color, size: 8),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              subject?.name ?? l10n.agendaNoSubject,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            formatMediumDate(context, record.date),
            style: context.textTheme.bodySmall?.copyWith(color: c.textMuted),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: color.withValues(alpha: 0.45)),
            ),
            child: Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            key: Key('attendance-clear-${record.id}'),
            tooltip: l10n.attendanceClear,
            onPressed: onClear,
            visualDensity: VisualDensity.compact,
            icon: Icon(AppIconsRegular.x, size: 15, color: c.textMuted),
          ),
        ],
      ),
    );
  }
}
