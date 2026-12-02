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
    this.palette = CalculatorPalette.darkSlate,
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

class _CalculatorButtonState extends State<CalculatorButton> {
  bool _pressed = false;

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
        onTapDown: (_) {
          HapticFeedback.selectionClick();
          setState(() => _pressed = true);
        },
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onPressed();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.93 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              boxShadow: [
                BoxShadow(
                  color: style.shadowColor.withValues(
                    alpha: _pressed ? 0.16 : (widget.liquidGlass ? 0.34 : 0.24),
                  ),
                  blurRadius: widget.liquidGlass ? (_pressed ? 8 : 18) : 10,
                  spreadRadius: widget.liquidGlass ? -1 : 0,
                  offset: Offset(0, _pressed ? 2 : 6),
                ),
                if (widget.liquidGlass &&
                    (widget.tone == GlassButtonTone.equals ||
                        widget.tone == GlassButtonTone.operator))
                  BoxShadow(
                    color: style.rimSecondary.withValues(alpha: 0.16),
                    blurRadius: 16,
                    offset: const Offset(0, -1),
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: borderRadius,
              child: widget.liquidGlass
                  ? _buildLiquidGlassBody(style, borderRadius)
                  : _buildMatteBody(style, borderRadius),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLiquidGlassBody(
    GlassToneStyle style,
    BorderRadius borderRadius,
  ) {
    final pressedBoost = _pressed ? 0.14 : 0.0;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: CustomPaint(
        foregroundPainter: _LiquidGlassRimPainter(
          borderRadius: borderRadius,
          rimHighlight: style.rimHighlight,
          rimSecondary: style.rimSecondary,
          specularAlpha: (style.specularAlpha + pressedBoost).clamp(0.0, 0.85),
          pressed: _pressed,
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
              stops: const [0.0, 0.52, 1.0],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Liquid glass top-left curved caustic sheen
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    gradient: RadialGradient(
                      center: const Alignment(-0.55, -0.78),
                      radius: 1.15,
                      colors: [
                        Colors.white.withValues(
                          alpha: (style.specularAlpha * 0.72 + pressedBoost)
                              .clamp(0.0, 0.7),
                        ),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              // Subtle bottom internal refraction glow
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.62, 1.0],
                      colors: [
                        Colors.transparent,
                        style.rimSecondary.withValues(alpha: 0.22),
                      ],
                    ),
                  ),
                ),
              ),
              _buildContent(style.foreground),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatteBody(GlassToneStyle style, BorderRadius borderRadius) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: _pressed
            ? Color.alphaBlend(
                Colors.white.withValues(alpha: 0.14),
                style.matteColor,
              )
            : style.matteColor,
        borderRadius: borderRadius,
        border: Border.all(color: style.matteBorder, width: 1.15),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              Colors.white.withValues(alpha: 0.12),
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
      child: _buildContent(style.foreground),
    );
  }

  Widget _buildContent(Color foreground) {
    return Padding(
      padding: widget.contentPadding,
      child: Align(
        alignment: widget.contentAlignment,
        child:
            widget.child ??
            (widget.icon != null
                ? Icon(
                    widget.icon,
                    color: foreground,
                    size: widget.fontSize.clamp(16.0, 24.0),
                  )
                : Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foreground,
                      fontSize: widget.fontSize,
                      fontWeight: widget.fontWeight,
                      letterSpacing: widget.label.length > 2 ? 0.1 : -0.2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  )),
      ),
    );
  }
}

class _LiquidGlassRimPainter extends CustomPainter {
  const _LiquidGlassRimPainter({
    required this.borderRadius,
    required this.rimHighlight,
    required this.rimSecondary,
    required this.specularAlpha,
    required this.pressed,
  });

  final BorderRadius borderRadius;
  final Color rimHighlight;
  final Color rimSecondary;
  final double specularAlpha;
  final bool pressed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final insetRect = rect.deflate(0.75);
    final rrect = borderRadius.toRRect(insetRect);

    // 1. Curved top liquid meniscus reflection
    canvas.save();
    canvas.clipRRect(rrect);
    final glossRect = Rect.fromLTWH(
      size.width * 0.08,
      -size.height * 0.22,
      size.width * 0.84,
      size.height * 0.62,
    );
    final glossPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: (specularAlpha * 0.68).clamp(0.0, 0.7)),
          Colors.white.withValues(alpha: (specularAlpha * 0.12).clamp(0.0, 0.25)),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(glossRect);
    canvas.drawOval(glossRect, glossPaint);
    canvas.restore();

    // 2. Directional optical glass specular rim stroke
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = pressed ? 1.7 : 1.35
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          rimHighlight,
          rimHighlight.withValues(alpha: 0.16),
          rimSecondary.withValues(alpha: 0.14),
          rimSecondary,
        ],
        stops: const [0.0, 0.36, 0.68, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassRimPainter oldDelegate) {
    return oldDelegate.rimHighlight != rimHighlight ||
        oldDelegate.rimSecondary != rimSecondary ||
        oldDelegate.specularAlpha != specularAlpha ||
        oldDelegate.pressed != pressed ||
        oldDelegate.borderRadius != borderRadius;
  }
}
