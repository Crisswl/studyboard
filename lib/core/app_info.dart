/// Static app metadata shown in settings and tests.
abstract final class AppInfo {
  static const name = 'StudyBoard';
  static const version = '0.4.5';
  static const license = 'GPL-3.0-or-later';
}

/// Default color palette for subjects (10 curated tones).
///
/// The first ten values mirror the sidebar dots from the reference design.
abstract final class SubjectPalette {
  static const List<int> colors = [
    0xFF3662E3, // blue
    0xFF4AA2E4, // sky
    0xFF39A7B0, // teal
    0xFF54B785, // mint
    0xFF3E9B63, // green
    0xFF9BBF4A, // lime
    0xFFC18D2F, // amber
    0xFFE07A5F, // coral
    0xFFD9689A, // rose
    0xFF8B6FE8, // violet
  ];
}
