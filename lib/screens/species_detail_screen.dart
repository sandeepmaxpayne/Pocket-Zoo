import 'package:flutter/material.dart';
import '../data/species_data.dart';
import '../models/species.dart';
import '../services/voice_service.dart';
import '../widgets/species_art.dart';
import '../widgets/voice_button.dart';

class SpeciesDetailScreen extends StatefulWidget {
  final Species species;
  final bool isFavorite;
  final bool defaultDeepMode;
  final VoidCallback onToggleFavorite;
  final ValueChanged<Species> onCompare;
  final ValueChanged<SpeciesCategory> onStartCategoryQuiz;
  final ValueChanged<Species> onOpenSpecies;
  final Set<String> lockedIds;

  const SpeciesDetailScreen({
    super.key,
    required this.species,
    required this.isFavorite,
    this.defaultDeepMode = false,
    required this.onToggleFavorite,
    required this.onCompare,
    required this.onStartCategoryQuiz,
    required this.onOpenSpecies,
    this.lockedIds = const {},
  });

  @override
  State<SpeciesDetailScreen> createState() => _SpeciesDetailScreenState();
}

class _SpeciesDetailScreenState extends State<SpeciesDetailScreen> {
  late bool _deepDive;

  @override
  void initState() {
    super.initState();
    _deepDive = widget.defaultDeepMode;
  }

