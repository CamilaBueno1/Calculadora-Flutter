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
    this.palette = CalculatorPalette.darkSlate,
    this.liquidGlass = true,
    this.degrees = true,
    this.hasMemory = false,
    this.justCalculated = false,
    this.compact = false,
  });

  final String expression;
  final String display;
  final String? preview;
  final String? errorMessage;
  final VoidCallback onCopy;
  final VoidCallback? onSwipeBackspace;
  final CalculatorPalette palette;
  final bool liquidGlass;
  final bool degrees;
  final bool hasMemory;
  final bool justCalculated;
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
            child: ClipRRect(
              borderRadius: radius,
              child: liquidGlass
                  ? BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: _buildDisplayContainer(radius),
                    )
                  : _buildDisplayContainer(radius),
            ),
          ),
          SizedBox(height: compact ? 6 : 10),
          // Iconic horizontal divider line inspired by the reference UI
          Container(
            height: liquidGlass ? 1.5 : 1.4,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: LinearGradient(
                colors: [
                  palette.dividerColor.withValues(alpha: 0.08),
                  palette.dividerColor,
                  palette.dividerColor,
                  palette.dividerColor.withValues(alpha: 0.08),
                ],
                stops: const [0.0, 0.14, 0.86, 1.0],
              ),
              boxShadow: liquidGlass
                  ? [
                      BoxShadow(
                        color: palette.dividerGlow,
                        blurRadius: 8,
                        spreadRadius: 0.5,
                      ),
                    ]
                  : null,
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
                  alpha: liquidGlass ? 0.55 : 0.72,
                ),
                width: liquidGlass ? 1.2 : 1.0,
              )
            : null,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (liquidGlass)
            IgnorePointer(
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  height: compact ? 22 : 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(compact ? 22 : 30),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(
                          alpha: palette.isDark ? 0.12 : 0.45,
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
                  child: Text(
                    errorMessage!,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.errorColor,
                      fontSize: compact ? 11 : 13,
                      fontWeight: FontWeight.w500,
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
                      fontSize: compact ? 12 : 16,
                      fontWeight: FontWeight.w400,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                )
              else
                SizedBox(height: compact ? 2 : 6),
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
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
                          fontSize: compact ? 38 : 62,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -1.6,
                          height: 1.05,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (justCalculated && display != 'Error')
                        Padding(
                          padding: const EdgeInsets.only(left: 2),
                          child: RichText(
                            text: TextSpan(
                              text: '=',
                              style: TextStyle(
                                color: palette.resultEqualsAccent,
                                fontSize: compact ? 34 : 54,
                                fontWeight: FontWeight.w300,
                                height: 1.05,
                              ),
                            ),
                          ),
                        ),
                    ],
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
          _statusPill(degrees ? 'DEG' : 'RAD'),
          if (hasMemory) ...[const SizedBox(width: 6), _statusPill('M')],
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              expression.isEmpty ? ' ' : expression,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.expressionColor,
                fontSize: 13,
                fontWeight: FontWeight.w400,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 30,
            height: 30,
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          children: [
            _statusPill(degrees ? 'DEG' : 'RAD'),
            if (hasMemory) _statusPill('M'),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              expression.isEmpty ? ' ' : expression,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.expressionColor,
                fontSize: 18,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.2,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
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
            fontSize: 16,
            onPressed: onCopy,
          ),
        ),
      ],
    );
  }

  Widget _statusPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: palette.isDark
            ? Colors.white.withValues(alpha: 0.10)
            : Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: palette.displayBorder.withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: palette.expressionColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
