import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/sheet_container.dart';
import '../domain/academic_period.dart';
import 'period_localizations.dart';
import 'providers/period_providers.dart';

const periodPickerNewValue = '__new_period__';
const periodPickerManageValue = '__manage_periods__';

/// Bottom sheet listing all terms. Pops with a period id to activate, or one
/// of the action sentinel values above.
class PeriodPickerSheet extends ConsumerWidget {
  const PeriodPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final periodsAsync = ref.watch(allPeriodsProvider);

    return SheetContainer(
      maxHeightFactor: 0.86,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.periodPickerTitle,
                  style: context.textTheme.headlineSmall,
                ),
              ),
              BoardCloser(onTap: () => Navigator.of(context).pop()),
            ],
          ),
          const SizedBox(height: 18),
          periodsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                l10n.periodActionError,
                style: context.textTheme.bodyMedium?.copyWith(color: c.danger),
              ),
            ),
            data: (periods) {
              if (periods.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      IconTile(
                        icon: AppIconsRegular.calendarDots,
                        background: c.inputFill,
                        borderColor: c.outline,
                        foreground: c.textMuted,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          l10n.periodPickerEmpty,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < periods.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    _PeriodOption(period: periods[i]),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Divider(color: c.outline),
          const SizedBox(height: 10),
          _PickerAction(
            key: const Key('period-picker-new'),
            icon: AppIconsRegular.calendarPlus,
            label: l10n.periodMenuNew,
            onTap: () => Navigator.of(context).pop(periodPickerNewValue),
          ),
          const SizedBox(height: 4),
          _PickerAction(
            key: const Key('period-picker-manage'),
            icon: AppIconsRegular.slidersHorizontal,
            label: l10n.periodMenuManage,
            onTap: () => Navigator.of(context).pop(periodPickerManageValue),
          ),
        ],
      ),
    );
  }
}

class _PeriodOption extends StatelessWidget {
  const _PeriodOption({required this.period});

  final AcademicPeriod period;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final shape = BorderRadius.circular(14);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('period-option-${period.id}'),
        borderRadius: shape,
        onTap: () =>
            Navigator.of(context).pop(period.isActive ? null : period.id),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: period.isActive ? c.surface : c.inputFill,
            borderRadius: shape,
            border: Border.all(
              color: period.isActive ? c.heroBorder : c.outline,
            ),
          ),
          child: Row(
            children: [
              IconTile(
                icon: AppIconsRegular.graduationCap,
                background: period.isActive
                    ? c.primary.withValues(alpha: 0.2)
                    : c.bg,
                foreground: period.isActive ? c.accent : c.primaryBright,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      period.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${periodKindLabel(l10n, period.kind)} · '
                      '${formatMediumDate(context, period.startDate)} – '
                      '${formatMediumDate(context, period.endDate)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (period.isActive)
                Icon(AppIconsFill.checkCircle, size: 21, color: c.primaryBright)
              else
                Icon(AppIconsRegular.caretRight, size: 16, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerAction extends StatelessWidget {
  const _PickerAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 19, color: c.primaryBright),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: context.textTheme.titleSmall)),
            ],
          ),
        ),
      ),
    );
  }
}
