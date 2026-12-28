import 'dart:math';
import 'package:flutter/material.dart';
import '../data/species_data.dart';
import '../models/species.dart';
import '../widgets/species_art.dart';

class CompareTabView extends StatelessWidget {
  final Species left;
  final Species right;
  final ValueChanged<Species> onPickLeft;
  final ValueChanged<Species> onPickRight;
  final Set<String> lockedIds;

  const CompareTabView({
    super.key,
    required this.left,
    required this.right,
    required this.onPickLeft,
    required this.onPickRight,
    this.lockedIds = const {},
  });

  List<Species> get _availableSpecies => unlockedSpeciesFor(lockedIds);

  List<String> _buildSummary() {
    final bullets = <String>[];
    if (left.category == right.category) {
      bullets.add('Same group: both are ${left.category.label}.');
    } else {
      bullets.add('Different groups: ${left.category.label} vs ${right.category.label}.');
    }
    final shared = left.habitatIds.where(right.habitatIds.contains).toList();
    if (shared.isNotEmpty) {
      final names = shared
          .map((id) => kHabitats.firstWhere((h) => h.id == id).name)
          .take(2)
          .join(', ');
      bullets.add('Shared habitat: $names.');
    } else {
      bullets.add('Different primary habitats across ecosystems.');
    }
    if (left.indiaPresence && right.indiaPresence) {
      bullets.add('Both can be found wild inside India.');
    } else if (left.indiaPresence || right.indiaPresence) {
      final who = left.indiaPresence ? left.name : right.name;
      bullets.add('Only $who is native to India.');
    }
    if (left.sizeRating != right.sizeRating) {
      final bigger = left.sizeRating > right.sizeRating ? left.name : right.name;
      bullets.add('Larger scale: $bigger.');
    }
    if (left.speedRating != right.speedRating) {
      final faster = left.speedRating > right.speedRating ? left.name : right.name;
      bullets.add('Faster movement rating: $faster.');
    }
    return bullets;
  }

  void _surprisePair() {
    final rng = Random();
    final pool = _availableSpecies;
    final a = pool[rng.nextInt(pool.length)];
    var b = pool[rng.nextInt(pool.length)];
    if (b.id == a.id) {
      b = pool[(pool.indexOf(a) + 7) % pool.length];
    }
    onPickLeft(a);
    onPickRight(b);
  }

  @override
  Widget build(BuildContext context) {
    final summary = _buildSummary();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Species Comparison',
                style: TextStyle(fontFamily: 'Courgette', fontSize: 26, color: Colors.white),
              ),
            ),
            IconButton(
              tooltip: 'Swap sides',
              onPressed: () {
                final a = left;
                onPickLeft(right);
                onPickRight(a);
              },
              icon: const Icon(Icons.swap_horiz_rounded, color: Color(0xFF2EC4B6)),
            ),
            TextButton.icon(
              onPressed: _surprisePair,
              icon: const Icon(Icons.shuffle_rounded, size: 17, color: Color(0xFFF4B942)),
              label: const Text('Random', style: TextStyle(color: Color(0xFFF4B942), fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 10),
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
        const SizedBox(height: 14),
        // Same / Different Summary
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF2EC4B6).withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF2EC4B6).withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SAME / DIFFERENT SUMMARY',
                style: TextStyle(color: Color(0xFF2EC4B6), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1),
              ),
              const SizedBox(height: 6),
              ...summary.map(
                (line) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text('• $line', style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.35)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _barRow('Speed', left.speedRating, right.speedRating, left.topSpeed, right.topSpeed, const Color(0xFF56CCF2)),
        _barRow('Size Scale', left.sizeRating, right.sizeRating, left.size, right.size, const Color(0xFFF4B942)),
        _barRow('Rarity', left.rarityRating, right.rarityRating, left.status.label, right.status.label, const Color(0xFFE76F51)),
        const SizedBox(height: 6),
        _textRow('Group', left.category.label, right.category.label),
        _textRow('Order', left.orderName, right.orderName),
        _textRow('Family', left.familyName, right.familyName),
        _textRow('Diet', left.diet, right.diet),
        _textRow('Activity', left.activityPattern, right.activityPattern),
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
            items: _availableSpecies
                .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(
                        '${s.emblemEmoji} ${s.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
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
                      Text(ll, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11.5)),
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
                      Text(rl, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11.5)),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF0F2E2A),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(child: Text(lv, style: const TextStyle(color: Colors.white, fontSize: 12))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11, fontWeight: FontWeight.w700)),
            ),
            Expanded(child: Text(rv, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white, fontSize: 12))),
          ],
        ),
      );
}
