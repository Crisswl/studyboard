import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_utils.dart';
import '../../../core/widgets/date_time_fields.dart';
import '../../../core/widgets/sheet_container.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../domain/break_repository.dart';
import '../domain/period_break.dart';
import 'providers/break_providers.dart';

/// Modal form to create or edit a recess. Pops with `true` after saving.
class BreakFormSheet extends ConsumerStatefulWidget {
  const BreakFormSheet({super.key, this.breakItem});

  final PeriodBreak? breakItem;

  @override
  ConsumerState<BreakFormSheet> createState() => _BreakFormSheetState();
}

class _BreakFormSheetState extends ConsumerState<BreakFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;
  late DateTime _startDate;
  late DateTime _endDate;
  bool _saving = false;
  String? _nameError;
  String? _rangeError;
  String? _submitError;

  bool get _isEditing => widget.breakItem != null;

  @override
  void initState() {
    super.initState();
    final now = dateOnly(DateTime.now());
    _nameController = TextEditingController(text: widget.breakItem?.name ?? '');
    _noteController = TextEditingController(text: widget.breakItem?.note ?? '');
    _startDate = widget.breakItem?.startDate ?? now;
    _endDate = widget.breakItem?.endDate ?? now;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final l10n = context.l10n;
    final current = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: isStart ? l10n.breaksStartLabel : l10n.breaksEndLabel,
      cancelText: l10n.cancel,
      confirmText: l10n.save,
    );
    if (picked == null || !mounted) return;
    setState(() {
      final value = dateOnly(picked);
      if (isStart) {
        _startDate = value;
        if (_endDate.isBefore(_startDate)) _endDate = _startDate;
      } else {
        _endDate = value;
      }
      _rangeError = null;
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    setState(() {
      _nameError = null;
      _rangeError = null;
      _submitError = null;
    });
    if (name.isEmpty) {
      setState(() => _nameError = l10n.breaksNameRequired);
      return;
    }
    if (name.length > 120) {
      setState(() => _nameError = l10n.breaksNameTooLong);
      return;
    }
    if (_endDate.isBefore(_startDate)) {
      setState(() => _rangeError = l10n.breaksInvalidRange);
      return;
    }
    final active = ref.read(activePeriodProvider).value;
    final periodId = widget.breakItem?.periodId ?? active?.id;
    if (periodId == null) {
      setState(() => _submitError = l10n.periodEmptyTitle);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final repository = ref.read(breakRepositoryProvider);
    try {
      if (_isEditing) {
        await repository.updateBreak(
          id: widget.breakItem!.id,
          name: name,
          startDate: _startDate,
          endDate: _endDate,
          note: _noteController.text,
        );
      } else {
        await repository.createBreak(
          periodId: periodId,
          name: name,
          startDate: _startDate,
          endDate: _endDate,
          note: _noteController.text,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on BreakValidationException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        switch (error.error) {
          case BreakValidationError.emptyName:
            _nameError = l10n.breaksNameRequired;
          case BreakValidationError.nameTooLong:
            _nameError = l10n.breaksNameTooLong;
          case BreakValidationError.invalidRange:
            _rangeError = l10n.breaksInvalidRange;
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
    final active = ref.watch(activePeriodProvider).value;
    final periodName = _isEditing ? null : active?.name;

    return SheetContainer(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Text(
              _isEditing
                  ? l10n.breaksFormEditTitle
                  : l10n.breaksFormCreateTitle,
              style: context.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.breaksFormSubtitle,
              style: context.textTheme.bodyMedium?.copyWith(color: c.textMuted),
            ),
            if (periodName != null) ...[
              const SizedBox(height: 8),
              Text(
                periodName,
                style: context.textTheme.labelMedium?.copyWith(
                  color: c.primaryBright,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            TextField(
              key: const Key('break-name-field'),
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.breaksNameLabel,
                hintText: l10n.breaksNameHint,
                errorText: _nameError,
              ),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppDateField(
                    key: const Key('break-start-field'),
                    label: l10n.breaksStartLabel,
                    date: _startDate,
                    onTap: () => _pickDate(isStart: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppDateField(
                    key: const Key('break-end-field'),
                    label: l10n.breaksEndLabel,
                    date: _endDate,
                    onTap: () => _pickDate(isStart: false),
                  ),
                ),
              ],
            ),
            if (_rangeError != null) ...[
              const SizedBox(height: 8),
              Text(
                _rangeError!,
                style: context.textTheme.bodySmall?.copyWith(color: c.danger),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              key: const Key('break-note-field'),
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              minLines: 2,
              decoration: InputDecoration(labelText: l10n.breaksNoteLabel),
            ),
            if (_submitError != null) ...[
              const SizedBox(height: 12),
              Text(
                _submitError!,
                style: context.textTheme.bodySmall?.copyWith(color: c.danger),
              ),
            ],
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(false),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('break-save-button'),
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.save),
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
