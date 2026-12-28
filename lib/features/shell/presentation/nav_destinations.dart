import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../l10n/generated/app_localizations.dart';

/// One of the five primary destinations shown in the sidebar and mobile bar.
class ShellDestination {
  const ShellDestination({
    required this.path,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.shortcutDigit,
  });

  final String path;
  final IconData icon;
  final IconData activeIcon;
  final String Function(AppLocalizations l10n) label;
  final int shortcutDigit;
}

final List<ShellDestination> shellDestinations = [
  ShellDestination(
    path: '/',
    icon: AppIconsRegular.house,
    activeIcon: AppIconsFill.house,
    label: (l10n) => l10n.navHome,
    shortcutDigit: 1,
  ),
  ShellDestination(
    path: '/agenda',
    icon: AppIconsRegular.calendarDots,
    activeIcon: AppIconsFill.calendarDots,
    label: (l10n) => l10n.navAgenda,
    shortcutDigit: 2,
  ),
  ShellDestination(
    path: '/schedule',
    icon: AppIconsRegular.calendarBlank,
    activeIcon: AppIconsFill.calendarBlank,
    label: (l10n) => l10n.navSchedule,
    shortcutDigit: 3,
  ),
  ShellDestination(
    path: '/explore',
    icon: AppIconsRegular.squaresFour,
    activeIcon: AppIconsFill.squaresFour,
    label: (l10n) => l10n.navExplore,
    shortcutDigit: 4,
  ),
  ShellDestination(
    path: '/settings',
    icon: AppIconsRegular.gearSix,
    activeIcon: AppIconsFill.gearSix,
    label: (l10n) => l10n.navSettings,
    shortcutDigit: 5,
  ),
];

bool isDestinationActive(String destinationPath, String currentPath) {
  if (destinationPath == '/settings') {
    return currentPath == '/settings' || currentPath.startsWith('/settings/');
  }
  return currentPath == destinationPath;
}
