import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/snackbars.dart';
import '../../assessments/presentation/providers/assessment_providers.dart';
import '../../breaks/presentation/providers/break_providers.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../schedule/presentation/providers/schedule_providers.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../data/ics_file_saver.dart';
import '../domain/ics_builder.dart';

/// File-saving function used by the export action. Tests override it.
typedef IcsFileSaver = Future<String> Function({
  required String content,
  required String filename,
});

final icsFileSaverProvider = Provider<IcsFileSaver>((ref) => saveIcsFile);

/// Exports the active term as an `.ics` calendar file and reports the result.
Future<void> exportActivePeriodAsIcs(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = context.l10n;
  final period = ref.read(activePeriodProvider).value;
  if (period == null) {
    showAppSnackBar(context, l10n.periodEmptyTitle, isError: true);
    return;
  }
  try {
    final subjects = await ref
        .read(subjectRepositoryProvider)
        .watchForPeriod(period.id)
        .first;
    final blocks = await ref
        .read(scheduleRepositoryProvider)
        .getForPeriod(period.id);
    final assessments = await ref
        .read(assessmentRepositoryProvider)
        .getForPeriod(period.id);
    final reminders = await ref
        .read(assessmentRepositoryProvider)
        .watchRemindersForPeriod(period.id)
        .first;
    final breaks = await ref
        .read(breakRepositoryProvider)
        .watchForPeriod(period.id)
        .first;
    if (blocks.isEmpty && assessments.isEmpty) {
      if (!context.mounted) return;
      showAppSnackBar(context, l10n.exportEmpty, isError: true);
      return;
    }
    final content = buildIcs(
      period: period,
      subjects: subjects,
      blocks: blocks,
      assessments: assessments,
      reminders: reminders,
      breaks: breaks,
    );
    final safeName = period.name
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final filename =
        'studyboard-${safeName.isEmpty ? 'calendar' : safeName.toLowerCase()}.ics';
    final location = await ref.read(icsFileSaverProvider)(
      content: content,
      filename: filename,
    );
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.exportSaved(location));
  } catch (_) {
    if (!context.mounted) return;
    showAppSnackBar(context, l10n.exportError, isError: true);
  }
}
