import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/date_time_fields.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/sheet_container.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../../subjects/presentation/subject_actions.dart';
import '../domain/assessment.dart';
import '../domain/assessment_repository.dart';
import 'providers/assessment_providers.dart';

/// Modal form to create or edit a task or exam. Pops with `true` on save.
class AssessmentFormSheet extends ConsumerStatefulWidget {
  const AssessmentFormSheet({super.key, this.assessment, this.initialKind});

  final Assessment? assessment;

  /// Used when creating a new item so the kind pill starts selected.
  final AssessmentKind? initialKind;

  @override
  ConsumerState<AssessmentFormSheet> createState() =>
      _AssessmentFormSheetState();
}

class _AssessmentFormSheetState extends ConsumerState<AssessmentFormSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late final TextEditingController _scoreController;
  late final TextEditingController _maxScoreController;
  late final TextEditingController _weightController;
  late AssessmentKind _kind;
  String? _subjectId;
  late DateTime _dueDate;
  late TimeOfDay _dueTime;
  late bool _isAllDay;
  late AssessmentPriority _priority;
  int? _remindOffset;
  bool _saving = false;
  String? _titleError;
  String? _submitError;

  bool get _isEditing => widget.assessment != null;

  @override
  void initState() {
    super.initState();
    final item = widget.assessment;
    final subjects = ref.read(subjectsProvider).value ?? const [];
    _titleController = TextEditingController(text: item?.title ?? '');
    _notesController = TextEditingController(text: item?.description ?? '');
    _scoreController = TextEditingController(
      text: item?.score == null ? '' : _trimNumber(item!.score!),
    );
    _maxScoreController = TextEditingController(
      text: _trimNumber(item?.maxScore ?? 100),
    );
    _weightController = TextEditingController(
      text: _trimNumber(item?.weight ?? 1),
    );
    _kind = item?.kind ?? widget.initialKind ?? AssessmentKind.task;
    _subjectId =
        item?.subjectId ?? (subjects.isEmpty ? null : subjects.first.id);
    final now = DateTime.now();
    if (item == null) {
      _dueDate = DateTime(now.year, now.month, now.day);
      _dueTime = const TimeOfDay(hour: 23, minute: 59);
      _isAllDay = false;
      _priority = AssessmentPriority.medium;
      _remindOffset = -1440;
    } else {
      final local = item.localDate;
      _dueDate = local;
      final time = item.isAllDay ? now : item.dueAt.toLocal();
      _dueTime = TimeOfDay(hour: time.hour, minute: time.minute);
      _isAllDay = item.isAllDay;
      _priority = item.priority;
      final reminders = ref.read(remindersProvider).value ?? const [];
      for (final reminder in reminders) {
        if (reminder.assessmentId == item.id) {
          _remindOffset = reminder.offsetMinutes;
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _scoreController.dispose();
    _maxScoreController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  String _trimNumber(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toString();
  }

  double? _parseNumber(String text) {
    final normalized = text.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  Future<void> _pickDate() async {
    final l10n = context.l10n;
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: l10n.assessmentDueDate,
      cancelText: l10n.cancel,
      confirmText: l10n.save,
    );
    if (picked == null || !mounted) return;
    setState(() => _dueDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime,
      helpText: context.l10n.assessmentDueTime,
      cancelText: context.l10n.cancel,
      confirmText: context.l10n.save,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() => _dueTime = picked);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = l10n.assessmentTitleRequired);
      return;
    }
    if (title.length > 160) {
      setState(() => _titleError = l10n.assessmentTitleTooLong);
      return;
    }
    final subjectId = _subjectId;
    if (subjectId == null) {
      setState(() => _submitError = l10n.assessmentSubjectMissing);
      return;
    }
    final score = _parseNumber(_scoreController.text);
    final maxScore = _parseNumber(_maxScoreController.text) ?? 100;
    final weight = _parseNumber(_weightController.text) ?? 1;
    if (_scoreController.text.trim().isNotEmpty && score == null) {
      setState(() => _submitError = l10n.assessmentInvalidGrade);
      return;
    }
    if (maxScore <= 0 || weight <= 0 || (score != null && score < 0)) {
      setState(() => _submitError = l10n.assessmentInvalidGrade);
      return;
    }

    final dueAt = _isAllDay
        ? DateTime.utc(_dueDate.year, _dueDate.month, _dueDate.day)
        : DateTime(
            _dueDate.year,
            _dueDate.month,
            _dueDate.day,
            _dueTime.hour,
            _dueTime.minute,
          ).toUtc();

    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _submitError = null;
    });
    final repository = ref.read(assessmentRepositoryProvider);
    try {
      if (_isEditing) {
        await repository.updateAssessment(
          id: widget.assessment!.id,
          subjectId: subjectId,
          kind: _kind,
          title: title,
          dueAt: dueAt,
          isAllDay: _isAllDay,
          priority: _priority,
          description: _notesController.text,
          score: score,
          maxScore: maxScore,
          weight: weight,
          remindOffsetMinutes: _remindOffset,
        );
      } else {
        await repository.createAssessment(
          subjectId: subjectId,
          kind: _kind,
          title: title,
          dueAt: dueAt,
          isAllDay: _isAllDay,
          priority: _priority,
          description: _notesController.text,
          score: score,
          maxScore: maxScore,
          weight: weight,
          remindOffsetMinutes: _remindOffset,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AssessmentValidationException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        switch (error.error) {
          case AssessmentValidationError.emptyTitle:
            _titleError = l10n.assessmentTitleRequired;
          case AssessmentValidationError.titleTooLong:
            _titleError = l10n.assessmentTitleTooLong;
          case AssessmentValidationError.subjectMissing:
            _submitError = l10n.assessmentSubjectMissing;
          case AssessmentValidationError.invalidGrade:
            _submitError = l10n.assessmentInvalidGrade;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submitError = l10n.genericError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final subjects = ref.watch(subjectsProvider).value ?? const [];
    final titleText = _isEditing
        ? l10n.assessmentFormEditTitle
        : _kind == AssessmentKind.exam
        ? l10n.assessmentFormCreateExamTitle
        : l10n.assessmentFormCreateTaskTitle;

    return SheetContainer(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titleText, style: context.textTheme.headlineSmall),
                    const SizedBox(height: 6),
                    Text(
                      _isEditing
                          ? l10n.assessmentFormEditSubtitle
                          : l10n.assessmentFormCreateSubtitle,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              BoardIconButton(
                icon: AppIconsRegular.x,
                tooltip: l10n.close,
                size: 36,
                iconSize: 16,
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (subjects.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.inputFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.classNoSubjects,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      showSubjectForm(context, ref);
                    },
                    icon: const Icon(AppIconsRegular.plus, size: 16),
                    label: Text(l10n.subjectNewButton),
                  ),
                ],
              ),
            )
          else ...[
            Text(l10n.assessmentKind, style: context.textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoicePill(
                  key: const Key('assessment-kind-task'),
                  label: l10n.kindTask,
                  selected: _kind == AssessmentKind.task,
                  onTap: _saving
                      ? () {}
                      : () => setState(() => _kind = AssessmentKind.task),
                ),
                ChoicePill(
                  key: const Key('assessment-kind-exam'),
                  label: l10n.kindExam,
                  selected: _kind == AssessmentKind.exam,
                  onTap: _saving
                      ? () {}
                      : () => setState(() => _kind = AssessmentKind.exam),
                ),
                ChoicePill(
                  key: const Key('assessment-kind-other'),
                  label: l10n.kindOther,
                  selected: _kind == AssessmentKind.other,
                  onTap: _saving
                      ? () {}
                      : () => setState(() => _kind = AssessmentKind.other),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.assessmentTitle, style: context.textTheme.labelLarge),
            const SizedBox(height: 8),
            TextField(
              key: const Key('assessment-title-field'),
              controller: _titleController,
              enabled: !_saving,
              autofocus: !_isEditing,
              maxLength: 160,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_titleError != null) setState(() => _titleError = null);
              },
              decoration: InputDecoration(
                hintText: l10n.assessmentTitleHint,
                errorText: _titleError,
                counterText: '',
                prefixIcon: Icon(
                  AppIconsRegular.pencilSimple,
                  size: 19,
                  color: c.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.assessmentSubject, style: context.textTheme.labelLarge),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: const Key('assessment-subject-field'),
              initialValue: _subjectId,
              isExpanded: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(AppIconsRegular.bookOpen, size: 19),
              ),
              hint: Text(l10n.assessmentSubject),
              items: [
                for (final subject in subjects)
                  DropdownMenuItem(
                    value: subject.id,
                    child: Text(
                      subject.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _subjectId = value),
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final date = AppDateField(
                  key: const Key('assessment-due-date-field'),
                  label: l10n.assessmentDueDate,
                  date: _dueDate,
                  onTap: _saving ? null : _pickDate,
                );
                final time = AppTimeField(
                  key: const Key('assessment-due-time-field'),
                  label: l10n.assessmentDueTime,
                  time: _dueTime,
                  enabled: !_isAllDay,
                  onTap: _saving ? null : _pickTime,
                );
                if (constraints.maxWidth < 420) {
                  return Column(
                    children: [date, const SizedBox(height: 14), time],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: date),
                    const SizedBox(width: 12),
                    Expanded(child: time),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
              decoration: BoxDecoration(
                color: c.inputFill,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.outline),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.assessmentAllDay,
                      style: context.textTheme.bodyMedium,
                    ),
                  ),
                  Switch(
                    key: const Key('assessment-all-day-switch'),
                    value: _isAllDay,
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _isAllDay = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.assessmentPriority, style: context.textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final priority in AssessmentPriority.values)
                  ChoicePill(
                    key: Key('assessment-priority-${priority.dbValue}'),
                    label: switch (priority) {
                      AssessmentPriority.none => l10n.priorityNone,
                      AssessmentPriority.low => l10n.priorityLow,
                      AssessmentPriority.medium => l10n.priorityMedium,
                      AssessmentPriority.high => l10n.priorityHigh,
                    },
                    selected: _priority == priority,
                    onTap: _saving
                        ? () {}
                        : () => setState(() => _priority = priority),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.assessmentReminder, style: context.textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoicePill(
                  key: const Key('assessment-reminder-none'),
                  label: l10n.reminderNone,
                  selected: _remindOffset == null,
                  onTap: _saving
                      ? () {}
                      : () => setState(() => _remindOffset = null),
                ),
                ChoicePill(
                  key: const Key('assessment-reminder-hour'),
                  label: l10n.reminderOneHour,
                  selected: _remindOffset == -60,
                  onTap: _saving
                      ? () {}
                      : () => setState(() => _remindOffset = -60),
                ),
                ChoicePill(
                  key: const Key('assessment-reminder-day'),
                  label: l10n.reminderOneDay,
                  selected: _remindOffset == -1440,
                  onTap: _saving
                      ? () {}
                      : () => setState(() => _remindOffset = -1440),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.assessmentGrade, style: context.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              l10n.assessmentGradeHint,
              style: context.textTheme.bodySmall?.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('assessment-score-field'),
                    controller: _scoreController,
                    enabled: !_saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.assessmentScore,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('assessment-max-field'),
                    controller: _maxScoreController,
                    enabled: !_saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.assessmentMaxScore,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('assessment-weight-field'),
                    controller: _weightController,
                    enabled: !_saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.assessmentWeight,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.assessmentNotes, style: context.textTheme.labelLarge),
            const SizedBox(height: 8),
            TextField(
              key: const Key('assessment-notes-field'),
              controller: _notesController,
              enabled: !_saving,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              minLines: 2,
              decoration: InputDecoration(hintText: l10n.assessmentNotesHint),
            ),
          ],
          if (_submitError != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.dangerSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.dangerBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    AppIconsRegular.warningCircle,
                    size: 18,
                    color: c.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _submitError!,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.danger,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 26),
          Row(
            children: [
              TextButton(
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
              const Spacer(),
              FilledButton(
                key: const Key('assessment-save-button'),
                onPressed: _saving || subjects.isEmpty ? null : _save,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_saving) ...[
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 10),
                    ] else ...[
                      const Icon(AppIconsRegular.check, size: 17),
                      const SizedBox(width: 8),
                    ],
                    Text(l10n.save),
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
