import 'dart:math' as math;
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/calculator_theme.dart';

enum GlassButtonTone {
  number,
  utility,
  operator,
  equals,
  zero,
  science,
  control,
  activeControl,
}

class CalculatorButton extends StatefulWidget {
  const CalculatorButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.tone = GlassButtonTone.number,
    this.palette = CalculatorPalette.obsidianChampagne,
    this.liquidGlass = true,
    this.icon,
    this.fontSize = 22,
    this.fontWeight = FontWeight.w500,
    this.borderRadius,
    this.contentAlignment = Alignment.center,
    this.contentPadding = EdgeInsets.zero,
    this.child,
  });

  final String label;
  final VoidCallback onPressed;
  final GlassButtonTone tone;
  final CalculatorPalette palette;
  final bool liquidGlass;
  final IconData? icon;
  final double fontSize;
  final FontWeight fontWeight;
  final double? borderRadius;
  final Alignment contentAlignment;
  final EdgeInsetsGeometry contentPadding;
  final Widget? child;

  @override
  State<CalculatorButton> createState() => _CalculatorButtonState();
}

class _CalculatorButtonState extends State<CalculatorButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;
  bool _pressed = false;
  Offset? _tapOffset;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  GlassToneStyle get _style => switch (widget.tone) {
    GlassButtonTone.number => widget.palette.numberTone,
    GlassButtonTone.utility => widget.palette.utilityTone,
    GlassButtonTone.operator => widget.palette.operatorTone,
    GlassButtonTone.equals => widget.palette.equalsTone,
    GlassButtonTone.zero => widget.palette.zeroTone,
    GlassButtonTone.science => widget.palette.scienceTone,
    GlassButtonTone.control => widget.palette.controlTone,
    GlassButtonTone.activeControl => widget.palette.activeControlTone,
  };

  void _triggerPressDown(TapDownDetails details) {
    HapticFeedback.lightImpact();
    _tapOffset = details.localPosition;
    setState(() => _pressed = true);
    _glowController.forward(from: 0.0);
  }

  void _triggerRelease({required bool invokeCallback}) {
    if (_pressed) {
      setState(() => _pressed = false);
    }
    if (invokeCallback) {
      widget.onPressed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _style;
    final radius = widget.borderRadius ?? 999.0;
    final borderRadius = BorderRadius.circular(radius);

    return Semantics(
      button: true,
      label: widget.label.isEmpty ? 'Botón' : widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _triggerPressDown,
        onTapCancel: () => _triggerRelease(invokeCallback: false),
        onTapUp: (_) => _triggerRelease(invokeCallback: true),
        child: AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            final t = _glowController.value;
            // Smooth luminous flash: peaks instantly on press, then silky decay
            final decay = _glowController.isAnimating
                ? math.sin((1.0 - t) * math.pi * 0.5)
                : 0.0;
            final glowIntensity = _pressed
                ? 1.0
                : Curves.easeOutCubic.transform(decay);

            final haloColor = Color.lerp(
              style.causticGlow,
              style.rimIridescent,
              0.55,
            )!;

            return AnimatedScale(
              scale: _pressed ? 0.92 : 1.0,
              duration: const Duration(milliseconds: 115),
              curve: Curves.easeOutCubic,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  boxShadow: [
                    // Deep sculpted ambient drop shadow
                    BoxShadow(
                      color: style.shadowColor.withValues(
                        alpha: _pressed
                            ? 0.22
                            : (widget.liquidGlass ? 0.42 : 0.28),
                      ),
                      blurRadius: widget.liquidGlass ? (_pressed ? 10 : 20) : 12,
                      spreadRadius: widget.liquidGlass ? -2 : 0,
                      offset: Offset(0, _pressed ? 2 : 7),
                    ),
                    // Resting subtle glass caustic halo
                    if (widget.liquidGlass)
                      BoxShadow(
                        color: style.causticGlow.withValues(
                          alpha:
                              (widget.tone == GlassButtonTone.equals
                                  ? 0.42
                                  : 0.20) +
                              glowIntensity * 0.48,
                        ),
                        blurRadius: 14 + glowIntensity * 22,
                        spreadRadius: glowIntensity * 2.4,
                        offset: const Offset(0, 1),
                      ),
                    // Radiant press illumination flare around the button!
                    if (glowIntensity > 0.01)
                      BoxShadow(
                        color: haloColor.withValues(
                          alpha: (glowIntensity * 0.78).clamp(0.0, 0.9),
                        ),
                        blurRadius: 24 * glowIntensity + 6,
                        spreadRadius: 1.8 * glowIntensity,
                      ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: borderRadius,
                  child: widget.liquidGlass
                      ? _buildLiquidGlassBody(
                          style,
                          borderRadius,
                          glowIntensity,
                          t,
                        )
                      : _buildMatteBody(
                          style,
                          borderRadius,
                          glowIntensity,
                          t,
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLiquidGlassBody(
    GlassToneStyle style,
    BorderRadius borderRadius,
    double glowIntensity,
    double rippleProgress,
  ) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
      child: CustomPaint(
        foregroundPainter: _PrismaticLiquidPainter(
          borderRadius: borderRadius,
          rimHighlight: style.rimHighlight,
          rimIridescent: style.rimIridescent,
          rimSecondary: style.rimSecondary,
          specularAlpha: (style.specularAlpha + glowIntensity * 0.34).clamp(
            0.0,
            0.95,
          ),
          glowIntensity: glowIntensity,
          rippleProgress: rippleProgress,
          tapOffset: _tapOffset,
        ),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: style.fillColors,
              stops: const [0.0, 0.50, 1.0],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Upper-left convex glass lens highlight
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    gradient: RadialGradient(
                      center: const Alignment(-0.55, -0.75),
                      radius: 1.2,
                      colors: [
                        Colors.white.withValues(
                          alpha: (style.specularAlpha * 0.75 +
                                  glowIntensity * 0.32)
                              .clamp(0.0, 0.85),
                        ),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              // Lower internal caustic refraction crescent
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.58, 1.0],
                      colors: [
                        Colors.transparent,
                        style.rimIridescent.withValues(
                          alpha: (0.24 + glowIntensity * 0.38).clamp(0.0, 0.75),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Full crystal interior illumination surge on press
              if (glowIntensity > 0.01)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: borderRadius,
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.95,
                        colors: [
                          Colors.white.withValues(
                            alpha: (0.46 * glowIntensity).clamp(0.0, 0.65),
                          ),
                          style.rimIridescent.withValues(
                            alpha: (0.30 * glowIntensity).clamp(0.0, 0.5),
                          ),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.58, 1.0],
                      ),
                    ),
                  ),
                ),
              _buildContent(style, glowIntensity),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatteBody(
    GlassToneStyle style,
    BorderRadius borderRadius,
    double glowIntensity,
    double rippleProgress,
  ) {
    return CustomPaint(
      foregroundPainter: glowIntensity > 0.01
          ? _MatteGlowPainter(
              borderRadius: borderRadius,
              glowColor: style.rimIridescent,
              glowIntensity: glowIntensity,
              rippleProgress: rippleProgress,
              tapOffset: _tapOffset,
            )
          : null,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(
            color: Color.lerp(
              style.matteBorder,
              Colors.white,
              glowIntensity * 0.7,
            )!,
            width: 1.2 + glowIntensity * 0.8,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(
                Colors.white.withValues(alpha: 0.14 + glowIntensity * 0.24),
                style.matteColor,
              ),
              style.matteColor,
              Color.alphaBlend(
                Colors.black.withValues(alpha: 0.08),
                style.matteColor,
              ),
            ],
          ),
        ),
        child: _buildContent(style, glowIntensity),
      ),
    );
  }

  Widget _buildContent(GlassToneStyle style, double glowIntensity) {
    final textShadows = glowIntensity > 0.02
        ? [
            Shadow(
              color: style.rimHighlight.withValues(
                alpha: (0.75 * glowIntensity).clamp(0.0, 0.9),
              ),
              blurRadius: 12 * glowIntensity + 2,
            ),
          ]
        : null;

    return Padding(
      padding: widget.contentPadding,
      child: Align(
        alignment: widget.contentAlignment,
        child:
            widget.child ??
            (widget.icon != null
                ? Icon(
                    widget.icon,
                    color: style.foreground,
                    size: widget.fontSize.clamp(16.0, 24.0),
                    shadows: textShadows,
                  )
                : Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: style.foreground,
                      fontSize: widget.fontSize,
                      fontWeight: widget.fontWeight,
                      letterSpacing: widget.label.length > 2 ? 0.15 : -0.2,
                      shadows: textShadows,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  )),
      ),
    );
  }
}

class _PrismaticLiquidPainter extends CustomPainter {
  const _PrismaticLiquidPainter({
    required this.borderRadius,
    required this.rimHighlight,
    required this.rimIridescent,
    required this.rimSecondary,
    required this.specularAlpha,
    required this.glowIntensity,
    required this.rippleProgress,
    required this.tapOffset,
  });

  final BorderRadius borderRadius;
  final Color rimHighlight;
  final Color rimIridescent;
  final Color rimSecondary;
  final double specularAlpha;
  final double glowIntensity;
  final double rippleProgress;
  final Offset? tapOffset;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final insetRect = rect.deflate(0.85);
    final rrect = borderRadius.toRRect(insetRect);

    canvas.save();
    canvas.clipRRect(rrect);

    // 1. Curved liquid meniscus gloss reflection on the top dome
    final glossRect = Rect.fromLTWH(
      size.width * 0.07,
      -size.height * 0.24,
      size.width * 0.86,
      size.height * 0.62,
    );
    final glossPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: (specularAlpha * 0.72).clamp(0.0, 0.8)),
          Colors.white.withValues(alpha: (specularAlpha * 0.16).clamp(0.0, 0.3)),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(glossRect);
    canvas.drawOval(glossRect, glossPaint);

    // 2. Tap-originating luminous crystal ripple & light burst
    if (glowIntensity > 0.01) {
      final origin = tapOffset ?? Offset(size.width / 2, size.height / 2);
      final maxRadius = math.max(size.width, size.height) * 1.15;
      final currentRadius =
          maxRadius * (0.28 + Curves.easeOutQuart.transform(rippleProgress) * 0.9);

      final burstPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: (0.78 * glowIntensity).clamp(0.0, 0.9)),
            rimIridescent.withValues(alpha: (0.48 * glowIntensity).clamp(0.0, 0.7)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: origin, radius: currentRadius));
      canvas.drawCircle(origin, currentRadius, burstPaint);

      // Crisp expanding luminous glass ring wave
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * glowIntensity + 0.6
        ..color = Colors.white.withValues(
          alpha: (0.68 * glowIntensity).clamp(0.0, 0.85),
        );
      canvas.drawCircle(origin, currentRadius * 0.78, ringPaint);
    }

    canvas.restore();

    // 3. Prismatic iridescent optical border (splits light along curved rim)
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4 + glowIntensity * 1.1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(rimHighlight, Colors.white, glowIntensity)!,
          rimIridescent.withValues(
            alpha: (rimIridescent.a + glowIntensity * 0.35).clamp(0.0, 1.0),
          ),
          rimSecondary.withValues(
            alpha: (0.26 + glowIntensity * 0.52).clamp(0.0, 1.0),
          ),
          Color.lerp(rimSecondary, Colors.white, glowIntensity * 0.65)!,
        ],
        stops: const [0.0, 0.34, 0.68, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _PrismaticLiquidPainter oldDelegate) {
    return oldDelegate.rimHighlight != rimHighlight ||
        oldDelegate.rimIridescent != rimIridescent ||
        oldDelegate.rimSecondary != rimSecondary ||
        oldDelegate.specularAlpha != specularAlpha ||
        oldDelegate.glowIntensity != glowIntensity ||
        oldDelegate.rippleProgress != rippleProgress ||
        oldDelegate.tapOffset != tapOffset ||
        oldDelegate.borderRadius != borderRadius;
  }
}

