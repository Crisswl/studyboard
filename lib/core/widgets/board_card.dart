import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';

/// Base card surface: dark (or white in light mode) with a 1 px outline and
/// 18 px radius. Matches the layered surfaces from the reference design.
class BoardCard extends StatelessWidget {
  const BoardCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.gradient,
    this.borderColor,
    this.radius = 18,
    this.onTap,
    this.clipBehavior = Clip.none,
    this.boxShadow,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;
  final Clip clipBehavior;
  final List<BoxShadow>? boxShadow;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(radius);
    final decorated = Container(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? c.bg) : null,
        gradient: gradient,
        borderRadius: shape,
        border: Border.all(color: borderColor ?? c.outline),
        boxShadow: boxShadow,
      ),
      clipBehavior: clipBehavior,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: shape,
                child: Padding(padding: padding, child: child),
              ),
            ),
    );
    return decorated;
  }
}
