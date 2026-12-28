import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/app_info.dart';
import '../../../core/extensions/build_context_x.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../export/presentation/export_actions.dart';

/// Local settings: appearance, language, data shortcuts, and about info.
/// There are no accounts, passwords, or subscriptions in StudyBoard.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final prefs = ref.watch(appPreferencesProvider);
    final notifier = ref.read(appPreferencesProvider.notifier);

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 720 ? 32.0 : 20.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 112),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: l10n.settingsTitle,
                    subtitle: l10n.settingsSubtitle,
                  ),
                  const SizedBox(height: 24),
                  BoardCard(
                    radius: 18,
                    padding: const EdgeInsets.all(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [c.blueBannerStart, c.blueBannerEnd],
                    ),
                    borderColor: c.primaryBright.withValues(alpha: 0.55),
                    boxShadow: [
                      BoxShadow(
                        color: c.blueBannerStart.withValues(alpha: 0.22),
                        blurRadius: 28,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconTile(
                          icon: AppIconsRegular.lockOpen,
                          size: 46,
                          radius: 13,
                          background: Colors.white.withValues(alpha: 0.16),
                          foreground: Colors.white,
                          borderColor: Colors.white.withValues(alpha: 0.24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.settingsAccountlessTitle,
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.settingsAccountlessBody,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.84),
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _SectionLabel(text: l10n.appearanceSection),
                  const SizedBox(height: 10),
                  BoardCard(
                    padding: const EdgeInsets.all(18),
                    child: LayoutBuilder(
                      builder: (context, inner) {
                        final themeBlock = _PreferenceBlock(
                          icon: AppIconsRegular.palette,
                          label: l10n.themeLabel,
                          children: [
                            ChoicePill(
                              key: const Key('theme-option-system'),
                              label: l10n.themeSystem,
                              selected: prefs.themeMode == AppThemeMode.system,
                              onTap: () =>
                                  notifier.setThemeMode(AppThemeMode.system),
                            ),
                            ChoicePill(
                              key: const Key('theme-option-light'),
                              label: l10n.themeLight,
                              selected: prefs.themeMode == AppThemeMode.light,
                              onTap: () =>
                                  notifier.setThemeMode(AppThemeMode.light),
                            ),
                            ChoicePill(
                              key: const Key('theme-option-dark'),
                              label: l10n.themeDark,
                              selected: prefs.themeMode == AppThemeMode.dark,
                              onTap: () =>
                                  notifier.setThemeMode(AppThemeMode.dark),
                            ),
                          ],
                        );

                        final languageBlock = _PreferenceBlock(
                          icon: AppIconsRegular.translate,
                          label: l10n.languageLabel,
                          children: [
                            ChoicePill(
                              key: const Key('language-option-system'),
                              label: l10n.languageSystem,
                              selected: prefs.language == AppLanguage.system,
                              onTap: () =>
                                  notifier.setLanguage(AppLanguage.system),
                            ),
                            ChoicePill(
                              key: const Key('language-option-es'),
                              label: l10n.languageSpanish,
                              selected: prefs.language == AppLanguage.spanish,
                              onTap: () =>
                                  notifier.setLanguage(AppLanguage.spanish),
                            ),
                            ChoicePill(
                              key: const Key('language-option-en'),
                              label: l10n.languageEnglish,
                              selected: prefs.language == AppLanguage.english,
                              onTap: () =>
                                  notifier.setLanguage(AppLanguage.english),
                            ),
                          ],
                        );

                        if (inner.maxWidth < 680) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              themeBlock,
                              Divider(height: 34, color: c.outline),
                              languageBlock,
                            ],
                          );
                        }
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: themeBlock),
                              VerticalDivider(
                                width: 36,
                                thickness: 1,
                                color: c.outline,
                              ),
                              Expanded(child: languageBlock),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),
                  _SectionLabel(text: l10n.dataSection),
                  const SizedBox(height: 10),
                  BoardCard(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        _SettingsNavRow(
                          key: const Key('settings-periods-row'),
                          icon: AppIconsRegular.graduationCap,
                          title: l10n.dataPeriodsTitle,
                          subtitle: l10n.dataPeriodsSubtitle,
                          onTap: () => context.go('/settings/periods'),
                        ),
                        Divider(
                          height: 1,
                          indent: 64,
                          endIndent: 10,
                          color: c.outline.withValues(alpha: 0.55),
                        ),
                        _SettingsNavRow(
                          key: const Key('settings-pdf-import-row'),
                          icon: AppIconsRegular.note,
                          title: l10n.dataPdfImportTitle,
                          subtitle: l10n.dataPdfImportSubtitle,
                          onTap: () => context.go('/settings/import-schedule'),
                        ),
                        Divider(
                          height: 1,
                          indent: 64,
                          endIndent: 10,
                          color: c.outline.withValues(alpha: 0.55),
                        ),
                        _SettingsNavRow(
                          key: const Key('settings-export-row'),
                          icon: AppIconsRegular.calendarStar,
                          title: l10n.dataExportTitle,
                          subtitle: l10n.dataExportSubtitle,
                          onTap: () => exportActivePeriodAsIcs(context, ref),
                        ),
                        Divider(
                          height: 1,
                          indent: 64,
                          endIndent: 10,
                          color: c.outline.withValues(alpha: 0.55),
                        ),
                        _SettingsNavRow(
                          key: const Key('settings-groups-row'),
                          icon: AppIconsRegular.users,
                          title: l10n.dataGroupsTitle,
                          subtitle: l10n.dataGroupsSubtitle,
                          onTap: () => context.go('/groups'),
                        ),
                        Divider(
                          height: 1,
                          indent: 64,
                          endIndent: 10,
                          color: c.outline.withValues(alpha: 0.55),
                        ),
                        _SettingsNavRow(
                          key: const Key('settings-sync-row'),
                          icon: AppIconsRegular.shieldCheck,
                          title: l10n.dataSyncTitle,
                          subtitle: l10n.dataSyncSubtitle,
                          onTap: () => context.go('/sync'),
                        ),
                        Divider(
                          height: 1,
                          indent: 64,
                          endIndent: 10,
                          color: c.outline.withValues(alpha: 0.55),
                        ),
                        _SettingsNavRow(
                          key: const Key('settings-scan-row'),
                          icon: AppIconsRegular.magnifyingGlass,
                          title: l10n.dataAiScanTitle,
                          subtitle: l10n.dataAiScanSubtitle,
                          onTap: () => context.go('/scan'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _SectionLabel(text: l10n.aboutSection),
                  const SizedBox(height: 10),
                  BoardCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconTile(
                              icon: AppIconsRegular.info,
                              size: 44,
                              foreground: c.accent,
                              background: c.surface,
                              borderColor: c.heroBorder.withValues(alpha: 0.4),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                l10n.aboutDescription,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: c.textMuted,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Divider(color: c.outline),
                        const SizedBox(height: 14),
                        _InfoRow(
                          label: l10n.versionLabel,
                          value: AppInfo.version,
                        ),
                        const SizedBox(height: 12),
                        _InfoRow(
                          label: l10n.licenseLabel,
                          value: l10n.licenseValue,
                        ),
                      ],
                    ),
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text.toUpperCase(),
        style: context.textTheme.labelSmall?.copyWith(
          color: c.textMuted,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _PreferenceBlock extends StatelessWidget {
  const _PreferenceBlock({
    required this.icon,
    required this.label,
    required this.children,
  });

  final IconData icon;
  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconTile(
              icon: icon,
              size: 38,
              radius: 11,
              foreground: c.primaryBright,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                label,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: children),
      ],
    );
  }
}

class _SettingsNavRow extends StatelessWidget {
  const _SettingsNavRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(13);
    return Material(
      color: Colors.transparent,
      borderRadius: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              IconTile(
                icon: icon,
                size: 44,
                foreground: c.accent,
                background: c.surface,
                borderColor: c.heroBorder.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(AppIconsRegular.caretRight, size: 17, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: context.textTheme.bodyMedium?.copyWith(color: c.textMuted),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          style: context.textTheme.labelLarge?.copyWith(
            color: c.text,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
