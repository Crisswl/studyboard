/// A course inside an academic term, with its own color and teacher.
class Subject {
  const Subject({
    required this.id,
    required this.periodId,
    required this.name,
    required this.color,
    required this.sortOrder,
    this.teacherName,
  });

  final String id;
  final String periodId;
  final String name;

  /// Opaque ARGB color (`0xAARRGGBB`).
  final int color;
  final int sortOrder;
  final String? teacherName;

  String get initials {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      final word = words.first;
      return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${words.first[0]}${words.last[0]}'.toUpperCase();
  }
}
