import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/shortcuts/shortcut_labels.dart';
import '../../../core/widgets/study_board_logo.dart';
import '../../search/presentation/quick_add_sheet.dart';
import '../../search/presentation/search_sheet.dart';
import 'nav_destinations.dart';
import 'widgets/app_sidebar.dart';
import 'widgets/right_rail.dart';

const double _mobileBreakpoint = 760;
const double _railBreakpoint = 1320;
const double _autoCollapseBreakpoint = 1120;

/// Responsive three-zone layout: sidebar, workspace, and contextual right rail.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool? _collapsedOverride;

  void _navigate(String target, String currentPath) {
    if (target == currentPath) return;
    context.go(target);
  }

  void _toggleCollapse(bool currentCollapsed) {
    setState(() => _collapsedOverride = !currentCollapsed);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final currentPath = GoRouterState.of(context).uri.path;
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < _mobileBreakpoint;
    final autoCollapsed = width < _autoCollapseBreakpoint;
    final collapsed = _collapsedOverride ?? autoCollapsed;
    final showRail = width >= _railBreakpoint;
    final showFab = const {
      '/',
      '/agenda',
      '/schedule',
      '/explore',
    }.contains(currentPath);

    final shortcutBindings = <ShortcutActivator, VoidCallback>{};
    const digitKeys = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit5,
    ];
    for (final destination in shellDestinations) {
      final key = digitKeys[destination.shortcutDigit - 1];
      void go() => _navigate(destination.path, currentPath);
      shortcutBindings[SingleActivator(key, meta: true)] = go;
      shortcutBindings[SingleActivator(key, control: true)] = go;
    }
    void openSearch() => showSearchSheet(context);
    shortcutBindings[const SingleActivator(
          LogicalKeyboardKey.keyK,
          meta: true,
        )] =
        openSearch;
    shortcutBindings[const SingleActivator(
          LogicalKeyboardKey.keyK,
          control: true,
        )] =
        openSearch;

    final workspace = Column(
      children: [
        if (isMobile)
          _MobileHeader(
            onMenu: () => _scaffoldKey.currentState?.openDrawer(),
            onSearch: () => showSearchSheet(context),
          ),
        Expanded(child: widget.child),
      ],
    );

    final center = Stack(
      children: [
        Positioned.fill(child: workspace),
        if (showFab)
          Positioned(
            right: isMobile ? 16 : 26,
            bottom: isMobile ? 18 : 26,
            child: const _GlobalAddFab(),
          ),
      ],
    );

    final body = Row(
      children: [
        if (!isMobile)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(color: c.outline.withValues(alpha: 0.55)),
              ),
            ),
            child: AppSidebar(
              currentPath: currentPath,
              collapsed: collapsed,
              onNavigate: (target) => _navigate(target, currentPath),
              onToggleCollapse: () => _toggleCollapse(collapsed),
            ),
          ),
        Expanded(child: center),
        if (showRail) const RightRail(),
      ],
    );

    return CallbackShortcuts(
      bindings: shortcutBindings,
      child: Focus(
        autofocus: true,
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: c.canvas,
          drawer: isMobile
              ? Drawer(
                  backgroundColor: c.bg,
                  shape: const RoundedRectangleBorder(),
                  child: Builder(
                    builder: (drawerContext) {
                      return SafeArea(
                        right: false,
                        child: AppSidebar(
                          currentPath: currentPath,
                          collapsed: false,
                          onNavigate: (target) {
                            Navigator.of(drawerContext).pop();
                            _navigate(target, currentPath);
                          },
                          onToggleCollapse: () =>
                              Navigator.of(drawerContext).pop(),
                        ),
                      );
                    },
                  ),
                )
              : null,
          body: SafeArea(bottom: !isMobile, child: body),
          bottomNavigationBar: isMobile
              ? _MobileBottomBar(
                  currentPath: currentPath,
                  onNavigate: (target) => _navigate(target, currentPath),
                )
              : null,
        ),
      ),
    );
  }
}

class _GlobalAddFab extends ConsumerWidget {
  const _GlobalAddFab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    return Tooltip(
      message: l10n.add,
      child: Semantics(
        button: true,
        label: l10n.add,
        child: SizedBox(
          width: 58,
          height: 58,
          child: Material(
            color: c.primary,
            shape: CircleBorder(
              side: BorderSide(color: c.primaryBright.withValues(alpha: 0.55)),
            ),
            elevation: 8,
            shadowColor: c.primary.withValues(alpha: 0.5),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const Key('global-add-fab'),
              onTap: () => showQuickAddSheet(context, ref),
              child: Icon(AppIconsRegular.plus, size: 24, color: c.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileHeader extends StatelessWidget {
  const _MobileHeader({required this.onMenu, required this.onSearch});

  final VoidCallback onMenu;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(
          bottom: BorderSide(color: c.outline.withValues(alpha: 0.65)),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('mobile-menu-button'),
            tooltip: l10n.expandSidebarTooltip,
            onPressed: onMenu,
            icon: const Icon(AppIconsRegular.list, size: 21),
          ),
          const SizedBox(width: 2),
          const StudyBoardMark(size: 28),
          const SizedBox(width: 8),
          const StudyBoardWordmark(fontSize: 17),
          const Spacer(),
          IconButton(
            tooltip: l10n.searchTooltipShortcut(searchShortcutLabel),
            onPressed: onSearch,
            icon: const Icon(AppIconsRegular.magnifyingGlass, size: 20),
          ),
        ],
      ),
    );
  }
}

class _MobileBottomBar extends StatelessWidget {
  const _MobileBottomBar({required this.currentPath, required this.onNavigate});

  final String currentPath;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(
          top: BorderSide(color: c.outline.withValues(alpha: 0.75)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 7, 6, 6),
          child: Row(
            children: [
              for (final destination in shellDestinations)
                Expanded(
                  child: _BottomNavItem(
                    destination: destination,
                    active: isDestinationActive(destination.path, currentPath),
                    label: destination.label(l10n),
                    onTap: () => onNavigate(destination.path),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.destination,
    required this.active,
    required this.label,
    required this.onTap,
  });

  final ShellDestination destination;
  final bool active;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(12);
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('bottom-nav-${destination.path}'),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
            decoration: BoxDecoration(
              color: active ? c.surface : Colors.transparent,
              borderRadius: shape,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  active ? destination.activeIcon : destination.icon,
                  size: 20,
                  color: active
                      ? (context.isDark ? c.accent : c.primary)
                      : c.textMuted,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    color: active ? c.text : c.textMuted,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
