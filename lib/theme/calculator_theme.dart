import 'package:flutter/material.dart';

/// Visual themes inspired by the slate-charcoal & warm champagne reference UI,
/// enhanced with true Liquid Glass crystalline rendering.
enum CalculatorVisualTheme { darkSlate, crystalWhite }

class GlassToneStyle {
  const GlassToneStyle({
    required this.fillColors,
    required this.foreground,
    required this.rimHighlight,
    required this.rimSecondary,
    required this.specularAlpha,
    required this.shadowColor,
    required this.matteColor,
    required this.matteBorder,
  });

  final List<Color> fillColors;
  final Color foreground;
  final Color rimHighlight;
  final Color rimSecondary;
  final double specularAlpha;
  final Color shadowColor;
  final Color matteColor;
  final Color matteBorder;
}

class CalculatorPalette {
  const CalculatorPalette({
    required this.theme,
    required this.brightness,
    required this.backgroundGradient,
    required this.orbPrimary,
    required this.orbSecondary,
    required this.orbAccent,
    required this.titleColor,
    required this.subtitleColor,
    required this.displayFillColors,
    required this.displayMatteColor,
    required this.displayBorder,
    required this.expressionColor,
    required this.previewColor,
    required this.resultColor,
    required this.resultEqualsAccent,
    required this.errorColor,
    required this.dividerColor,
    required this.dividerGlow,
    required this.sheetBackground,
    required this.numberTone,
    required this.utilityTone,
    required this.operatorTone,
    required this.equalsTone,
    required this.zeroTone,
    required this.scienceTone,
    required this.controlTone,
    required this.activeControlTone,
  });

  final CalculatorVisualTheme theme;
  final Brightness brightness;
  final List<Color> backgroundGradient;
  final Color orbPrimary;
  final Color orbSecondary;
  final Color orbAccent;
  final Color titleColor;
  final Color subtitleColor;
  final List<Color> displayFillColors;
  final Color displayMatteColor;
  final Color displayBorder;
  final Color expressionColor;
  final Color previewColor;
  final Color resultColor;
  final Color resultEqualsAccent;
  final Color errorColor;
  final Color dividerColor;
  final Color dividerGlow;
  final Color sheetBackground;

  final GlassToneStyle numberTone;
  final GlassToneStyle utilityTone;
  final GlassToneStyle operatorTone;
  final GlassToneStyle equalsTone;
  final GlassToneStyle zeroTone;
  final GlassToneStyle scienceTone;
  final GlassToneStyle controlTone;
  final GlassToneStyle activeControlTone;

  bool get isDark => brightness == Brightness.dark;

