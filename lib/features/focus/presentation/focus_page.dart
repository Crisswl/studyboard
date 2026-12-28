import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/time/date_utils.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/snackbars.dart';
import '../../../core/widgets/subject_avatar.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../domain/focus_session.dart';
import 'providers/focus_providers.dart';

enum _FocusMode {
  focus(minutes: 25),
  shortBreak(minutes: 5),
  longBreak(minutes: 15);

  const _FocusMode({required this.minutes});

  final int minutes;

  int get totalSeconds => minutes * 60;
}

/// Pomodoro-style focus timer that records completed focus sessions locally.
class FocusPage extends ConsumerStatefulWidget {
  const FocusPage({super.key});

  @override
  ConsumerState<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends ConsumerState<FocusPage> {
  _FocusMode _mode = _FocusMode.focus;
  late int _remainingSeconds;
  Timer? _timer;
  bool _running = false;
  bool _saving = false;
  bool _completed = false;
  DateTime? _startedAt;
  String _subjectValue = '';

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _mode.totalSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _elapsedSeconds => _mode.totalSeconds - _remainingSeconds;

  void _selectMode(_FocusMode mode) {
    if (_mode == mode && _remainingSeconds == mode.totalSeconds) return;
    _timer?.cancel();
    setState(() {
      _mode = mode;
      _remainingSeconds = mode.totalSeconds;
      _running = false;
      _completed = false;
      _startedAt = null;
    });
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() {
      if (_remainingSeconds <= 0) {
        _remainingSeconds = _mode.totalSeconds;
        _startedAt = DateTime.now();
      } else {
        _startedAt ??= DateTime.now();
      }
      _running = true;
      _completed = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    if (_remainingSeconds > 1) {
      setState(() => _remainingSeconds -= 1);
      return;
    }
    _timer?.cancel();
    setState(() {
      _remainingSeconds = 0;
      _running = false;
      _completed = true;
    });
    if (_mode == _FocusMode.focus) {
      _recordSession(
        _mode.totalSeconds,
        startedAt:
            _startedAt ??
            DateTime.now().subtract(Duration(seconds: _mode.totalSeconds)),
        messageKey: 'complete',
      );
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = _mode.totalSeconds;
      _running = false;
      _completed = false;
      _startedAt = null;
    });
  }

  Future<void> _saveProgress() async {
    final elapsed = _elapsedSeconds;
    if (elapsed <= 0 || _saving) return;
    _timer?.cancel();
    await _recordSession(
      elapsed,
      startedAt:
          _startedAt ?? DateTime.now().subtract(Duration(seconds: elapsed)),
      messageKey: 'progress',
    );
    if (!mounted) return;
    setState(() {
      _remainingSeconds = _mode.totalSeconds;
      _running = false;
      _completed = false;
      _startedAt = null;
    });
  }

  Future<void> _recordSession(
    int seconds, {
    required DateTime startedAt,
    required String messageKey,
  }) async {
    final l10n = context.l10n;
    setState(() => _saving = true);
    try {
      await ref
          .read(focusRepositoryProvider)
          .recordSession(
            startedAt: startedAt,
            endedAt: DateTime.now(),
            durationSeconds: seconds,
            subjectId: _subjectValue.isEmpty ? null : _subjectValue,
          );
      if (!mounted) return;
      showAppSnackBar(
        context,
        messageKey == 'complete'
            ? l10n.focusSessionSaved
            : l10n.focusProgressSaved,
      );
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, l10n.periodActionError, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _formatClock(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final subjects = ref.watch(subjectsProvider).value ?? const [];
    final subjectById = ref.watch(subjectByIdProvider);
    final sessions =
        ref.watch(focusSessionsProvider).value ?? const <FocusSession>[];
    final today = dateOnly(DateTime.now());
    final todaySessions = sessions
        .where((session) => dateOnly(session.startedAt) == today)
        .toList(growable: false);
    final todaySeconds = todaySessions.fold<int>(
      0,
      (sum, session) => sum + session.durationSeconds,
    );
    final todayMinutes = (todaySeconds / 60).round();
    final recent = sessions.take(8).toList(growable: false);
    final elapsed = _elapsedSeconds;
    final progress = _mode.totalSeconds == 0
        ? 0.0
        : (elapsed / _mode.totalSeconds).clamp(0.0, 1.0);
    final isFocus = _mode == _FocusMode.focus;
    final modeColor = isFocus ? c.accent : c.success;
    final modeIcon = switch (_mode) {
      _FocusMode.focus => AppIconsRegular.timer,
      _FocusMode.shortBreak => AppIconsRegular.coffee,
      _FocusMode.longBreak => AppIconsRegular.hourglassMedium,
    };
    final modeLabel = switch (_mode) {
      _FocusMode.focus => l10n.focusModeFocus,
      _FocusMode.shortBreak => l10n.focusModeShort,
      _FocusMode.longBreak => l10n.focusModeLong,
    };
    final canSave = isFocus && !_running && elapsed > 0 && !_saving;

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
                    title: l10n.focusTitle,
                    subtitle: l10n.focusSubtitle,
                    leading: BoardIconButton(
                      icon: AppIconsRegular.arrowLeft,
                      tooltip: l10n.backTooltip,
                      onPressed: () => context.go('/explore'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, layout) {
                      final timer = _buildTimerCard(
                        context,
                        modeColor: modeColor,
                        modeIcon: modeIcon,
                        modeLabel: modeLabel,
                        progress: progress,
                        elapsed: elapsed,
                        isFocus: isFocus,
                        canSave: canSave,
                        subjects: subjects,
                      );
                      final side = _buildSideColumn(
                        context,
                        todayMinutes: todayMinutes,
                        todayCount: todaySessions.length,
                        recent: recent,
                        subjectById: subjectById,
                      );
                      if (layout.maxWidth < 820) {
                        return Column(
                          children: [timer, const SizedBox(height: 18), side],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: timer),
                          const SizedBox(width: 18),
                          Expanded(flex: 5, child: side),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTimerCard(
    BuildContext context, {
    required Color modeColor,
    required IconData modeIcon,
    required String modeLabel,
    required double progress,
    required int elapsed,
    required bool isFocus,
    required bool canSave,
    required List<Subject> subjects,
  }) {
    final c = context.colors;
    final l10n = context.l10n;
    final running = _running;
    final toggleLabel = running
        ? l10n.focusPause
        : (_startedAt != null && _remainingSeconds < _mode.totalSeconds)
        ? l10n.focusResume
        : l10n.focusStart;

    return BoardCard(
      radius: 20,
      padding: const EdgeInsets.all(22),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [c.heroStart, c.heroEnd],
      ),
      borderColor: c.heroBorder.withValues(alpha: 0.75),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoicePill(
                key: const Key('focus-mode-focus'),
                label: l10n.focusModeFocus,
                selected: _mode == _FocusMode.focus,
                onTap: () => _selectMode(_FocusMode.focus),
              ),
              ChoicePill(
                key: const Key('focus-mode-short'),
                label: l10n.focusModeShort,
                selected: _mode == _FocusMode.shortBreak,
                onTap: () => _selectMode(_FocusMode.shortBreak),
              ),
              ChoicePill(
                key: const Key('focus-mode-long'),
                label: l10n.focusModeLong,
                selected: _mode == _FocusMode.longBreak,
                onTap: () => _selectMode(_FocusMode.longBreak),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Center(
            child: SizedBox(
              width: 224,
              height: 224,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 10,
                      strokeCap: StrokeCap.round,
                      backgroundColor: c.outline.withValues(alpha: 0.6),
                      color: modeColor,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(modeIcon, size: 22, color: modeColor),
                      const SizedBox(height: 6),
                      Text(
                        modeLabel.toUpperCase(),
                        style: context.textTheme.labelSmall?.copyWith(
                          color: modeColor,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          fontSize: 10.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatClock(_remainingSeconds),
                        key: const Key('focus-clock'),
                        style: context.textTheme.headlineLarge?.copyWith(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_completed && isFocus) ...[
            const SizedBox(height: 16),
            Center(
              child: Text(
                '${l10n.focusCompletedTitle} ${l10n.focusCompletedBody}',
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: c.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          if (subjects.isNotEmpty) ...[
            DropdownButtonFormField<String>(
              key: const Key('focus-subject-field'),
              initialValue: _subjectValue,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.focusSubject,
                prefixIcon: Icon(
                  AppIconsRegular.bookOpen,
                  size: 19,
                  color: c.textMuted,
                ),
              ),
              items: [
                DropdownMenuItem<String>(
                  value: '',
                  child: Text(l10n.focusNoSubject),
                ),
                for (final subject in subjects)
                  DropdownMenuItem<String>(
                    value: subject.id,
                    child: Text(
                      subject.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: running
                  ? null
                  : (value) => setState(() => _subjectValue = value ?? ''),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: const Key('focus-toggle-button'),
                  onPressed: _saving ? null : _toggle,
                  icon: Icon(
                    running ? AppIconsRegular.pause : AppIconsRegular.play,
                    size: 18,
                  ),
                  label: Text(toggleLabel),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                key: const Key('focus-reset-button'),
                onPressed: _saving ? null : _reset,
                icon: const Icon(
                  AppIconsRegular.arrowCounterClockwise,
                  size: 17,
                ),
                label: Text(l10n.focusReset),
              ),
            ],
          ),
          if (canSave) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('focus-save-button'),
              onPressed: _saveProgress,
              icon: const Icon(AppIconsRegular.check, size: 17),
              label: Text(l10n.focusSaveProgress),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(AppIconsRegular.info, size: 15, color: c.textMuted),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  isFocus ? l10n.focusHint : l10n.focusBreakHint,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSideColumn(
    BuildContext context, {
    required int todayMinutes,
    required int todayCount,
    required List<FocusSession> recent,
    required Map<String, Subject> subjectById,
  }) {
    final c = context.colors;
    final l10n = context.l10n;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: BoardCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.focusMinutesToday,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ),
                        Icon(
                          AppIconsRegular.timer,
                          size: 17,
                          color: c.primaryBright,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$todayMinutes',
                      key: const Key('focus-today-minutes'),
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      l10n.focusMinutesShort(todayMinutes),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BoardCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.focusSessionsCount,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ),
                        Icon(
                          AppIconsRegular.checkCircle,
                          size: 17,
                          color: c.primaryBright,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$todayCount',
                      key: const Key('focus-today-sessions'),
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      l10n.attendanceToday,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        BoardCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconTile(
                    icon: AppIconsRegular.hourglassMedium,
                    size: 38,
                    radius: 11,
                    foreground: c.accent,
                    background: c.surface,
                    borderColor: c.heroBorder.withValues(alpha: 0.4),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      l10n.focusHistory,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (recent.isEmpty)
                Text(
                  l10n.focusHistoryEmpty,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                  ),
                )
              else
                for (var i = 0; i < recent.length; i++) ...[
                  if (i > 0) Divider(height: 18, color: c.outline),
                  _SessionRow(
                    session: recent[i],
                    subjectName:
                        subjectById[recent[i].subjectId]?.name ??
                        l10n.focusNoSubject,
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, required this.subjectName});

  final FocusSession session;
  final String subjectName;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final local = session.startedAt;
    return Row(
      children: [
        SubjectDot(color: c.success, size: 8),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subjectName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${formatMediumDate(context, local)} · '
                '${formatTimeOfDayValue(context, TimeOfDay.fromDateTime(local))}',
                style: context.textTheme.bodySmall?.copyWith(
                  color: c.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          l10n.focusMinutesShort(session.durationMinutes),
          style: context.textTheme.labelMedium?.copyWith(
            color: c.accent,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
