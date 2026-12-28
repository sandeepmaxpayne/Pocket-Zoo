import 'dart:math';
import 'package:flutter/material.dart';
import '../data/species_data.dart';
import '../models/species.dart';
import '../widgets/voice_button.dart';

class AtlasTabView extends StatefulWidget {
  final ValueChanged<Species> onOpenSpecies;
  final ValueChanged<String> onFilterHabitat;
  final bool showHeader;
  final Set<String> lockedIds;

  const AtlasTabView({
    super.key,
    required this.onOpenSpecies,
    required this.onFilterHabitat,
    this.showHeader = true,
    this.lockedIds = const {},
  });

  @override
  State<AtlasTabView> createState() => _AtlasTabViewState();
}

class _AtlasTabViewState extends State<AtlasTabView> {
  int _section = 0; // 0: Habitats, 1: Lab, 2: Wordbook, 3: Discoveries
  final _wordCtrl = TextEditingController();
  final Set<String> _revealedMyths = {};

  // Three Clues: Creature Detective mini-game state
  late Species _mystery;
  late List<Species> _choices;
  int _cluesShown = 1;
  String? _pickedId;
  int _detectiveScore = 0;

  List<Species> get _availableSpecies => unlockedSpeciesFor(widget.lockedIds);

  @override
  void initState() {
    super.initState();
    _newDetectiveRound();
  }

