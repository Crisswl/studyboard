import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';

/// Shared page heading with optional leading control and trailing action.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.textTheme.headlineLarge),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              subtitle!,
              style: context.textTheme.bodyLarge?.copyWith(color: c.textMuted),
            ),
          ),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        final titleRow = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading != null) ...[
              Padding(padding: const EdgeInsets.only(top: 2), child: leading),
              const SizedBox(width: 14),
            ],
            Expanded(child: heading),
          ],
        );

        if (trailing == null) return titleRow;
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleRow, const SizedBox(height: 18), trailing!],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: titleRow),
            const SizedBox(width: 24),
            Padding(padding: const EdgeInsets.only(top: 4), child: trailing!),
          ],
        );
      },
    );
  }
}

/// Circular outlined icon button used for back navigation and rail controls.
class BoardIconButton extends StatelessWidget {
  const BoardIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 40,
    this.iconSize = 18,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final button = SizedBox(
      width: size,
      height: size,
      child: Material(
        color: filled ? c.inputFill : Colors.transparent,
        shape: CircleBorder(side: BorderSide(color: c.outline)),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          onPressed: onPressed,
          padding: EdgeInsets.zero,
          iconSize: iconSize,
          icon: Icon(icon),
          color: c.text,
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
