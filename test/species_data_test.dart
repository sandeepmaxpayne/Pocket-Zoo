import 'package:flutter_test/flutter_test.dart';
import 'package:pokemon_data_app/data/species_data.dart';
import 'package:pokemon_data_app/models/species.dart';

void main() {
  test('Pocket Zoo dataset contains 36 unique species across all 7 categories', () {
    expect(kAllSpecies.length, 36);
    final ids = kAllSpecies.map((s) => s.id).toSet();
    expect(ids.length, kAllSpecies.length);
    for (final cat in SpeciesCategory.values) {
      expect(kAllSpecies.any((s) => s.category == cat), isTrue,
          reason: 'Expected species in category $cat');
    }
  });

  test('All quiz questions reference valid species and valid answer indices', () {
    final ids = kAllSpecies.map((s) => s.id).toSet();
    expect(kQuizQuestions.length, greaterThanOrEqualTo(10));
    for (final q in kQuizQuestions) {
      expect(ids.contains(q.speciesId), isTrue,
          reason: 'Unknown speciesId ${q.speciesId}');
      expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
    }
  });
}
