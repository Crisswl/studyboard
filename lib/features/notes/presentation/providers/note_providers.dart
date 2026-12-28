import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../periods/presentation/providers/period_providers.dart';
import '../../data/attachment_picker.dart';
import '../../data/attachment_saver.dart';
import '../../data/note_repository_impl.dart';
import '../../domain/note.dart';
import '../../domain/note_repository.dart';

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepositoryImpl(ref.watch(databaseProvider));
});

final notesProvider = StreamProvider<List<Note>>((ref) {
  final active = ref.watch(activePeriodProvider).value;
  if (active == null) return Stream.value(const <Note>[]);
  return ref.watch(noteRepositoryProvider).watchForPeriod(active.id);
});

final attachmentsProvider = StreamProvider<List<Attachment>>((ref) {
  final active = ref.watch(activePeriodProvider).value;
  if (active == null) return Stream.value(const <Attachment>[]);
  return ref.watch(noteRepositoryProvider).watchAttachmentsForPeriod(active.id);
});

/// File picker used when attaching a file. Tests override it.
final attachmentPickerProvider = Provider<Future<PickedAttachment?> Function()>(
  (ref) => pickAttachmentFile,
);

/// File saver used when downloading an attachment. Tests override it.
final attachmentSaverProvider = Provider<AttachmentSaver>(
  (ref) => saveAttachmentFile,
);
