import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/term.dart';
import '../widgets/term_card.dart';

/// Visor de tarjetas con los 3 gestos:
///
/// 1. Desplazarse: 1 dedo a izquierda o derecha.
/// 2. Dar la vuelta: 1 toque con 1 dedo (inglés ↔ español).
/// 3. Expandir: 2 dedos arrastrando de abajo hacia arriba (abre el ejemplo).
///    Para cerrar: 2 dedos de arriba hacia abajo.
///
/// En la PC también funciona con el teclado:
/// ← → cambian de tarjeta, Espacio/Enter la voltea, ↑ abre y ↓ cierra.
class ViewerScreen extends StatefulWidget {
  const ViewerScreen({super.key, required this.terms});

  final List<Term> terms;

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  static const double _tapSlop = 18; // px de movimiento máximo para un "toque"
  static const double _twoFingerDistance = 48; // px para abrir/cerrar
  static const Duration _tapMaxDuration = Duration(milliseconds: 350);

  final PageController _pages = PageController();
  final ValueNotifier<bool> _multiTouch = ValueNotifier<bool>(false);

  int _index = 0;
  bool _flipped = false;
  bool _expanded = false;

  // Seguimiento manual de los dedos (para distinguir 1 dedo de 2 dedos).
  final Set<int> _active = <int>{};
  int? _firstPointer;
  Offset _startPos = Offset.zero;
  Duration _startTime = Duration.zero;
  bool _moved = false;
  bool _wasMulti = false;
  bool _triggered = false;
  double _accDx = 0;
  double _accDy = 0;

  @override
  void dispose() {
    _pages.dispose();
    _multiTouch.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- acciones

  void _toggleFlip() {
    HapticFeedback.selectionClick();
    setState(() => _flipped = !_flipped);
  }

  void _setExpanded(bool value) {
    if (value == _expanded) return;
    final term = widget.terms[_index];
    if (value && !(term.en.hasExample || term.es.hasExample)) return;
    HapticFeedback.lightImpact();
    setState(() => _expanded = value);
  }

  void _onPageChanged(int i) {
    // Al cambiar de tarjeta, la nueva empieza en inglés y cerrada.
    setState(() {
      _index = i;
      _flipped = false;
      _expanded = false;
    });
  }

  // ------------------------------------------------------------------ gestos

  void _resetGesture() {
    _firstPointer = null;
    _moved = false;
    _wasMulti = false;
    _triggered = false;
    _accDx = 0;
    _accDy = 0;
    _multiTouch.value = false;
  }

  void _onPointerDown(PointerDownEvent e) {
    _active.add(e.pointer);
    if (_active.length == 1) {
      _resetGesture();
      _firstPointer = e.pointer;
      _startPos = e.position;
      _startTime = e.timeStamp;
    } else {
      _wasMulti = true;
      _multiTouch.value = true;
    }
  }

  void _onPointerMove(PointerMoveEvent e) {
    if (e.pointer == _firstPointer &&
        (e.position - _startPos).distance > _tapSlop) {
      _moved = true;
    }

    if (_active.length >= 2 && !_triggered) {
      // Promedio del movimiento de los dedos.
      _accDx += e.delta.dx / _active.length;
      _accDy += e.delta.dy / _active.length;

      final mostlyVertical = _accDy.abs() > _accDx.abs() * 1.2;
      if (mostlyVertical && _accDy <= -_twoFingerDistance) {
        _triggered = true;
        _setExpanded(true); // de abajo hacia arriba → abrir
      } else if (mostlyVertical && _accDy >= _twoFingerDistance) {
        _triggered = true;
        _setExpanded(false); // de arriba hacia abajo → cerrar
      }
    }
  }

  void _onPointerUp(PointerUpEvent e) {
    _active.remove(e.pointer);
    if (_active.isEmpty) {
      final isTap = !_wasMulti &&
          !_moved &&
          (e.timeStamp - _startTime) < _tapMaxDuration;
      _resetGesture();
      if (isTap) _toggleFlip();
    }
  }

  void _onPointerCancel(PointerCancelEvent e) {
    _active.remove(e.pointer);
    if (_active.isEmpty) _resetGesture();
  }

  // ------------------------------------------------------------------ teclado

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    const duration = Duration(milliseconds: 280);

    if (key == LogicalKeyboardKey.arrowRight) {
      _pages.nextPage(duration: duration, curve: Curves.easeOut);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _pages.previousPage(duration: duration, curve: Curves.easeOut);
    } else if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.enter) {
      _toggleFlip();
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _setExpanded(true);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _setExpanded(false);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // ------------------------------------------------------------------- vista

  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cómo usar las tarjetas'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('👈👉  1 dedo a los lados: cambiar de tarjeta'),
            SizedBox(height: 10),
            Text('👆  1 toque: dar la vuelta (EN ↔ ES)'),
            SizedBox(height: 10),
            Text('✌️  2 dedos de abajo hacia arriba: abrir el ejemplo'),
            SizedBox(height: 10),
            Text('✌️  2 dedos de arriba hacia abajo: cerrarlo'),
            SizedBox(height: 14),
            Text(
              'En la PC: ← → cambian, Espacio voltea, ↑ abre y ↓ cierra.',
              style: TextStyle(fontSize: 13, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final terms = widget.terms;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Glosario Wireless'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Center(
            child: Text(
              '${_index + 1} / ${terms.length}',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          IconButton(
            tooltip: 'Ayuda',
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelp,
          ),
        ],
      ),
      body: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerUp,
          onPointerCancel: _onPointerCancel,
          child: ValueListenableBuilder<bool>(
            valueListenable: _multiTouch,
            builder: (context, multi, _) {
              return PageView.builder(
                controller: _pages,
                itemCount: terms.length,
                onPageChanged: _onPageChanged,
                // Con 2 dedos no se cambia de página: ese gesto es para expandir.
                physics: multi
                    ? const NeverScrollableScrollPhysics()
                    : const PageScrollPhysics(),
                itemBuilder: (context, i) {
                  final isCurrent = i == _index;
                  return TermCard(
                    key: ValueKey<int>(i),
                    term: terms[i],
                    flipped: isCurrent && _flipped,
                    expanded: isCurrent && _expanded,
                    multiTouch: _multiTouch,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}