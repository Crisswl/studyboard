import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';
import 'app_icons.dart';

/// Shared sheet shell: centered, max-width constrained, rounded top corners,
/// and able to resize when the on-screen keyboard appears.
class SheetContainer extends StatelessWidget {
  const SheetContainer({
    super.key,
    required this.child,
    this.maxWidth = 600,
    this.maxHeightFactor = 0.92,
    this.padding = const EdgeInsets.fromLTRB(24, 10, 24, 24),
  });

  final Widget child;
  final double maxWidth;
  final double maxHeightFactor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: media.size.height * maxHeightFactor,
        ),
        child: Material(
          color: c.bg,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            side: BorderSide(color: c.outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Small grab handle centered at the top of a bottom sheet.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Container(
        width: 42,
        height: 4,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: c.textMuted.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}

/// Small circular close button reused by sheets.
class BoardCloser extends StatelessWidget {
  const BoardCloser({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: 36,
      height: 36,
      child: Material(
        color: Colors.transparent,
        shape: CircleBorder(side: BorderSide(color: c.outline)),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          onPressed: onTap,
          tooltip: context.l10n.close,
          padding: EdgeInsets.zero,
          iconSize: 16,
          icon: const Icon(AppIconsRegular.x),
        ),
      ),
    );
  }
}
