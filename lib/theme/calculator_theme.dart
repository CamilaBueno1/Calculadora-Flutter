import 'package:flutter/material.dart';

/// Curated luxury Liquid Glass visual themes:
/// 1. [obsidianChampagne]: Elevated reference palette (deep slate + luminous champagne gold + pearl prism).
/// 2. [auroraCrystal]: Futuristic iridescent midnight glass with aqua, lavender & rose-gold caustics.
/// 3. [pearlSand]: Elevated light reference palette (warm alabaster & sculpted champagne glass).
enum CalculatorVisualTheme { obsidianChampagne, auroraCrystal, pearlSand }

class GlassToneStyle {
  const GlassToneStyle({
    required this.fillColors,
    required this.foreground,
    required this.rimHighlight,
    required this.rimIridescent,
    required this.rimSecondary,
    required this.causticGlow,
    required this.specularAlpha,
    required this.shadowColor,
    required this.matteColor,
    required this.matteBorder,
  });

  final List<Color> fillColors;
  final Color foreground;
  final Color rimHighlight;
  final Color rimIridescent;
  final Color rimSecondary;
  final Color causticGlow;
  final double specularAlpha;
  final Color shadowColor;
  final Color matteColor;
  final Color matteBorder;
}

class CalculatorPalette {
  const CalculatorPalette({
    required this.theme,
    required this.name,
    required this.swatchColor,
    required this.brightness,
    required this.backgroundGradient,
    required this.auroraPrimary,
    required this.auroraSecondary,
    required this.auroraTertiary,
    required this.ribbonColor,
    required this.dockFillColors,
    required this.dockBorder,
    required this.titleColor,
    required this.subtitleColor,
    required this.displayFillColors,
    required this.displayMatteColor,
    required this.displayBorder,
    required this.expressionColor,
    required this.operatorHighlightColor,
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
  final String name;
  final Color swatchColor;
  final Brightness brightness;
  final List<Color> backgroundGradient;
  final Color auroraPrimary;
  final Color auroraSecondary;
  final Color auroraTertiary;
  final Color ribbonColor;
  final List<Color> dockFillColors;
  final Color dockBorder;
  final Color titleColor;
  final Color subtitleColor;
  final List<Color> displayFillColors;
  final Color displayMatteColor;
  final Color displayBorder;
  final Color expressionColor;
  final Color operatorHighlightColor;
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

  CalculatorVisualTheme get nextTheme => switch (theme) {
    CalculatorVisualTheme.obsidianChampagne =>
      CalculatorVisualTheme.auroraCrystal,
    CalculatorVisualTheme.auroraCrystal => CalculatorVisualTheme.pearlSand,
    CalculatorVisualTheme.pearlSand => CalculatorVisualTheme.obsidianChampagne,
  };

  /// 1. Obsidian Champagne — Luxury Liquid Glass evolution of the reference
  /// dark slate & warm champagne palette with subtle iridescent prism edges.
  static const obsidianChampagne = CalculatorPalette(
    theme: CalculatorVisualTheme.obsidianChampagne,
    name: 'Obsidiana',
    swatchColor: Color(0xFFE6D4B5),
    brightness: Brightness.dark,
    backgroundGradient: [
      Color(0xFF1A2028),
      Color(0xFF28303B),
      Color(0xFF151A21),
    ],
    auroraPrimary: Color(0x99E8D3B0),
    auroraSecondary: Color(0x7876B4D8),
    auroraTertiary: Color(0x66C79CE0),
    ribbonColor: Color(0x38F6E8CE),
    dockFillColors: [
      Color(0x22FFFFFF),
      Color(0x10C4D4E4),
      Color(0x1C141920),
    ],
    dockBorder: Color(0x45F4E9D6),
    titleColor: Color(0xFFF6EFE2),
    subtitleColor: Color(0xFFA7B0BA),
    displayFillColors: [
      Color(0x2EFFFFFF),
      Color(0x18E8D7BC),
      Color(0x1E182029),
    ],
    displayMatteColor: Color(0xFF2C343E),
    displayBorder: Color(0x66F8EEDD),
    expressionColor: Color(0xFFC8CED6),
    operatorHighlightColor: Color(0xFFF0D7AE),
    previewColor: Color(0xFFB3BCC6),
    resultColor: Color(0xFFFBF5EA),
    resultEqualsAccent: Color(0xFFE8D1A8),
    errorColor: Color(0xFFFF8E96),
    dividerColor: Color(0xB8EBDAC0),
    dividerGlow: Color(0x88F0D8B0),
    sheetBackground: Color(0xE81E242D),
    // Deep smoked crystal domes with icy-champagne prismatic rims
    numberTone: GlassToneStyle(
      fillColors: [
        Color(0x48FFFFFF),
        Color(0x22556478),
        Color(0x38202833),
      ],
      foreground: Color(0xFFF5EFE6),
      rimHighlight: Color(0xE0FFFFFF),
      rimIridescent: Color(0x8892D7F8),
      rimSecondary: Color(0x68E8D4B4),
      causticGlow: Color(0x2A98C8E8),
      specularAlpha: 0.34,
      shadowColor: Color(0x780B0E13),
      matteColor: Color(0xFF39424D),
      matteBorder: Color(0x668D9AA8),
    ),
    // Frosted champagne-gold crystal utilities (AC, ±, %)
    utilityTone: GlassToneStyle(
      fillColors: [
        Color(0xD8F2E4CC),
        Color(0xB4D8C4A3),
        Color(0xC2C2AC88),
      ],
      foreground: Color(0xFF1F252D),
      rimHighlight: Color(0xFAFFFFFF),
      rimIridescent: Color(0xB8FFF4DF),
      rimSecondary: Color(0x90FFE5BC),
      causticGlow: Color(0x4AEBD4AE),
      specularAlpha: 0.56,
      shadowColor: Color(0x5812161C),
      matteColor: Color(0xFFD6C7AE),
      matteBorder: Color(0xCCF3E8D6),
    ),
    // Sculpted liquid gold-champagne crystal operators (÷, ×, -, +)
    operatorTone: GlassToneStyle(
      fillColors: [
        Color(0xE0F6E7CD),
        Color(0xBEDCC59F),
        Color(0xC8C7AD82),
      ],
      foreground: Color(0xFF1B2028),
      rimHighlight: Color(0xFCFFFFFF),
      rimIridescent: Color(0xC4FFF3D6),
      rimSecondary: Color(0x98FFE0A8),
      causticGlow: Color(0x58F2D6A4),
      specularAlpha: 0.62,
      shadowColor: Color(0x5A11151A),
      matteColor: Color(0xFFDECBA9),
      matteBorder: Color(0xD8F8EDD8),
    ),
    // Jewel-like radiant liquid amber-gold equals button
    equalsTone: GlassToneStyle(
      fillColors: [
        Color(0xF0FFF1D6),
        Color(0xDCE8CA96),
        Color(0xE2CFA86E),
      ],
      foreground: Color(0xFF181C22),
      rimHighlight: Color(0xFFFFFFFF),
      rimIridescent: Color(0xCCFFE9B8),
      rimSecondary: Color(0xB0FFF2D6),
      causticGlow: Color(0x78F5D496),
      specularAlpha: 0.72,
      shadowColor: Color(0x70E6C488),
      matteColor: Color(0xFFE6CE9F),
      matteBorder: Color(0xECFFF4DF),
    ),
    // Wide 0 champagne-pearl crystal pill (faithful to reference image)
    zeroTone: GlassToneStyle(
      fillColors: [
        Color(0xD6EFE2CB),
        Color(0xB2D6C3A4),
        Color(0xC0BFA988),
      ],
      foreground: Color(0xFF1E242B),
      rimHighlight: Color(0xFAFFFFFF),
      rimIridescent: Color(0xA8FFF4E2),
      rimSecondary: Color(0x88FFE6BE),
      causticGlow: Color(0x46E8D1AB),
      specularAlpha: 0.54,
      shadowColor: Color(0x5812161C),
      matteColor: Color(0xFFD5C6AE),
      matteBorder: Color(0xC8F0E4D0),
    ),
    // Frosted sapphire-slate crystal scientific keys
    scienceTone: GlassToneStyle(
      fillColors: [
        Color(0x3E7D93AE),
        Color(0x26445468),
        Color(0x34283340),
      ],
      foreground: Color(0xFFECE2D2),
      rimHighlight: Color(0xB2FFFFFF),
      rimIridescent: Color(0x668ED0F5),
      rimSecondary: Color(0x4AE6D3B5),
      causticGlow: Color(0x2482B9DA),
      specularAlpha: 0.24,
      shadowColor: Color(0x500C1015),
      matteColor: Color(0xFF333D48),
      matteBorder: Color(0x5E7E90A4),
    ),
    // Translucent glass control pills
    controlTone: GlassToneStyle(
      fillColors: [
        Color(0x34FFFFFF),
        Color(0x18BFD2E6),
        Color(0x241B222B),
      ],
      foreground: Color(0xFFECE5D9),
      rimHighlight: Color(0xB0FFFFFF),
      rimIridescent: Color(0x6098D5F4),
      rimSecondary: Color(0x4CEAD6B8),
      causticGlow: Color(0x229BCBE8),
      specularAlpha: 0.28,
      shadowColor: Color(0x440D1116),
      matteColor: Color(0xFF343D47),
      matteBorder: Color(0x668594A4),
    ),
    // Glowing active chip
    activeControlTone: GlassToneStyle(
      fillColors: [
        Color(0xE0F5E7CE),
        Color(0xC0DBC49E),
        Color(0xCAC5AB81),
      ],
      foreground: Color(0xFF1A2027),
      rimHighlight: Color(0xFCFFFFFF),
      rimIridescent: Color(0xB8FFF3DA),
      rimSecondary: Color(0x90FFE2B2),
      causticGlow: Color(0x56EFD3A4),
      specularAlpha: 0.56,
      shadowColor: Color(0x56DFC292),
      matteColor: Color(0xFFDECBA9),
      matteBorder: Color(0xDCF7ECD8),
    ),
  );

  /// 2. Aurora Crystal — Ultra-novel iridescent Apple Liquid Glass aesthetic
  /// with midnight indigo depths, neon-aqua & amethyst-pearl refraction.
  static const auroraCrystal = CalculatorPalette(
    theme: CalculatorVisualTheme.auroraCrystal,
    name: 'Aurora',
    swatchColor: Color(0xFF7BE8FF),
    brightness: Brightness.dark,
    backgroundGradient: [
      Color(0xFF0D1326),
      Color(0xFF181D3A),
      Color(0xFF11152A),
    ],
    auroraPrimary: Color(0xAA47D8FF),
    auroraSecondary: Color(0x99B56BFF),
    auroraTertiary: Color(0x88FF78B9),
    ribbonColor: Color(0x4488F0FF),
    dockFillColors: [
      Color(0x26FFFFFF),
      Color(0x1295C8FF),
      Color(0x2010142A),
    ],
    dockBorder: Color(0x52B4E8FF),
    titleColor: Color(0xFFF2F8FF),
    subtitleColor: Color(0xFFA0B3D2),
    displayFillColors: [
      Color(0x30FFFFFF),
      Color(0x1C7CCBFF),
      Color(0x24131934),
    ],
    displayMatteColor: Color(0xFF1B2340),
    displayBorder: Color(0x6EC8ECFF),
    expressionColor: Color(0xFFBBD0EB),
    operatorHighlightColor: Color(0xFF7BEBFF),
    previewColor: Color(0xFF9EB9DC),
    resultColor: Color(0xFFFFFFFF),
    resultEqualsAccent: Color(0xFF7BEBFF),
    errorColor: Color(0xFFFF7DA6),
    dividerColor: Color(0xCC7BEBFF),
    dividerGlow: Color(0x9964D2FF),
    sheetBackground: Color(0xEB141932),
    numberTone: GlassToneStyle(
      fillColors: [
        Color(0x46FFFFFF),
        Color(0x226888C8),
        Color(0x3A1A2348),
      ],
      foreground: Color(0xFFF4F8FF),
      rimHighlight: Color(0xE8FFFFFF),
      rimIridescent: Color(0xAA6EE6FF),
      rimSecondary: Color(0x80C886FF),
      causticGlow: Color(0x3C6CD8FF),
      specularAlpha: 0.38,
      shadowColor: Color(0x7A070A18),
      matteColor: Color(0xFF232C50),
      matteBorder: Color(0x6E7DA2E0),
    ),
    utilityTone: GlassToneStyle(
      fillColors: [
        Color(0x9ED8C8FF),
        Color(0x78A98EFF),
        Color(0x887C68D4),
      ],
      foreground: Color(0xFFFFFFFF),
      rimHighlight: Color(0xFAFFFFFF),
      rimIridescent: Color(0xC2F2B8FF),
      rimSecondary: Color(0x9888E8FF),
      causticGlow: Color(0x58B68AFF),
      specularAlpha: 0.54,
      shadowColor: Color(0x66160F38),
      matteColor: Color(0xFF6B58B8),
      matteBorder: Color(0xB8CBB8FF),
    ),
    operatorTone: GlassToneStyle(
      fillColors: [
        Color(0xB09CF4FF),
        Color(0x8C58CFF5),
        Color(0x983EA5E8),
      ],
      foreground: Color(0xFF0A1628),
      rimHighlight: Color(0xFCFFFFFF),
      rimIridescent: Color(0xD0B6FCFF),
      rimSecondary: Color(0xA0E2A4FF),
      causticGlow: Color(0x6856D8FF),
      specularAlpha: 0.64,
      shadowColor: Color(0x640A2C46),
      matteColor: Color(0xFF56C6EC),
      matteBorder: Color(0xD8BDF6FF),
    ),
    equalsTone: GlassToneStyle(
      fillColors: [
        Color(0xDEFFB3DC),
        Color(0xC8CC7EFF),
        Color(0xD463D4FF),
      ],
      foreground: Color(0xFF0E1124),
      rimHighlight: Color(0xFFFFFFFF),
      rimIridescent: Color(0xDCFFD4EC),
      rimSecondary: Color(0xB89CF5FF),
      causticGlow: Color(0x88C884FF),
      specularAlpha: 0.74,
      shadowColor: Color(0x789F6EFF),
      matteColor: Color(0xFFC582FF),
      matteBorder: Color(0xECFFD6F2),
    ),
    zeroTone: GlassToneStyle(
      fillColors: [
        Color(0x8E9EEBFF),
        Color(0x6865A4F0),
        Color(0x784870C4),
      ],
      foreground: Color(0xFFFFFFFF),
      rimHighlight: Color(0xF5FFFFFF),
      rimIridescent: Color(0xB88EF0FF),
      rimSecondary: Color(0x8AD092FF),
      causticGlow: Color(0x5468C4FF),
      specularAlpha: 0.50,
      shadowColor: Color(0x60091834),
      matteColor: Color(0xFF4C7CC8),
      matteBorder: Color(0xB8A6DCFF),
    ),
    scienceTone: GlassToneStyle(
      fillColors: [
        Color(0x3A89A8F0),
        Color(0x24465896),
        Color(0x321F2A56),
      ],
      foreground: Color(0xFFE5EEFF),
      rimHighlight: Color(0xBCFFFFFF),
      rimIridescent: Color(0x7876D8FF),
      rimSecondary: Color(0x5CC88AFF),
      causticGlow: Color(0x2E74B4FF),
      specularAlpha: 0.26,
      shadowColor: Color(0x52080C1E),
      matteColor: Color(0xFF202A4E),
      matteBorder: Color(0x667494D6),
    ),
    controlTone: GlassToneStyle(
      fillColors: [
        Color(0x36FFFFFF),
        Color(0x1C84C2FF),
        Color(0x28172040),
      ],
      foreground: Color(0xFFEAF2FF),
      rimHighlight: Color(0xBCFFFFFF),
      rimIridescent: Color(0x7278E2FF),
      rimSecondary: Color(0x56C48AFF),
      causticGlow: Color(0x2878D0FF),
      specularAlpha: 0.30,
      shadowColor: Color(0x48070B1A),
      matteColor: Color(0xFF222C4E),
      matteBorder: Color(0x667A9CD4),
    ),
    activeControlTone: GlassToneStyle(
      fillColors: [
        Color(0xBA9CF4FF),
        Color(0x9660D2FA),
        Color(0xA444A8EA),
      ],
      foreground: Color(0xFF0A1426),
      rimHighlight: Color(0xFCFFFFFF),
      rimIridescent: Color(0xD0C2FDFF),
      rimSecondary: Color(0x98DCA8FF),
      causticGlow: Color(0x6664DCFF),
      specularAlpha: 0.60,
      shadowColor: Color(0x5A36A8E4),
      matteColor: Color(0xFF5DCBF0),
      matteBorder: Color(0xD8C2F8FF),
    ),
  );

  /// 3. Pearl Sand — Radiant sunlit alabaster & warm champagne crystal
  /// (elevated evolution of the light beige reference calculator).
  static const pearlSand = CalculatorPalette(
    theme: CalculatorVisualTheme.pearlSand,
    name: 'Perla',
    swatchColor: Color(0xFFF5ECE0),
    brightness: Brightness.light,
    backgroundGradient: [
      Color(0xFFECE4D6),
      Color(0xFFDED2BF),
      Color(0xFFD5C6B0),
    ],
    auroraPrimary: Color(0xCCFFFFFF),
    auroraSecondary: Color(0x88A7D4E8),
    auroraTertiary: Color(0x88F0C7B4),
    ribbonColor: Color(0x66FFFFFF),
    dockFillColors: [
      Color(0x88FFFFFF),
      Color(0x4AF6F0E4),
      Color(0x56E4D8C5),
    ],
    dockBorder: Color(0xDCFFFFFF),
    titleColor: Color(0xFF2B3139),
    subtitleColor: Color(0xFF6B655B),
    displayFillColors: [
      Color(0xCCFFFFFF),
      Color(0x9EF7F1E7),
      Color(0xA6EAE0D0),
    ],
    displayMatteColor: Color(0xFFF2ECE1),
    displayBorder: Color(0xECFFFFFF),
    expressionColor: Color(0xFF6A645B),
    operatorHighlightColor: Color(0xFF8B643C),
    previewColor: Color(0xFF7B7469),
    resultColor: Color(0xFF242A32),
    resultEqualsAccent: Color(0xFF8C6B47),
    errorColor: Color(0xFFC0454B),
    dividerColor: Color(0x969C8A70),
    dividerGlow: Color(0xB8FFFFFF),
    sheetBackground: Color(0xF0F2ECE1),
    numberTone: GlassToneStyle(
      fillColors: [
        Color(0xDEFFFFFF),
        Color(0xB0F9F4EB),
        Color(0xBCECE3D4),
      ],
      foreground: Color(0xFF2B3139),
      rimHighlight: Color(0xFFFFFFFF),
      rimIridescent: Color(0xA0B8E2F4),
      rimSecondary: Color(0x8ED8C4A8),
      causticGlow: Color(0x55FFFFFF),
      specularAlpha: 0.68,
      shadowColor: Color(0x30726450),
      matteColor: Color(0xFFF5EFE6),
      matteBorder: Color(0xECFFFFFF),
    ),
    utilityTone: GlassToneStyle(
      fillColors: [
        Color(0xD4EFE4D1),
        Color(0xB0DDCEB5),
        Color(0xBCCEBCA0),
      ],
      foreground: Color(0xFF262C33),
      rimHighlight: Color(0xFCFFFFFF),
      rimIridescent: Color(0x9CFCE4C8),
      rimSecondary: Color(0x88B49E80),
      causticGlow: Color(0x48E8D3B2),
      specularAlpha: 0.54,
      shadowColor: Color(0x366D5E49),
      matteColor: Color(0xFFDFD2BC),
      matteBorder: Color(0xDCF7F0E4),
    ),
    operatorTone: GlassToneStyle(
      fillColors: [
        Color(0xD8E6D7BE),
        Color(0xB8D2BE9E),
        Color(0xC2C2AC8A),
      ],
      foreground: Color(0xFF22272E),
      rimHighlight: Color(0xFCFFFFFF),
      rimIridescent: Color(0xA4FFE6C4),
      rimSecondary: Color(0x8EA48E6E),
      causticGlow: Color(0x50DEC59C),
      specularAlpha: 0.56,
      shadowColor: Color(0x3C645642),
      matteColor: Color(0xFFD2C1A6),
      matteBorder: Color(0xD6F2E8D6),
    ),
    equalsTone: GlassToneStyle(
      fillColors: [
        Color(0xDC55606E),
        Color(0xC83C4552),
        Color(0xD42A313C),
      ],
      foreground: Color(0xFFF9F3E9),
      rimHighlight: Color(0xEEFFFFFF),
      rimIridescent: Color(0x88A6D6EE),
      rimSecondary: Color(0x80E8D2AE),
      causticGlow: Color(0x523E4856),
      specularAlpha: 0.44,
      shadowColor: Color(0x582D343E),
      matteColor: Color(0xFF3E4752),
      matteBorder: Color(0x9E96A2AE),
    ),
    zeroTone: GlassToneStyle(
      fillColors: [
        Color(0xE2FFFFFF),
        Color(0xB6F8F3EA),
        Color(0xC2EBE1D2),
      ],
      foreground: Color(0xFF2A3038),
      rimHighlight: Color(0xFFFFFFFF),
      rimIridescent: Color(0x9CB8E0F2),
      rimSecondary: Color(0x8AD6C2A6),
      causticGlow: Color(0x54FFFFFF),
      specularAlpha: 0.68,
      shadowColor: Color(0x30726450),
      matteColor: Color(0xFFF4EEE4),
      matteBorder: Color(0xECFFFFFF),
    ),
    scienceTone: GlassToneStyle(
      fillColors: [
        Color(0xC2FAF6EF),
        Color(0x9CEAE0D1),
        Color(0xAADFD3C0),
      ],
      foreground: Color(0xFF343B44),
      rimHighlight: Color(0xF6FFFFFF),
      rimIridescent: Color(0x88BCDCF0),
      rimSecondary: Color(0x74BDA98E),
      causticGlow: Color(0x38FFFFFF),
      specularAlpha: 0.46,
      shadowColor: Color(0x2A6B5F4E),
      matteColor: Color(0xFFEAE1D3),
      matteBorder: Color(0xD8FAF6EF),
    ),
    controlTone: GlassToneStyle(
      fillColors: [
        Color(0xC8FFFFFF),
        Color(0x9AEFE6D8),
        Color(0xA6E3D7C5),
      ],
      foreground: Color(0xFF323840),
      rimHighlight: Color(0xF8FFFFFF),
      rimIridescent: Color(0x8ABEE0F2),
      rimSecondary: Color(0x78BFA98E),
      causticGlow: Color(0x40FFFFFF),
      specularAlpha: 0.50,
      shadowColor: Color(0x2A6E614E),
      matteColor: Color(0xFFECE3D5),
      matteBorder: Color(0xDCFFFFFF),
    ),
    activeControlTone: GlassToneStyle(
      fillColors: [
        Color(0xDC55606E),
        Color(0xC63B4450),
        Color(0xD22B323D),
      ],
      foreground: Color(0xFFF8F2E7),
      rimHighlight: Color(0xECFFFFFF),
      rimIridescent: Color(0x88A6D6EE),
      rimSecondary: Color(0x78E6D0AC),
      causticGlow: Color(0x4C3D4754),
      specularAlpha: 0.42,
      shadowColor: Color(0x4C2D343E),
      matteColor: Color(0xFF3E4752),
      matteBorder: Color(0x9A96A2AE),
    ),
  );

  static CalculatorPalette of(CalculatorVisualTheme theme) => switch (theme) {
    CalculatorVisualTheme.obsidianChampagne => obsidianChampagne,
    CalculatorVisualTheme.auroraCrystal => auroraCrystal,
    CalculatorVisualTheme.pearlSand => pearlSand,
  };
}
