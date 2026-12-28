import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/sheet_container.dart';
import '../../../core/widgets/subject_avatar.dart';
import '../../assessments/domain/assessment.dart';
import '../../assessments/presentation/providers/assessment_providers.dart';
import '../../groups/domain/study_group.dart';
import '../../groups/presentation/providers/group_providers.dart';
import '../../notes/domain/note.dart';
import '../../notes/presentation/providers/note_providers.dart';
import '../../periods/domain/academic_period.dart';
import '../../periods/presentation/period_localizations.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../../subjects/domain/subject.dart';
import '../../subjects/presentation/providers/subject_providers.dart';
import '../domain/search_matching.dart';

/// Opens the global search sheet across terms, subjects, deadlines, notes,
/// and study groups.
Future<void> showSearchSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => const SearchSheet(),
  );
}

class SearchSheet extends ConsumerStatefulWidget {
  const SearchSheet({super.key});

  @override
  ConsumerState<SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends ConsumerState<SearchSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(String location) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go(location);
  }

  String _kindLabel(AssessmentKind kind) {
    final l10n = context.l10n;
    return switch (kind) {
      AssessmentKind.task => l10n.kindTask,
      AssessmentKind.exam => l10n.kindExam,
      AssessmentKind.other => l10n.kindOther,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final tokens = searchTokens(_controller.text);
    final hasQuery = tokens.isNotEmpty;

    final periods =
        ref.watch(allPeriodsProvider).value ?? const <AcademicPeriod>[];
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
    final assessments =
        ref.watch(assessmentsProvider).value ?? const <Assessment>[];
    final notes = ref.watch(notesProvider).value ?? const <Note>[];
    final groups = ref.watch(studyGroupsProvider).value ?? const <StudyGroup>[];
    final subjectById = ref.watch(subjectByIdProvider);

    final periodMatches = hasQuery
        ? periods
              .where(
                (period) => matchesSearchTokens([
                  period.name,
                  periodKindLabel(l10n, period.kind),
                ], tokens),
              )
              .toList(growable: false)
        : const <AcademicPeriod>[];
    final subjectMatches = hasQuery
        ? subjects
              .where(
                (subject) => matchesSearchTokens([
                  subject.name,
                  subject.teacherName,
                ], tokens),
              )
              .toList(growable: false)
        : const <Subject>[];
    final assessmentMatches = hasQuery
        ? assessments
              .where(
                (item) => matchesSearchTokens([
                  item.title,
                  item.description,
                  _kindLabel(item.kind),
                  subjectById[item.subjectId]?.name,
                ], tokens),
              )
              .toList(growable: false)
        : const <Assessment>[];
    final noteMatches = hasQuery
        ? notes
              .where(
                (note) => matchesSearchTokens([
                  note.title,
                  note.body,
                  if (note.subjectId != null) subjectById[note.subjectId]?.name,
                ], tokens),
              )
              .toList(growable: false)
        : const <Note>[];
    final groupMatches = hasQuery
        ? groups
              .where(
                (group) => matchesSearchTokens([
                  group.name,
                  group.description,
                  group.meetingNote,
                  if (group.subjectId != null)
                    subjectById[group.subjectId]?.name,
                  for (final member in group.members) ...[
                    member.name,
                    member.contact,
                  ],
                ], tokens),
              )
              .toList(growable: false)
        : const <StudyGroup>[];

    final hasAnyMatch =
        periodMatches.isNotEmpty ||
        subjectMatches.isNotEmpty ||
        assessmentMatches.isNotEmpty ||
        noteMatches.isNotEmpty ||
        groupMatches.isNotEmpty;

    return SheetContainer(
      maxHeightFactor: 0.88,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.searchTitle,
                  style: context.textTheme.headlineSmall,
                ),
              ),
              BoardCloser(onTap: () => Navigator.of(context).pop()),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('search-field'),
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: Icon(
                AppIconsRegular.magnifyingGlass,
                size: 19,
                color: c.textMuted,
              ),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.searchClear,
                      icon: const Icon(AppIconsRegular.x, size: 16),
                      onPressed: () {
                        _controller.clear();
                        setState(() {});
                      },
                    ),
            ),
          ),
          const SizedBox(height: 18),
          if (!hasQuery)
            _SearchMessage(
              key: const Key('search-empty-hint'),
              icon: AppIconsRegular.magnifyingGlass,
              title: l10n.searchEmptyTitle,
              body: l10n.searchEmptyBody,
            )
          else if (!hasAnyMatch)
            _SearchMessage(
              key: const Key('search-no-results'),
              icon: AppIconsRegular.magnifyingGlass,
              title: l10n.searchNoResultsTitle,
              body: l10n.searchNoResultsBody,
            )
          else ...[
            if (periodMatches.isNotEmpty)
              _SearchSection(
                key: const Key('search-section-periods'),
                title: l10n.searchPeriodsSection,
                children: [
                  for (final period in periodMatches)
                    _SearchResultTile(
                      key: Key('search-result-period-${period.id}'),
                      leading: IconTile(
                        icon: AppIconsRegular.graduationCap,
                        size: 40,
                        radius: 11,
                        foreground: c.accent,
                        background: c.surface,
                        borderColor: c.heroBorder.withValues(alpha: 0.4),
                      ),
                      title: period.name,
                      subtitle:
                          '${periodKindLabel(l10n, period.kind)} · '
                          '${formatMediumDate(context, period.startDate)} – '
                          '${formatMediumDate(context, period.endDate)}',
                      onTap: () => _open('/settings/periods'),
                    ),
                ],
              ),
            if (subjectMatches.isNotEmpty)
              _SearchSection(
                key: const Key('search-section-subjects'),
                title: l10n.searchSubjectsSection,
                children: [
                  for (final subject in subjectMatches)
                    _SearchResultTile(
                      key: Key('search-result-subject-${subject.id}'),
                      leading: SubjectAvatar(
                        subject: subject,
                        size: 40,
                        radius: 11,
                      ),
                      title: subject.name,
                      subtitle: subject.teacherName?.trim().isNotEmpty == true
                          ? subject.teacherName!.trim()
                          : l10n.subjectNoTeacher,
                      onTap: () => _open('/subjects'),
                    ),
                ],
              ),
            if (assessmentMatches.isNotEmpty)
              _SearchSection(
                key: const Key('search-section-assessments'),
                title: l10n.searchAssessmentsSection,
                children: [
                  for (final item in assessmentMatches)
                    _SearchResultTile(
                      key: Key('search-result-assessment-${item.id}'),
                      leading: IconTile(
                        icon: switch (item.kind) {
                          AssessmentKind.task => AppIconsRegular.listChecks,
                          AssessmentKind.exam => AppIconsRegular.exam,
                          AssessmentKind.other => AppIconsRegular.notebook,
                        },
                        size: 40,
                        radius: 11,
                        foreground: c.accent,
                        background: c.surface,
                        borderColor: c.heroBorder.withValues(alpha: 0.4),
                      ),
                      title: item.title,
                      subtitle:
                          '${_kindLabel(item.kind)} · '
                          '${subjectById[item.subjectId]?.name ?? l10n.agendaNoSubject} · '
                          '${formatMediumDate(context, item.localDate)}',
                      onTap: () => _open('/agenda'),
                    ),
                ],
              ),
            if (noteMatches.isNotEmpty)
              _SearchSection(
                key: const Key('search-section-notes'),
                title: l10n.searchNotesSection,
                children: [
                  for (final note in noteMatches)
                    _SearchResultTile(
                      key: Key('search-result-note-${note.id}'),
                      leading: IconTile(
                        icon: AppIconsRegular.note,
                        size: 40,
                        radius: 11,
                        foreground: c.accent,
                        background: c.surface,
                        borderColor: c.heroBorder.withValues(alpha: 0.4),
                      ),
                      title: note.title,
                      subtitle: _noteSubtitle(note.body, l10n.notesBodyEmpty),
                      onTap: () => _open('/notes'),
                    ),
                ],
              ),
            if (groupMatches.isNotEmpty)
              _SearchSection(
                key: const Key('search-section-groups'),
                title: l10n.searchGroupsSection,
                children: [
                  for (final group in groupMatches)
                    _SearchResultTile(
                      key: Key('search-result-group-${group.id}'),
                      leading: _GroupBadge(
                        initials: group.initials,
                        color: Color(group.color),
                      ),
                      title: group.name,
                      subtitle: group.description?.trim().isNotEmpty == true
                          ? group.description!.trim()
                          : l10n.groupsMembersTitle(group.members.length),
                      onTap: () => _open('/groups'),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  String _noteSubtitle(String? body, String fallback) {
    final firstLine = body
        ?.split('\n')
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => '');
    return (firstLine == null || firstLine.isEmpty) ? fallback : firstLine;
  }
}

class _SearchMessage extends StatelessWidget {
  const _SearchMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Center(
        child: Column(
          children: [
            IconTile(
              icon: icon,
              size: 56,
              radius: 28,
              background: c.inputFill,
              borderColor: c.outline,
              foreground: c.textMuted,
            ),
            const SizedBox(height: 16),
            Text(title, style: context.textTheme.titleMedium),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Text(
                body,
                textAlign: TextAlign.center,
                style: context.textTheme.bodySmall?.copyWith(
                  color: c.textMuted,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchSection extends StatelessWidget {
  const _SearchSection({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title,
              style: context.textTheme.labelSmall?.copyWith(
                color: c.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(14);
    return Material(
      color: Colors.transparent,
      borderRadius: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: context.isDark
                ? c.surface.withValues(alpha: 0.75)
                : c.surface,
            borderRadius: shape,
            border: Border.all(color: c.heroBorder.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(AppIconsRegular.caretRight, size: 16, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupBadge extends StatelessWidget {
  const _GroupBadge({required this.initials, required this.color});

  final String initials;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDark ? 0.24 : 0.18),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: context.textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