  /// Dark Slate & Warm Champagne — faithful to the main reference phone mockup
  /// elevated with luminous Liquid Glass refraction.
  static const darkSlate = CalculatorPalette(
    theme: CalculatorVisualTheme.darkSlate,
    brightness: Brightness.dark,
    backgroundGradient: [
      Color(0xFF474E55),
      Color(0xFF3A4047),
      Color(0xFF2D3339),
    ],
    orbPrimary: Color(0x55D8CCB6),
    orbSecondary: Color(0x458FA8B8),
    orbAccent: Color(0x40E4D4BA),
    titleColor: Color(0xFFF0E9DC),
    subtitleColor: Color(0xFFB3ABA0),
    displayFillColors: [
      Color(0x28FFFFFF),
      Color(0x14E5DAC6),
      Color(0x10282E34),
    ],
    displayMatteColor: Color(0xFF3E444B),
    displayBorder: Color(0x55F2E9DA),
    expressionColor: Color(0xFFC8BFB0),
    previewColor: Color(0xFFB0A99B),
    resultColor: Color(0xFFE6DCCB),
    resultEqualsAccent: Color(0xFFCBBFA9),
    errorColor: Color(0xFFE58C8A),
    dividerColor: Color(0x88DDD3C2),
    dividerGlow: Color(0x44EAE0CE),
    sheetBackground: Color(0xE8373D44),
    // Deep slate circular crystal buttons (7-9, 4-6, 1-3, .)
    numberTone: GlassToneStyle(
      fillColors: [Color(0x406D7680), Color(0x2C495058), Color(0x36363C42)],
      foreground: Color(0xFFEAE3D6),
      rimHighlight: Color(0xB8FFFFFF),
      rimSecondary: Color(0x42D8CEBD),
      specularAlpha: 0.24,
      shadowColor: Color(0x5A1C2024),
      matteColor: Color(0xFF4C535A),
      matteBorder: Color(0x66929BA3),
    ),
    // Warm sand / champagne crystal buttons (AC, ±, %)
    utilityTone: GlassToneStyle(
      fillColors: [Color(0xC4E3D9C7), Color(0xA6CFC3AE), Color(0xB3BFAEA0)],
      foreground: Color(0xFF353B41),
      rimHighlight: Color(0xECFFFFFF),
      rimSecondary: Color(0x70FFF6E8),
      specularAlpha: 0.42,
      shadowColor: Color(0x4822262A),
      matteColor: Color(0xFFD2C7B4),
      matteBorder: Color(0xAAECE4D6),
    ),
    // Warm champagne crystal operator column (÷, ×, -, +)
    operatorTone: GlassToneStyle(
      fillColors: [Color(0xCBE7DDCB), Color(0xAED3C7B2), Color(0xB8C5B8A2)],
      foreground: Color(0xFF30363C),
      rimHighlight: Color(0xF2FFFFFF),
      rimSecondary: Color(0x78FFF7EB),
      specularAlpha: 0.46,
      shadowColor: Color(0x4C1F2327),
      matteColor: Color(0xFFD5C9B5),
      matteBorder: Color(0xBBF0E8DA),
    ),
    // Equals button — luminous golden champagne crystal
    equalsTone: GlassToneStyle(
      fillColors: [Color(0xDCEDE3D1), Color(0xC2D9CCA8), Color(0xC9CBB99B)],
      foreground: Color(0xFF282E34),
      rimHighlight: Color(0xFAFFFFFF),
      rimSecondary: Color(0x90FFF8E6),
      specularAlpha: 0.52,
      shadowColor: Color(0x52D8C9AE),
      matteColor: Color(0xFFDCCEB7),
      matteBorder: Color(0xCCF5EEE0),
    ),
    // Wide 0 pill — matching the reference image's warm sand pill!
    zeroTone: GlassToneStyle(
      fillColors: [Color(0xC2E1D7C5), Color(0xA4CCC0AB), Color(0xB0BFB39E)],
      foreground: Color(0xFF363C42),
      rimHighlight: Color(0xEAFFFFFF),
      rimSecondary: Color(0x6EFFF5E6),
      specularAlpha: 0.40,
      shadowColor: Color(0x481F2428),
      matteColor: Color(0xFFD0C5B2),
      matteBorder: Color(0xAAEAE1D2),
    ),
    // Scientific keys — frosted cool slate crystal
    scienceTone: GlassToneStyle(
      fillColors: [Color(0x3664707C), Color(0x2447505A), Color(0x2E3B434B)],
      foreground: Color(0xFFE4DAC8),
      rimHighlight: Color(0x8EFFFFFF),
      rimSecondary: Color(0x38D5CBB8),
      specularAlpha: 0.18,
      shadowColor: Color(0x401A1F24),
      matteColor: Color(0xFF454C54),
      matteBorder: Color(0x52808A94),
    ),
    // Quick controls & header chips
    controlTone: GlassToneStyle(
      fillColors: [Color(0x30FFFFFF), Color(0x18D8CEBC), Color(0x20353B42)],
      foreground: Color(0xFFE4DBCC),
      rimHighlight: Color(0x88FFFFFF),
      rimSecondary: Color(0x36E2D7C4),
      specularAlpha: 0.22,
      shadowColor: Color(0x38191D21),
      matteColor: Color(0xFF474E56),
      matteBorder: Color(0x588A929A),
    ),
    // Active toggle chip (e.g., Liquid Glass ON, 2nd ON, Scientific ON)
    activeControlTone: GlassToneStyle(
      fillColors: [Color(0xCBE7DDCB), Color(0xAED3C6B0), Color(0xB8C4B69F)],
      foreground: Color(0xFF2D3339),
      rimHighlight: Color(0xF5FFFFFF),
      rimSecondary: Color(0x80FFF8EA),
      specularAlpha: 0.45,
      shadowColor: Color(0x44D6C8B0),
      matteColor: Color(0xFFD6CAB6),
      matteBorder: Color(0xCCF2EAE0),
    ),
  );

