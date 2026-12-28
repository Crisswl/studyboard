/// A local study group with its members.
class StudyGroup {
  const StudyGroup({
    required this.id,
    required this.periodId,
    required this.name,
    required this.color,
    required this.members,
    this.subjectId,
    this.description,
    this.meetingNote,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String periodId;
  final String? subjectId;
  final String name;
  final String? description;
  final String? meetingNote;

  /// Opaque ARGB color (`0xAARRGGBB`).
  final int color;
  final List<StudyGroupMember> members;
  final DateTime createdAt;
  final DateTime updatedAt;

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

/// A person in a local study group.
class StudyGroupMember {
  const StudyGroupMember({
    required this.id,
    required this.groupId,
    required this.name,
    this.contact,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String groupId;
  final String name;
  final String? contact;
  final DateTime createdAt;
  final DateTime updatedAt;
}
