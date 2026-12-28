import 'package:flutter_test/flutter_test.dart';
import 'package:studyboard/features/search/domain/search_matching.dart';

void main() {
  test('normalizes case and common Spanish diacritics', () {
    expect(normalizeSearchText('Cálculo Diferencial'), 'calculo diferencial');
    expect(normalizeSearchText('FÍSICA  Y  ÑANDÚ'), 'fisica  y  nandu');
    expect(normalizeSearchText('Programación'), 'programacion');
  });

  test('splits queries into tokens ignoring extra whitespace', () {
    expect(searchTokens('  cálculo   integral '), ['calculo', 'integral']);
    expect(searchTokens('   '), isEmpty);
  });

  test('matches every token across any field and ignores empty queries', () {
    final fields = ['Parcial de Cálculo', 'Integrales por partes', null];
    expect(matchesSearchTokens(fields, searchTokens('calculo')), isTrue);
    expect(
      matchesSearchTokens(fields, searchTokens('parcial integral')),
      isTrue,
    );
    expect(
      matchesSearchTokens(fields, searchTokens('calculo examen')),
      isFalse,
    );
    expect(matchesSearchTokens(fields, searchTokens('')), isFalse);
    expect(matchesSearchTokens([null, ''], searchTokens('algo')), isFalse);
  });
}
