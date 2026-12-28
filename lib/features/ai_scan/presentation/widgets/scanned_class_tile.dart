import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/build_context_x.dart';
import '../../../../core/time/date_formatting.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../domain/schedule_scan.dart';

/// Preview tile for a class detected in a timetable image or PDF.
class ScannedClassTile extends StatelessWidget {
  const ScannedClassTile({
    super.key,
    required this.item,
    required this.onRemove,
  });

  final ScannedClass item;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final weekdayDate = DateTime(2024, 1, 1 + (item.weekday - 1));
    final timeText =
        '${formatMinutesOfDay(context, item.startMinute)} – '
        '${formatMinutesOfDay(context, item.endMinute)}';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: c.inputFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.subjectName,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppIconsRegular.clock,
                          size: 14,
                          color: c.primaryBright,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${formatShortWeekday(context, weekdayDate)} · '
                          '$timeText',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: c.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    if (item.room != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppIconsRegular.mapPin,
                            size: 14,
                            color: c.primaryBright,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.room!,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ),
                    if (item.teacherName != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppIconsRegular.chalkboardTeacher,
                            size: 14,
                            color: c.primaryBright,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.teacherName!,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            key: Key('scan-class-remove-${item.subjectName}-${item.weekday}'),
            tooltip: l10n.delete,
            onPressed: onRemove,
            icon: Icon(AppIconsRegular.x, size: 16, color: c.textMuted),
          ),
        ],
      ),
    );
  }
}
