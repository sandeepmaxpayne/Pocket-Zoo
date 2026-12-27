import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/species.dart';

class SpeciesArtPlate extends StatelessWidget {
  final Species species;
  final double height;
  final double borderRadius;
  final bool showStatus;

  const SpeciesArtPlate({
    super.key,
    required this.species,
    this.height = 140,
    this.borderRadius = 18,
    this.showStatus = true,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _BiomeLayerPainter(
                gradient: species.biomeGradient,
                accent: species.category.accent,
                seed: species.id.hashCode,
              ),
            ),
            // Centered botanical compass ring + species emblem
            Center(
              child: Container(
                width: height * 0.62,
                height: height * 0.62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.22),
                  border: Border.all(
                    color: species.category.accent.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: species.category.accent.withValues(alpha: 0.20),
                      blurRadius: 18,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  species.emblemEmoji,
                  style: TextStyle(fontSize: height * 0.34),
                ),
              ),
            ),
            if (showStatus)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: species.status.color.withValues(alpha: 0.7)),
                  ),
                  child: Text(
                    species.status.code,
                    style: TextStyle(
                      color: species.status.color,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BiomeLayerPainter extends CustomPainter {
  final List<Color> gradient;
  final Color accent;
  final int seed;

  _BiomeLayerPainter({
    required this.gradient,
    required this.accent,
    required this.seed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gradient,
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    final rng = math.Random(seed);

    // Ambient sun/moon orb
    final orbX = size.width * (0.2 + rng.nextDouble() * 0.6);
    final orbY = size.height * 0.28;
    canvas.drawCircle(
      Offset(orbX, orbY),
      size.height * 0.36,
      Paint()..color = accent.withValues(alpha: 0.14),
    );

    // Paper-cut undulating habitat ridges
    for (var layer = 0; layer < 2; layer++) {
      final path = Path()..moveTo(0, size.height);
      final baseY = size.height * (0.62 + layer * 0.16);
      final amp = 10.0 + layer * 4.0;
      final phase = rng.nextDouble() * math.pi * 2;
      for (double x = 0; x <= size.width; x += size.width / 16) {
        final y = baseY + math.sin((x / size.width) * math.pi * 2.2 + phase) * amp;
        path.lineTo(x, y);
      }
      path.lineTo(size.width, size.height);
      path.close();
      canvas.drawPath(
        path,
        Paint()..color = Colors.black.withValues(alpha: layer == 0 ? 0.18 : 0.32),
      );
    }

    // Subtle botanical compass arcs
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      size.height * 0.42,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.09),
    );
  }

  @override
  bool shouldRepaint(covariant _BiomeLayerPainter oldDelegate) {
    return oldDelegate.seed != seed || oldDelegate.accent != accent;
  }
}
