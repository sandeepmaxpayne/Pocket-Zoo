import 'package:flutter/material.dart';
import '../data/species_data.dart';
import '../models/species.dart';
import '../widgets/species_art.dart';
import '../widgets/voice_button.dart';

class WeeklyRevealScreen extends StatelessWidget {
  final WeeklyRevealSnapshot snapshot;
  final ValueChanged<Species> onOpenSpecies;
  final VoidCallback onReplayCelebration;

  const WeeklyRevealScreen({
    super.key,
    required this.snapshot,
    required this.onOpenSpecies,
    required this.onReplayCelebration,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final latestEntry = snapshot.latestReveal;
    final latestSpecies = findSpeciesById(latestEntry.speciesId);
    final nextEntry = snapshot.nextReveal;
    final nextSpecies = nextEntry != null ? findSpeciesById(nextEntry.speciesId) : null;
    final progress = (snapshot.unlockedCount / kWeeklyRevealTotal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF081F1C),
        title: const Text(
          'Monday Mystery Vault',
          style: TextStyle(fontFamily: 'Courgette', fontSize: 23, color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
        children: [
          // Progress Header Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF153D36), Color(0xFF0B2420)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.38)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4B942).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        snapshot.allRevealed
                            ? 'ALL 50 UNLOCKED'
                            : 'WEEK ${snapshot.unlockedCount} OF $kWeeklyRevealTotal',
                        style: const TextStyle(
                          color: Color(0xFFF4B942),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${snapshot.unlockedCount} / $kWeeklyRevealTotal',
                      style: const TextStyle(
                        color: Color(0xFFF4B942),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 9,
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFFF4B942)),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  snapshot.allRevealed
                      ? 'Congratulations! All 50 hidden Monday species are now unlocked—bringing your offline atlas to all 300 species.'
                      : 'Every Monday at midnight, one rare hidden species unlocks in sequence. Next reveal: ${formatShortMonday(snapshot.nextRevealMonday)} (${formatCountdownTo(snapshot.nextRevealMonday, now)}).',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12.8, height: 1.4),
                ),
                if (snapshot.allRevealed) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: onReplayCelebration,
                    icon: const Icon(Icons.celebration_rounded, size: 18),
                    label: const Text('Blast Congratulations Ribbons', style: TextStyle(fontWeight: FontWeight.w800)),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFF4B942),
                      foregroundColor: const Color(0xFF081F1C),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Latest Revealed Species Card
          if (latestSpecies != null) ...[
            const SizedBox(height: 18),
            const Text(
              'THIS WEEK’S REVEAL',
              style: TextStyle(
                color: Color(0xFF2EC4B6),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => onOpenSpecies(latestSpecies),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2E2A),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: latestSpecies.category.accent.withValues(alpha: 0.45)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SpeciesArtPlate(species: latestSpecies, height: 145, borderRadius: 0),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${latestSpecies.category.label.toUpperCase()} • WEEK ${snapshot.unlockedCount}',
                                style: TextStyle(
                                  color: latestSpecies.category.accent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const Spacer(),
                              VoicePillButton(
                                textToSpeak: '${latestSpecies.name}. ${latestSpecies.scientificName}',
                                label: 'Hear',
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            latestSpecies.name,
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${latestSpecies.scientificName} • ${latestSpecies.region}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.68),
                              fontSize: 12.5,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            latestSpecies.summary,
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.84), fontSize: 13, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Next Monday Mystery Hint Card
          if (nextEntry != null && nextSpecies != null) ...[
            const SizedBox(height: 18),
            const Text(
              'NEXT MONDAY HINT',
              style: TextStyle(
                color: Color(0xFFF4B942),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0C2622),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.35)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4B942).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.35)),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.lock_clock_rounded, color: Color(0xFFF4B942), size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'WEEK ${snapshot.unlockedCount + 1}',
                              style: const TextStyle(
                                color: Color(0xFFF4B942),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              formatShortMonday(snapshot.nextRevealMonday),
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 11.5),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Hidden ${nextSpecies.category.label.replaceAll(RegExp(r's$'), '')} • Mystery Clue',
                          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '“${nextEntry.hint}”',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 13,
                            height: 1.4,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Group: ${nextSpecies.category.label}  •  ${formatCountdownTo(snapshot.nextRevealMonday, now)}',
                          style: TextStyle(color: const Color(0xFF2EC4B6).withValues(alpha: 0.9), fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Full 50-week sequential roadmap
          const SizedBox(height: 22),
          const Text(
            'ALL 50 MONDAY REVEALS',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(kWeeklyRevealEntries.length, (i) {
            final entry = kWeeklyRevealEntries[i];
            final sp = findSpeciesById(entry.speciesId);
            final unlocked = i < snapshot.unlockedCount;
            final isNext = i == snapshot.unlockedCount;
            final revealDate = revealDateForIndex(snapshot.startMonday, i);

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: unlocked ? const Color(0xFF0F2E2A) : const Color(0xFF0A211E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isNext
                      ? const Color(0xFFF4B942).withValues(alpha: 0.5)
                      : unlocked
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.white.withValues(alpha: 0.04),
                ),
              ),
              child: ListTile(
                onTap: unlocked && sp != null ? () => onOpenSpecies(sp) : null,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: unlocked && sp != null
                        ? sp.category.accent.withValues(alpha: 0.18)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: unlocked && sp != null
                      ? Text(sp.emblemEmoji, style: const TextStyle(fontSize: 22))
                      : Icon(
                          isNext ? Icons.lock_clock_rounded : Icons.lock_outline_rounded,
                          color: isNext ? const Color(0xFFF4B942) : Colors.white30,
                          size: 20,
                        ),
                ),
                title: Text(
                  unlocked && sp != null
                      ? sp.name
                      : isNext
                          ? 'Next Monday Mystery'
                          : 'Hidden Species #${i + 1}',
                  style: TextStyle(
                    color: unlocked ? Colors.white : (isNext ? const Color(0xFFF4B942) : Colors.white54),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  unlocked && sp != null
                      ? 'Week ${i + 1} • ${sp.category.label} • ${sp.region}'
                      : isNext
                          ? 'Unlocks ${formatShortMonday(revealDate)} • Hint shown above'
                          : 'Unlocks ${formatShortMonday(revealDate)} • ${sp?.category.label ?? 'Rare species'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 11.5),
                ),
                trailing: unlocked
                    ? const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white54, size: 14)
                    : Text(
                        'W${i + 1}',
                        style: TextStyle(
                          color: isNext ? const Color(0xFFF4B942) : Colors.white30,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
