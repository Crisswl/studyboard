import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../periods/presentation/providers/period_providers.dart';

class _ExploreModule {
  const _ExploreModule({
    required this.id,
    required this.icon,
    required this.title,
    this.onTap,
  });

  final String id;
  final IconData icon;
  final String title;
  final void Function(BuildContext context)? onTap;
}

class _ExploreGroup {
  const _ExploreGroup({required this.title, required this.modules});

  final String title;
  final List<_ExploreModule> modules;
}

/// Module directory grouped by area. Every module navigates to its feature.
class ExplorePage extends ConsumerWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    // Keeps the academic-year shortcut in sync with whether a term exists.
    final activePeriod = ref.watch(activePeriodProvider).value;

    final groups = <_ExploreGroup>[
      _ExploreGroup(
        title: l10n.exploreQuickAccess,
        modules: [
          _ExploreModule(
            id: 'exams',
            icon: AppIconsRegular.exam,
            title: l10n.moduleExams,
            onTap: (context) => context.go('/agenda'),
          ),
          _ExploreModule(
            id: 'exam-timeline',
            icon: AppIconsRegular.calendarStar,
            title: l10n.moduleExamTimeline,
            onTap: (context) => context.go('/agenda'),
          ),
          _ExploreModule(
            id: 'study-groups',
            icon: AppIconsRegular.users,
            title: l10n.moduleStudyGroups,
            onTap: (context) => context.go('/groups'),
          ),
          _ExploreModule(
            id: 'notes',
            icon: AppIconsRegular.note,
            title: l10n.moduleNotes,
            onTap: (context) => context.go('/notes'),
          ),
          _ExploreModule(
            id: 'tasks',
            icon: AppIconsRegular.listChecks,
            title: l10n.moduleTasks,
            onTap: (context) => context.go('/agenda'),
          ),
          _ExploreModule(
            id: 'reminders',
            icon: AppIconsRegular.bellSimple,
            title: l10n.moduleReminders,
            onTap: (context) => context.go('/agenda'),
          ),
          _ExploreModule(
            id: 'class-schedules',
            icon: AppIconsRegular.clock,
            title: l10n.moduleClassSchedules,
            onTap: (context) => context.go('/schedule'),
          ),
        ],
      ),
      _ExploreGroup(
        title: l10n.exploreScheduleGroup,
        modules: [
          _ExploreModule(
            id: 'periods',
            icon: AppIconsRegular.graduationCap,
            title: l10n.moduleAcademicYear,
            onTap: (context) => context.go('/settings/periods'),
          ),
          _ExploreModule(
            id: 'breaks',
            icon: AppIconsRegular.calendarMinus,
            title: l10n.moduleBreaks,
            onTap: (context) => context.go('/breaks'),
          ),
        ],
      ),
      _ExploreGroup(
        title: l10n.exploreAcademic,
        modules: [
          _ExploreModule(
            id: 'grades',
            icon: AppIconsRegular.chartLineUp,
            title: l10n.moduleGrades,
            onTap: (context) => context.go('/grades'),
          ),
          _ExploreModule(
            id: 'compare-periods',
            icon: AppIconsRegular.scales,
            title: l10n.moduleComparePeriods,
            onTap: (context) => context.go('/compare'),
          ),
          _ExploreModule(
            id: 'subjects',
            icon: AppIconsRegular.bookOpen,
            title: l10n.moduleSubjects,
            onTap: (context) => context.go('/subjects'),
          ),
          _ExploreModule(
            id: 'teachers',
            icon: AppIconsRegular.chalkboardTeacher,
            title: l10n.moduleTeachers,
            onTap: (context) => context.go('/subjects'),
          ),
        ],
      ),
      _ExploreGroup(
        title: l10n.exploreTools,
        modules: [
          _ExploreModule(
            id: 'focus-timer',
            icon: AppIconsRegular.timer,
            title: l10n.moduleFocusTimer,
            onTap: (context) => context.go('/focus'),
          ),
          _ExploreModule(
            id: 'agendas',
            icon: AppIconsRegular.notebook,
            title: l10n.moduleAgendas,
            onTap: (context) => context.go('/agenda'),
          ),
          _ExploreModule(
            id: 'attendance',
            icon: AppIconsRegular.checkSquare,
            title: l10n.moduleAttendance,
            onTap: (context) => context.go('/attendance'),
          ),
          _ExploreModule(
            id: 'grade-calculator',
            icon: AppIconsRegular.calculator,
            title: l10n.moduleGradeCalculator,
            onTap: (context) => context.go('/grades'),
          ),
          _ExploreModule(
            id: 'ai-scan',
            icon: AppIconsRegular.magnifyingGlass,
            title: l10n.moduleAiScan,
            onTap: (context) => context.go('/scan'),
          ),
          _ExploreModule(
            id: 'sync',
            icon: AppIconsRegular.shieldCheck,
            title: l10n.moduleSync,
            onTap: (context) => context.go('/sync'),
          ),
        ],
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 720 ? 32.0 : 20.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 112),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: l10n.navExplore,
                    subtitle: l10n.exploreIntro,
                  ),
                  if (activePeriod != null) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(
                          AppIconsRegular.graduationCap,
                          size: 16,
                          color: c.primaryBright,
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            '${l10n.periodMenuActiveLabel}: ${activePeriod.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: c.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 26),
                  LayoutBuilder(
                    builder: (context, inner) {
                      if (inner.maxWidth >= 920) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  _GroupCard(group: groups[0]),
                                  const SizedBox(height: 24),
                                  _GroupCard(group: groups[1]),
                                ],
                              ),
                            ),
                            const SizedBox(width: 22),
                            Expanded(
                              child: Column(
                                children: [
                                  _GroupCard(group: groups[2]),
                                  const SizedBox(height: 24),
                                  _GroupCard(group: groups[3]),
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          for (var i = 0; i < groups.length; i++) ...[
                            if (i > 0) const SizedBox(height: 24),
                            _GroupCard(group: groups[i]),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group});

  final _ExploreGroup group;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            group.title,
            style: context.textTheme.titleMedium?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        BoardCard(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              for (var i = 0; i < group.modules.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 56,
                    endIndent: 8,
                    color: c.outline.withValues(alpha: 0.55),
                  ),
                _ModuleRow(module: group.modules[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({required this.module});

  final _ExploreModule module;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(13);

    return Material(
      color: Colors.transparent,
      borderRadius: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('explore-${module.id}'),
        onTap: () => module.onTap?.call(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
          decoration: BoxDecoration(
            color: context.isDark
                ? c.surface.withValues(alpha: 0.75)
                : c.surface,
            borderRadius: shape,
            border: Border.all(color: c.heroBorder.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              IconTile(
                icon: module.icon,
                size: 40,
                radius: 11,
                background: c.primary.withValues(
                  alpha: context.isDark ? 0.24 : 0.16,
                ),
                foreground: context.isDark ? c.accent : c.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  module.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                AppIconsRegular.caretRight,
                size: 16,
                color: c.primaryBright,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
