import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/time/date_utils.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/empty_state_panel.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/academic_period.dart';
import 'period_actions.dart';
import 'period_localizations.dart';
import 'providers/period_providers.dart';

/// Lists, creates, edits, activates, and deletes academic terms.
class PeriodsPage extends ConsumerWidget {
  const PeriodsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final periodsAsync = ref.watch(allPeriodsProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 640 ? 32.0 : 20.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 110),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: l10n.periodsTitle,
                    subtitle: l10n.periodsSubtitle,
                    leading: BoardIconButton(
                      icon: AppIconsRegular.arrowLeft,
                      tooltip: l10n.backTooltip,
                      onPressed: () => context.go('/settings'),
                    ),
                    trailing: FilledButton.icon(
                      key: const Key('period-new-button'),
                      onPressed: () => showPeriodForm(context, ref),
                      icon: const Icon(AppIconsRegular.plus, size: 17),
                      label: Text(l10n.periodNewButton),
                    ),
                  ),
                  const SizedBox(height: 28),
                  periodsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 64),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, _) => EmptyStatePanel(
                      icon: AppIconsRegular.warningCircle,
                      title: l10n.periodActionError,
                      body: l10n.genericError,
                    ),
                    data: (periods) {
                      if (periods.isEmpty) {
                        return EmptyStatePanel(
                          icon: AppIconsRegular.calendarDots,
                          title: l10n.periodEmptyTitle,
                          body: l10n.periodEmptyBody,
                          action: FilledButton.icon(
                            key: const Key('period-empty-action'),
                            onPressed: () => showPeriodForm(context, ref),
                            icon: const Icon(AppIconsRegular.plus, size: 17),
                            label: Text(l10n.periodEmptyAction),
                          ),
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < periods.length; i++) ...[
                            if (i > 0) const SizedBox(height: 14),
                            PeriodCard(period: periods[i]),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Icon(
                                AppIconsRegular.shieldCheck,
                                size: 15,
                                color: c.textMuted,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  l10n.settingsAccountlessBody,
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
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

enum _PeriodMenuAction { edit, activate, delete }

/// Card summarizing one academic term.
class PeriodCard extends ConsumerWidget {
  const PeriodCard({super.key, required this.period});

  final AcademicPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final active = period.isActive;

    return BoardCard(
      key: Key('period-card-${period.id}'),
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      gradient: active
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [c.surface, c.bg],
            )
          : null,
      borderColor: active ? c.heroBorder.withValues(alpha: 0.75) : c.outline,
      boxShadow: active && context.isDark
          ? [
              BoxShadow(
                color: c.primary.withValues(alpha: 0.16),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ]
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(
            icon: AppIconsRegular.graduationCap,
            size: 48,
            background: active
                ? c.primary.withValues(alpha: context.isDark ? 0.24 : 0.14)
                : c.iconTile,
            foreground: active ? c.accent : c.primaryBright,
            borderColor: active
                ? c.heroBorder.withValues(alpha: 0.55)
                : Colors.transparent,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        period.name,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (active)
                        _SmallBadge(
                          label: l10n.periodActiveBadge,
                          icon: AppIconsFill.checkCircle,
                          background: c.primary,
                          foreground: c.onPrimary,
                          borderColor: c.primary,
                        ),
                      _SmallBadge(
                        label: periodKindLabel(l10n, period.kind),
                        background: c.inputFill.withValues(alpha: 0.7),
                        foreground: c.textMuted,
                        borderColor: c.outline,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Icon(
                        AppIconsRegular.calendarBlank,
                        size: 15,
                        color: c.textMuted,
                      ),
                      Text(
                        l10n.periodDateRange(
                          formatMediumDate(context, period.startDate),
                          formatMediumDate(context, period.endDate),
                        ),
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                      Text(
                        '· ${_durationLabel(l10n, period.startDate, period.endDate)}',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: c.textMuted.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                  if (active) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          AppIconsRegular.shieldCheck,
                          size: 14,
                          color: c.primaryBright,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            l10n.periodActiveNote,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: c.primaryBright,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          PopupMenuButton<_PeriodMenuAction>(
            key: Key('period-menu-${period.id}'),
            tooltip: l10n.periodOptionsTooltip,
            padding: EdgeInsets.zero,
            icon: Icon(
              AppIconsRegular.dotsThreeVertical,
              color: c.textMuted,
              size: 20,
            ),
            onSelected: (action) {
              switch (action) {
                case _PeriodMenuAction.edit:
                  showPeriodForm(context, ref, period: period);
                case _PeriodMenuAction.activate:
                  activatePeriod(context, ref, period.id);
                case _PeriodMenuAction.delete:
                  confirmDeletePeriod(context, ref, period);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _PeriodMenuAction.edit,
                child: _MenuRow(
                  icon: AppIconsRegular.pencilSimple,
                  label: l10n.edit,
                ),
              ),
              if (!active)
                PopupMenuItem(
                  value: _PeriodMenuAction.activate,
                  child: _MenuRow(
                    icon: AppIconsRegular.checkCircle,
                    label: l10n.periodActivate,
                  ),
                ),
              PopupMenuItem(
                value: _PeriodMenuAction.delete,
                child: _MenuRow(
                  icon: AppIconsRegular.trash,
                  label: l10n.delete,
                  color: c.danger,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _durationLabel(AppLocalizations l10n, DateTime start, DateTime end) {
    final days = dateOnly(end).difference(dateOnly(start)).inDays + 1;
    return l10n.periodDurationDays(days);
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final effective = color ?? c.text;
    return Row(
      children: [
        Icon(icon, size: 17, color: effective),
        const SizedBox(width: 10),
        Text(
          label,
          style: context.textTheme.bodyMedium?.copyWith(color: effective),
        ),
      ],
    );
  }
}

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({
    required this.label,
    required this.background,
    required this.foreground,
    required this.borderColor,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
