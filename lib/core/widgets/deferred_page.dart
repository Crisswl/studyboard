import 'package:material_ui/material_ui.dart';

import '../extensions/build_context_x.dart';
import 'app_icons.dart';

/// Hosts a screen that lives in a deferred library so its code (and heavy
/// dependencies such as the PDF parser) is only downloaded when the route is
/// opened for the first time.
///
/// The [builder] must only reference symbols from the deferred library; it is
/// invoked after [load] completes.
class DeferredPage extends StatefulWidget {
  const DeferredPage({super.key, required this.load, required this.builder});

  final Future<void> Function() load;
  final Widget Function() builder;

  @override
  State<DeferredPage> createState() => _DeferredPageState();
}

class _DeferredPageState extends State<DeferredPage> {
  Widget? _child;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await widget.load();
      if (!mounted) return;
      setState(() {
        _failed = false;
        _child = widget.builder();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = _child;
    if (child != null) return child;
    final c = context.colors;
    final l10n = context.l10n;
    return Center(
      child: _failed
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(AppIconsRegular.warningCircle, color: c.danger, size: 28),
                const SizedBox(height: 10),
                Text(
                  l10n.screenLoadError,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    setState(() => _failed = false);
                    _load();
                  },
                  child: Text(l10n.retry),
                ),
              ],
            )
          : const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
    );
  }
}
