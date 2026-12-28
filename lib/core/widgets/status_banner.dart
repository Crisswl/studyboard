import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';

/// Inline feedback banner used for errors and confirmations inside cards.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.message,
    required this.icon,
    required this.foreground,
    required this.background,
    required this.border,
  });

  final String message;
  final IconData icon;
  final Color foreground;
  final Color background;
  final Color border;

  /// Error styling using the current theme colors.
  factory StatusBanner.error(
    BuildContext context, {
    Key? key,
    required String message,
    required IconData icon,
  }) {
    final c = context.colors;
    return StatusBanner(
      key: key,
      message: message,
      icon: icon,
      foreground: c.danger,
      background: c.dangerSurface,
      border: c.dangerBorder,
    );
  }

  /// Confirmation/notice styling using the current theme colors.
  factory StatusBanner.notice(
    BuildContext context, {
    Key? key,
    required String message,
    required IconData icon,
  }) {
    final c = context.colors;
    return StatusBanner(
      key: key,
      message: message,
      icon: icon,
      foreground: c.accent,
      background: c.inputFill,
      border: c.outline,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.text,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
