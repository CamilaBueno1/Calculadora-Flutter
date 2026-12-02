import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/calculator_model.dart';
import '../theme/calculator_theme.dart';
import '../widgets/calculator_button.dart';
import '../widgets/calculator_display.dart';
import '../widgets/liquid_backdrop.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorModel _calculator = CalculatorModel();
  final FocusNode _keyboardFocusNode = FocusNode();

  CalculatorVisualTheme _visualTheme = CalculatorVisualTheme.obsidianChampagne;
  bool _liquidGlass = true;
  bool _scientificExpanded = false;
  int _interactionPulse = 0;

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
    setState(() {
      _calculator.press(key);
      _interactionPulse++;
    });
  }

  void _cycleTheme() {
    setState(() {
      _visualTheme = _palette.nextTheme;
      _interactionPulse++;
    });
  }

  void _toggleLiquidGlass() {
    setState(() {
      _liquidGlass = !_liquidGlass;
      _interactionPulse++;
    });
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
              ? const Color(0xEA1E2532)
              : const Color(0xEA2B323C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          content: const Text(
            'Copiado al portapapeles',
            style: TextStyle(color: Color(0xFFF6EFE2)),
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
                  borderRadius: BorderRadius.circular(32),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: liquidGlass ? 26 : 10,
                      sigmaY: liquidGlass ? 26 : 10,
                    ),
                    child: Container(
                      height: MediaQuery.sizeOf(sheetContext).height * 0.66,
                      decoration: BoxDecoration(
                        color: palette.sheetBackground,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                          color: palette.displayBorder.withValues(alpha: 0.72),
                          width: 1.3,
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
                                  color: palette.operatorHighlightColor,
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
                                                    () => _calculator
                                                        .loadResult(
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
          body: Stack(
            fit: StackFit.expand,
            children: [
              LiquidBackdrop(
                palette: palette,
                liquidGlass: _liquidGlass,
                shiftIndex: _interactionPulse,
              ),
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
                              ? const EdgeInsets.fromLTRB(14, 6, 14, 8)
                              : const EdgeInsets.fromLTRB(16, 8, 16, 12),
                          child: Column(
                            children: [
                              _buildHeader(compact: landscape),
                              SizedBox(height: landscape ? 6 : 10),
                              Expanded(
                                child: landscape
                                    ? _buildLandscapeLayout()
                                    : _buildPortraitLayout(),
                              ),
                            ],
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
    );
  }

  Widget _buildHeader({required bool compact}) {
    final palette = _palette;
    final buttonHeight = compact ? 34.0 : 38.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = !compact && constraints.maxWidth < 355;
        final gap = narrow ? 5.0 : 7.0;
        final fontSize = narrow ? 11.0 : 12.0;

        final themeButton = SizedBox(
          width: compact ? 112 : null,
          height: buttonHeight,
          child: CalculatorButton(
            label: 'Cambiar tema',
            tone: GlassButtonTone.control,
            palette: palette,
            liquidGlass: _liquidGlass,
            fontSize: fontSize,
            onPressed: _cycleTheme,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: narrow ? 6 : 9),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.swatchColor,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.9),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: palette.swatchColor.withValues(alpha: 0.7),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      palette.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.controlTone.foreground,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        final glassToggle = SizedBox(
          width: compact ? 92 : null,
          height: buttonHeight,
          child: CalculatorButton(
            label: _liquidGlass ? 'Cristal' : 'Clásico',
            tone: _liquidGlass
                ? GlassButtonTone.activeControl
                : GlassButtonTone.control,
            palette: palette,
            liquidGlass: _liquidGlass,
            fontSize: fontSize,
            onPressed: _toggleLiquidGlass,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _liquidGlass
                        ? Icons.auto_awesome_rounded
                        : Icons.blur_off_rounded,
                    size: narrow ? 12 : 13.5,
                    color: _liquidGlass
                        ? palette.activeControlTone.foreground
                        : palette.controlTone.foreground,
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      _liquidGlass ? 'Cristal' : 'Clásico',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _liquidGlass
                            ? palette.activeControlTone.foreground
                            : palette.controlTone.foreground,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        return Row(
          children: [
            if (compact)
              themeButton
            else
              Expanded(flex: narrow ? 30 : 28, child: themeButton),
            SizedBox(width: gap),
            if (compact)
              glassToggle
            else
              Expanded(flex: narrow ? 25 : 24, child: glassToggle),
            if (compact) const Spacer() else SizedBox(width: gap),
            // History crystal icon with active glowing dot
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
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 6.5,
                          height: 6.5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.operatorHighlightColor,
                            boxShadow: [
                              BoxShadow(
                                color: palette.operatorHighlightColor,
                                blurRadius: 5,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!compact) ...[
              SizedBox(width: gap),
              Expanded(
                flex: narrow ? 27 : 26,
                child: SizedBox(
                  height: buttonHeight,
                  child: CalculatorButton(
                    label: _scientificExpanded ? 'Básica' : 'Científica',
                    tone: _scientificExpanded
                        ? GlassButtonTone.activeControl
                        : GlassButtonTone.control,
                    palette: palette,
                    liquidGlass: _liquidGlass,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    onPressed: () => setState(() {
                      _scientificExpanded = !_scientificExpanded;
                      _interactionPulse++;
                    }),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPortraitLayout() {
    return Column(
      children: [
        Expanded(
          flex: _scientificExpanded ? 23 : 30,
          child: CalculatorDisplay(
            expression: _calculator.expressionLabel,
            display: _calculator.display,
            preview: _calculator.preview,
            errorMessage: _calculator.errorMessage,
            onCopy: () => _copy(_calculator.preview ?? _calculator.display),
            onSwipeBackspace: () => _press('⌫'),
            onToggleDegrees: () => setState(_calculator.toggleDegrees),
            palette: _palette,
            liquidGlass: _liquidGlass,
            degrees: _calculator.degrees,
            hasMemory: _calculator.hasMemory,
            memoryLabel: _calculator.memoryLabel,
            justCalculated: _calculator.justCalculated,
            pulseCount: _interactionPulse,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(height: 36, child: _buildQuickControls()),
        const SizedBox(height: 10),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeInOutCubic,
          alignment: Alignment.topCenter,
          child: _scientificExpanded
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SizedBox(
                    height: 144,
                    child: _buildScientificGrid(columns: 6),
                  ),
                )
              : const SizedBox(width: double.infinity, height: 0),
        ),
        Expanded(
          flex: 56,
          child: _buildGlassDock(
            compact: false,
            child: _buildStandardKeyboard(compact: false),
          ),
        ),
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
            onToggleDegrees: () => setState(_calculator.toggleDegrees),
            palette: _palette,
            liquidGlass: _liquidGlass,
            degrees: _calculator.degrees,
            hasMemory: _calculator.hasMemory,
            memoryLabel: _calculator.memoryLabel,
            justCalculated: _calculator.justCalculated,
            pulseCount: _interactionPulse,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(height: 32, child: _buildQuickControls()),
        const SizedBox(height: 6),
        Expanded(
          flex: 58,
          child: _buildGlassDock(
            compact: true,
            child: Row(
              children: [
                Expanded(flex: 5, child: _buildScientificGrid(columns: 4)),
                const SizedBox(width: 10),
                Expanded(flex: 6, child: _buildStandardKeyboard(compact: true)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Floating translucent crystal deck wrapping the keypad for layered 3D
  /// Spatial / VisionOS depth in Liquid Glass mode.
  Widget _buildGlassDock({required bool compact, required Widget child}) {
    if (!_liquidGlass) return child;
    final palette = _palette;
    final radius = BorderRadius.circular(compact ? 24 : 34);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: EdgeInsets.all(compact ? 8 : 12),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: palette.dockFillColors,
            ),
            border: Border.all(color: palette.dockBorder, width: 1.15),
          ),
          child: child,
        ),
      ),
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
    final gap = compact ? 7.0 : 11.0;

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
      fontWeight: (tone == GlassButtonTone.operator ||
              tone == GlassButtonTone.equals)
          ? FontWeight.w500
          : FontWeight.w400,
      borderRadius: 999,
      contentAlignment: isWideZero ? Alignment.centerLeft : Alignment.center,
      contentPadding: isWideZero
          ? EdgeInsets.only(left: (colWidth * 0.42).clamp(18.0, 32.0))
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
