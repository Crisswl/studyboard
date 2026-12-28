import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/sheet_container.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../domain/subject.dart';
import '../domain/subject_repository.dart';
import 'providers/subject_providers.dart';
import 'subject_palette.dart';

/// Modal form to create or edit a subject. Pops with `true` after saving.
class SubjectFormSheet extends ConsumerStatefulWidget {
  const SubjectFormSheet({super.key, this.subject});

  final Subject? subject;

  @override
  ConsumerState<SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends ConsumerState<SubjectFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _teacherController;
  late int _color;
  bool _saving = false;
  String? _nameError;
  String? _submitError;

  bool get _isEditing => widget.subject != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.subject?.name ?? '');
    _teacherController = TextEditingController(
      text: widget.subject?.teacherName ?? '',
    );
    _color = widget.subject?.color ?? subjectPalette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _teacherController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = l10n.subjectNameRequired);
      return;
    }
    if (name.length > 120) {
      setState(() => _nameError = l10n.subjectNameTooLong);
      return;
    }
    final active = ref.read(activePeriodProvider).value;
    final periodId = widget.subject?.periodId ?? active?.id;
    if (periodId == null) {
      setState(() => _submitError = l10n.subjectNoPeriod);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _submitError = null;
    });
    final repository = ref.read(subjectRepositoryProvider);
    try {
      if (_isEditing) {
        await repository.updateSubject(
          id: widget.subject!.id,
          name: name,
          color: _color,
          teacherName: _teacherController.text,
        );
      } else {
        await repository.createSubject(
          periodId: periodId,
          name: name,
          color: _color,
          teacherName: _teacherController.text,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on SubjectValidationException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _nameError = switch (error.error) {
          SubjectValidationError.emptyName => l10n.subjectNameRequired,
          SubjectValidationError.nameTooLong => l10n.subjectNameTooLong,
          SubjectValidationError.duplicateName => l10n.subjectNameDuplicate,
        };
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
    final periodName = widget.subject == null ? active?.name : null;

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
                          ? l10n.subjectFormEditTitle
                          : l10n.subjectFormCreateTitle,
                      style: context.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isEditing
                          ? l10n.subjectFormEditSubtitle
                          : l10n.subjectFormCreateSubtitle,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                    if (periodName != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            AppIconsRegular.graduationCap,
                            size: 14,
                            color: c.primaryBright,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            periodName,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: c.primaryBright,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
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
          Text(l10n.subjectName, style: context.textTheme.labelLarge),
          const SizedBox(height: 8),
          TextField(
            key: const Key('subject-name-field'),
            controller: _nameController,
            enabled: !_saving,
            autofocus: !_isEditing,
            maxLength: 120,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
            decoration: InputDecoration(
              hintText: l10n.subjectNameHint,
              errorText: _nameError,
              counterText: '',
              prefixIcon: Icon(
                AppIconsRegular.bookOpen,
                size: 19,
                color: c.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.subjectTeacher, style: context.textTheme.labelLarge),
          const SizedBox(height: 8),
          TextField(
            key: const Key('subject-teacher-field'),
            controller: _teacherController,
            enabled: !_saving,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _saving ? null : _save(),
            decoration: InputDecoration(
              hintText: l10n.subjectTeacherHint,
              prefixIcon: Icon(
                AppIconsRegular.chalkboardTeacher,
                size: 19,
                color: c.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(l10n.subjectColor, style: context.textTheme.labelLarge),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final value in subjectPalette)
                _ColorSwatch(
                  key: Key('subject-color-$value'),
                  color: Color(value),
                  selected: _color == value,
                  onTap: _saving ? null : () => setState(() => _color = value),
                ),
            ],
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
                key: const Key('subject-save-button'),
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

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    super.key,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? c.text : c.outline,
              width: selected ? 3 : 1,
            ),
          ),
          child: selected
              ? const Icon(AppIconsRegular.check, size: 18, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}
