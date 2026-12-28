import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';

/// Pill-shaped selectable chip (filters, term kind, theme, and language).
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.unselectedBackground,
    this.semanticSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? unselectedBackground;
  final bool? semanticSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(999);
    return Semantics(
      button: true,
      selected: semanticSelected ?? selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: shape,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: selected
                  ? c.primary
                  : (unselectedBackground ?? c.inputFill),
              borderRadius: shape,
              border: Border.all(color: selected ? c.primary : c.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 15,
                    color: selected ? c.onPrimary : c.textMuted,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: selected ? c.onPrimary : c.text,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
