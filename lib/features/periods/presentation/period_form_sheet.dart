import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/database/database_exceptions.dart';
import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/time/date_utils.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/sheet_container.dart';
import '../domain/academic_period.dart';
import '../domain/period_repository.dart';
import 'period_localizations.dart';
import 'providers/period_providers.dart';

/// Modal form to create or edit an academic term.
///
/// Pops with `true` after a successful save.
class PeriodFormSheet extends ConsumerStatefulWidget {
  const PeriodFormSheet({super.key, this.period});

  /// Null when creating a new term.
  final AcademicPeriod? period;

  @override
  ConsumerState<PeriodFormSheet> createState() => _PeriodFormSheetState();
}

class _PeriodFormSheetState extends ConsumerState<PeriodFormSheet> {
  late final TextEditingController _nameController;
  late AcademicPeriodKind _kind;
  late DateTime _startDate;
  late DateTime _endDate;
  bool _activate = true;
  bool _saving = false;
  String? _nameError;
  String? _submitError;

  bool get _isEditing => widget.period != null;

  @override
  void initState() {
    super.initState();
    final period = widget.period;
    final today = dateOnly(DateTime.now());
    _nameController = TextEditingController(text: period?.name ?? '');
    _kind = period?.kind ?? AcademicPeriodKind.semester;
    _startDate = period?.startDate ?? today;
    _endDate = period?.endDate ?? today.add(const Duration(days: 120));
    _activate = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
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
      helpText: isStart ? l10n.periodSelectStart : l10n.periodSelectEnd,
      cancelText: l10n.cancel,
      confirmText: l10n.save,
    );
    if (picked == null || !mounted) return;
    setState(() {
      final value = dateOnly(picked);
      if (isStart) {
        _startDate = value;
      } else {
        _endDate = value;
      }
    });
  }

  void _onNameChanged(String _) {
    if (_nameError != null) {
      setState(() => _nameError = null);
    }
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = l10n.periodNameRequired);
      return;
    }
    if (name.length > 80) {
      setState(() => _nameError = l10n.periodNameTooLong);
      return;
    }
    if (_endDate.isBefore(_startDate)) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _submitError = null;
    });

    final repository = ref.read(periodRepositoryProvider);
    try {
      if (_isEditing) {
        await repository.updatePeriod(
          id: widget.period!.id,
          name: name,
          kind: _kind,
          startDate: _startDate,
          endDate: _endDate,
        );
      } else {
        await repository.createPeriod(
          name: name,
          kind: _kind,
          startDate: _startDate,
          endDate: _endDate,
          activate: _activate,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on PeriodValidationException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _nameError = switch (error.error) {
          PeriodValidationError.emptyName => l10n.periodNameRequired,
          PeriodValidationError.nameTooLong => l10n.periodNameTooLong,
          PeriodValidationError.duplicateName => l10n.periodNameDuplicate,
          PeriodValidationError.invalidDateRange => null,
        };
      });
    } on PeriodNotFoundException {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submitError = l10n.periodActionError;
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
    final dateError = _endDate.isBefore(_startDate)
        ? l10n.periodInvalidRange
        : null;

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
                          ? l10n.periodFormEditTitle
                          : l10n.periodFormCreateTitle,
                      style: context.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isEditing
                          ? l10n.periodFormEditSubtitle
                          : l10n.periodFormCreateSubtitle,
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
          Text(l10n.periodName, style: context.textTheme.labelLarge),
          const SizedBox(height: 8),
          TextField(
            key: const Key('period-name-field'),
            controller: _nameController,
            enabled: !_saving,
            autofocus: !_isEditing,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: _onNameChanged,
            onSubmitted: (_) => _saving ? null : _save(),
            decoration: InputDecoration(
              hintText: l10n.periodNameHint,
              errorText: _nameError,
              counterText: '',
              prefixIcon: Icon(
                AppIconsRegular.bookBookmark,
                size: 19,
                color: c.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.periodKind, style: context.textTheme.labelLarge),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kind in AcademicPeriodKind.values)
                ChoicePill(
                  key: Key('period-kind-${kind.dbValue}'),
                  label: periodKindLabel(l10n, kind),
                  selected: _kind == kind,
                  onTap: _saving ? () {} : () => setState(() => _kind = kind),
                ),
            ],
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final start = _DateField(
                key: const Key('period-start-field'),
                label: l10n.periodStartDate,
                value: _startDate,
                onTap: _saving ? null : () => _pickDate(isStart: true),
              );
              final end = _DateField(
                key: const Key('period-end-field'),
                label: l10n.periodEndDate,
                value: _endDate,
                onTap: _saving ? null : () => _pickDate(isStart: false),
              );
              if (constraints.maxWidth < 420) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
          if (dateError != null) ...[
            const SizedBox(height: 9),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(
                    AppIconsRegular.warningCircle,
                    size: 15,
                    color: c.danger,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    dateError,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: c.danger,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (!_isEditing) ...[
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
              decoration: BoxDecoration(
                color: c.inputFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.outline),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.periodActivateSwitch,
                          style: context.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.periodFirstActiveNote,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    key: const Key('period-activate-switch'),
                    value: _activate,
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _activate = value),
                  ),
                ],
              ),
            ),
          ],
          if (_submitError != null) ...[
            const SizedBox(height: 16),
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
                key: const Key('period-save-button'),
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

class _DateField extends StatelessWidget {
  const _DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textTheme.labelLarge),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: shape,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: c.inputFill,
                borderRadius: shape,
                border: Border.all(color: c.outline),
              ),
              child: Row(
                children: [
                  Icon(
                    AppIconsRegular.calendarBlank,
                    size: 18,
                    color: c.primaryBright,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      formatMediumDate(context, value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(AppIconsRegular.caretDown, size: 15, color: c.textMuted),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
