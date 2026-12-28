import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_icons.dart';

import '../../../../core/extensions/build_context_x.dart';
import '../../../../core/shortcuts/shortcut_labels.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/study_board_logo.dart';
import '../../../../features/periods/presentation/period_actions.dart';
import '../../../../features/periods/presentation/providers/period_providers.dart';
import '../../../../features/search/presentation/quick_add_sheet.dart';
import '../../../../features/search/presentation/search_sheet.dart';
import '../../../../features/subjects/domain/subject.dart';
import '../../../../features/subjects/presentation/providers/subject_providers.dart';
import '../../../../features/subjects/presentation/subject_actions.dart';
import '../nav_destinations.dart';

/// Left navigation: brand, five destinations with shortcuts, active term
/// selector, live subject list, and the lavender "Add" button.
class AppSidebar extends ConsumerWidget {
  const AppSidebar({
    super.key,
    required this.currentPath,
    required this.collapsed,
    required this.onNavigate,
    required this.onToggleCollapse,
  });

  final String currentPath;
  final bool collapsed;
  final ValueChanged<String> onNavigate;
  final VoidCallback onToggleCollapse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;

    return Container(
      width: collapsed ? 84 : 276,
      color: c.bg,
      child: Column(
        children: [
          _BrandHeader(
            collapsed: collapsed,
            onToggleCollapse: onToggleCollapse,
            onSearch: () => showSearchSheet(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                collapsed ? 14 : 16,
                10,
                collapsed ? 14 : 16,
                16,
              ),
              child: Column(
                crossAxisAlignment: collapsed
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  for (final destination in shellDestinations)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _SidebarNavTile(
                        destination: destination,
                        active: isDestinationActive(
                          destination.path,
                          currentPath,
                        ),
                        collapsed: collapsed,
                        onTap: () => onNavigate(destination.path),
                      ),
                    ),
                  const SizedBox(height: 14),
                  _PeriodSelector(collapsed: collapsed),
                  const SizedBox(height: 22),
                  if (collapsed)
                    Divider(color: c.outline, indent: 10, endIndent: 10)
                  else
                    _SubjectsSection(),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              collapsed ? 16 : 16,
              8,
              collapsed ? 16 : 16,
              16,
            ),
            child: collapsed
                ? Tooltip(
                    message: l10n.add,
                    child: _AddButton(
                      collapsed: true,
                      onTap: () => showQuickAddSheet(context, ref),
                    ),
                  )
                : _AddButton(
                    collapsed: false,
                    onTap: () => showQuickAddSheet(context, ref),
                  ),
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({
    required this.collapsed,
    required this.onToggleCollapse,
    required this.onSearch,
  });

  final bool collapsed;
  final VoidCallback onToggleCollapse;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (collapsed) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
        child: Column(
          children: [
            const StudyBoardMark(size: 36),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _MiniIconButton(
                  icon: AppIconsRegular.magnifyingGlass,
                  tooltip: l10n.searchTooltipShortcut(searchShortcutLabel),
                  onTap: onSearch,
                ),
                const SizedBox(width: 2),
                _MiniIconButton(
                  icon: AppIconsRegular.sidebarSimple,
                  tooltip: l10n.expandSidebarTooltip,
                  onTap: onToggleCollapse,
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 10, 10),
      child: Row(
        children: [
          const StudyBoardMark(size: 34),
          const SizedBox(width: 9),
          const Expanded(child: StudyBoardWordmark(fontSize: 19)),
          _MiniIconButton(
            icon: AppIconsRegular.magnifyingGlass,
            tooltip: l10n.searchTooltipShortcut(searchShortcutLabel),
            onTap: onSearch,
          ),
          const SizedBox(width: 2),
          _MiniIconButton(
            icon: AppIconsRegular.sidebarSimple,
            tooltip: l10n.collapseSidebarTooltip,
            onTap: onToggleCollapse,
          ),
        ],
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 34,
        height: 34,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Icon(icon, size: 18, color: c.textMuted),
          ),
        ),
      ),
    );
  }
}

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.destination,
    required this.active,
    required this.collapsed,
    required this.onTap,
  });

  final ShellDestination destination;
  final bool active;
  final bool collapsed;
  final VoidCallback onTap;

  String _shortcutLabel() => digitShortcutLabel(destination.shortcutDigit);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final label = destination.label(l10n);
    final shape = BorderRadius.circular(13);

    final tile = Container(
      height: 46,
      decoration: BoxDecoration(
        gradient: active
            ? LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [c.navStart, c.navEnd],
              )
            : null,
        borderRadius: shape,
        border: Border.all(
          color: active
              ? c.heroBorder.withValues(alpha: context.isDark ? 0.9 : 0.55)
              : Colors.transparent,
        ),
        boxShadow: active && context.isDark
            ? [
                BoxShadow(
                  color: c.primary.withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('nav-${destination.path}'),
          onTap: onTap,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              if (active)
                Positioned(
                  left: 0,
                  top: 11,
                  bottom: 11,
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: c.primaryBright,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 13),
                child: Row(
                  mainAxisAlignment: collapsed
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    Icon(
                      active ? destination.activeIcon : destination.icon,
                      size: 20,
                      color: active
                          ? (context.isDark ? c.accent : c.primary)
                          : c.textMuted,
                    ),
                    if (!collapsed) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.labelLarge?.copyWith(
                            color: active ? c.text : c.textMuted,
                            fontWeight: active
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? c.primary.withValues(alpha: 0.22)
                              : c.inputFill,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: active
                                ? c.primary.withValues(alpha: 0.35)
                                : c.outline.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Text(
                          _shortcutLabel(),
                          style: context.textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            color: active ? c.accent : c.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!collapsed) return tile;
    return Tooltip(message: '$label · ${_shortcutLabel()}', child: tile);
  }
}

class _PeriodSelector extends ConsumerWidget {
  const _PeriodSelector({required this.collapsed});

  final bool collapsed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final hasPeriod = active != null;

    if (collapsed) {
      return Tooltip(
        message: active == null
            ? l10n.selectPeriodTooltip
            : '${l10n.periodMenuActiveLabel}: ${active.name}',
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('sidebar-period-selector'),
            onTap: () => showPeriodPicker(context, ref),
            child: IconTile(
              icon: AppIconsRegular.graduationCap,
              size: 46,
              background: hasPeriod ? c.surface : c.inputFill,
              foreground: hasPeriod ? c.accent : c.textMuted,
              borderColor: hasPeriod ? c.heroBorder : c.outline,
            ),
          ),
        ),
      );
    }

    final shape = BorderRadius.circular(14);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('sidebar-period-selector'),
        onTap: () => showPeriodPicker(context, ref),
        borderRadius: shape,
        child: Container(
          padding: const EdgeInsets.fromLTRB(11, 10, 10, 10),
          decoration: BoxDecoration(
            color: hasPeriod
                ? (context.isDark
                      ? c.surface.withValues(alpha: 0.82)
                      : c.surface)
                : c.inputFill,
            borderRadius: shape,
            border: Border.all(
              color: hasPeriod
                  ? c.heroBorder.withValues(alpha: 0.65)
                  : c.outline,
            ),
          ),
          child: Row(
            children: [
              IconTile(
                icon: AppIconsRegular.graduationCap,
                size: 36,
                radius: 10,
                background: hasPeriod
                    ? c.primary.withValues(alpha: context.isDark ? 0.25 : 0.16)
                    : c.bg,
                foreground: hasPeriod ? c.accent : c.textMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.periodMenuActiveLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: c.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      active?.name ?? l10n.noPeriodShort,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        color: hasPeriod ? c.text : c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(AppIconsRegular.caretUpDown, size: 15, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
    final visible = subjects.take(7).toList(growable: false);
    final remaining = subjects.length - visible.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 2, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.subjectsSection.toUpperCase(),
                  style: context.textTheme.labelSmall?.copyWith(
                    color: c.textMuted,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              if (active != null)
                Tooltip(
                  message: l10n.subjectNewButton,
                  child: InkWell(
                    key: const Key('sidebar-subject-add'),
                    onTap: () => showSubjectForm(context, ref),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: Icon(
                        AppIconsRegular.plus,
                        size: 14,
                        color: c.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        if (subjects.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.outline,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.noSubjectsYet,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          )
        else ...[
          for (final subject in visible)
            _SidebarSubjectTile(
              key: Key('sidebar-subject-${subject.id}'),
              subject: subject,
              onTap: () => showSubjectForm(context, ref, subject: subject),
            ),
          if (remaining > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 8, 0),
              child: Text(
                l10n.sidebarMoreSubjects(remaining),
                style: context.textTheme.labelSmall?.copyWith(
                  color: c.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _SidebarSubjectTile extends StatelessWidget {
  const _SidebarSubjectTile({
    super.key,
    required this.subject,
    required this.onTap,
  });

  final Subject subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(subject.color),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  subject.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.collapsed, required this.onTap});

  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final shape = BorderRadius.circular(14);

    final button = Material(
      color: Colors.transparent,
      borderRadius: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('sidebar-add-button'),
        onTap: onTap,
        child: Ink(
          height: 48,
          width: collapsed ? 48 : double.infinity,
          decoration: BoxDecoration(
            color: c.accent,
            borderRadius: shape,
            border: Border.all(color: c.accentBorder),
            boxShadow: context.isDark
                ? [
                    BoxShadow(
                      color: c.accent.withValues(alpha: 0.20),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(AppIconsRegular.plus, size: 18, color: c.onAccent),
              if (!collapsed) ...[
                const SizedBox(width: 8),
                Text(
                  l10n.add,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: c.onAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      label: l10n.add,
      child: collapsed ? Tooltip(message: l10n.add, child: button) : button,
    );
  }
}
