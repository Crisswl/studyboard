import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/empty_state_panel.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/snackbars.dart';
import '../../../core/widgets/subject_avatar.dart';
import '../../periods/presentation/period_actions.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../data/attachment_picker.dart';
import '../domain/note.dart';
import '../domain/note_repository.dart';
import 'note_actions.dart';
import 'providers/note_providers.dart';

/// Study notes: free-form notes per subject with inline file attachments.
class NotesPage extends ConsumerStatefulWidget {
  const NotesPage({super.key});

  @override
  ConsumerState<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends ConsumerState<NotesPage> {
  String? _subjectFilter;

  String _attachmentErrorMessage(AttachmentValidationException error) {
    final l10n = context.l10n;
    return switch (error.error) {
      AttachmentValidationError.tooLarge => l10n.notesAttachmentTooLarge,
      AttachmentValidationError.emptyFile => l10n.notesAttachmentEmpty,
      AttachmentValidationError.emptyName => l10n.notesAttachmentFailed,
    };
  }

  Future<void> _attach(Note note) async {
    final l10n = context.l10n;
    PickedAttachment? picked;
    try {
      picked = await ref.read(attachmentPickerProvider)();
    } on AttachmentValidationException catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, _attachmentErrorMessage(error), isError: true);
      return;
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, l10n.notesAttachmentPickerError, isError: true);
      return;
    }
    if (picked == null || !mounted) return;
    try {
      await ref
          .read(noteRepositoryProvider)
          .addAttachment(
            noteId: note.id,
            fileName: picked.fileName,
            mimeType: picked.mimeType,
            bytes: picked.bytes,
          );
      if (!mounted) return;
      showAppSnackBar(context, l10n.notesAttachmentAdded);
    } on AttachmentValidationException catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, _attachmentErrorMessage(error), isError: true);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, l10n.notesAttachmentFailed, isError: true);
    }
  }

  Future<void> _download(Attachment attachment) async {
    final l10n = context.l10n;
    try {
      final location = await ref.read(attachmentSaverProvider)(
        bytes: attachment.data,
        filename: attachment.fileName,
        mimeType: attachment.mimeType,
      );
      if (!mounted) return;
      showAppSnackBar(context, l10n.notesAttachmentSaved(location));
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, l10n.notesAttachmentFailed, isError: true);
    }
  }

  Future<void> _deleteAttachment(Attachment attachment) async {
    final l10n = context.l10n;
    final c = context.colors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.notesAttachmentDeleteTitle(attachment.fileName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('attachment-delete-confirm'),
            style: FilledButton.styleFrom(backgroundColor: c.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(noteRepositoryProvider).deleteAttachment(attachment.id);
      if (!mounted) return;
      showAppSnackBar(context, l10n.notesAttachmentDeleted);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, l10n.periodActionError, isError: true);
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
    final notes = ref.watch(notesProvider).value ?? const <Note>[];
    final attachments =
        ref.watch(attachmentsProvider).value ?? const <Attachment>[];
    final subjectById = ref.watch(subjectByIdProvider);
    final filterValid =
        _subjectFilter == null ||
        subjects.any((subject) => subject.id == _subjectFilter);
    final activeFilter = filterValid ? _subjectFilter : null;
    final visible = activeFilter == null
        ? notes
        : notes
              .where((note) => note.subjectId == activeFilter)
              .toList(growable: false);
    final attachmentsByNote = <String, List<Attachment>>{};
    for (final attachment in attachments) {
      attachmentsByNote
          .putIfAbsent(attachment.noteId, () => [])
          .add(attachment);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 720 ? 32.0 : 20.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 112),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: l10n.notesTitle,
                    subtitle: l10n.notesSubtitle,
                    leading: BoardIconButton(
                      icon: AppIconsRegular.arrowLeft,
                      tooltip: l10n.backTooltip,
                      onPressed: () => context.go('/explore'),
                    ),
                    trailing: FilledButton.icon(
                      key: const Key('notes-new-button'),
                      onPressed: active == null
                          ? null
                          : () => showNoteForm(context, ref),
                      icon: const Icon(AppIconsRegular.plus, size: 17),
                      label: Text(l10n.notesNewButton),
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
                  else ...[
                    if (subjects.isNotEmpty && notes.isNotEmpty) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoicePill(
                            key: const Key('notes-filter-all'),
                            label: l10n.notesFilterAll,
                            selected: activeFilter == null,
                            onTap: () => setState(() => _subjectFilter = null),
                          ),
                          for (final subject in subjects)
                            ChoicePill(
                              key: Key('notes-filter-${subject.id}'),
                              label: subject.name,
                              selected: activeFilter == subject.id,
                              onTap: () =>
                                  setState(() => _subjectFilter = subject.id),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (notes.isEmpty)
                      EmptyStatePanel(
                        icon: AppIconsRegular.note,
                        title: l10n.notesEmptyTitle,
                        body: l10n.notesEmptyBody,
                        action: FilledButton.icon(
                          key: const Key('notes-empty-action'),
                          onPressed: () => showNoteForm(context, ref),
                          icon: const Icon(AppIconsRegular.plus, size: 17),
                          label: Text(l10n.notesNewButton),
                        ),
                      )
                    else if (visible.isEmpty)
                      BoardCard(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          l10n.notesEmptyBody,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.colors.textMuted,
                          ),
                        ),
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < visible.length; i++) ...[
                            if (i > 0) const SizedBox(height: 14),
                            _NoteCard(
                              key: Key('note-card-${visible[i].id}'),
                              note: visible[i],
                              subject: visible[i].subjectId == null
                                  ? null
                                  : subjectById[visible[i].subjectId],
                              attachments:
                                  attachmentsByNote[visible[i].id] ??
                                  const <Attachment>[],
                              formatBytes: _formatBytes,
                              onEdit: () =>
                                  showNoteForm(context, ref, note: visible[i]),
                              onDelete: () =>
                                  confirmDeleteNote(context, ref, visible[i]),
                              onAttach: () => _attach(visible[i]),
                              onDownload: _download,
                              onDeleteAttachment: _deleteAttachment,
                            ),
                          ],
                        ],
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

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    super.key,
    required this.note,
    required this.subject,
    required this.attachments,
    required this.formatBytes,
    required this.onEdit,
    required this.onDelete,
    required this.onAttach,
    required this.onDownload,
    required this.onDeleteAttachment,
  });

  final Note note;
  final Subject? subject;
  final List<Attachment> attachments;
  final String Function(int bytes) formatBytes;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAttach;
  final ValueChanged<Attachment> onDownload;
  final ValueChanged<Attachment> onDeleteAttachment;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return BoardCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (subject != null) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: SubjectDot(color: Color(subject!.color), size: 9),
                ),
                const SizedBox(width: 9),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${subject?.name ?? l10n.notesNoSubject} · '
                      '${l10n.notesUpdated(formatMediumDate(context, note.updatedAt))}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: Key('note-edit-${note.id}'),
                tooltip: l10n.edit,
                onPressed: onEdit,
                icon: const Icon(AppIconsRegular.pencilSimple, size: 18),
              ),
              IconButton(
                key: Key('note-delete-${note.id}'),
                tooltip: l10n.delete,
                onPressed: onDelete,
                icon: Icon(AppIconsRegular.trash, size: 18, color: c.danger),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (note.body != null)
            Text(
              note.body!,
              style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
            )
          else
            Text(
              l10n.notesBodyEmpty,
              style: context.textTheme.bodySmall?.copyWith(
                color: c.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          const SizedBox(height: 14),
          Divider(height: 1, color: c.outline),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.notesAttachmentsTitle(attachments.length),
                  style: context.textTheme.labelMedium?.copyWith(
                    color: c.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton.icon(
                key: Key('note-attach-${note.id}'),
                onPressed: onAttach,
                icon: const Icon(AppIconsRegular.plus, size: 15),
                label: Text(l10n.notesAddAttachment),
              ),
            ],
          ),
          if (attachments.isNotEmpty) ...[
            const SizedBox(height: 6),
            for (var i = 0; i < attachments.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _AttachmentRow(
                key: Key('attachment-row-${attachments[i].id}'),
                attachment: attachments[i],
                sizeLabel: formatBytes(attachments[i].sizeBytes),
                onDownload: () => onDownload(attachments[i]),
                onDelete: () => onDeleteAttachment(attachments[i]),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _AttachmentRow extends StatelessWidget {
  const _AttachmentRow({
    super.key,
    required this.attachment,
    required this.sizeLabel,
    required this.onDownload,
    required this.onDelete,
  });

  final Attachment attachment;
  final String sizeLabel;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 7, 4, 7),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        children: [
          IconTile(
            icon: AppIconsRegular.bookBookmark,
            size: 32,
            radius: 9,
            foreground: c.accent,
            background: c.bg,
            borderColor: c.outline,
            iconSize: 16,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  sizeLabel,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: Key('attachment-download-${attachment.id}'),
            tooltip: l10n.notesAttachmentSave,
            onPressed: onDownload,
            icon: const Icon(AppIconsRegular.caretDown, size: 17),
          ),
          IconButton(
            key: Key('attachment-delete-${attachment.id}'),
            tooltip: l10n.delete,
            onPressed: onDelete,
            icon: Icon(AppIconsRegular.trash, size: 17, color: c.danger),
          ),
        ],
      ),
    );
  }
}
