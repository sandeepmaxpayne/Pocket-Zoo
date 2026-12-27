import 'package:flutter/material.dart';
import '../models/species.dart';
import '../widgets/species_art.dart';

class SpeciesDetailScreen extends StatelessWidget {
  final Species species;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final ValueChanged<Species> onCompare;

  const SpeciesDetailScreen({
    super.key,
    required this.species,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onCompare,
  });

  @override
  Widget build(BuildContext context) {
    final accent = species.category.accent;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: const Color(0xFF081F1C),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isFavorite ? const Color(0xFFF4B942) : Colors.white,
                ),
                onPressed: onToggleFavorite,
              ),
              IconButton(
                icon: const Icon(Icons.compare_arrows_rounded, color: Colors.white),
                onPressed: () {
                  Navigator.pop(context);
                  onCompare(species);
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  SpeciesArtPlate(
                    species: species,
                    height: 260,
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
                        stops: const [0.4, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _badge(species.category.label, accent),
                      _badge('${species.status.code} • ${species.status.label}', species.status.color),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    species.name,
                    style: const TextStyle(
                      fontFamily: 'Courgette',
                      fontSize: 34,
                      color: Colors.white,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    species.scientificName,
                    style: TextStyle(
                      color: accent.withValues(alpha: 0.9),
                      fontSize: 15.5,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    species.summary,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Quick Field Metrics
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 2.25,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    children: [
                      _statCard('Habitat', species.habitat, Icons.terrain_rounded, accent),
                      _statCard('Region', species.region, Icons.public_rounded, const Color(0xFF2EC4B6)),
                      _statCard('Diet', species.diet, Icons.restaurant_rounded, const Color(0xFFF4B942)),
                      _statCard('Lifespan', species.lifespan, Icons.schedule_rounded, const Color(0xFF56CCF2)),
                      _statCard('Size', species.size, Icons.straighten_rounded, const Color(0xFFA3E635)),
                      _statCard('Weight', species.weight, Icons.scale_rounded, const Color(0xFFE76F51)),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _sectionTitle('Field Profile'),
                  const SizedBox(height: 10),
                  _meter('Speed (${species.topSpeed})', species.speedRating, const Color(0xFF56CCF2)),
                  const SizedBox(height: 10),
                  _meter('Size Scale', species.sizeRating, const Color(0xFFF4B942)),
                  const SizedBox(height: 10),
                  _meter('Rarity Index', species.rarityRating, species.status.color),
                  const SizedBox(height: 22),
                  _calloutCard(
                    title: 'Key Adaptation',
                    body: species.adaptation,
                    icon: Icons.bolt_rounded,
                    color: const Color(0xFF2EC4B6),
                  ),
                  const SizedBox(height: 14),
                  _calloutCard(
                    title: 'Conservation Spotlight',
                    body: species.conservationNote,
                    icon: Icons.shield_rounded,
                    color: species.status.color,
                  ),
                  const SizedBox(height: 22),
                  _sectionTitle('Did You Know?'),
                  const SizedBox(height: 10),
                  ...species.funFacts.map(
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
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 14.5, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.55)),
        ),
        child: Text(
          text,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
        ),
      );

  Widget _statCard(String label, String value, IconData icon, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFF0F2E2A),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 5),
                Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 11.5)),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          fontFamily: 'Courgette',
          fontSize: 22,
          color: Colors.white,
        ),
      );

  Widget _meter(String label, int val, Color color) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13.5)),
              Text('$val / 100', style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w800)),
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
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(body, style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 14, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      );
}
