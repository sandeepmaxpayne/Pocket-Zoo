import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_zoo/data/species_data.dart';
import 'package:pocket_zoo/models/species.dart';

void main() {
  test('Pocket Zoo dataset contains 300 unique species across all 9 taxonomic groups', () {
    expect(kAllSpecies.length, 300);
    final ids = kAllSpecies.map((s) => s.id).toSet();
    expect(ids.length, kAllSpecies.length);
    final names = kAllSpecies.map((s) => s.name.toLowerCase()).toSet();
    expect(names.length, kAllSpecies.length);
    final scis = kAllSpecies.map((s) => s.scientificName.toLowerCase()).toSet();
    expect(scis.length, kAllSpecies.length);
    for (final cat in SpeciesCategory.values) {
      expect(kAllSpecies.any((s) => s.category == cat), isTrue,
          reason: 'Expected species in category $cat');
    }
    final habitatIds = kHabitats.map((h) => h.id).toSet();
    for (final s in kAllSpecies) {
      expect(s.pronunciation.isNotEmpty, isTrue, reason: 'Missing pronunciation for ${s.id}');
      expect(s.idClues.length, greaterThanOrEqualTo(3), reason: 'Need 3 ID clues for ${s.id}');
      expect(s.myth.isNotEmpty && s.fact.isNotEmpty, isTrue, reason: 'Missing myth/fact for ${s.id}');
      for (final h in s.habitatIds) {
        expect(habitatIds.contains(h), isTrue, reason: 'Unknown habitat $h in ${s.id}');
      }
    }
  });

  test('Legacy bookmarked species IDs are preserved cleanly', () {
    const legacyIds = [
      'bengal_tiger', 'african_elephant', 'snow_leopard', 'red_panda', 'pangolin',
      'platypus', 'snowy_owl', 'harpy_eagle', 'peregrine_falcon', 'emperor_penguin',
      'shoebill_stork', 'resplendent_quetzal', 'komodo_dragon', 'green_sea_turtle',
      'king_cobra', 'veiled_chameleon', 'gharial', 'axolotl', 'red_eyed_tree_frog',
      'poison_dart_frog', 'giant_salamander', 'glass_frog', 'humpback_whale',
      'giant_manta_ray', 'dumbo_octopus', 'leafy_seadragon', 'narwhal',
      'monarch_butterfly', 'orchid_mantis', 'hercules_beetle', 'peacock_spider',
      'blue_morpho', 'okapi', 'saola', 'kakapo', 'javan_rhino',
    ];
    final ids = kAllSpecies.map((s) => s.id).toSet();
    for (final oldId in legacyIds) {
      expect(ids.contains(oldId), isTrue, reason: 'Missing legacy ID $oldId');
    }
  });

  test('All 120 quiz questions are unique, valid, and reference existing species', () {
    final ids = kAllSpecies.map((s) => s.id).toSet();
    expect(kQuizQuestions.length, 120);
    expect(kQuizQuestions.map((q) => q.id).toSet().length, 120);
    for (final q in kQuizQuestions) {
      expect(ids.contains(q.speciesId), isTrue, reason: 'Unknown speciesId ${q.speciesId} in ${q.id}');
      expect(q.hint.isNotEmpty, isTrue, reason: 'Empty hint in ${q.id}');
      expect(q.explanation.isNotEmpty, isTrue, reason: 'Empty explanation in ${q.id}');
      expect(q.correctIndices.isNotEmpty, isTrue, reason: 'No correct indices in ${q.id}');
      for (final idx in q.correctIndices) {
        expect(idx, inInclusiveRange(0, q.options.length - 1), reason: 'Out-of-range answer in ${q.id}');
      }
      if (q.type == QuizQuestionType.multiSelect) {
        expect(q.correctIndices.length, greaterThanOrEqualTo(2),
            reason: 'Multi-select ${q.id} should have 2+ correct answers');
      } else {
        expect(q.correctIndices.length, 1, reason: 'Single/TF ${q.id} must have 1 correct answer');
      }
    }
  });

  test('Habitats, superpowers, myths, glossary, and discoveries are complete and cross-linked', () {
    final ids = kAllSpecies.map((s) => s.id).toSet();
    expect(kHabitats.length, 9);
    expect(kScienceExplainers.length, 12);
    expect(kMythCards.length, 16);
    expect(kDiscoveryNotes.length, 6);
    expect(kGlossaryTerms.length, greaterThanOrEqualTo(80));
    for (final ex in kScienceExplainers) {
      for (final spId in ex.exampleSpeciesIds) {
        expect(ids.contains(spId), isTrue, reason: 'Unknown species $spId in ${ex.id}');
      }
    }
    for (final m in kMythCards) {
      expect(ids.contains(m.speciesId), isTrue, reason: 'Unknown species ${m.speciesId} in myth ${m.id}');
    }
  });

  test('50 hidden Monday reveal species are unique, valid, quiz-safe, and unlock sequentially every Monday', () {
    final allIds = kAllSpecies.map((s) => s.id).toSet();
    final quizIds = kQuizQuestions.map((q) => q.speciesId).toSet();
    final atlasIds = {
      for (final ex in kScienceExplainers) ...ex.exampleSpeciesIds,
      for (final m in kMythCards) m.speciesId,
    };

    expect(kWeeklyRevealEntries.length, 50);
    expect(kAllWeeklyRevealIds.length, 50);

    for (final entry in kWeeklyRevealEntries) {
      expect(allIds.contains(entry.speciesId), isTrue,
          reason: 'Unknown weekly reveal species ${entry.speciesId}');
      expect(quizIds.contains(entry.speciesId), isFalse,
          reason: 'Weekly reveal ${entry.speciesId} must not lock quiz questions');
      expect(atlasIds.contains(entry.speciesId), isFalse,
          reason: 'Weekly reveal ${entry.speciesId} must not break Atlas cross-links');
      expect(entry.hint.trim().length, greaterThanOrEqualTo(30),
          reason: 'Hint too short for ${entry.speciesId}');
      final sp = findSpeciesById(entry.speciesId)!;
      expect(entry.hint.toLowerCase().contains(sp.name.toLowerCase()), isFalse,
          reason: 'Hint leaks name for ${entry.speciesId}');
      expect(entry.hint.toLowerCase().contains(sp.scientificName.toLowerCase()), isFalse,
          reason: 'Hint leaks scientific name for ${entry.speciesId}');
    }

    // Schedule progression check (Monday Dec 28, 2026 -> 50 weeks)
    final start = DateTime(2026, 12, 28); // Monday
    expect(mondayOf(DateTime(2026, 12, 30)), start); // Wednesday maps to same Monday
    final w1 = evaluateWeeklyReveal(now: start, startMonday: start);
    expect(w1.unlockedCount, 1);
    expect(w1.lockedRevealIds.length, 49);
    expect(w1.allRevealed, isFalse);
    expect(w1.nextRevealMonday, DateTime(2027, 1, 4));

    final w2 = evaluateWeeklyReveal(now: DateTime(2027, 1, 4), startMonday: start);
    expect(w2.unlockedCount, 2);
    expect(w2.lockedRevealIds.length, 48);

    // Monotonic guard: backward clock adjustment does not hide already-unlocked species
    final backClock = evaluateWeeklyReveal(now: start, startMonday: start, previousMaxUnlocked: 12);
    expect(backClock.unlockedCount, 12);

    // Week 50 triggers completion flag
    final w50 = evaluateWeeklyReveal(
      now: start.add(const Duration(days: 49 * 7)),
      startMonday: start,
    );
    expect(w50.unlockedCount, 50);
    expect(w50.lockedRevealIds, isEmpty);
    expect(w50.allRevealed, isTrue);

    // Beyond week 50 clamps safely at 50
    final w60 = evaluateWeeklyReveal(
      now: start.add(const Duration(days: 59 * 7)),
      startMonday: start,
    );
    expect(w60.unlockedCount, 50);
    expect(w60.allRevealed, isTrue);
  });
}
