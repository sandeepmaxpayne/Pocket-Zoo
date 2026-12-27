import 'package:flutter/material.dart';
import '../data/species_data.dart';
import '../models/species.dart';
import '../widgets/species_art.dart';

class CompareTabView extends StatelessWidget {
  final Species left;
  final Species right;
  final ValueChanged<Species> onPickLeft;
  final ValueChanged<Species> onPickRight;

  const CompareTabView({
    super.key,
    required this.left,
    required this.right,
    required this.onPickLeft,
    required this.onPickRight,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
      children: [
        const Text(
          'Species Comparison',
          style: TextStyle(fontFamily: 'Courgette', fontSize: 24, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _selector(left, onPickLeft)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text('VS', style: TextStyle(color: Color(0xFFF4B942), fontWeight: FontWeight.w900)),
            ),
            Expanded(child: _selector(right, onPickRight)),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: SpeciesArtPlate(species: left, height: 112, borderRadius: 16)),
            const SizedBox(width: 12),
            Expanded(child: SpeciesArtPlate(species: right, height: 112, borderRadius: 16)),
          ],
        ),
        const SizedBox(height: 18),
        _barRow('Speed', left.speedRating, right.speedRating, left.topSpeed, right.topSpeed, const Color(0xFF56CCF2)),
        _barRow('Size Scale', left.sizeRating, right.sizeRating, left.size, right.size, const Color(0xFFF4B942)),
        _barRow('Rarity', left.rarityRating, right.rarityRating, left.status.label, right.status.label, const Color(0xFFE76F51)),
        const SizedBox(height: 8),
        _textRow('Category', left.category.label, right.category.label),
        _textRow('Diet', left.diet, right.diet),
        _textRow('Weight', left.weight, right.weight),
        _textRow('Lifespan', left.lifespan, right.lifespan),
        _textRow('Habitat', left.habitat, right.habitat),
        _textRow('Region', left.region, right.region),
      ],
    );
  }

  Widget _selector(Species current, ValueChanged<Species> onPick) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF0F2E2A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<Species>(
            value: current,
            isExpanded: true,
            dropdownColor: const Color(0xFF0F2E2A),
            items: kAllSpecies
                .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(
                        '${s.emblemEmoji} ${s.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 13.5),
                      ),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) onPick(v);
            },
          ),
        ),
      );

  Widget _barRow(String title, int lv, int rv, String ll, String rl, Color color) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF0F2E2A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: lv / 100,
                          minHeight: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          valueColor: AlwaysStoppedAnimation(color),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(ll, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: rv / 100,
                          minHeight: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          valueColor: const AlwaysStoppedAnimation(Color(0xFF2EC4B6)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(rl, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _textRow(String label, String lv, String rv) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFF0F2E2A),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(child: Text(lv, style: const TextStyle(color: Colors.white, fontSize: 12.5))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11.5, fontWeight: FontWeight.w700)),
            ),
            Expanded(child: Text(rv, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white, fontSize: 12.5))),
          ],
        ),
      );
}
