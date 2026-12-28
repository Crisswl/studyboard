import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';

/// Rounded icon tile used across cards, module lists, and navigation.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.size = 44,
    this.iconSize,
    this.background,
    this.foreground,
    this.radius = 12,
    this.borderColor,
  });

  final IconData icon;
  final double size;
  final double? iconSize;
  final Color? background;
  final Color? foreground;
  final double radius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? c.iconTile,
        borderRadius: BorderRadius.circular(radius),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: iconSize ?? size * 0.48,
        color: foreground ?? c.primaryBright,
      ),
    );
  }
}
