import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/time/date_utils.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/empty_state_panel.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../periods/presentation/period_actions.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../domain/period_break.dart';
import 'break_actions.dart';
import 'providers/break_providers.dart';

/// Recess manager: holidays and pauses that hide classes for a date range.
class BreaksPage extends ConsumerWidget {
  const BreaksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final breaks = ref.watch(breaksProvider).value ?? const <PeriodBreak>[];
    final today = dateOnly(DateTime.now());
    final todayBreak = findBreakOn(breaks, today);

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
                    title: l10n.breaksTitle,
                    subtitle: l10n.breaksSubtitle,
                    leading: BoardIconButton(
                      icon: AppIconsRegular.arrowLeft,
                      tooltip: l10n.backTooltip,
                      onPressed: () => context.go('/explore'),
                    ),
                    trailing: FilledButton.icon(
                      key: const Key('breaks-new-button'),
                      onPressed: active == null
                          ? null
                          : () => showBreakForm(context, ref),
                      icon: const Icon(AppIconsRegular.plus, size: 17),
                      label: Text(l10n.breaksNewButton),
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
                    if (todayBreak != null) ...[
                      BoardCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        borderColor: c.heroBorder.withValues(alpha: 0.6),
                        child: Row(
                          children: [
                            Icon(
                              AppIconsRegular.coffee,
                              size: 18,
                              color: c.accent,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.breaksActiveToday(todayBreak.name),
                                key: const Key('breaks-today-banner'),
                                style: context.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (breaks.isEmpty)
                      EmptyStatePanel(
                        icon: AppIconsRegular.calendarMinus,
                        title: l10n.breaksEmptyTitle,
                        body: l10n.breaksEmptyBody,
                        action: FilledButton.icon(
                          key: const Key('breaks-empty-action'),
                          onPressed: () => showBreakForm(context, ref),
                          icon: const Icon(AppIconsRegular.plus, size: 17),
                          label: Text(l10n.breaksNewButton),
                        ),
                      )
                    else
                      BoardCard(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            for (var i = 0; i < breaks.length; i++) ...[
                              if (i > 0) Divider(height: 1, color: c.outline),
                              _BreakRow(
                                key: Key('break-row-${breaks[i].id}'),
                                item: breaks[i],
                                onEdit: () => showBreakForm(
                                  context,
                                  ref,
                                  breakItem: breaks[i],
                                ),
                                onDelete: () =>
                                    confirmDeleteBreak(context, ref, breaks[i]),
                              ),
                            ],
                          ],
                        ),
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

class _BreakRow extends StatelessWidget {
  const _BreakRow({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final PeriodBreak item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(
            icon: AppIconsRegular.coffee,
            size: 40,
            radius: 11,
            foreground: c.accent,
            background: c.surface,
            borderColor: c.heroBorder.withValues(alpha: 0.4),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${formatMediumDate(context, item.startDate)} – '
                  '${formatMediumDate(context, item.endDate)} · '
                  '${l10n.breaksDays(item.dayCount)}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                  ),
                ),
                if (item.note != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.note!,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            key: Key('break-edit-${item.id}'),
            tooltip: l10n.edit,
            onPressed: onEdit,
            icon: const Icon(AppIconsRegular.pencilSimple, size: 18),
          ),
          IconButton(
            key: Key('break-delete-${item.id}'),
            tooltip: l10n.delete,
            onPressed: onDelete,
            icon: Icon(AppIconsRegular.trash, size: 18, color: c.danger),
          ),
        ],
      ),
    );
  }
}