  @override
  void dispose() {
    VoiceService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.species;
    final accent = s.category.accent;
    final neighbours = relatedSpecies(s, limit: 6, lockedIds: widget.lockedIds);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 252,
            pinned: true,
            backgroundColor: const Color(0xFF081F1C),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                tooltip: 'Bookmark to Field Journal',
                icon: Icon(
                  widget.isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: widget.isFavorite ? const Color(0xFFF4B942) : Colors.white,
                ),
                onPressed: widget.onToggleFavorite,
              ),
              IconButton(
                tooltip: 'Compare species',
                icon: const Icon(Icons.compare_arrows_rounded, color: Colors.white),
                onPressed: () {
                  Navigator.pop(context);
                  widget.onCompare(s);
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  SpeciesArtPlate(
                    species: s,
                    height: 252,
                    borderRadius: 0,
                    showStatus: false,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.2),
                          const Color(0xFF081F1C),
                        ],
                        stops: const [0.38, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _badge(s.category.label, accent),
                      _badge('${s.status.code} • ${s.status.label}', s.status.color),
                      if (s.indiaPresence)
                        _badge('🇮🇳 India Wildlife', const Color(0xFFF4B942)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.name,
                    style: const TextStyle(
                      fontFamily: 'Courgette',
                      fontSize: 33,
                      color: Colors.white,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${s.scientificName}  •  Order ${s.orderName}  •  Family ${s.familyName}',
                    style: TextStyle(
                      color: accent.withValues(alpha: 0.92),
                      fontSize: 13.5,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pronunciation: ${s.pronunciation}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Voice Pronunciation & Read Aloud Controls
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      VoicePillButton(
                        label: 'Pronounce Name',
                        textToSpeak: '${s.name}. Scientific name: ${s.scientificName}.',
                        rateOverride: 0.78,
                        accent: const Color(0xFFF4B942),
                      ),
                      VoicePillButton(
                        label: 'Read Profile Aloud',
                        textToSpeak: s.voiceSummary,
                        accent: const Color(0xFF2EC4B6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Quick Peek / Deep Dive Segmented Switch
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F2E2A),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _modeTab(
                            label: 'Quick Peek',
                            selected: !_deepDive,
                            onTap: () => setState(() => _deepDive = false),
                          ),
                        ),
                        Expanded(
                          child: _modeTab(
                            label: 'Deep Dive',
                            selected: _deepDive,
                            onTap: () => setState(() => _deepDive = true),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.summary,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.90),
                      fontSize: 15.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Quick Field Metrics Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 2.2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    children: [
                      _statCard('Habitat', s.habitat, Icons.terrain_rounded, accent),
                      _statCard('Region', s.region, Icons.public_rounded, const Color(0xFF2EC4B6)),
                      _statCard('Diet', s.diet, Icons.restaurant_rounded, const Color(0xFFF4B942)),
                      _statCard('Activity', s.activityPattern, Icons.wb_twilight_rounded, const Color(0xFFC084FC)),
                      _statCard('Lifespan', s.lifespan, Icons.schedule_rounded, const Color(0xFF56CCF2)),
                      _statCard('Size', s.size, Icons.straighten_rounded, const Color(0xFFA3E635)),
                      _statCard('Weight', s.weight, Icons.scale_rounded, const Color(0xFFE76F51)),
                      _statCard('Movement / Speed', s.topSpeed, Icons.speed_rounded, const Color(0xFF38BDF8)),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _sectionTitle('Spot This Animal'),
                  const SizedBox(height: 8),
                  ...s.idClues.asMap().entries.map(
                        (e) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F2E2A),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${e.key + 1}',
                                  style: TextStyle(color: accent, fontSize: 11.5, fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  e.value,
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 13.8, height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  const SizedBox(height: 16),
                  _calloutCard(
                    title: 'Survival Toolkit (Adaptation)',
                    body: s.adaptation,
                    icon: Icons.bolt_rounded,
                    color: const Color(0xFF2EC4B6),
                  ),
                  const SizedBox(height: 12),
                  // Myth vs Fact Card
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F2E2A),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.35)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.fact_check_rounded, color: Color(0xFFF4B942), size: 20),
                            SizedBox(width: 8),
                            Text('Myth vs Fact', style: TextStyle(color: Color(0xFFF4B942), fontSize: 14, fontWeight: FontWeight.w800)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Myth: “${s.myth}”', style: const TextStyle(color: Color(0xFFF87171), fontSize: 13.5, height: 1.4)),
                        const SizedBox(height: 5),
                        Text('Fact: ${s.fact}', style: const TextStyle(color: Color(0xFF4ADE80), fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.4)),
                      ],
                    ),
                  ),
                  if (_deepDive) ...[
                    const SizedBox(height: 20),
                    _sectionTitle('Field Profile'),
                    const SizedBox(height: 10),
                    _meter('Speed (${s.topSpeed})', s.speedRating, const Color(0xFF56CCF2)),
                    const SizedBox(height: 10),
                    _meter('Size Scale', s.sizeRating, const Color(0xFFF4B942)),
                    const SizedBox(height: 10),
                    _meter('Rarity Index', s.rarityRating, s.status.color),
                    const SizedBox(height: 18),
                    _calloutCard(
                      title: 'Behaviour & Ecology',
                      body: s.behaviourEcology,
                      icon: Icons.hub_rounded,
                      color: const Color(0xFF6FCF97),
                    ),
                    const SizedBox(height: 12),
                    _calloutCard(
                      title: 'Growing Up (Life Cycle)',
                      body: s.lifeCycle,
                      icon: Icons.eco_rounded,
                      color: const Color(0xFF56CCF2),
                    ),
                    const SizedBox(height: 12),
                    _calloutCard(
                      title: 'Conservation Corner',
                      body: s.conservationNote,
                      icon: Icons.shield_rounded,
                      color: s.status.color,
                    ),
                  ],
                  const SizedBox(height: 20),
                  _sectionTitle('Did You Know?'),
                  const SizedBox(height: 10),
                  ...s.funFacts.map(
                    (fact) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F2E2A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.auto_awesome_rounded, color: accent, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              fact,
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 14, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Test yourself CTA
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onStartCategoryQuiz(s.category);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF4B942),
                        foregroundColor: const Color(0xFF081F1C),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: const Icon(Icons.quiz_rounded),
                      label: Text(
                        'Play ${s.category.label} 8-Question Quiz',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                      ),
                    ),
                  ),
                  if (neighbours.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _sectionTitle('Meet Its Neighbours'),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 118,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: neighbours.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, idx) {
                          final n = neighbours[idx];
                          return InkWell(
                            onTap: () => widget.onOpenSpecies(n),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              width: 132,
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F2E2A),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(n.emblemEmoji, style: const TextStyle(fontSize: 28)),
                                  Text(
                                    n.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    n.category.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: n.category.accent, fontSize: 10.5, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    'Editorial note: Original Pocket Zoo profile · Conservation categories reflect IUCN global assessments checked Dec 28, 2026.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeTab({required String label, required bool selected, required VoidCallback onTap}) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF2EC4B6) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? const Color(0xFF081F1C) : Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );

  Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.55)),
        ),
        child: Text(
          text,
          style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700),
        ),
      );

  Widget _statCard(String label, String value, IconData icon, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0F2E2A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 13.5, color: color),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          fontFamily: 'Courgette',
          fontSize: 21,
          color: Colors.white,
        ),
      );

  Widget _meter(String label, int val, Color color) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13))),
              Text('$val / 100', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (val / 100).clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      );

  Widget _calloutCard({
    required String title,
    required String body,
    required IconData icon,
    required Color color,
  }) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: color, fontSize: 13.5, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(body, style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 13.5, height: 1.42)),
                ],
              ),
            ),
          ],
        ),
      );
}
