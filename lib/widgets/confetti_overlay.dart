import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Decorative animated confetti particles for the match summary hero card.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = math.Random(42);
    const palette = [
      AppColors.primary,
      AppColors.secondaryContainer,
      AppColors.tertiaryFixedDim,
      AppColors.emerald,
      AppColors.primaryContainer,
    ];
    _particles = List.generate(26, (i) {
      return _ConfettiParticle(
        xFraction: rng.nextDouble(),
        startY: rng.nextDouble() * 0.4,
        speed: 0.35 + rng.nextDouble() * 0.65,
        size: 5 + rng.nextDouble() * 5,
        rotationOffset: rng.nextDouble() * math.pi * 2,
        swayAmplitude: 8 + rng.nextDouble() * 14,
        color: palette[i % palette.length],
        isCircle: i % 3 == 0,
      );
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(
              progress: _controller.value,
              particles: _particles,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.xFraction,
    required this.startY,
    required this.speed,
    required this.size,
    required this.rotationOffset,
    required this.swayAmplitude,
    required this.color,
    required this.isCircle,
  });

  final double xFraction;
  final double startY;
  final double speed;
  final double size;
  final double rotationOffset;
  final double swayAmplitude;
  final Color color;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.progress,
    required this.particles,
  });

  final double progress;
  final List<_ConfettiParticle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final t = (progress * p.speed + p.startY) % 1.0;
      final y = t * size.height;
      final x = p.xFraction * size.width +
          math.sin(t * math.pi * 4 + p.rotationOffset) * p.swayAmplitude;
      final alpha = (1.0 - (t - 0.7).clamp(0.0, 0.3) / 0.3).clamp(0.0, 0.75);

      final paint = Paint()..color = p.color.withValues(alpha: alpha);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * math.pi * 3 + p.rotationOffset);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.55,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