  @override
  void didUpdateWidget(covariant AtlasTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lockedIds.contains(_mystery.id) ||
        _choices.any((c) => widget.lockedIds.contains(c.id))) {
      _newDetectiveRound();
    }
  }

  void _newDetectiveRound() {
    final rng = Random();
    final pool = _availableSpecies;
    final target = pool[rng.nextInt(pool.length)];
    final distractors = pool
        .where((s) => s.id != target.id)
        .toList()
      ..shuffle(rng);
    final options = [target, ...distractors.take(3)]..shuffle(rng);
    setState(() {
      _mystery = target;
      _choices = options;
      _cluesShown = 1;
      _pickedId = null;
    });
  }

  void _guessMystery(String id) {
    if (_pickedId != null) return;
    setState(() {
      _pickedId = id;
      if (id == _mystery.id) {
        _detectiveScore += (4 - _cluesShown).clamp(1, 3);
      }
    });
  }

  @override
  void dispose() {
    _wordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, widget.showHeader ? 12 : 2, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.showHeader) ...[
                const Text(
                  'Atlas & Science Lab',
                  style: TextStyle(fontFamily: 'Courgette', fontSize: 28, color: Colors.white),
                ),
                const SizedBox(height: 10),
              ],
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _pill(0, 'Habitats (${kHabitats.length})', Icons.landscape_rounded),
                    _pill(1, 'Science Lab', Icons.science_rounded),
                    _pill(2, 'Wordbook (${kGlossaryTerms.length})', Icons.menu_book_rounded),
                    _pill(3, 'Discoveries', Icons.auto_awesome_rounded),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _section,
            children: [
              _buildHabitats(),
              _buildLab(),
              _buildWordbook(),
              _buildDiscoveries(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pill(int idx, String label, IconData icon) {
    final active = _section == idx;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: active,
        showCheckmark: false,
        avatar: Icon(icon, size: 16, color: active ? const Color(0xFF081F1C) : const Color(0xFF2EC4B6)),
        label: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF081F1C) : Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        selectedColor: const Color(0xFFF4B942),
        backgroundColor: const Color(0xFF0F2E2A),
        side: BorderSide(color: active ? const Color(0xFFF4B942) : Colors.white.withValues(alpha: 0.1)),
        onSelected: (_) => setState(() => _section = idx),
      ),
    );
  }

  Widget _buildHabitats() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
      itemCount: kHabitats.length,
      itemBuilder: (_, idx) {
        final h = kHabitats[idx];
        final residents = _availableSpecies.where((s) => s.habitatIds.contains(h.id)).toList();
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: h.gradient,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(h.emoji, style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                        Text(h.climate, style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 12)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${residents.length} species',
                      style: const TextStyle(color: Color(0xFFF4B942), fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(h.overview, style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13.5, height: 1.4)),
              const SizedBox(height: 8),
              _miniLine('Food Web', h.foodWebChain, const Color(0xFF6FCF97)),
              const SizedBox(height: 4),
              _miniLine('🇮🇳 India Trail', h.indiaHighlight, const Color(0xFFF4B942)),
              const SizedBox(height: 4),
              _miniLine('Action', h.conservationAction, const Color(0xFF56CCF2)),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: residents.take(8).length,
                  separatorBuilder: (_, __) => const SizedBox(width: 7),
                  itemBuilder: (_, rIdx) {
                    final sp = residents[rIdx];
                    return InkWell(
                      onTap: () => widget.onOpenSpecies(sp),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                        ),
                        child: Text(
                          '${sp.emblemEmoji} ${sp.name}',
                          style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => widget.onFilterHabitat(h.id),
                  icon: const Icon(Icons.explore_rounded, size: 16, color: Color(0xFFF4B942)),
                  label: const Text('Explore all residents', style: TextStyle(color: Color(0xFFF4B942), fontWeight: FontWeight.w700, fontSize: 12.5)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _miniLine(String title, String text, Color color) => RichText(
        text: TextSpan(
          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12.2, height: 1.38),
          children: [
            TextSpan(text: '$title: ', style: TextStyle(color: color, fontWeight: FontWeight.w800)),
            TextSpan(text: text),
          ],
        ),
      );

  Widget _buildLab() {
    final clues = _mystery.idClues;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
      children: [
        // Interactive Three-Clues Creature Detective Game
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF0F2E2A),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('🕵️', style: TextStyle(fontSize: 26)),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Three Clues: Creature Detective', style: TextStyle(color: Color(0xFFF4B942), fontSize: 15.5, fontWeight: FontWeight.w800)),
                        Text('Guess with fewer clues to earn up to 3 points!', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4B942).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('$_detectiveScore pts', style: const TextStyle(color: Color(0xFFF4B942), fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...List.generate(_cluesShown.clamp(1, clues.length), (i) => Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Clue ${i + 1}: ${clues[i]}', style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.35)),
                  )),
              if (_pickedId == null && _cluesShown < clues.length)
                TextButton.icon(
                  onPressed: () => setState(() => _cluesShown++),
                  icon: const Icon(Icons.lightbulb_outline_rounded, size: 17, color: Color(0xFF2EC4B6)),
                  label: Text('Reveal Clue ${_cluesShown + 1}', style: const TextStyle(color: Color(0xFF2EC4B6), fontWeight: FontWeight.w700)),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _choices.map((c) {
                  final picked = _pickedId == c.id;
                  final right = c.id == _mystery.id;
                  Color border = Colors.white.withValues(alpha: 0.14);
                  Color bg = const Color(0xFF081F1C);
                  if (_pickedId != null) {
                    if (right) {
                      border = const Color(0xFF4ADE80);
                      bg = const Color(0xFF4ADE80).withValues(alpha: 0.18);
                    } else if (picked) {
                      border = const Color(0xFFF87171);
                      bg = const Color(0xFFF87171).withValues(alpha: 0.18);
                    }
                  }
                  return InkWell(
                    onTap: () => _guessMystery(c.id),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border),
                      ),
                      child: Text(
                        _pickedId != null ? '${c.emblemEmoji} ${c.name}' : c.name,
                        style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (_pickedId != null) ...[
                const SizedBox(height: 10),
                Text(
                  _pickedId == _mystery.id
                      ? 'Spot on! It’s the ${_mystery.name} (${_mystery.scientificName}).'
                      : 'Nice try! The mystery animal is the ${_mystery.name}.',
                  style: TextStyle(
                    color: _pickedId == _mystery.id ? const Color(0xFF4ADE80) : const Color(0xFFF87171),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => widget.onOpenSpecies(_mystery),
                      child: const Text('Open Profile', style: TextStyle(color: Color(0xFF2EC4B6), fontWeight: FontWeight.w700)),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: _newDetectiveRound,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF4B942),
                        foregroundColor: const Color(0xFF081F1C),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 17),
                      label: const Text('Next Mystery', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text('Animal Superpowers (Real Adaptations)', style: TextStyle(fontFamily: 'Courgette', fontSize: 22, color: Colors.white)),
        const SizedBox(height: 10),
        ...kScienceExplainers.map((ex) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0F2E2A),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ex.accent.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(ex.emoji, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ex.title, style: TextStyle(color: ex.accent, fontSize: 15, fontWeight: FontWeight.w800)),
                            Text(ex.tagline, style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(ex.explanation, style: const TextStyle(color: Colors.white, fontSize: 13.2, height: 1.4)),
                  const SizedBox(height: 4),
                  Text(ex.howItWorks, style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 12.6, height: 1.38)),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 7,
                    runSpacing: 6,
                    children: ex.exampleSpeciesIds.map((id) {
                      final sp = findSpeciesById(id);
                      if (sp == null) return const SizedBox.shrink();
                      return ActionChip(
                        backgroundColor: Colors.black.withValues(alpha: 0.25),
                        side: BorderSide(color: ex.accent.withValues(alpha: 0.4)),
                        label: Text('${sp.emblemEmoji} ${sp.name}', style: const TextStyle(color: Colors.white, fontSize: 11.5)),
                        onPressed: () => widget.onOpenSpecies(sp),
                      );
                    }).toList(),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 16),
        const Text('Myth Busters (Tap to Reveal)', style: TextStyle(fontFamily: 'Courgette', fontSize: 22, color: Colors.white)),
        const SizedBox(height: 10),
        ...kMythCards.map((m) {
          final open = _revealedMyths.contains(m.id);
          return InkWell(
            onTap: () => setState(() {
              if (open) {
                _revealedMyths.remove(m.id);
              } else {
                _revealedMyths.add(m.id);
              }
            }),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0F2E2A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: open ? const Color(0xFF4ADE80).withValues(alpha: 0.5) : const Color(0xFFF87171).withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(open ? Icons.check_circle_rounded : Icons.help_outline_rounded,
                          color: open ? const Color(0xFF4ADE80) : const Color(0xFFF87171), size: 19),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('Myth: “${m.myth}”', style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  if (open) ...[
                    const SizedBox(height: 8),
                    Text('Fact: ${m.reality}', style: const TextStyle(color: Color(0xFF4ADE80), fontSize: 13, fontWeight: FontWeight.w600, height: 1.38)),
                    const SizedBox(height: 4),
                    Text('Why people believe it: ${m.whyItPersists}', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
                  ] else
                    Padding(
                      padding: const EdgeInsets.only(top: 5, left: 27),
                      child: Text('Tap to reveal the science →', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11.5)),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildWordbook() {
    final q = _wordCtrl.text.trim().toLowerCase();
    final filtered = kGlossaryTerms.where((t) {
      if (q.isEmpty) return true;
      return t.term.toLowerCase().contains(q) ||
          t.category.toLowerCase().contains(q) ||
          t.definition.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: _wordCtrl,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search ${kGlossaryTerms.length} science & wildlife terms...',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.45)),
              prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54),
              filled: true,
              fillColor: const Color(0xFF0F2E2A),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            itemCount: filtered.length,
            itemBuilder: (_, idx) {
              final g = filtered[idx];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2E2A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.term, style: const TextStyle(color: Color(0xFFF4B942), fontSize: 15.5, fontWeight: FontWeight.w800)),
                              Text('${g.pronunciation}  •  ${g.category}', style: TextStyle(color: Colors.white.withValues(alpha: 0.58), fontSize: 11.5)),
                            ],
                          ),
                        ),
                        VoicePillButton(
                          label: 'Say',
                          textToSpeak: '${g.term}. ${g.definition}',
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(g.definition, style: const TextStyle(color: Colors.white, fontSize: 13.3, height: 1.4)),
                    const SizedBox(height: 4),
                    Text('Example: ${g.example}', style: TextStyle(color: const Color(0xFF2EC4B6).withValues(alpha: 0.9), fontSize: 12.2)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDiscoveries() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF2EC4B6).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF2EC4B6).withValues(alpha: 0.35)),
          ),
          child: const Text(
            'Offline Edition Snapshot · Checked Dec 28, 2026.\n“Newly described” means formally published by scientists—not newly evolved. This app stays 100% offline with zero live tracking.',
            style: TextStyle(color: Colors.white, fontSize: 12.5, height: 1.42),
          ),
        ),
        ...kDiscoveryNotes.map((d) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFF0F2E2A),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.badge, style: const TextStyle(color: Color(0xFFF4B942), fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  const SizedBox(height: 3),
                  Text(d.title, style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(d.summary, style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 13.2, height: 1.4)),
                  const SizedBox(height: 6),
                  _miniLine('How scientists know', d.howScientistsKnow, const Color(0xFF56CCF2)),
                  const SizedBox(height: 3),
                  _miniLine('Why it matters', d.whyItMatters, const Color(0xFF6FCF97)),
                  const SizedBox(height: 6),
                  Text('${d.authority} · Checked ${d.checkedDate}', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11)),
                ],
              ),
            )),
        const SizedBox(height: 16),
        const Text('Editorial Sources & Ownership', style: TextStyle(fontFamily: 'Courgette', fontSize: 21, color: Colors.white)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0F2E2A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pocket Zoo uses original editorial text, original custom vector artwork, and Android’s built-in offline Text-to-Speech engine. No copyrighted photos or scraped paragraphs are bundled.',
                style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.42),
              ),
              const SizedBox(height: 10),
              ...kEditorialSources.map((src) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(color: Colors.white70, fontSize: 12.2, height: 1.35),
                        children: [
                          TextSpan(text: '• ${src['name']}: ', style: const TextStyle(color: Color(0xFFF4B942), fontWeight: FontWeight.w700)),
                          TextSpan(text: src['note']),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }
}
