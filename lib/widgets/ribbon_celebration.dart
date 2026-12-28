import 'dart:math';
import 'package:flutter/material.dart';

/// Full-screen pure-Flutter celebratory overlay that blasts curling colourful
/// confetti ribbons across the viewport for ~8 seconds when all 50 hidden
/// Monday species have been revealed.
class RibbonCelebrationOverlay extends StatefulWidget {
  final VoidCallback onClose;
  final Duration duration;

  const RibbonCelebrationOverlay({
    super.key,
    required this.onClose,
    this.duration = const Duration(seconds: 8),
  });

  @override
  State<RibbonCelebrationOverlay> createState() => _RibbonCelebrationOverlayState();
}

class _RibbonParticle {
  final double originX; // 0..1
  final double velocityX;
  final double initialVelocityY;
  final double gravity;
  final double width;
  final double length;
  final double wobbleFreq;
  final double wobbleAmp;
  final double spinSpeed;
  final double phase;
  final double delay; // 0..0.28
  final Color color;
  final bool isStreamer;

  _RibbonParticle({
    required this.originX,
    required this.velocityX,
    required this.initialVelocityY,
    required this.gravity,
    required this.width,
    required this.length,
    required this.wobbleFreq,
    required this.wobbleAmp,
    required this.spinSpeed,
    required this.phase,
    required this.delay,
    required this.color,
    required this.isStreamer,
  });
}

class _RibbonCelebrationOverlayState extends State<RibbonCelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_RibbonParticle> _particles;

  static const _palette = [
    Color(0xFFF4B942), // warm gold
    Color(0xFF2EC4B6), // emerald teal
    Color(0xFF6FCF97), // botanical green
    Color(0xFFFF8C61), // coral
    Color(0xFFFCE38A), // cream gold
    Color(0xFFC084FC), // violet
    Color(0xFF38BDF8), // sky blue
    Color(0xFFFF6B8A), // rose
  ];

  @override
  void initState() {
    super.initState();
    final rng = Random(50);
    _particles = List.generate(96, (i) {
      final leftCannon = i % 3 == 0;
      final rightCannon = i % 3 == 1;
      final isStreamer = i % 4 == 0;
      return _RibbonParticle(
        originX: leftCannon
            ? 0.08 + rng.nextDouble() * 0.14
            : rightCannon
                ? 0.78 + rng.nextDouble() * 0.14
                : 0.25 + rng.nextDouble() * 0.5,
        velocityX: leftCannon
            ? 110 + rng.nextDouble() * 220
            : rightCannon
                ? -(110 + rng.nextDouble() * 220)
                : (rng.nextDouble() - 0.5) * 260,
        initialVelocityY: -(420 + rng.nextDouble() * 340),
        gravity: 240 + rng.nextDouble() * 140,
        width: isStreamer ? 6 + rng.nextDouble() * 4 : 8 + rng.nextDouble() * 6,
        length: isStreamer ? 34 + rng.nextDouble() * 28 : 16 + rng.nextDouble() * 14,
        wobbleFreq: 3.5 + rng.nextDouble() * 5.0,
        wobbleAmp: 10 + rng.nextDouble() * 22,
        spinSpeed: (rng.nextBool() ? 1 : -1) * (2.5 + rng.nextDouble() * 4.5),
        phase: rng.nextDouble() * pi * 2,
        delay: rng.nextDouble() * 0.32,
        color: _palette[i % _palette.length],
        isStreamer: isStreamer,
      );
    });

    _ctrl = AnimationController(vsync: this, duration: widget.duration)..forward();
  }

  void _replay() {
    _ctrl.reset();
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF041210).withValues(alpha: 0.72),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => CustomPaint(
                painter: _RibbonPainter(
                  progress: _ctrl.value,
                  particles: _particles,
                  durationSeconds: widget.duration.inMilliseconds / 1000.0,
                ),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 380),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2E2A),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFFF4B942).withValues(alpha: 0.65), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF4B942).withValues(alpha: 0.22),
                      blurRadius: 32,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🎉', style: TextStyle(fontSize: 52)),
                    const SizedBox(height: 10),
                    const Text(
                      'Congratulations!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Courgette',
                        fontSize: 30,
                        color: Color(0xFFF4B942),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'You revealed all 50 hidden Monday species!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Every single one of Pocket Zoo’s 300 extraordinary species across 9 taxonomic groups is now permanently unlocked in your offline atlas.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _replay,
                            icon: const Icon(Icons.replay_rounded, size: 18, color: Color(0xFFF4B942)),
                            label: const Text(
                              'Replay Ribbons',
                              style: TextStyle(color: Color(0xFFF4B942), fontWeight: FontWeight.w700),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: const Color(0xFFF4B942).withValues(alpha: 0.55)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: widget.onClose,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFF4B942),
                              foregroundColor: const Color(0xFF081F1C),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: const Text('Explore All 300', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  final double progress;
  final List<_RibbonParticle> particles;
  final double durationSeconds;

  _RibbonPainter({
    required this.progress,
    required this.particles,
    required this.durationSeconds,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in particles) {
      final localP = (progress - p.delay) / (1.0 - p.delay);
      if (localP <= 0 || localP >= 1) continue;

      final t = localP * durationSeconds * 0.62;
      final fadeOut = localP > 0.78 ? ((1.0 - localP) / 0.22).clamp(0.0, 1.0) : 1.0;

      final startX = size.width * p.originX;
      final startY = size.height * 0.86;
      final sway = sin(t * p.wobbleFreq + p.phase) * p.wobbleAmp;
      final x = startX + p.velocityX * t * 0.65 + sway;
      final y = startY + p.initialVelocityY * t + 0.5 * p.gravity * t * t;

      if (y > size.height + 80 || x < -80 || x > size.width + 80) continue;

      paint.color = p.color.withValues(alpha: (0.95 * fadeOut).clamp(0.0, 1.0));

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.phase + t * p.spinSpeed);

      if (p.isStreamer) {
        final curl = sin(t * 7 + p.phase) * 5;
        final path = Path()
          ..moveTo(-p.width / 2, -p.length / 2)
          ..quadraticBezierTo(curl, 0, -p.width / 2, p.length / 2)
          ..lineTo(p.width / 2, p.length / 2)
          ..quadraticBezierTo(curl + p.width, 0, p.width / 2, -p.length / 2)
          ..close();
        canvas.drawPath(path, paint);
      } else {
        final flip = max(0.2, cos(t * p.spinSpeed * 1.1 + p.phase).abs());
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.width, height: p.length * flip),
            const Radius.circular(2.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
