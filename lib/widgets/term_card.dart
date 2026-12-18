import 'dart:math' as math;

import 'package:flutter/foundation.dart' show Listenable, ValueListenable;
import 'package:flutter/material.dart';

import '../models/term.dart';
import '../utils/power_text.dart';
import 'auto_fit_text.dart';

/// Tarjeta del glosario.
///
/// * [flipped]  → muestra el reverso (español) con una vuelta 3D.
/// * [expanded] → abre debajo un panel con el ejemplo o fórmula, como si
///   fuera la página de un libro que se abre. La tarjeta sigue visible.
///
/// Al darle la vuelta, la tarjeta y el panel giran juntos como una sola pieza,
/// así el ejemplo también aparece en el idioma correspondiente.
class TermCard extends StatefulWidget {
  const TermCard({
    super.key,
    required this.term,
    required this.flipped,
    required this.expanded,
    required this.multiTouch,
  });

  final Term term;
  final bool flipped;
  final bool expanded;

  /// true mientras hay 2 o más dedos en pantalla (para no hacer scroll
  /// dentro del panel mientras se arrastra con dos dedos).
  final ValueListenable<bool> multiTouch;

  @override
  State<TermCard> createState() => _TermCardState();
}

class _TermCardState extends State<TermCard> with TickerProviderStateMixin {
  late final AnimationController _flip;
  late final AnimationController _expand;

  @override
  void initState() {
    super.initState();
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
      value: widget.flipped ? 1 : 0,
    );
    _expand = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: widget.expanded ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(TermCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flipped != widget.flipped) {
      widget.flipped ? _flip.forward() : _flip.reverse();
    }
    if (oldWidget.expanded != widget.expanded) {
      widget.expanded ? _expand.forward() : _expand.reverse();
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    _expand.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availH = math.max(0.0, constraints.maxHeight - 24);
        final width = math.min(constraints.maxWidth - 32, 520.0);
        final panelFull = availH * 0.34;

        return Center(
          child: SizedBox(
            width: math.max(0.0, width),
            child: AnimatedBuilder(
              animation: Listenable.merge([_flip, _expand]),
              builder: (context, _) {
                final angle = Curves.easeInOutCubic.transform(_flip.value) * math.pi;
                final showBack = angle > math.pi / 2;
                final e = Curves.easeOutCubic.transform(_expand.value);
                final face = showBack ? widget.term.es : widget.term.en;

                final cardHeight = availH * (0.78 - 0.26 * e);

                final unit = Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: cardHeight,
                      width: double.infinity,
                      child: _CardFace(face: face, isSpanish: showBack),
                    ),
                    SizedBox(height: 14 * e),
                    SizedBox(
                      height: panelFull * e,
                      width: double.infinity,
                      child: ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          minHeight: panelFull,
                          maxHeight: panelFull,
                          child: Opacity(
                            opacity: e.clamp(0.0, 1.0).toDouble(),
                            child: Transform(
                              alignment: Alignment.topCenter,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.0015)
                                ..rotateX((1 - e) * math.pi / 2),
                              child: _ExamplePanel(
                                face: face,
                                isSpanish: showBack,
                                multiTouch: widget.multiTouch,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );

                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateY(angle),
                  // Pasada la mitad de la vuelta el contenido se vería en
                  // espejo, así que se gira otra media vuelta.
                  child: showBack
                      ? Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationY(math.pi),
                          child: unit,
                        )
                      : unit,
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({required this.face, required this.isSpanish});

  final TermFace face;
  final bool isSpanish;

  @override
  Widget build(BuildContext context) {
    final colors = isSpanish
        ? const [Color(0xFF0F766E), Color(0xFF134E4A)]
        : const [Color(0xFF4338CA), Color(0xFF1E1B4B)];

    final headlineStyle = const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w800,
      height: 1.1,
    );

    final descStyle = TextStyle(
      color: Colors.white.withAlpha(210),
      fontSize: 16,
      height: 1.35,
    );

    final subtitle = face.subtitle;

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(110),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _LangBadge(label: isSpanish ? 'ES' : 'EN'),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 1) Lo más importante: la sigla (o el nombre si no hay).
                    AutoFitText(
                      face.headline,
                      style: headlineStyle,
                      maxFont: face.hasAbbreviation ? 60 : 38,
                      minFont: face.hasAbbreviation ? 22 : 18,
                      maxLines: face.hasAbbreviation ? 3 : 4,
                    ),
                    // 2) Qué significa la sigla.
                    if (subtitle != null && subtitle.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      AutoFitText(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withAlpha(235),
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                        maxFont: 22,
                        minFont: 13,
                        maxLines: 3,
                      ),
                    ],
                    const SizedBox(height: 14),
                    Container(
                      width: 44,
                      height: 3,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(90),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // 3) Breve descripción.
                    Text.rich(
                      TextSpan(children: powerSpans(face.description, descStyle)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (face.hasExample)
            Icon(
              Icons.keyboard_double_arrow_up,
              size: 22,
              color: Colors.white.withAlpha(90),
            ),
        ],
      ),
    );
  }
}

class _LangBadge extends StatelessWidget {
  const _LangBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(40),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _ExamplePanel extends StatelessWidget {
  const _ExamplePanel({
    required this.face,
    required this.isSpanish,
    required this.multiTouch,
  });

  final TermFace face;
  final bool isSpanish;
  final ValueListenable<bool> multiTouch;

  @override
  Widget build(BuildContext context) {
    final accent = isSpanish ? const Color(0xFF5EEAD4) : const Color(0xFFA5B4FC);

    final exampleStyle = const TextStyle(
      color: Colors.white,
      fontSize: 15,
      height: 1.5,
      fontFamily: 'monospace',
      fontFamilyFallback: ['Consolas', 'Menlo', 'Courier New'],
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withAlpha(120), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(90),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isSpanish ? 'EJEMPLO / FÓRMULA' : 'EXAMPLE / FORMULA',
            style: TextStyle(
              color: accent,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ValueListenableBuilder<bool>(
              valueListenable: multiTouch,
              builder: (context, multi, _) {
                return SingleChildScrollView(
                  physics: multi
                      ? const NeverScrollableScrollPhysics()
                      : const ClampingScrollPhysics(),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text.rich(
                      TextSpan(
                        children: powerSpans(
                          face.hasExample ? face.example : '—',
                          exampleStyle,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}