import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/sheet_container.dart';
import '../domain/study_group_repository.dart';
import 'providers/group_providers.dart';

/// Modal form to add a member to a study group. Pops with `true` after saving.
class MemberFormSheet extends ConsumerStatefulWidget {
  const MemberFormSheet({super.key, required this.groupId});

  final String groupId;

  @override
  ConsumerState<MemberFormSheet> createState() => _MemberFormSheetState();
}

class _MemberFormSheetState extends ConsumerState<MemberFormSheet> {
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  bool _saving = false;
  String? _nameError;
  String? _contactError;
  String? _submitError;

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final contact = _contactController.text.trim();
    setState(() {
      _nameError = null;
      _contactError = null;
      _submitError = null;
    });
    if (name.isEmpty) {
      setState(() => _nameError = l10n.groupsMemberNameRequired);
      return;
    }
    if (name.length > 80) {
      setState(() => _nameError = l10n.groupsMemberNameTooLong);
      return;
    }
    if (contact.length > 120) {
      setState(() => _contactError = l10n.groupsMemberContactTooLong);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ref
          .read(studyGroupRepositoryProvider)
          .addMember(groupId: widget.groupId, name: name, contact: contact);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on StudyGroupValidationException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _nameError = switch (error.error) {
          StudyGroupValidationError.emptyMemberName =>
            l10n.groupsMemberNameRequired,
          StudyGroupValidationError.memberNameTooLong =>
            l10n.groupsMemberNameTooLong,
          StudyGroupValidationError.memberContactTooLong =>
            l10n.groupsMemberContactTooLong,
          _ => l10n.genericError,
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
    return SheetContainer(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          Text(
            l10n.groupsMemberFormTitle,
            style: context.textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.groupsFormSubtitle,
            style: context.textTheme.bodyMedium?.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: 20),
          TextField(
            key: const Key('member-name-field'),
            controller: _nameController,
            autofocus: true,
            enabled: !_saving,
            maxLength: 80,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.groupsMemberNameLabel,
              hintText: l10n.groupsMemberNameHint,
              errorText: _nameError,
              counterText: '',
            ),
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('member-contact-field'),
            controller: _contactController,
            enabled: !_saving,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: l10n.groupsMemberContactLabel,
              hintText: l10n.groupsMemberContactHint,
              errorText: _contactError,
            ),
          ),
          if (_submitError != null) ...[
            const SizedBox(height: 14),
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
                key: const Key('member-save-button'),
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
                      const Icon(AppIconsRegular.plus, size: 17),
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
