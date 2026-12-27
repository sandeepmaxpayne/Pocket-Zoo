import 'dart:math';
import 'package:flutter/material.dart';
import '../data/species_data.dart';
import '../models/species.dart';
import '../services/local_storage.dart';

class QuizTabView extends StatefulWidget {
  final int highScore;
  final ValueChanged<int> onNewHighScore;

  const QuizTabView({
    super.key,
    required this.highScore,
    required this.onNewHighScore,
  });

  @override
  State<QuizTabView> createState() => _QuizTabViewState();
}

class _QuizTabViewState extends State<QuizTabView> {
  late List<QuizQuestion> _questions;
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    final copy = List<QuizQuestion>.from(kQuizQuestions)..shuffle(Random());
    setState(() {
      _questions = copy.take(8).toList();
      _index = 0;
      _score = 0;
      _selected = null;
      _finished = false;
    });
  }

  void _choose(int optionIdx) {
    if (_selected != null) return;
    final q = _questions[_index];
    setState(() {
      _selected = optionIdx;
      if (optionIdx == q.correctIndex) _score++;
    });
  }

  Future<void> _next() async {
    if (_index + 1 >= _questions.length) {
      final best = await LocalStorageService.instance.setHighScore(_score);
      widget.onNewHighScore(best);
      if (mounted) setState(() => _finished = true);
    } else {
      setState(() {
        _index++;
        _selected = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      final pct = ((_score / _questions.length) * 100).round();
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: const Color(0xFF0F2E2A),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.4)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🏆', style: TextStyle(fontSize: 52)),
                const SizedBox(height: 10),
                const Text(
                  'Expedition Complete!',
                  style: TextStyle(fontFamily: 'Courgette', fontSize: 28, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'You scored $_score / ${_questions.length} ($pct%)',
                  style: const TextStyle(color: Color(0xFFF4B942), fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'All-time best: ${max(widget.highScore, _score)} / ${_questions.length}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _restart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF4B942),
                    foregroundColor: const Color(0xFF081F1C),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Play Again', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final q = _questions[_index];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
      children: [
        Row(
          children: [
            Text(
              'Question ${_index + 1} of ${_questions.length}',
              style: const TextStyle(color: Color(0xFF2EC4B6), fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              'Score: $_score  •  Best: ${widget.highScore}',
              style: const TextStyle(color: Color(0xFFF4B942), fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (_index + 1) / _questions.length,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF2EC4B6)),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF0F2E2A),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Text(
            q.prompt,
            style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w700, height: 1.35),
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(q.options.length, (idx) {
          final isPicked = _selected == idx;
          final isCorrect = idx == q.correctIndex;
          Color border = Colors.white.withValues(alpha: 0.10);
          Color bg = const Color(0xFF0F2E2A);
          if (_selected != null) {
            if (isCorrect) {
              border = const Color(0xFF4ADE80);
              bg = const Color(0xFF4ADE80).withValues(alpha: 0.16);
            } else if (isPicked) {
              border = const Color(0xFFF87171);
              bg = const Color(0xFFF87171).withValues(alpha: 0.16);
            }
          }
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => _choose(idx),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border, width: 1.3),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        q.options[idx],
                        style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (_selected != null && isCorrect)
                      const Icon(Icons.check_circle_rounded, color: Color(0xFF4ADE80)),
                    if (_selected != null && isPicked && !isCorrect)
                      const Icon(Icons.cancel_rounded, color: Color(0xFFF87171)),
                  ],
                ),
              ),
            ),
          );
        }),
        if (_selected != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF2EC4B6).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF2EC4B6).withValues(alpha: 0.35)),
            ),
            child: Text(
              q.explanation,
              style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: _next,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF4B942),
              foregroundColor: const Color(0xFF081F1C),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
              _index + 1 >= _questions.length ? 'See Results' : 'Next Question',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
            ),
          ),
        ],
      ],
    );
  }
}
