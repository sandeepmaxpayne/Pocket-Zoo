import 'package:flutter/material.dart';
import '../models/species.dart';
import 'species_part1.dart';
import 'species_part2.dart';
import 'species_part3.dart';
import 'species_part4.dart';
import 'species_part5.dart';
import 'species_part6.dart';
import 'species_part7.dart';

export 'atlas_data.dart';
export 'quiz_data.dart';
export 'weekly_reveal_data.dart';

final List<Species> kAllSpecies = List<Species>.unmodifiable([
  ...kSpeciesPart1,
  ...kSpeciesPart2,
  ...kSpeciesPart3,
  ...kSpeciesPart4,
  ...kSpeciesPart5,
  ...kSpeciesPart6,
  ...kSpeciesPart7,
]);

Species? findSpeciesById(String id) {
  for (final s in kAllSpecies) {
    if (s.id == id) return s;
  }
  return null;
}

List<Species> unlockedSpeciesFor(Set<String> lockedIds) {
  if (lockedIds.isEmpty) return kAllSpecies;
  return kAllSpecies.where((s) => !lockedIds.contains(s.id)).toList(growable: false);
}

List<Species> relatedSpecies(Species species, {int limit = 6, Set<String>? lockedIds}) {
  final pool = lockedIds == null || lockedIds.isEmpty
      ? kAllSpecies
      : kAllSpecies.where((s) => !lockedIds.contains(s.id));
  final sameCat = pool
      .where((s) => s.id != species.id && s.category == species.category)
      .toList();
  final sharedHabitat = pool
      .where((s) =>
          s.id != species.id &&
          s.category != species.category &&
          s.habitatIds.any(species.habitatIds.contains))
      .toList();
  return [...sameCat.take(4), ...sharedHabitat.take(limit)].take(limit).toList();
}

const List<CollectionShelf> kCollectionShelves = [
  CollectionShelf(
    id: 'india',
    title: 'India Wildlife',
    subtitle: 'Local icons & endemics',
    emoji: '🇮🇳',
    traitKey: 'india',
    accent: Color(0xFFF4B942),
  ),
  CollectionShelf(
    id: 'nocturnal',
    title: 'Night Hunters',
    subtitle: 'Life after sunset',
    emoji: '🌙',
    traitKey: 'nocturnal',
    accent: Color(0xFFC084FC),
  ),
  CollectionShelf(
    id: 'water',
    title: 'Water Worlds',
    subtitle: 'Reefs, rivers & tides',
    emoji: '🌊',
    traitKey: 'water',
    accent: Color(0xFF38BDF8),
  ),
  CollectionShelf(
    id: 'camouflage',
    title: 'Disguise Masters',
    subtitle: 'Hidden in plain sight',
    emoji: '🎭',
    traitKey: 'camouflage',
    accent: Color(0xFF6FCF97),
  ),
  CollectionShelf(
    id: 'architect',
    title: 'Animal Architects',
    subtitle: 'Dams, webs & leaf nests',
    emoji: '🏗️',
    traitKey: 'architect',
    accent: Color(0xFF2EC4B6),
  ),
  CollectionShelf(
    id: 'tiny_giant',
    title: 'Tiny Giants',
    subtitle: 'Small size, huge impact',
    emoji: '✨',
    traitKey: 'tiny_giant',
    accent: Color(0xFFFF8C61),
  ),
  CollectionShelf(
    id: 'ancient',
    title: 'Ancient Survivors',
    subtitle: 'Deep-time lineages',
    emoji: '🦕',
    traitKey: 'ancient',
    accent: Color(0xFFE76F51),
  ),
  CollectionShelf(
    id: 'backyard',
    title: 'Backyard Wildlife',
    subtitle: 'Spotted near homes',
    emoji: '🏡',
    traitKey: 'backyard',
    accent: Color(0xFF4ADE80),
  ),
];

const List<Map<String, String>> kEditorialSources = [
  {'name': 'Mammal Diversity Database (ASM v2.5)', 'note': 'Global mammal taxonomy & synonyms (checked Dec 28, 2026)'},
  {'name': 'AviList Global Avian Checklist v2026', 'note': 'Unified consensus global bird checklist (Oct 20, 2026)'},
  {'name': 'The Reptile Database', 'note': 'Accepted living reptile names & classification'},
  {'name': 'Amphibian Species of the World (AMNH)', 'note': 'Specialist amphibian taxonomy reference'},
  {'name': 'FishBase', 'note': 'Global fish biology, ecology & nomenclature'},
  {'name': 'IUCN Red List of Threatened Species', 'note': 'Global extinction-risk categories (LC–CR)'},
  {'name': 'Animal Diversity Web (Univ. of Michigan)', 'note': 'Natural history & adaptation cross-checks'},
];
