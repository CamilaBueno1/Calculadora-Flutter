import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/calculator_model.dart';
import '../theme/calculator_theme.dart';
import '../widgets/calculator_button.dart';
import '../widgets/calculator_display.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorModel _calculator = CalculatorModel();
  final FocusNode _keyboardFocusNode = FocusNode();

  CalculatorVisualTheme _visualTheme = CalculatorVisualTheme.crystalWhite;
  bool _liquidGlass = true;
  bool _scientificExpanded = false;

  CalculatorPalette get _palette => CalculatorPalette.of(_visualTheme);

  static const _standardRows = [
    ['AC', '±', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['0', '.', '='],
  ];

  static const _scientificBaseKeys = [
    '2nd',
    'sin',
    'cos',
    'tan',
    'π',
    'e',
    'x²',
    'x³',
    'xʸ',
    '√x',
    '∛x',
    '10ˣ',
    'eˣ',
    'log',
    'ln',
    '1/x',
    '|x|',
    '(',
    ')',
    'n!',
    'mod',
  ];

  @override
  void dispose() {
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  void _press(String key) {
    setState(() => _calculator.press(key));
  }

  void _toggleTheme() {
    setState(() {
      _visualTheme = _visualTheme == CalculatorVisualTheme.darkSlate
          ? CalculatorVisualTheme.crystalWhite
          : CalculatorVisualTheme.darkSlate;
    });
  }

  void _toggleLiquidGlass() {
    setState(() => _liquidGlass = !_liquidGlass);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    final logicalKey = event.logicalKey;
    if (logicalKey == LogicalKeyboardKey.enter ||
        logicalKey == LogicalKeyboardKey.numpadEnter) {
      _press('=');
      return KeyEventResult.handled;
    }
    if (logicalKey == LogicalKeyboardKey.backspace) {
      _press('⌫');
      return KeyEventResult.handled;
    }
    if (logicalKey == LogicalKeyboardKey.escape ||
        logicalKey == LogicalKeyboardKey.delete) {
      _press('AC');
      return KeyEventResult.handled;
    }

    final char = event.character;
    if (char == null || char.isEmpty) return KeyEventResult.ignored;
    switch (char) {
      case '0':
      case '1':
      case '2':
      case '3':
      case '4':
      case '5':
      case '6':
      case '7':
      case '8':
      case '9':
      case '+':
      case '-':
      case '%':
      case '(':
      case ')':
      case '^':
      case '=':
        _press(char);
        return KeyEventResult.handled;
      case '.':
      case ',':
        _press('.');
        return KeyEventResult.handled;
      case '*':
      case 'x':
      case 'X':
        _press('×');
        return KeyEventResult.handled;
      case '/':
        _press('÷');
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  Future<void> _copy(String value) async {
    if (value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    final palette = _palette;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: palette.isDark
              ? const Color(0xE62E343B)
              : const Color(0xE63A4046),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          content: const Text(
            'Copiado al portapapeles',
            style: TextStyle(color: Color(0xFFF3ECE0)),
          ),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  Future<void> _showHistory() async {
    final palette = _palette;
    final liquidGlass = _liquidGlass;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final records = List<CalculationRecord>.of(_calculator.history);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: liquidGlass ? 22 : 8,
                      sigmaY: liquidGlass ? 22 : 8,
                    ),
                    child: Container(
                      height: MediaQuery.sizeOf(sheetContext).height * 0.66,
                      decoration: BoxDecoration(
                        color: palette.sheetBackground,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: palette.displayBorder.withValues(alpha: 0.65),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 14, 10),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.history_rounded,
                                  color: palette.titleColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Historial',
                                    style: TextStyle(
                                      color: palette.titleColor,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (records.isNotEmpty) ...[
                                  SizedBox(
                                    width: 78,
                                    height: 36,
                                    child: CalculatorButton(
                                      label: 'Limpiar',
                                      tone: GlassButtonTone.control,
                                      palette: palette,
                                      liquidGlass: liquidGlass,
                                      fontSize: 12,
                                      onPressed: () {
                                        setState(_calculator.clearHistory);
                                        setSheetState(() {});
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: CalculatorButton(
                                    label: 'Cerrar',
                                    icon: Icons.close_rounded,
                                    tone: GlassButtonTone.control,
                                    palette: palette,
                                    liquidGlass: liquidGlass,
                                    fontSize: 18,
                                    onPressed: () =>
                                        Navigator.pop(sheetContext),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: records.isEmpty
                                ? Center(
                                    child: Text(
                                      'Tus cálculos recientes aparecerán aquí.',
                                      style: TextStyle(
                                        color: palette.subtitleColor,
                                        fontSize: 14,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(
                                      14,
                                      4,
                                      14,
                                      16,
                                    ),
                                    itemCount: records.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      final record = records[index];
                                      final prettyExpr = record.expression
                                          .replaceAll('*', '×')
                                          .replaceAll('/', '÷');
                                      return SizedBox(
                                        height: 66,
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: CalculatorButton(
                                                label: prettyExpr,
                                                tone: GlassButtonTone.number,
                                                palette: palette,
                                                liquidGlass: liquidGlass,
                                                borderRadius: 20,
                                                onPressed: () {
                                                  setState(
                                                    () => _calculator
                                                        .loadExpression(
                                                          record.expression,
                                                        ),
                                                  );
                                                  Navigator.pop(sheetContext);
                                                },
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 8,
                                                      ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        prettyExpr,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          color: palette
                                                              .expressionColor,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        '= ${record.result}',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          color: palette
                                                              .resultColor,
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            SizedBox(
                                              width: 64,
                                              height: 44,
                                              child: CalculatorButton(
                                                label: 'Usar',
                                                tone: GlassButtonTone.utility,
                                                palette: palette,
                                                liquidGlass: liquidGlass,
                                                fontSize: 12,
                                                onPressed: () {
                                                  setState(
                                                    () =>
                                                        _calculator.loadResult(
                                                          record.result,
                                                        ),
                                                  );
                                                  Navigator.pop(sheetContext);
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            SizedBox(
                                              width: 40,
                                              height: 40,
                                              child: CalculatorButton(
                                                label: 'Copiar cálculo',
                                                icon:
                                                    Icons.content_copy_rounded,
                                                tone: GlassButtonTone.control,
                                                palette: palette,
                                                liquidGlass: liquidGlass,
                                                fontSize: 16,
                                                onPressed: () => _copy(
                                                  '$prettyExpr = ${record.result}',
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;
    final overlayStyle = palette.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle.copyWith(statusBarColor: Colors.transparent),
      child: Focus(
        focusNode: _keyboardFocusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: Scaffold(
          body: AnimatedContainer(
            duration: const Duration(milliseconds: 360),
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
                // Luminous ambient orbs that refract through the Liquid Glass buttons
                if (_liquidGlass) ...[
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 520),
                    curve: Curves.easeOutCubic,
                    top: _scientificExpanded ? -55 : -25,
                    right: palette.isDark ? -65 : -45,
                    child: _ambientOrb(palette.orbPrimary, 260),
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 520),
                    curve: Curves.easeOutCubic,
                    bottom: _scientificExpanded ? 110 : 75,
                    left: palette.isDark ? -90 : -70,
                    child: _ambientOrb(palette.orbSecondary, 280),
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 520),
                    curve: Curves.easeOutCubic,
                    bottom: -70,
                    right: -40,
                    child: _ambientOrb(palette.orbAccent, 240),
                  ),
                ],
                SafeArea(
                  child: OrientationBuilder(
                    builder: (context, orientation) {
                      final landscape = orientation == Orientation.landscape;
                      return Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: landscape ? 980 : 460,
                          ),
                          child: Padding(
                            padding: landscape
                                ? const EdgeInsets.fromLTRB(16, 6, 16, 8)
                                : const EdgeInsets.fromLTRB(12, 8, 12, 14),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final compact =
                                    landscape || constraints.maxWidth < 360;
                                return Column(
                                  children: [
                                    _buildHeader(
                                      compact: compact,
                                      showScientificToggle: !landscape,
                                    ),
                                    SizedBox(height: landscape ? 6 : 10),
                                    Expanded(
                                      child: landscape
                                          ? _buildLandscapeLayout()
                                          : _buildPortraitLayout(
                                              compact: compact,
                                            ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ambientOrb(Color color, double size) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: color.a * 0.35),
              color.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader({
    required bool compact,
    required bool showScientificToggle,
  }) {
    final palette = _palette;
    final buttonHeight = compact ? 34.0 : 38.0;
    final controlGap = compact ? 6.0 : 8.0;

    return Row(
      children: [
        // Theme toggle (Dark Slate <-> Light Warm Sand from the reference image)
        SizedBox(
          width: buttonHeight,
          height: buttonHeight,
          child: CalculatorButton(
            label: palette.isDark ? 'Modo claro' : 'Modo oscuro',
            icon: palette.isDark
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            tone: GlassButtonTone.control,
            palette: palette,
            liquidGlass: _liquidGlass,
            fontSize: 17,
            onPressed: _toggleTheme,
          ),
        ),
        SizedBox(width: controlGap),
        // Liquid Glass mode toggle (Cristal <-> Clásico)
        SizedBox(
          height: buttonHeight,
          width: compact ? 86 : 96,
          child: CalculatorButton(
            label: _liquidGlass ? 'Cristal' : 'Clásico',
            tone: _liquidGlass
                ? GlassButtonTone.activeControl
                : GlassButtonTone.control,
            palette: palette,
            liquidGlass: _liquidGlass,
            fontSize: 12,
            onPressed: _toggleLiquidGlass,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _liquidGlass
                      ? Icons.auto_awesome_rounded
                      : Icons.blur_off_rounded,
                  size: 14,
                  color: _liquidGlass
                      ? palette.activeControlTone.foreground
                      : palette.controlTone.foreground,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    _liquidGlass ? 'Cristal' : 'Clásico',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _liquidGlass
                          ? palette.activeControlTone.foreground
                          : palette.controlTone.foreground,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        // History quick button
        SizedBox(
          width: buttonHeight,
          height: buttonHeight,
          child: CalculatorButton(
            label: 'Historial',
            tone: GlassButtonTone.control,
            palette: palette,
            liquidGlass: _liquidGlass,
            fontSize: 18,
            onPressed: _showHistory,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.history_rounded,
                  color: palette.controlTone.foreground,
                  size: 18,
                ),
                if (_calculator.history.isNotEmpty)
                  Positioned(
                    top: 7,
                    right: 7,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.operatorTone.matteColor,
                        border: Border.all(
                          color: palette.controlTone.foreground.withValues(
                            alpha: 0.4,
                          ),
                          width: 0.6,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (showScientificToggle) ...[
          SizedBox(width: controlGap),
          SizedBox(
            width: compact ? 92 : 102,
            height: buttonHeight,
            child: CalculatorButton(
              label: _scientificExpanded ? 'Básica' : 'Científica',
              tone: _scientificExpanded
                  ? GlassButtonTone.activeControl
                  : GlassButtonTone.control,
              palette: palette,
              liquidGlass: _liquidGlass,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              onPressed: () =>
                  setState(() => _scientificExpanded = !_scientificExpanded),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPortraitLayout({required bool compact}) {
    return Column(
      children: [
        Expanded(
          flex: compact
              ? (_scientificExpanded ? 20 : 26)
              : (_scientificExpanded ? 24 : 31),
          child: CalculatorDisplay(
            expression: _calculator.expressionLabel,
            display: _calculator.display,
            preview: _calculator.preview,
            errorMessage: _calculator.errorMessage,
            onCopy: () => _copy(_calculator.preview ?? _calculator.display),
            onSwipeBackspace: () => _press('⌫'),
            palette: _palette,
            liquidGlass: _liquidGlass,
            degrees: _calculator.degrees,
            hasMemory: _calculator.hasMemory,
            justCalculated: _calculator.justCalculated,
            compact: compact,
          ),
        ),
        SizedBox(height: compact ? 7 : 10),
        SizedBox(height: compact ? 32 : 36, child: _buildQuickControls()),
        SizedBox(height: compact ? 7 : 10),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeInOutCubic,
          alignment: Alignment.topCenter,
          child: _scientificExpanded
              ? Padding(
                  padding: EdgeInsets.only(bottom: compact ? 6 : 10),
                  child: SizedBox(
                    height: compact ? 122 : 146,
                    child: _buildScientificGrid(columns: 6),
                  ),
                )
              : const SizedBox(width: double.infinity, height: 0),
        ),
        Expanded(flex: 55, child: _buildStandardKeyboard(compact: compact)),
      ],
    );
  }

  Widget _buildLandscapeLayout() {
    return Column(
      children: [
        Expanded(
          flex: 28,
          child: CalculatorDisplay(
            compact: true,
            expression: _calculator.expressionLabel,
            display: _calculator.display,
            preview: _calculator.preview,
            errorMessage: _calculator.errorMessage,
            onCopy: () => _copy(_calculator.preview ?? _calculator.display),
            onSwipeBackspace: () => _press('⌫'),
            palette: _palette,
            liquidGlass: _liquidGlass,
            degrees: _calculator.degrees,
            hasMemory: _calculator.hasMemory,
            justCalculated: _calculator.justCalculated,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(height: 32, child: _buildQuickControls()),
        const SizedBox(height: 6),
        Expanded(
          flex: 58,
          child: Row(
            children: [
              Expanded(flex: 5, child: _buildScientificGrid(columns: 4)),
              const SizedBox(width: 10),
              Expanded(flex: 6, child: _buildStandardKeyboard(compact: true)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickControls() {
    final palette = _palette;
    final controls = <Widget>[
      _control(
        _calculator.degrees ? 'DEG' : 'RAD',
        active: !_calculator.degrees,
        onPressed: () => setState(_calculator.toggleDegrees),
      ),
      _control('MC', onPressed: () => setState(_calculator.memoryClear)),
      _control(
        'MR',
        active: _calculator.hasMemory,
        onPressed: () => setState(_calculator.memoryRecall),
      ),
      _control('M+', onPressed: () => setState(_calculator.memoryAdd)),
      _control('M-', onPressed: () => setState(_calculator.memorySubtract)),
      CalculatorButton(
        label: 'Borrar',
        icon: Icons.backspace_outlined,
        tone: GlassButtonTone.control,
        palette: palette,
        liquidGlass: _liquidGlass,
        fontSize: 16,
        onPressed: () => _press('⌫'),
      ),
    ];

    return Row(
      children: [
        for (var index = 0; index < controls.length; index++) ...[
          if (index > 0) const SizedBox(width: 6),
          Expanded(child: controls[index]),
        ],
      ],
    );
  }

  Widget _control(
    String label, {
    bool active = false,
    required VoidCallback onPressed,
  }) {
    return CalculatorButton(
      label: label,
      tone: active ? GlassButtonTone.activeControl : GlassButtonTone.control,
      palette: _palette,
      liquidGlass: _liquidGlass,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      onPressed: onPressed,
    );
  }

  Widget _buildStandardKeyboard({required bool compact}) {
    final gap = compact ? 7.0 : 12.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final colWidth = (constraints.maxWidth - gap * 3) / 4;
        return Column(
          children: [
            for (var rowIndex = 0; rowIndex < _standardRows.length; rowIndex++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: rowIndex == _standardRows.length - 1 ? 0 : gap,
                  ),
                  child: Row(
                    children: [
                      for (
                        var colIndex = 0;
                        colIndex < _standardRows[rowIndex].length;
                        colIndex++
                      ) ...[
                        if (colIndex > 0) SizedBox(width: gap),
                        SizedBox(
                          width: _standardRows[rowIndex][colIndex] == '0'
                              ? colWidth * 2 + gap
                              : colWidth,
                          height: double.infinity,
                          child: _keyButton(
                            _standardRows[rowIndex][colIndex],
                            compact: compact,
                            colWidth: colWidth,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _keyButton(
    String key, {
    required bool compact,
    required double colWidth,
  }) {
    final tone = switch (key) {
      'AC' || '±' || '%' => GlassButtonTone.utility,
      '÷' || '×' || '-' || '+' => GlassButtonTone.operator,
      '=' => GlassButtonTone.equals,
      '0' => GlassButtonTone.zero,
      _ => GlassButtonTone.number,
    };

    final fontSize = switch (key) {
      'AC' => compact ? 15.0 : 19.0,
      '±' || '%' => compact ? 16.0 : 21.0,
      '÷' || '×' || '-' || '+' || '=' => compact ? 20.0 : 27.0,
      _ => compact ? 18.0 : 24.0,
    };

    final isWideZero = key == '0';
    return CalculatorButton(
      label: key,
      tone: tone,
      palette: _palette,
      liquidGlass: _liquidGlass,
      fontSize: fontSize,
      fontWeight:
          (tone == GlassButtonTone.operator || tone == GlassButtonTone.equals)
          ? FontWeight.w500
          : FontWeight.w400,
      borderRadius: 999,
      contentAlignment: isWideZero ? Alignment.centerLeft : Alignment.center,
      contentPadding: isWideZero
          ? EdgeInsets.only(left: (colWidth * 0.42).clamp(18.0, 34.0))
          : EdgeInsets.zero,
      onPressed: () => _press(key),
    );
  }

  Widget _buildScientificGrid({required int columns}) {
    final keys = List<String>.of(_scientificBaseKeys);
    if (_calculator.secondFunction) {
      keys[1] = 'sin⁻¹';
      keys[2] = 'cos⁻¹';
      keys[3] = 'tan⁻¹';
      keys[11] = '2ˣ';
      keys[13] = 'log₂';
      keys[16] = 'Rand';
    }

    final rows = (keys.length / columns).ceil();
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = (constraints.maxWidth - 6 * (columns - 1)) / columns;
        final cellHeight = (constraints.maxHeight - 6 * (rows - 1)) / rows;
        return GridView.count(
          padding: EdgeInsets.zero,
          crossAxisCount: columns,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
          childAspectRatio: (cellWidth / cellHeight).clamp(0.4, 6.0),
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final key in keys)
              CalculatorButton(
                label: key,
                tone: key == '2nd' && _calculator.secondFunction
                    ? GlassButtonTone.activeControl
                    : key == '2nd'
                    ? GlassButtonTone.utility
                    : GlassButtonTone.science,
                palette: _palette,
                liquidGlass: _liquidGlass,
                borderRadius: 14,
                fontSize: key.length > 4 ? 11 : 12.5,
                fontWeight: FontWeight.w500,
                onPressed: () {
                  if (key == '2nd') {
                    setState(_calculator.toggleSecondFunction);
                  } else {
                    _press(key);
                  }
                },
              ),
          ],
        );
      },
    );
  }
}
