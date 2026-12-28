import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';
import '../../features/subjects/domain/subject.dart';

/// Rounded color tile with the subject's initials.
class SubjectAvatar extends StatelessWidget {
  const SubjectAvatar({
    super.key,
    required this.subject,
    this.size = 42,
    this.radius = 12,
    this.filled = true,
  });

  final Subject subject;
  final double size;
  final double radius;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final color = Color(subject.color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: filled
            ? color.withValues(alpha: context.isDark ? 0.24 : 0.18)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      alignment: Alignment.center,
      child: Text(
        subject.initials,
        style: context.textTheme.labelMedium?.copyWith(
          color: context.isDark ? color : _darken(color),
          fontWeight: FontWeight.w800,
          fontSize: size * 0.3,
        ),
      ),
    );
  }

  Color _darken(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness * 0.55).clamp(0.0, 1.0)).toColor();
  }
}

/// Small colored dot used in lists and schedule blocks.
class SubjectDot extends StatelessWidget {
  const SubjectDot({super.key, required this.color, this.size = 9});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
