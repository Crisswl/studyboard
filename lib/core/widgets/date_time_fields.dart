import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';
import '../time/date_formatting.dart';
import 'app_icons.dart';

/// Tappable date field matching the app's filled input style.
class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.label,
    required this.date,
    required this.onTap,
    this.icon = AppIconsRegular.calendarBlank,
  });

  final String label;
  final DateTime date;
  final VoidCallback? onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textTheme.labelLarge),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: shape,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: c.inputFill,
                borderRadius: shape,
                border: Border.all(color: c.outline),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: c.primaryBright),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      formatMediumDate(context, date),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(AppIconsRegular.caretDown, size: 15, color: c.textMuted),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tappable time field matching the app's filled input style.
class AppTimeField extends StatelessWidget {
  const AppTimeField({
    super.key,
    required this.label,
    required this.time,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final TimeOfDay time;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(12);
    final display = MaterialLocalizations.of(context)
        .formatTimeOfDay(time, alwaysUse24HourFormat: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textTheme.labelLarge),
        const SizedBox(height: 8),
        Opacity(
          opacity: enabled ? 1 : 0.55,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: enabled ? onTap : null,
              borderRadius: shape,
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: c.inputFill,
                  borderRadius: shape,
                  border: Border.all(color: c.outline),
                ),
                child: Row(
                  children: [
                    Icon(
                      AppIconsRegular.clock,
                      size: 18,
                      color: c.primaryBright,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        display,
                        style: context.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      AppIconsRegular.caretDown,
                      size: 15,
                      color: c.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
