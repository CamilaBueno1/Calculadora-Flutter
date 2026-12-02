import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/calculator_theme.dart';

/// Renders a layered, artistic Liquid Aurora canvas with flowing optical light
/// ribbons, luminous bokeh orbs, and delicate caustic arcs so that foreground
/// Liquid Glass buttons refract rich depth and color.
class LiquidBackdrop extends StatelessWidget {
  const LiquidBackdrop({
    super.key,
    required this.palette,
    required this.liquidGlass,
    required this.shiftIndex,
  });

  final CalculatorPalette palette;
  final bool liquidGlass;
  final int shiftIndex;

  @override
  Widget build(BuildContext context) {
    final phase = (shiftIndex % 6) / 6.0;
    final dx = math.sin(phase * math.pi * 2) * 24;
    final dy = math.cos(phase * math.pi * 2) * 18;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.backgroundGradient,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (liquidGlass) ...[
            // Top-right warm/luminous aurora orb
            AnimatedPositioned(
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              top: -70 + dy,
              right: -65 + dx,
              child: _glowOrb(palette.auroraPrimary, 300),
            ),
            // Mid-left cool prism orb positioned right behind the keypad deck
            AnimatedPositioned(
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              top: 230 - dy,
              left: -95 - dx,
              child: _glowOrb(palette.auroraSecondary, 320),
            ),
            // Bottom-right accent caustic orb behind equals/operators
            AnimatedPositioned(
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              bottom: -65 + dy * 0.7,
              right: -45 - dx * 0.8,
              child: _glowOrb(palette.auroraTertiary, 280),
            ),
            // Flowing liquid silk light ribbons & delicate optical lens arcs
            IgnorePointer(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: phase),
                duration: const Duration(milliseconds: 680),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return CustomPaint(
                    painter: _LiquidRibbonPainter(
                      palette: palette,
                      phase: value,
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _glowOrb(Color color, double size) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: color.a * 0.44),
              color.withValues(alpha: color.a * 0.12),
              color.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.38, 0.7, 1.0],
          ),
        ),
      ),
    );
  }
}

class _LiquidRibbonPainter extends CustomPainter {
  const _LiquidRibbonPainter({
    required this.palette,
    required this.phase,
  });

  final CalculatorPalette palette;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final waveOffset = math.sin(phase * math.pi * 2) * 26;

    // 1. Primary flowing liquid glass ribbon sweeping behind display & keypad
    final ribbonPath = Path()
      ..moveTo(-size.width * 0.15, size.height * 0.28 + waveOffset)
      ..cubicTo(
        size.width * 0.22,
        size.height * 0.12 - waveOffset,
        size.width * 0.65,
        size.height * 0.56 + waveOffset,
        size.width * 1.15,
        size.height * 0.34 - waveOffset * 0.6,
      );

    final softRibbonPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 54
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26)
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          palette.auroraSecondary.withValues(alpha: 0.05),
          palette.ribbonColor,
          palette.auroraPrimary.withValues(alpha: 0.32),
          palette.auroraTertiary.withValues(alpha: 0.08),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(ribbonPath, softRibbonPaint);

    // 2. Second lower luminous caustic ribbon behind the keypad
    final lowerRibbon = Path()
      ..moveTo(-size.width * 0.1, size.height * 0.78 - waveOffset * 0.8)
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.58 + waveOffset,
        size.width * 0.72,
        size.height * 0.92 - waveOffset,
        size.width * 1.12,
        size.height * 0.68 + waveOffset * 0.5,
      );

    final lowerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 44
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24)
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          palette.auroraTertiary.withValues(alpha: 0.08),
          palette.auroraPrimary.withValues(alpha: 0.28),
          palette.auroraSecondary.withValues(alpha: 0.30),
          palette.ribbonColor.withValues(alpha: 0.05),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(lowerRibbon, lowerPaint);

    // 3. Delicate crisp optical prism ring accents
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          palette.ribbonColor.withValues(alpha: palette.isDark ? 0.28 : 0.45),
          Colors.transparent,
          palette.auroraPrimary.withValues(alpha: palette.isDark ? 0.18 : 0.30),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawCircle(
      Offset(size.width * 0.86, size.height * 0.18 + waveOffset * 0.4),
      size.shortestSide * 0.34,
      ringPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.14, size.height * 0.72 - waveOffset * 0.4),
      size.shortestSide * 0.42,
      ringPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidRibbonPainter oldDelegate) {
    return oldDelegate.palette != palette || oldDelegate.phase != phase;
  }
}
