import 'package:flutter/material.dart';

enum SpeciesCategory {
  mammals('Mammals', 'Warm-blooded vertebrates with hair or fur', Icons.pets_rounded, Color(0xFFF4B942)),
  birds('Birds', 'Feathered vertebrates with beaks and hollow bones', Icons.flutter_dash_rounded, Color(0xFF56CCF2)),
  reptiles('Reptiles', 'Scaly ectothermic vertebrates adapted to land and sea', Icons.grass_rounded, Color(0xFF6FCF97)),
  amphibians('Amphibians', 'Dual-life vertebrates with moist permeable skin', Icons.water_drop_rounded, Color(0xFF2EC4B6)),
  fish('Fish', 'Gill-breathing aquatic vertebrates with fins', Icons.waves_rounded, Color(0xFF38BDF8)),
  insects('Insects', 'Six-legged arthropods—Earth’s most diverse group', Icons.bug_report_rounded, Color(0xFFFF8C61)),
  arachnids('Arachnids', 'Eight-legged chelicerates without antennae', Icons.hub_rounded, Color(0xFFC084FC)),
  molluscs('Molluscs', 'Soft-bodied invertebrates, many with shells or arms', Icons.spa_rounded, Color(0xFFF472B6)),
  invertebrates('Other Invertebrates', 'Crustaceans, jellies, corals, echinoderms & more', Icons.auto_awesome_rounded, Color(0xFFE76F51));

  final String label;
  final String tagline;
  final IconData icon;
  final Color accent;
  const SpeciesCategory(this.label, this.tagline, this.icon, this.accent);
}

enum ConservationStatus {
  leastConcern('LC', 'Least Concern', Color(0xFF4ADE80)),
  nearThreatened('NT', 'Near Threatened', Color(0xFFA3E635)),
  vulnerable('VU', 'Vulnerable', Color(0xFFFACC15)),
  endangered('EN', 'Endangered', Color(0xFFFB923C)),
  criticallyEndangered('CR', 'Critically Endangered', Color(0xFFF87171));

  final String code;
  final String label;
  final Color color;
  const ConservationStatus(this.code, this.label, this.color);
}

enum QuizQuestionType {
  singleChoice('Single Choice'),
  trueFalse('True / False'),
  multiSelect('Select All');

  final String label;
  const QuizQuestionType(this.label);
}

enum QuizDifficulty {
  easy('Easy Explorer', Color(0xFF4ADE80)),
  medium('Curious Naturalist', Color(0xFFF4B942)),
  expert('Expert Tracker', Color(0xFFF87171));

  final String label;
  final Color color;
  const QuizDifficulty(this.label, this.color);
}

class Species {
  final String id;
  final String name;
  final String scientificName;
  final String pronunciation;
  final SpeciesCategory category;
  final String orderName;
  final String familyName;
  final ConservationStatus status;
  final String habitat;
  final List<String> habitatIds;
  final String region;
  final bool indiaPresence;
  final String diet;
  final String activityPattern;
  final String lifespan;
  final String size;
  final String weight;
  final String topSpeed;
  final int speedRating; // 1..100
  final int sizeRating; // 1..100
  final int rarityRating; // 1..100
  final List<String> traits;
  final String summary;
  final List<String> idClues;
  final String adaptation;
  final String behaviourEcology;
  final String lifeCycle;
  final String conservationNote;
  final String myth;
  final String fact;
  final List<String> funFacts;
  final String emblemEmoji;
  final List<Color> biomeGradient;

  const Species({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.pronunciation,
    required this.category,
    required this.orderName,
    required this.familyName,
    required this.status,
    required this.habitat,
    required this.habitatIds,
    required this.region,
    this.indiaPresence = false,
    required this.diet,
    required this.activityPattern,
    required this.lifespan,
    required this.size,
    required this.weight,
    required this.topSpeed,
    required this.speedRating,
    required this.sizeRating,
    required this.rarityRating,
    required this.traits,
    required this.summary,
    required this.idClues,
    required this.adaptation,
    required this.behaviourEcology,
    required this.lifeCycle,
    required this.conservationNote,
    required this.myth,
    required this.fact,
    required this.funFacts,
    required this.emblemEmoji,
    required this.biomeGradient,
  });

  String get voiceSummary =>
      '$name. Scientific name: $scientificName. $summary Survival adaptation: $adaptation';
}

class QuizQuestion {
  final String id;
  final String prompt;
  final List<String> options;
  final List<int> correctIndices; // length 1 for single/TF, 2+ for multiSelect
  final QuizQuestionType type;
  final QuizDifficulty difficulty;
  final String topic;
  final String hint;
  final String explanation;
  final String speciesId;

  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndices,
    this.type = QuizQuestionType.singleChoice,
    this.difficulty = QuizDifficulty.easy,
    required this.topic,
    required this.hint,
    required this.explanation,
    required this.speciesId,
  });

  int get correctIndex => correctIndices.first;
}

class HabitatInfo {
  final String id;
  final String name;
  final String emoji;
  final String climate;
  final String overview;
  final String foodWebChain;
  final String conservationThreat;
  final String conservationAction;
  final String indiaHighlight;
  final List<Color> gradient;

  const HabitatInfo({
    required this.id,
    required this.name,
    required this.emoji,
    required this.climate,
    required this.overview,
    required this.foodWebChain,
    required this.conservationThreat,
    required this.conservationAction,
    required this.indiaHighlight,
    required this.gradient,
  });
}

class ScienceExplainer {
  final String id;
  final String title;
  final String emoji;
  final String tagline;
  final String explanation;
  final String howItWorks;
  final List<String> exampleSpeciesIds;
  final Color accent;

  const ScienceExplainer({
    required this.id,
    required this.title,
    required this.emoji,
    required this.tagline,
    required this.explanation,
    required this.howItWorks,
    required this.exampleSpeciesIds,
    required this.accent,
  });
}

class MythCard {
  final String id;
  final String myth;
  final String reality;
  final String whyItPersists;
  final String speciesId;

  const MythCard({
    required this.id,
    required this.myth,
    required this.reality,
    required this.whyItPersists,
    required this.speciesId,
  });
}

class GlossaryTerm {
  final String term;
  final String pronunciation;
  final String category;
  final String definition;
  final String example;

  const GlossaryTerm({
    required this.term,
    required this.pronunciation,
    required this.category,
    required this.definition,
    required this.example,
  });
}

class DiscoveryNote {
  final String id;
  final String badge;
  final String title;
  final String summary;
  final String howScientistsKnow;
  final String whyItMatters;
  final String authority;
  final String checkedDate;

  const DiscoveryNote({
    required this.id,
    required this.badge,
    required this.title,
    required this.summary,
    required this.howScientistsKnow,
    required this.whyItMatters,
    required this.authority,
    required this.checkedDate,
  });
}

class CollectionShelf {
  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final String traitKey;
  final Color accent;

  const CollectionShelf({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.traitKey,
    required this.accent,
  });
}
