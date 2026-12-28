import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/date_time_fields.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/sheet_container.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/domain/subject_repository.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../../subjects/presentation/subject_palette.dart';
import '../domain/class_block.dart';
import '../domain/schedule_repository.dart';
import 'providers/schedule_providers.dart';

/// Modal form to create or edit a weekly class block.
class ClassFormSheet extends ConsumerStatefulWidget {
  const ClassFormSheet({super.key, this.block});

  final ClassBlock? block;

  @override
  ConsumerState<ClassFormSheet> createState() => _ClassFormSheetState();
}

class _ClassFormSheetState extends ConsumerState<ClassFormSheet> {
  late final TextEditingController _subjectController;
  late final TextEditingController _roomController;
  String? _subjectId;
  String? _subjectError;
  late final Set<int> _weekdays;
  late TimeOfDay _start;
  late TimeOfDay _end;
  bool _saving = false;
  String? _submitError;

  bool get _isEditing => widget.block != null;

  @override
  void initState() {
    super.initState();
    final block = widget.block;
    final subjects = ref.read(subjectsProvider).value ?? const <Subject>[];
    Subject? selected;
    if (block != null) {
      for (final subject in subjects) {
        if (subject.id == block.subjectId) {
          selected = subject;
          break;
        }
      }
    }
    _subjectController = TextEditingController(text: selected?.name ?? '');
    _roomController = TextEditingController(text: block?.room ?? '');
    _subjectId = selected?.id;
    if (block != null && selected == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _subjectController.text.isNotEmpty) return;
        final current = ref.read(subjectsProvider).value ?? const <Subject>[];
        for (final subject in current) {
          if (subject.id == block.subjectId) {
            setState(() {
              _subjectController.text = subject.name;
              _subjectId = subject.id;
            });
            break;
          }
        }
      });
    }
    _weekdays = block == null ? <int>{} : {block.weekday};
    _start = block == null
        ? const TimeOfDay(hour: 8, minute: 0)
        : TimeOfDay(
            hour: block.startMinute ~/ 60,
            minute: block.startMinute % 60,
          );
    _end = block == null
        ? const TimeOfDay(hour: 9, minute: 30)
        : TimeOfDay(hour: block.endMinute ~/ 60, minute: block.endMinute % 60);
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  Subject? _matchSubject(List<Subject> subjects, String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final subject in subjects) {
      if (subject.name.trim().toLowerCase() == normalized) return subject;
    }
    return null;
  }

  void _selectSubject(Subject subject) {
    setState(() {
      _subjectController.text = subject.name;
      _subjectId = subject.id;
      _subjectError = null;
    });
  }

  void _toggleWeekday(int day) {
    setState(() {
      _submitError = null;
      if (_isEditing) {
        _weekdays
          ..clear()
          ..add(day);
      } else if (!_weekdays.remove(day)) {
        _weekdays.add(day);
      }
    });
  }

  bool _willCreateSubject(List<Subject> subjects) {
    final typed = _subjectController.text.trim();
    if (typed.isEmpty || typed.length > 120) return false;
    return _matchSubject(subjects, typed) == null;
  }

  Future<void> _cleanupSubject(String id) async {
    try {
      await ref.read(subjectRepositoryProvider).deleteSubject(id);
    } catch (_) {
      // Best-effort cleanup: the class failed to save anyway.
    }
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
      helpText: isStart
          ? context.l10n.classStartTime
          : context.l10n.classEndTime,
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
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final typedName = _subjectController.text.trim();
    if (typedName.isEmpty) {
      setState(() {
        _subjectError = l10n.classSubjectMissing;
        _submitError = null;
      });
      return;
    }
    if (typedName.length > 120) {
      setState(() {
        _subjectError = l10n.subjectNameTooLong;
        _submitError = null;
      });
      return;
    }
    final selectedDays = _weekdays.toList()..sort();
    if (selectedDays.isEmpty) {
      setState(() {
        _subjectError = null;
        _submitError = l10n.classWeekdayMissing;
      });
      return;
    }
    final startMinute = _start.hour * 60 + _start.minute;
    final endMinute = _end.hour * 60 + _end.minute;
    if (endMinute <= startMinute) {
      setState(() => _submitError = l10n.classInvalidTime);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _subjectError = null;
      _submitError = null;
    });

    final subjects = ref.read(subjectsProvider).value ?? const <Subject>[];
    final existing = _matchSubject(subjects, typedName);
    final active = ref.read(activePeriodProvider).value;
    String? periodId = existing?.periodId;
    if (periodId == null && widget.block != null) {
      for (final subject in subjects) {
        if (subject.id == widget.block!.subjectId) {
          periodId = subject.periodId;
          break;
        }
      }
    }
    periodId ??= active?.id;
    if (periodId == null) {
      setState(() {
        _saving = false;
        _submitError = l10n.subjectNoPeriod;
      });
      return;
    }

    final subjectRepository = ref.read(subjectRepositoryProvider);
    String? createdSubjectId;
    try {
      var subjectId = existing?.id;
      if (subjectId == null) {
        createdSubjectId = await subjectRepository.createSubject(
          periodId: periodId,
          name: typedName,
          color: subjectPalette[subjects.length % subjectPalette.length],
        );
        subjectId = createdSubjectId;
      }
      final repository = ref.read(scheduleRepositoryProvider);
      if (_isEditing) {
        await repository.updateBlock(
          id: widget.block!.id,
          subjectId: subjectId,
          weekday: selectedDays.first,
          startMinute: startMinute,
          endMinute: endMinute,
          room: _roomController.text,
        );
      } else {
        await repository.createBlocks(
          subjectId: subjectId,
          weekdays: selectedDays,
          startMinute: startMinute,
          endMinute: endMinute,
          room: _roomController.text,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on SubjectValidationException catch (error) {
      if (createdSubjectId != null) {
        await _cleanupSubject(createdSubjectId);
      }
      if (!mounted) return;
      setState(() {
        _saving = false;
        _subjectError = switch (error.error) {
          SubjectValidationError.emptyName => l10n.classSubjectMissing,
          SubjectValidationError.nameTooLong => l10n.subjectNameTooLong,
          SubjectValidationError.duplicateName => l10n.subjectNameDuplicate,
        };
      });
    } on ClassBlockValidationException catch (error) {
      if (createdSubjectId != null) {
        await _cleanupSubject(createdSubjectId);
      }
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submitError = switch (error.error) {
          ClassBlockValidationError.invalidTime => l10n.classInvalidTime,
          ClassBlockValidationError.overlap =>
            error.conflictingWeekdays.isEmpty
                ? l10n.classOverlap
                : l10n.classOverlapOnDays(
                    error.conflictingWeekdays
                        .map((day) => weekdayLongLabel(context, day))
                        .join(', '),
                  ),
          ClassBlockValidationError.subjectMissing => l10n.classSubjectMissing,
        };
      });
    } catch (_) {
      if (createdSubjectId != null) {
        await _cleanupSubject(createdSubjectId);
      }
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
                    Text(
                      _isEditing
                          ? l10n.classFormEditTitle
                          : l10n.classFormCreateTitle,
                      style: context.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isEditing
                          ? l10n.classFormEditSubtitle
                          : l10n.classFormCreateSubtitle,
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
          const SizedBox(height: 24),
          Text(l10n.classSubject, style: context.textTheme.labelLarge),
          const SizedBox(height: 8),
          TextField(
            key: const Key('class-subject-field'),
            controller: _subjectController,
            enabled: !_saving,
            maxLength: 120,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: (value) {
              final match = _matchSubject(subjects, value);
              setState(() {
                _subjectId = match?.id;
                if (_subjectError != null) _subjectError = null;
              });
            },
            decoration: InputDecoration(
              hintText: l10n.classSubjectHint,
              errorText: _subjectError,
              counterText: '',
              prefixIcon: Icon(
                AppIconsRegular.bookOpen,
                size: 19,
                color: c.textMuted,
              ),
            ),
          ),
          if (subjects.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              l10n.classSubjectExisting,
              style: context.textTheme.bodySmall?.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final subject in subjects)
                  ChoicePill(
                    key: Key('class-subject-option-${subject.id}'),
                    label: subject.name,
                    selected: _subjectId == subject.id,
                    onTap: _saving ? () {} : () => _selectSubject(subject),
                  ),
              ],
            ),
          ],
          if (_willCreateSubject(subjects)) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(AppIconsRegular.plus, size: 14, color: c.primaryBright),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.classSubjectCreateHint(_subjectController.text.trim()),
                    key: const Key('class-subject-create-hint'),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: c.primaryBright,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          Text(
            _isEditing ? l10n.classWeekday : l10n.classWeekdays,
            style: context.textTheme.labelLarge,
          ),
          if (!_isEditing) ...[
            const SizedBox(height: 4),
            Text(
              l10n.classWeekdaysHint,
              style: context.textTheme.bodySmall?.copyWith(color: c.textMuted),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var day = 1; day <= 7; day++)
                ChoicePill(
                  key: Key('class-weekday-$day'),
                  label: weekdayLabel(context, day),
                  selected: _weekdays.contains(day),
                  onTap: _saving ? () {} : () => _toggleWeekday(day),
                ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final start = AppTimeField(
                key: const Key('class-start-field'),
                label: l10n.classStartTime,
                time: _start,
                onTap: _saving ? null : () => _pickTime(isStart: true),
              );
              final end = AppTimeField(
                key: const Key('class-end-field'),
                label: l10n.classEndTime,
                time: _end,
                onTap: _saving ? null : () => _pickTime(isStart: false),
              );
              if (constraints.maxWidth < 420) {
                return Column(
                  children: [start, const SizedBox(height: 14), end],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: start),
                  const SizedBox(width: 12),
                  Expanded(child: end),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Text(l10n.classRoom, style: context.textTheme.labelLarge),
          const SizedBox(height: 8),
          TextField(
            key: const Key('class-room-field'),
            controller: _roomController,
            enabled: !_saving,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _saving ? null : _save(),
            decoration: InputDecoration(hintText: l10n.classRoomHint),
          ),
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
                key: const Key('class-save-button'),
                onPressed: _saving ? null : _save,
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
