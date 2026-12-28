import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';
import 'board_card.dart';

/// Friendly empty state with a large icon, title, explanation, and optional CTA.
class EmptyStatePanel extends StatelessWidget {
  const EmptyStatePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BoardCard(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 20 : 32,
        vertical: compact ? 24 : 40,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: compact ? 64 : 76,
                height: compact ? 64 : 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.surface.withValues(alpha: context.isDark ? 0.7 : 1),
                  border: Border.all(color: c.outline),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: compact ? 28 : 34,
                  color: c.primaryBright,
                ),
              ),
              SizedBox(height: compact ? 16 : 22),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),
              Text(
                body,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyLarge?.copyWith(
                  color: c.textMuted,
                  height: 1.5,
                ),
              ),
              if (action != null) ...[
                SizedBox(height: compact ? 18 : 24),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