  /// Pearl white with icy reflections for a clean crystal-glass surface.
  static const crystalWhite = CalculatorPalette(
    theme: CalculatorVisualTheme.crystalWhite,
    brightness: Brightness.light,
    backgroundGradient: [
      Color(0xFFF9FCFE),
      Color(0xFFEDF5F8),
      Color(0xFFDDEBF0),
    ],
    orbPrimary: Color(0x88FFFFFF),
    orbSecondary: Color(0x779BC7D1),
    orbAccent: Color(0x68D8E9E4),
    titleColor: Color(0xFF26343B),
    subtitleColor: Color(0xFF6E818A),
    displayFillColors: [
      Color(0xD6FFFFFF),
      Color(0xC8F6FBFD),
      Color(0xA8E8F0F4),
    ],
    displayMatteColor: Color(0xFFF8FCFE),
    displayBorder: Color(0xFFC5DCE2),
    expressionColor: Color(0xFF687D87),
    previewColor: Color(0xFF66818C),
    resultColor: Color(0xFF243239),
    resultEqualsAccent: Color(0xFF6B929D),
    errorColor: Color(0xFFB24A4A),
    dividerColor: Color(0x8885AEB9),
    dividerGlow: Color(0x70D9EFF4),
    sheetBackground: Color(0xF2F7FBFC),
    // Pearl-white crystal buttons
    numberTone: GlassToneStyle(
      fillColors: [Color(0xDBFFFFFF), Color(0xBDDDEAF0), Color(0xB0F4FAFC)],
      foreground: Color(0xFF29383F),
      rimHighlight: Color(0xFAFFFFFF),
      rimSecondary: Color(0x82A8CAD2),
      specularAlpha: 0.58,
      shadowColor: Color(0x38556F78),
      matteColor: Color(0xFFF4F9FB),
      matteBorder: Color(0xD8FFFFFF),
    ),
    // Soft blue-grey crystal utility buttons
    utilityTone: GlassToneStyle(
      fillColors: [Color(0xD8E9F0F3), Color(0xC5D8E2E8), Color(0xD4E5EAED)],
      foreground: Color(0xFF2D3B42),
      rimHighlight: Color(0xF5FFFFFF),
      rimSecondary: Color(0x7798BBC5),
      specularAlpha: 0.48,
      shadowColor: Color(0x38586F77),
      matteColor: Color(0xFFE3EDF0),
      matteBorder: Color(0xD5FFFFFF),
    ),
    // Frosted aqua operator keys
    operatorTone: GlassToneStyle(
      fillColors: [Color(0xD5EAF0F2), Color(0xBFD0E2E6), Color(0xC8D7E8E9)],
      foreground: Color(0xFF2D454C),
      rimHighlight: Color(0xF5FFFFFF),
      rimSecondary: Color(0x8895C6CB),
      specularAlpha: 0.52,
      shadowColor: Color(0x3B4D737C),
      matteColor: Color(0xFFD7E6E9),
      matteBorder: Color(0xD8FFFFFF),
    ),
    // The equals key glows softly in pale mint
    equalsTone: GlassToneStyle(
      fillColors: [Color(0xE2E2F3ED), Color(0xCED0E7E1), Color(0xD8C8E1DD)],
      foreground: Color(0xFF24423B),
      rimHighlight: Color(0xFFFFFFFF),
      rimSecondary: Color(0xAA9CCFC4),
      specularAlpha: 0.58,
      shadowColor: Color(0x50628681),
      matteColor: Color(0xFFD5E9E2),
      matteBorder: Color(0xE8FFFFFF),
    ),
    // The zero pill stands out without breaking the white palette
    zeroTone: GlassToneStyle(
      fillColors: [Color(0xE0FFFFFF), Color(0xCBE5F0F3), Color(0xB9F2F8FA)],
      foreground: Color(0xFF29383F),
      rimHighlight: Color(0xFAFFFFFF),
      rimSecondary: Color(0x82A8CAD2),
      specularAlpha: 0.58,
      shadowColor: Color(0x38556F78),
      matteColor: Color(0xFFF4F9FB),
      matteBorder: Color(0xDCFFFFFF),
    ),
    // Scientific keys receive a cool ice-blue tint
    scienceTone: GlassToneStyle(
      fillColors: [Color(0xD4EAF2F5), Color(0xBED9E8ED), Color(0xC9DDE9EC)],
      foreground: Color(0xFF34464E),
      rimHighlight: Color(0xF0FFFFFF),
      rimSecondary: Color(0x779BC5CF),
      specularAlpha: 0.48,
      shadowColor: Color(0x35526F77),
      matteColor: Color(0xFFDFEDF0),
      matteBorder: Color(0xD5FFFFFF),
    ),
    // Quick controls stay light and subdued
    controlTone: GlassToneStyle(
      fillColors: [Color(0xCFFFFFFF), Color(0xB7EAF2F4), Color(0xC3DCE9EC)],
      foreground: Color(0xFF34434A),
      rimHighlight: Color(0xEEFFFFFF),
      rimSecondary: Color(0x7797BEC7),
      specularAlpha: 0.48,
      shadowColor: Color(0x31546D75),
      matteColor: Color(0xFFE7F0F2),
      matteBorder: Color(0xE8FFFFFF),
    ),
    // Active controls use a slightly stronger icy tint
    activeControlTone: GlassToneStyle(
      fillColors: [Color(0xE0D7EDF0), Color(0xCFBEDDE3), Color(0xD5D5E9E9)],
      foreground: Color(0xFF2C4148),
      rimHighlight: Color(0xFFFFFFFF),
      rimSecondary: Color(0xA09CCBD1),
      specularAlpha: 0.54,
      shadowColor: Color(0x40536F77),
      matteColor: Color(0xFFD5E7EA),
      matteBorder: Color(0xE8FFFFFF),
    ),
  );

  static CalculatorPalette of(CalculatorVisualTheme theme) => switch (theme) {
    CalculatorVisualTheme.darkSlate => darkSlate,
    CalculatorVisualTheme.crystalWhite => crystalWhite,
  };
}
