import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/species_data.dart';
import '../models/species.dart';
import '../services/local_storage.dart';
import '../services/voice_service.dart';
import '../widgets/voice_button.dart';

class QuizTabView extends StatefulWidget {
  final QuizStats stats;
  final String? initialTopic;
  final VoidCallback onConsumedInitialTopic;
  final ValueChanged<QuizStats> onStatsUpdated;
  final ValueChanged<Species> onOpenSpecies;

  const QuizTabView({
    super.key,
    required this.stats,
    this.initialTopic,
    required this.onConsumedInitialTopic,
    required this.onStatsUpdated,
    required this.onOpenSpecies,
  });

  @override
  State<QuizTabView> createState() => _QuizTabViewState();
}

class _QuizTabViewState extends State<QuizTabView> {
  String _selectedTopic = 'mixed';
  QuizDifficulty? _selectedDifficulty;
  bool _inRound = false;
  bool _finished = false;
  List<QuizQuestion> _round = [];
  int _index = 0;
  int _score = 0;
  final Set<int> _selected = {};
  bool _submitted = false;
  bool _showHint = false;
  final List<QuizQuestion> _roundMissed = [];

  @override
  void didUpdateWidget(covariant QuizTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTopic != null && widget.initialTopic != oldWidget.initialTopic) {
      final topic = widget.initialTopic!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onConsumedInitialTopic();
        _startRound(topicOverride: topic);
      });
    }
  }

  @override
  void dispose() {
    VoiceService.instance.stop();
    super.dispose();
  }

  List<QuizQuestion> _poolFor(String topic, QuizDifficulty? diff) {
    Iterable<QuizQuestion> items = kQuizQuestions;
    if (topic == 'missed') {
      items = items.where((q) => widget.stats.missedIds.contains(q.id));
    } else if (topic != 'mixed') {
      items = items.where((q) => q.topic == topic);
    }
    if (diff != null) {
      final diffFiltered = items.where((q) => q.difficulty == diff).toList();
      if (diffFiltered.length >= kQuestionsPerRound) return diffFiltered;
    }
    return items.toList();
  }

  void _startRound({String? topicOverride}) {
    final topic = topicOverride ?? _selectedTopic;
    final rng = Random();
    var pool = _poolFor(topic, _selectedDifficulty);
    if (pool.isEmpty) {
      pool = List<QuizQuestion>.from(kQuizQuestions);
    }
    // Prefer unseen questions first so consecutive rounds feel fresh
    final unseen = pool.where((q) => !widget.stats.recentIds.contains(q.id)).toList()..shuffle(rng);
    final seen = pool.where((q) => widget.stats.recentIds.contains(q.id)).toList()..shuffle(rng);
    final ordered = [...unseen, ...seen];

    // Compose exact 8-question round (aiming for 5 single, 2 T/F, 1 multi when pool supports)
    final singles = ordered.where((q) => q.type == QuizQuestionType.singleChoice).toList();
    final tfs = ordered.where((q) => q.type == QuizQuestionType.trueFalse).toList();
    final multis = ordered.where((q) => q.type == QuizQuestionType.multiSelect).toList();

    final picked = <QuizQuestion>[];
    if (topic == 'mixed') {
      picked.addAll(singles.take(5));
      picked.addAll(tfs.take(2));
      picked.addAll(multis.take(1));
    }
    for (final q in ordered) {
      if (picked.length >= kQuestionsPerRound) break;
      if (!picked.any((p) => p.id == q.id)) picked.add(q);
    }
    // Fill from full bank if topic pool had < 8 questions so EVERY round is strictly 8 questions
    if (picked.length < kQuestionsPerRound) {
      final extras = List<QuizQuestion>.from(kQuizQuestions)..shuffle(rng);
      for (final q in extras) {
        if (picked.length >= kQuestionsPerRound) break;
        if (!picked.any((p) => p.id == q.id)) picked.add(q);
      }
    }
    picked.shuffle(rng);

    VoiceService.instance.stop();
    setState(() {
      _selectedTopic = topic;
      _round = picked.take(kQuestionsPerRound).toList();
      _index = 0;
      _score = 0;
      _selected.clear();
      _submitted = false;
      _showHint = false;
      _roundMissed.clear();
      _inRound = true;
      _finished = false;
    });
  }

  bool _isCorrectAnswer(QuizQuestion q) {
    final expected = q.correctIndices.toList()..sort();
    final got = _selected.toList()..sort();
    return listEquals(expected, got);
  }

  void _pickSingle(int idx) {
    if (_submitted) return;
    final q = _round[_index];
    setState(() {
      _selected
        ..clear()
        ..add(idx);
      _submitted = true;
      if (_isCorrectAnswer(q)) {
        _score++;
      } else {
        _roundMissed.add(q);
      }
    });
  }

  void _toggleMulti(int idx) {
    if (_submitted) return;
    setState(() {
      if (_selected.contains(idx)) {
        _selected.remove(idx);
      } else {
        _selected.add(idx);
      }
    });
  }

  void _submitMulti() {
    if (_submitted || _selected.isEmpty) return;
    final q = _round[_index];
    setState(() {
      _submitted = true;
      if (_isCorrectAnswer(q)) {
        _score++;
      } else {
        _roundMissed.add(q);
      }
    });
  }

  Future<void> _next() async {
    await VoiceService.instance.stop();
    if (_index + 1 >= _round.length) {
      final newHigh = max(widget.stats.highScore, _score);
      final newRounds = widget.stats.roundsPlayed + 1;
      final newStreak = _score >= 6 ? widget.stats.streak + 1 : 0;
      final nextMissed = Set<String>.from(widget.stats.missedIds);
      for (final q in _round) {
        if (_roundMissed.any((m) => m.id == q.id)) {
          nextMissed.add(q.id);
        } else {
          nextMissed.remove(q.id);
        }
      }
      final nextRecent = Set<String>.from(widget.stats.recentIds)
        ..addAll(_round.map((q) => q.id));
      if (nextRecent.length >= kQuizQuestions.length - 8) {
        nextRecent.clear();
        nextRecent.addAll(_round.map((q) => q.id));
      }
      final updated = QuizStats(
        highScore: newHigh,
        roundsPlayed: newRounds,
        streak: newStreak,
        missedIds: nextMissed,
        recentIds: nextRecent,
      );
      await LocalStorageService.instance.saveQuizStats(updated);
      widget.onStatsUpdated(updated);
      if (mounted) {
        setState(() => _finished = true);
      }
    } else {
      setState(() {
        _index++;
        _selected.clear();
        _submitted = false;
        _showHint = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_inRound) return _buildHub();
    if (_finished) return _buildSummary();
    return _buildActiveQuestion();
  }

  Widget _buildHub() {
    final topicTiles = <_TopicPack>[
      _TopicPack('mixed', 'Mixed Expedition', '5 single · 2 T/F · 1 multi-select', '🧭', const Color(0xFFF4B942), kQuizQuestions.length),
      _TopicPack('india', 'India Wildlife', 'Iconic subcontinent fauna', '🇮🇳', const Color(0xFFFF8C61), kQuizQuestions.where((q) => q.topic == 'india').length),
      _TopicPack('myths', 'Myths vs Facts', 'Bust common animal myths', '🧩', const Color(0xFFC084FC), kQuizQuestions.where((q) => q.topic == 'myths').length),
      _TopicPack('adaptations', 'Survival Toolkit', 'How bodies solve problems', '🧬', const Color(0xFF2EC4B6), kQuizQuestions.where((q) => q.topic == 'adaptations').length),
      _TopicPack('conservation', 'Conservation', 'IUCN & endangered recovery', '🛡️', const Color(0xFFF87171), kQuizQuestions.where((q) => q.topic == 'conservation').length),
      ...SpeciesCategory.values.map(
        (cat) => _TopicPack(
          cat.name,
          cat.label,
          '${kQuizQuestions.where((q) => q.topic == cat.name).length} dedicated questions',
          _emojiFor(cat),
          cat.accent,
          kQuizQuestions.where((q) => q.topic == cat.name).length,
        ),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
      children: [
        const Text('Field Ranger Quiz', style: TextStyle(fontFamily: 'Courgette', fontSize: 28, color: Colors.white)),
        const SizedBox(height: 4),
        Text(
          '${kQuizQuestions.length} offline questions  •  8 questions per round  •  3 question formats',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 12.5),
        ),
        const SizedBox(height: 14),
        // Stats banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0F2E2A),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              _statCol('BEST', '${widget.stats.highScore} / $kQuestionsPerRound', const Color(0xFFF4B942)),
              _statCol('ROUNDS', '${widget.stats.roundsPlayed}', const Color(0xFF2EC4B6)),
              _statCol('STREAK', '${widget.stats.streak}', const Color(0xFF6FCF97)),
              _statCol('MISSED', '${widget.stats.missedIds.length}', const Color(0xFFF87171)),
            ],
          ),
        ),
        if (widget.stats.missedIds.isNotEmpty) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _startRound(topicOverride: 'missed'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFF87171),
              side: const BorderSide(color: Color(0xFFF87171)),
              padding: const EdgeInsets.symmetric(vertical: 11),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.replay_rounded, size: 18),
            label: Text('Retry Missed Questions (${widget.stats.missedIds.length})', style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
        const SizedBox(height: 16),
        const Text('Difficulty', style: TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _diffChip(null, 'All Levels', const Color(0xFF2EC4B6)),
              ...QuizDifficulty.values.map((d) => _diffChip(d, d.label, d.color)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('Choose a Quiz Pack', style: TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: topicTiles.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.48,
          ),
          itemBuilder: (_, idx) {
            final t = topicTiles[idx];
            return InkWell(
              onTap: () => _startRound(topicOverride: t.id),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2E2A),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: t.accent.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(t.emoji, style: const TextStyle(fontSize: 22)),
                        const Spacer(),
                        Text('${t.count} Q', style: TextStyle(color: t.accent, fontSize: 11, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800)),
                        Text(t.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _statCol(String label, String value, Color color) => Expanded(
        child: Column(
          children: [
            Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 10, fontWeight: FontWeight.w700)),
          ],
        ),
      );

  Widget _diffChip(QuizDifficulty? diff, String label, Color color) {
    final active = _selectedDifficulty == diff;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: active,
        showCheckmark: false,
        label: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF081F1C) : Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        selectedColor: color,
        backgroundColor: const Color(0xFF0F2E2A),
        side: BorderSide(color: active ? color : Colors.white.withValues(alpha: 0.1)),
        onSelected: (_) => setState(() => _selectedDifficulty = diff),
      ),
    );
  }

  Widget _buildActiveQuestion() {
    final q = _round[_index];
    final sp = findSpeciesById(q.speciesId);
    final isMulti = q.type == QuizQuestionType.multiSelect;
    final correct = _submitted && _isCorrectAnswer(q);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white70),
              onPressed: () {
                VoiceService.instance.stop();
                setState(() => _inRound = false);
              },
            ),
            Expanded(
              child: Text(
                'Question ${_index + 1} of ${_round.length}',
                style: const TextStyle(color: Color(0xFF2EC4B6), fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              'Score: $_score',
              style: const TextStyle(color: Color(0xFFF4B942), fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (_index + 1) / _round.length,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF2EC4B6)),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _tag(q.type.label, const Color(0xFF56CCF2)),
            _tag(q.difficulty.label, q.difficulty.color),
            VoicePillButton(
              label: 'Read Question',
              textToSpeak: '${q.prompt}. Options: ${q.options.join(', ')}.',
              compact: true,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF0F2E2A),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                q.prompt,
                style: const TextStyle(fontSize: 19, color: Colors.white, fontWeight: FontWeight.w700, height: 1.35),
              ),
              if (isMulti) ...[
                const SizedBox(height: 8),
                const Text('Select ALL correct choices, then tap Check Answer.', style: TextStyle(color: Color(0xFFF4B942), fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (!_submitted)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _showHint = !_showHint),
              icon: const Icon(Icons.lightbulb_outline_rounded, size: 17, color: Color(0xFFF4B942)),
              label: Text(_showHint ? 'Hide Hint' : 'Show Hint', style: const TextStyle(color: Color(0xFFF4B942), fontWeight: FontWeight.w700)),
            ),
          ),
        if (_showHint && !_submitted)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF4B942).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.35)),
            ),
            child: Text('Hint: ${q.hint}', style: const TextStyle(color: Colors.white, fontSize: 13)),
          ),
        ...List.generate(q.options.length, (idx) {
          final isPicked = _selected.contains(idx);
          final isRightOpt = q.correctIndices.contains(idx);
          Color border = isPicked ? const Color(0xFFF4B942) : Colors.white.withValues(alpha: 0.10);
          Color bg = isPicked ? const Color(0xFFF4B942).withValues(alpha: 0.14) : const Color(0xFF0F2E2A);
          if (_submitted) {
            if (isRightOpt) {
              border = const Color(0xFF4ADE80);
              bg = const Color(0xFF4ADE80).withValues(alpha: 0.16);
            } else if (isPicked) {
              border = const Color(0xFFF87171);
              bg = const Color(0xFFF87171).withValues(alpha: 0.16);
            } else {
              border = Colors.white.withValues(alpha: 0.06);
              bg = const Color(0xFF0F2E2A);
            }
          }
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => isMulti ? _toggleMulti(idx) : _pickSingle(idx),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border, width: 1.3),
                ),
                child: Row(
                  children: [
                    if (isMulti)
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Icon(
                          isPicked ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                          color: _submitted
                              ? (isRightOpt ? const Color(0xFF4ADE80) : Colors.white54)
                              : (isPicked ? const Color(0xFFF4B942) : Colors.white54),
                          size: 20,
                        ),
                      ),
                    Expanded(
                      child: Text(q.options[idx], style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                    if (_submitted && isRightOpt)
                      const Icon(Icons.check_circle_rounded, color: Color(0xFF4ADE80)),
                    if (_submitted && isPicked && !isRightOpt)
                      const Icon(Icons.cancel_rounded, color: Color(0xFFF87171)),
                  ],
                ),
              ),
            ),
          );
        }),
        if (isMulti && !_submitted) ...[
          const SizedBox(height: 6),
          ElevatedButton(
            onPressed: _selected.isEmpty ? null : _submitMulti,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF4B942),
              foregroundColor: const Color(0xFF081F1C),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Check Answer', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        ],
        if (_submitted) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: (correct ? const Color(0xFF4ADE80) : const Color(0xFF2EC4B6)).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: (correct ? const Color(0xFF4ADE80) : const Color(0xFF2EC4B6)).withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  correct ? '✓ Correct!' : 'Remember this:',
                  style: TextStyle(color: correct ? const Color(0xFF4ADE80) : const Color(0xFFF4B942), fontWeight: FontWeight.w800, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(q.explanation, style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.4)),
                if (sp != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => widget.onOpenSpecies(sp),
                      icon: Text(sp.emblemEmoji, style: const TextStyle(fontSize: 16)),
                      label: Text('Explore ${sp.name} profile', style: const TextStyle(color: Color(0xFF2EC4B6), fontWeight: FontWeight.w700, fontSize: 12.5)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _next,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF4B942),
              foregroundColor: const Color(0xFF081F1C),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
              _index + 1 >= _round.length ? 'See Expedition Results' : 'Next Question',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummary() {
    final pct = ((_score / _round.length) * 100).round();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0F2E2A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.45)),
          ),
          child: Column(
            children: [
              Text(_score == 8 ? '🏆' : (_score >= 6 ? '🌟' : '🧭'), style: const TextStyle(fontSize: 52)),
              const SizedBox(height: 10),
              const Text('Expedition Complete!', style: TextStyle(fontFamily: 'Courgette', fontSize: 28, color: Colors.white)),
              const SizedBox(height: 8),
              Text('You scored $_score / ${_round.length} ($pct%)', style: const TextStyle(color: Color(0xFFF4B942), fontSize: 21, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('All-time best: ${max(widget.stats.highScore, _score)} / 8  •  Streak: ${widget.stats.streak}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 13)),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _startRound(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF4B942),
                      foregroundColor: const Color(0xFF081F1C),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Play Again', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() => _inRound = false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Quiz Packs'),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_roundMissed.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text('Questions to Review', style: TextStyle(color: Color(0xFFF87171), fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          ..._roundMissed.map((m) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2E2A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF87171).withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.prompt, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 5),
                    Text(m.explanation, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12.5, height: 1.38)),
                  ],
                ),
              )),
        ],
      ],
    );
  }

  Widget _tag(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Text(text, style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700)),
      );

  String _emojiFor(SpeciesCategory c) => switch (c) {
        SpeciesCategory.mammals => '🐘',
        SpeciesCategory.birds => '🦜',
        SpeciesCategory.reptiles => '🐍',
        SpeciesCategory.amphibians => '🐸',
        SpeciesCategory.fish => '🦈',
        SpeciesCategory.insects => '🦋',
        SpeciesCategory.arachnids => '🕷️',
        SpeciesCategory.molluscs => '🐙',
        SpeciesCategory.invertebrates => '🪸',
      };
}

class _TopicPack {
  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final Color accent;
  final int count;
  _TopicPack(this.id, this.title, this.subtitle, this.emoji, this.accent, this.count);
}
