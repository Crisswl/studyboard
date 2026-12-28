import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Enables drag-to-scroll with a mouse on web and desktop, while keeping
/// touch and trackpad behavior unchanged.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };
}
