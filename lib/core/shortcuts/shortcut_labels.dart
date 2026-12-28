import 'package:flutter/foundation.dart';

/// Whether shortcut hints should use the macOS Command symbol.
///
/// Web builds always show `Ctrl` because browsers reserve several `⌘` combos,
/// even though both Meta and Control bindings are accepted at runtime.
bool get usesCommandShortcutLabels =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

/// Label for a destination shortcut such as `⌘1` or `Ctrl 1`.
String digitShortcutLabel(int digit) =>
    usesCommandShortcutLabels ? '⌘$digit' : 'Ctrl $digit';

/// Label for the shortcut that opens global search.
String get searchShortcutLabel => usesCommandShortcutLabels ? '⌘K' : 'Ctrl K';
