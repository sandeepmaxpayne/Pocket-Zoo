import 'package:flutter/material.dart';

enum SpeciesCategory {
  mammals('Mammals', Icons.pets_rounded, Color(0xFFF4B942)),
  birds('Birds', Icons.flutter_dash_rounded, Color(0xFF56CCF2)),
  reptiles('Reptiles', Icons.grass_rounded, Color(0xFF6FCF97)),
  amphibians('Amphibians', Icons.water_drop_rounded, Color(0xFF2EC4B6)),
  marine('Marine Life', Icons.waves_rounded, Color(0xFF38BDF8)),
  insects('Insects', Icons.bug_report_rounded, Color(0xFFFF8C61)),
  rare('Rare & Endemic', Icons.auto_awesome_rounded, Color(0xFFE76F51));

  final String label;
  final IconData icon;
  final Color accent;
  const SpeciesCategory(this.label, this.icon, this.accent);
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

class Species {
  final String id;
  final String name;
  final String scientificName;
  final SpeciesCategory category;
  final ConservationStatus status;
  final String habitat;
  final String region;
  final String diet;
  final String lifespan;
  final String size;
  final String weight;
  final String topSpeed;
  final int speedRating; // 1..100 for visual meter
  final int sizeRating; // 1..100 for visual meter
  final int rarityRating; // 1..100 for visual meter
  final String summary;
  final String adaptation;
  final String conservationNote;
  final List<String> funFacts;
  final String emblemEmoji;
  final List<Color> biomeGradient;

  const Species({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.category,
    required this.status,
    required this.habitat,
    required this.region,
    required this.diet,
    required this.lifespan,
    required this.size,
    required this.weight,
    required this.topSpeed,
    required this.speedRating,
    required this.sizeRating,
    required this.rarityRating,
    required this.summary,
    required this.adaptation,
    required this.conservationNote,
    required this.funFacts,
    required this.emblemEmoji,
    required this.biomeGradient,
  });
}

class QuizQuestion {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String speciesId;

  const QuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.speciesId,
  });
}