class _MatteGlowPainter extends CustomPainter {
  const _MatteGlowPainter({
    required this.borderRadius,
    required this.glowColor,
    required this.glowIntensity,
    required this.rippleProgress,
    required this.tapOffset,
  });

  final BorderRadius borderRadius;
  final Color glowColor;
  final double glowIntensity;
  final double rippleProgress;
  final Offset? tapOffset;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rrect = borderRadius.toRRect(Offset.zero & size);
    canvas.save();
    canvas.clipRRect(rrect);

    final origin = tapOffset ?? Offset(size.width / 2, size.height / 2);
    final maxRadius = math.max(size.width, size.height) * 1.1;
    final radius =
        maxRadius * (0.25 + Curves.easeOutQuart.transform(rippleProgress) * 0.85);

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: (0.58 * glowIntensity).clamp(0.0, 0.8)),
          glowColor.withValues(alpha: (0.34 * glowIntensity).clamp(0.0, 0.5)),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: origin, radius: radius));
    canvas.drawCircle(origin, radius, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MatteGlowPainter oldDelegate) {
    return oldDelegate.glowIntensity != glowIntensity ||
        oldDelegate.rippleProgress != rippleProgress ||
        oldDelegate.tapOffset != tapOffset ||
        oldDelegate.glowColor != glowColor;
  }
}
