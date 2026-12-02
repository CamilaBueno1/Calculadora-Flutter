import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter/material.dart';

import '../theme/calculator_theme.dart';
import 'calculator_button.dart';

class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({
    super.key,
    required this.expression,
    required this.display,
    required this.preview,
    required this.errorMessage,
    required this.onCopy,
    this.onSwipeBackspace,
    this.onToggleDegrees,
    this.palette = CalculatorPalette.obsidianChampagne,
    this.liquidGlass = true,
    this.degrees = true,
    this.hasMemory = false,
    this.memoryLabel,
    this.justCalculated = false,
    this.pulseCount = 0,
    this.compact = false,
  });

  final String expression;
  final String display;
  final String? preview;
  final String? errorMessage;
  final VoidCallback onCopy;
  final VoidCallback? onSwipeBackspace;
  final VoidCallback? onToggleDegrees;
  final CalculatorPalette palette;
  final bool liquidGlass;
  final bool degrees;
  final bool hasMemory;
  final String? memoryLabel;
  final bool justCalculated;
  final int pulseCount;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(compact ? 22 : 30);

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) < -180) {
          onSwipeBackspace?.call();
        }
      },
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: liquidGlass
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: palette.isDark ? 0.34 : 0.10,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ]
                    : null,
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: liquidGlass
                    ? BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                        child: _buildDisplayContainer(radius),
                      )
                    : _buildDisplayContainer(radius),
              ),
            ),
          ),
          SizedBox(height: compact ? 6 : 10),
          // Luminous prismatic crystal divider line that glows softly on input
          _buildLuminousDivider(),
        ],
      ),
    );
  }

  Widget _buildLuminousDivider() {
    final alignmentX = ((pulseCount % 5) - 2) * 0.34;
    return SizedBox(
      height: 6,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: liquidGlass ? 1.8 : 1.4,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: LinearGradient(
                colors: [
                  palette.dividerColor.withValues(alpha: 0.05),
                  palette.dividerColor.withValues(alpha: 0.72),
                  palette.dividerColor,
                  palette.dividerColor.withValues(alpha: 0.72),
                  palette.dividerColor.withValues(alpha: 0.05),
                ],
                stops: const [0.0, 0.18, 0.5, 0.82, 1.0],
              ),
              boxShadow: liquidGlass
                  ? [
                      BoxShadow(
                        color: palette.dividerGlow,
                        blurRadius: 10,
                        spreadRadius: 0.8,
                      ),
                    ]
                  : null,
            ),
          ),
          if (liquidGlass)
            AnimatedAlign(
              duration: const Duration(milliseconds: 340),
              curve: Curves.easeOutCubic,
              alignment: Alignment(alignmentX, 0),
              child: Container(
                width: 38,
                height: 3.5,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.white.withValues(alpha: 0.92),
                      Colors.transparent,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: palette.dividerGlow,
                      blurRadius: 10,
                      spreadRadius: 1.5,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDisplayContainer(BorderRadius radius) {
    final usePanel = liquidGlass || !palette.isDark;
    return Container(
      width: double.infinity,
      padding: compact
          ? const EdgeInsets.fromLTRB(14, 6, 14, 6)
          : const EdgeInsets.fromLTRB(20, 14, 18, 12),
      decoration: BoxDecoration(
        borderRadius: radius,
        color: usePanel && !liquidGlass
            ? palette.displayMatteColor
            : Colors.transparent,
        gradient: liquidGlass
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: palette.displayFillColors,
              )
            : null,
        border: usePanel
            ? Border.all(
                color: palette.displayBorder.withValues(
                  alpha: liquidGlass ? 0.65 : 0.78,
                ),
                width: liquidGlass ? 1.35 : 1.0,
              )
            : null,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Curved crystal screen reflection along top edge
          if (liquidGlass)
            IgnorePointer(
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  height: compact ? 24 : 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(compact ? 22 : 30),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(
                          alpha: palette.isDark ? 0.16 : 0.56,
                        ),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTopMetaRow(),
              if (errorMessage != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: palette.errorColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: palette.errorColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      errorMessage!,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.errorColor,
                        fontSize: compact ? 11 : 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
              else if (preview != null &&
                  expression.isNotEmpty &&
                  !justCalculated)
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '= $preview',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.previewColor,
                      fontSize: compact ? 12.5 : 17,
                      fontWeight: FontWeight.w400,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                )
              else
                SizedBox(height: compact ? 2 : 4),
              Flexible(
                child: SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          display,
                          key: const ValueKey('calculator-display'),
                          maxLines: 1,
                          style: TextStyle(
                            color: display == 'Error'
                                ? palette.errorColor
                                : palette.resultColor,
                            fontSize: compact ? 38 : 64,
                            fontWeight: FontWeight.w300,
                            letterSpacing: -1.8,
                            height: 1.04,
                            shadows: liquidGlass && palette.isDark
                                ? [
                                    Shadow(
                                      color: palette.dividerGlow.withValues(
                                        alpha: justCalculated ? 0.55 : 0.25,
                                      ),
                                      blurRadius: justCalculated ? 18 : 8,
                                    ),
                                  ]
                                : null,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (justCalculated && display != 'Error')
                          Padding(
                            padding: const EdgeInsets.only(left: 3),
                            child: RichText(
                              text: TextSpan(
                                text: '=',
                                style: TextStyle(
                                  color: palette.resultEqualsAccent,
                                  fontSize: compact ? 34 : 54,
                                  fontWeight: FontWeight.w300,
                                  height: 1.04,
                                  shadows: liquidGlass
                                      ? [
                                          Shadow(
                                            color: palette.dividerGlow,
                                            blurRadius: 14,
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopMetaRow() {
    if (compact) {
      return Row(
        children: [
          _statusPill(degrees ? 'DEG' : 'RAD', onTap: onToggleDegrees),
          if (hasMemory) ...[
            const SizedBox(width: 6),
            _statusPill('M ${memoryLabel ?? ''}'.trim()),
          ],
          const SizedBox(width: 8),
          Expanded(child: _syntaxExpression(fontSize: 13.5, maxLines: 1)),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            _statusPill(degrees ? 'DEG' : 'RAD', onTap: onToggleDegrees),
            if (hasMemory) _statusPill('M ${memoryLabel ?? ''}'.trim()),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _syntaxExpression(fontSize: 19, maxLines: 2),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 34,
          height: 34,
          child: CalculatorButton(
            label: 'Copiar',
            icon: Icons.content_copy_rounded,
            tone: GlassButtonTone.control,
            palette: palette,
            liquidGlass: liquidGlass,
            fontSize: 15,
            onPressed: onCopy,
          ),
        ),
      ],
    );
  }

  /// Syntax-colored expression: operators glow in the theme's accent color
  /// while numbers stay crisp pearl/slate for instant readability.
  Widget _syntaxExpression({required double fontSize, required int maxLines}) {
    if (expression.isEmpty) {
      return Text(
        ' ',
        textAlign: TextAlign.right,
        style: TextStyle(fontSize: fontSize),
      );
    }

    const operatorChars = {'+', '-', '×', '÷', '^', '%', '(', ')'};
    final spans = <TextSpan>[];
    final buffer = StringBuffer();
    var currentIsOp = false;

    void flush() {
      if (buffer.isEmpty) return;
      spans.add(
        TextSpan(
          text: buffer.toString(),
          style: TextStyle(
            color: currentIsOp
                ? palette.operatorHighlightColor
                : palette.expressionColor,
            fontWeight: currentIsOp ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      );
      buffer.clear();
    }

    for (var i = 0; i < expression.length; i++) {
      final ch = expression[i];
      final isOp = operatorChars.contains(ch);
      if (buffer.isNotEmpty && isOp != currentIsOp) {
        flush();
      }
      currentIsOp = isOp;
      buffer.write(ch);
    }
    flush();

    return RichText(
      textAlign: TextAlign.right,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          letterSpacing: 0.3,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        children: spans,
      ),
    );
  }

  Widget _statusPill(String text, {VoidCallback? onTap}) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: palette.isDark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: palette.displayBorder.withValues(alpha: 0.42),
          width: 0.9,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: palette.operatorHighlightColor,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
        ),
      ),
    );

    if (onTap == null) return pill;
    return GestureDetector(onTap: onTap, child: pill);
  }
}
