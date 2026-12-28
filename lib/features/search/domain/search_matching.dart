/// Small, dependency-free text matching helpers for the global search.
///
/// Matching is case-insensitive and ignores common Spanish diacritics, so
/// typing `fisica` finds `Física` and `matematicas` finds `Matemáticas`.
library;

const Map<String, String> _diacritics = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'ã': 'a',
  'å': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ñ': 'n',
  'ç': 'c',
};

/// Lowercases [input] and strips common diacritics.
String normalizeSearchText(String input) {
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_diacritics[char] ?? char);
  }
  return buffer.toString();
}

/// Splits a raw query into normalized, non-empty whitespace-separated tokens.
List<String> searchTokens(String query) {
  return normalizeSearchText(query)
      .split(RegExp(r'\s+'))
      .where((token) => token.isNotEmpty)
      .toList();
}

/// Returns true when every token appears in at least one of [fields].
///
/// An empty token list never matches, so callers can treat an empty query as
/// "nothing to search for" without a separate branch.
bool matchesSearchTokens(Iterable<String?> fields, List<String> tokens) {
  if (tokens.isEmpty) return false;
  final haystack = fields
      .whereType<String>()
      .map(normalizeSearchText)
      .join(' ');
  return tokens.every(haystack.contains);
}
