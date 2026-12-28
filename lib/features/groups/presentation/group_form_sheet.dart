import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/sheet_container.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../../subjects/presentation/subject_palette.dart';
import '../domain/study_group.dart';
import '../domain/study_group_repository.dart';
import 'providers/group_providers.dart';

/// Modal form to create or edit a local study group. Pops with `true` after
/// saving.
class GroupFormSheet extends ConsumerStatefulWidget {
  const GroupFormSheet({super.key, this.group});

  final StudyGroup? group;

  @override
  ConsumerState<GroupFormSheet> createState() => _GroupFormSheetState();
}

class _GroupFormSheetState extends ConsumerState<GroupFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _meetingController;
  late final TextEditingController _descriptionController;
  String _subjectId = '';
  late int _color;
  bool _saving = false;
  String? _nameError;
  String? _subjectError;
  String? _submitError;

  bool get _isEditing => widget.group != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.group?.name ?? '');
    _meetingController = TextEditingController(
      text: widget.group?.meetingNote ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.group?.description ?? '',
    );
    _subjectId = widget.group?.subjectId ?? '';
    _color = widget.group?.color ?? subjectPalette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _meetingController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    setState(() {
      _nameError = null;
      _subjectError = null;
      _submitError = null;
    });
    if (name.isEmpty) {
      setState(() => _nameError = l10n.groupsNameRequired);
      return;
    }
    if (name.length > 80) {
      setState(() => _nameError = l10n.groupsNameTooLong);
      return;
    }
    final active = ref.read(activePeriodProvider).value;
    final periodId = widget.group?.periodId ?? active?.id;
    if (periodId == null) {
      setState(() => _submitError = l10n.periodEmptyTitle);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final repository = ref.read(studyGroupRepositoryProvider);
    final subjects = ref.read(subjectsProvider).value ?? const <Subject>[];
    final subjectExists =
        _subjectId.isEmpty ||
        subjects.any((subject) => subject.id == _subjectId);
    final subjectId = subjectExists && _subjectId.isNotEmpty
        ? _subjectId
        : null;
    try {
      if (_isEditing) {
        await repository.updateGroup(
          id: widget.group!.id,
          subjectId: subjectId,
          name: name,
          description: _descriptionController.text,
          meetingNote: _meetingController.text,
          color: _color,
        );
      } else {
        await repository.createGroup(
          periodId: periodId,
          subjectId: subjectId,
          name: name,
          description: _descriptionController.text,
          meetingNote: _meetingController.text,
          color: _color,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on StudyGroupValidationException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        switch (error.error) {
          case StudyGroupValidationError.emptyName:
            _nameError = l10n.groupsNameRequired;
          case StudyGroupValidationError.nameTooLong:
            _nameError = l10n.groupsNameTooLong;
          case StudyGroupValidationError.duplicateName:
            _nameError = l10n.groupsDuplicateName;
          case StudyGroupValidationError.subjectMissing:
            _subjectError = l10n.groupsSubjectMissing;
          case StudyGroupValidationError.emptyMemberName:
          case StudyGroupValidationError.memberNameTooLong:
          case StudyGroupValidationError.memberContactTooLong:
            _submitError = l10n.genericError;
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
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
    final hasSelected =
        _subjectId.isEmpty || subjects.any((s) => s.id == _subjectId);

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
                          ? l10n.groupsFormEditTitle
                          : l10n.groupsFormCreateTitle,
                      style: context.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.groupsFormSubtitle,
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
          TextField(
            key: const Key('group-name-field'),
            controller: _nameController,
            enabled: !_saving,
            autofocus: true,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.groupsNameLabel,
              hintText: l10n.groupsNameHint,
              errorText: _nameError,
              counterText: '',
            ),
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            key: const Key('group-subject-field'),
            initialValue: hasSelected ? _subjectId : '',
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.groupsSubjectLabel,
              errorText: _subjectError,
            ),
            items: [
              DropdownMenuItem<String>(
                value: '',
                child: Text(l10n.groupsNoSubject),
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
            onChanged: _saving
                ? null
                : (value) => setState(() {
                    _subjectId = value ?? '';
                    _subjectError = null;
                  }),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('group-meeting-field'),
            controller: _meetingController,
            enabled: !_saving,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.groupsMeetingLabel,
              hintText: l10n.groupsMeetingHint,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('group-description-field'),
            controller: _descriptionController,
            enabled: !_saving,
            textCapitalization: TextCapitalization.sentences,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: l10n.groupsDescriptionLabel,
              hintText: l10n.groupsDescriptionHint,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.groupsColorLabel, style: context.textTheme.labelLarge),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final value in subjectPalette)
                _GroupColorSwatch(
                  key: Key('group-color-$value'),
                  color: Color(value),
                  selected: _color == value,
                  onTap: _saving ? null : () => setState(() => _color = value),
                ),
            ],
          ),
          if (_submitError != null) ...[
            const SizedBox(height: 16),
            Text(
              _submitError!,
              style: context.textTheme.bodySmall?.copyWith(color: c.danger),
            ),
          ],
          const SizedBox(height: 22),
          Row(
            children: [
              TextButton(
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
              const Spacer(),
              FilledButton(
                key: const Key('group-save-button'),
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

class _GroupColorSwatch extends StatelessWidget {
  const _GroupColorSwatch({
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
            shape: BoxShape.circle,
            color: color,
            border: Border.all(
              color: selected ? c.text : Colors.transparent,
              width: 2.5,
            ),
          ),
          child: selected
              ? Icon(
                  AppIconsRegular.check,
                  size: 17,
                  color: color.computeLuminance() > 0.55
                      ? const Color(0xFF0B1220)
                      : Colors.white,
                )
              : null,
        ),
      ),
    );
  }
}
