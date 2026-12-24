import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'ding_bild.dart';
import 'runde.dart' show SitzZeichen, Sitzplan;
import 'stueck.dart';
import 'tisch.dart';

const _ziffern = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8,
  LogicalKeyboardKey.digit9,
  LogicalKeyboardKey.numpad1,
  LogicalKeyboardKey.numpad2,
  LogicalKeyboardKey.numpad3,
  LogicalKeyboardKey.numpad4,
  LogicalKeyboardKey.numpad5,
  LogicalKeyboardKey.numpad6,
  LogicalKeyboardKey.numpad7,
  LogicalKeyboardKey.numpad8,
  LogicalKeyboardKey.numpad9,
];

/// Die Tasten 1 bis 9 greifen von links nach rechts; so lange gedrückt, so lange liegt die Hand darauf.
/// Liegt nur ein Teil des Tisches hier, zählt [nur].
bool tischTaste(KeyEvent e, Tisch tisch, [List<String>? nur]) {
  final i = _ziffern.indexOf(e.logicalKey), dinge = nur ?? tisch.dinge;
  if (i < 0 || i % 9 >= dinge.length) return false;
  if (e is! KeyRepeatEvent) e is KeyUpEvent ? tisch.auf(dinge[i % 9]) : tisch.nieder(dinge[i % 9]);
  return true;
}

/// Ob hier jemand mit Tastatur spielt; dann stehen Ziffern an den Dingen.
bool get mitTastatur => kIsWeb && defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS || const {TargetPlatform.windows, TargetPlatform.linux, TargetPlatform.macOS}.contains(defaultTargetPlatform);

/// Der Tisch mit allen Dingen darauf. Jedes klingt in dem Augenblick, in dem man es berührt.
class TischBild extends StatelessWidget {
  const TischBild({super.key, required this.tisch, required this.namen, this.zeige, this.daempfe, this.ziffern = false, this.erklaere = false, this.plan, this.nur});
  final Tisch tisch;

  /// Wem was gehört, wenn mehrere am Tisch stehen, und welcher Teil davon hier liegt.
  final Sitzplan? plan;
  final List<String>? nur;
  final Map<String, Dingname> namen;

  /// Dieses Ding leuchtet: Es ist dran.
  final String? zeige;

  /// Dieses Ding soll still werden; ein Knopfdruck ohne Finger hält es dann an.
  final String? daempfe;
  final bool ziffern;

  /// Vor der Sendung steht dabei, wonach es klingt.
  final bool erklaere;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(MMass.r6)),
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF7E5230), Color(0xFF4C2C16)]),
          border: Border(top: BorderSide(color: Color(0xFFB98550), width: 3)),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final dinge = nur ?? tisch.dinge, n = dinge.length, gross = box.maxWidth > 900 ? 1.25 : 1.0, schrift = MediaQuery.textScalerOf(context).scale(gross * (erklaere ? 13.5 : 14.5));
            final wort = schrift * (erklaere ? 4.1 : 1.35) + 6;
            // Die Aufteilung, bei der die Dinge am größten werden, ohne dass sich die Namen drängen.
            var spalten = n, beste = 0.0;
            for (var s = math.min(n, 3); s <= n; s++) {
              final zeilen = (n / s).ceil(), b = (box.maxWidth - 12) / s, h = box.maxHeight.isFinite ? (box.maxHeight - 10 - (zeilen - 1) * 4) / zeilen - wort : b;
              final g = math.min(b - 6, h) * (b < schrift * 5.6 ? 0.75 : 1);
              if (g > beste) (beste, spalten) = (g, s);
            }
            final b = (box.maxWidth - 12) / spalten, g = (b < schrift * 5.6 ? beste / 0.75 : beste).clamp(34.0, 210.0);
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(6, 5, 6, 5),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  runSpacing: 4,
                  children: [
                    for (final (i, d) in dinge.indexed)
                      SizedBox(
                        width: b,
                        child: _Griffstelle(key: ValueKey('ding-$d'), tisch: tisch, id: d, name: namen[d]!, groesse: g, ziffer: ziffern && i < 9 ? i + 1 : null, leuchtet: zeige == d, daempft: daempfe == d, erklaere: erklaere, wortHoehe: wort, schrift: gross, platz: plan?.wem(d)),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      );
}

class _Griffstelle extends StatefulWidget {
  const _Griffstelle({super.key, required this.tisch, required this.id, required this.name, required this.groesse, required this.ziffer, required this.leuchtet, required this.daempft, required this.erklaere, required this.wortHoehe, required this.schrift, this.platz});

  /// Wem es gehört, wenn mehrere am Tisch stehen.
  final int? platz;
  final Tisch tisch;
  final String id;
  final Dingname name;
  final double groesse, wortHoehe, schrift;
  final int? ziffer;
  final bool leuchtet, daempft, erklaere;

  @override
  State<_Griffstelle> createState() => _GriffstelleState();
}

class _GriffstelleState extends State<_Griffstelle> with SingleTickerProviderStateMixin {
  late final AnimationController _ruck = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  int? _finger;
  double _y0 = 0;
  bool _fokus = false;

  @override
  void initState() {
    super.initState();
    widget.tisch.griffe[widget.id]!.addListener(_ruckt);
  }

  @override
  void dispose() {
    widget.tisch.griffe[widget.id]!.removeListener(_ruckt);
    _ruck.dispose();
    super.dispose();
  }

  void _ruckt() {
    if (mounted && !MBewegung.ruhig(context)) _ruck.forward(from: 0);
  }

  void _tippe() => widget.tisch.tippe(widget.id, aus: widget.daempft);

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context), g = widget.groesse, t = widget.tisch;
    final ist = widget.name.ist.text, klingt = L.of(context).send_klingt(widget.name.klingt.text);
    return Semantics(
      button: true,
      label: '$ist, $klingt',
      onTap: _tippe,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _fokus = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _tippe()), ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => _tippe())},
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) {
            if (_finger != null) return;
            _finger = e.pointer;
            _y0 = e.localPosition.dy;
            t.nieder(widget.id);
          },
          onPointerMove: (e) {
            if (e.pointer == _finger) t.zieh(widget.id, (e.localPosition.dy - _y0) / g);
          },
          onPointerUp: _hoch,
          onPointerCancel: _hoch,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: g + 6,
                height: g,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    if (widget.leuchtet || _fokus)
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(g * 0.2),
                            color: widget.leuchtet ? const Color(0x55FFD27A) : null,
                            border: Border.all(color: widget.leuchtet ? f.akzentHell : f.papier, width: 3),
                          ),
                        ),
                      ),
                    AnimatedBuilder(
                      animation: _ruck,
                      builder: (context, kind) {
                        final u = _ruck.value, a = u == 0 || u == 1 ? 0.0 : math.sin(u * math.pi * 3) * (1 - u);
                        return Transform.translate(offset: Offset(0, -5 * a.abs()), child: Transform.rotate(angle: 0.12 * a, child: kind));
                      },
                      child: DingBild(widget.id, groesse: g),
                    ),
                    if (Dinge.art(widget.id) != Dingart.tipp)
                      Positioned(
                        left: g * 0.12,
                        right: g * 0.12,
                        bottom: 0,
                        child: ValueListenableBuilder(
                          valueListenable: t.kraft[widget.id]!,
                          // Wie viel Schwung noch darin ist.
                          builder: (context, k, _) => k <= 0.02
                              ? const SizedBox(height: 7)
                              : Container(
                                  height: 7,
                                  alignment: Alignment.centerLeft,
                                  decoration: const BoxDecoration(color: Color(0xAA1A0E08), borderRadius: BorderRadius.all(Radius.circular(4))),
                                  child: FractionallySizedBox(widthFactor: k, child: DecoratedBox(decoration: BoxDecoration(color: k < 0.3 ? f.gefahr : f.akzentHell, borderRadius: const BorderRadius.all(Radius.circular(4))), child: const SizedBox.expand())),
                                ),
                        ),
                      ),
                    if (widget.platz case final p?) Positioned(right: -2, top: 0, child: SitzZeichen(p, groesse: (g * 0.24).clamp(23, 36))),
                    if (widget.ziffer case final z?)
                      Positioned(
                        left: -2,
                        top: 0,
                        child: Container(
                          width: 23,
                          height: 23,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: const Color(0xDD1A0E08), borderRadius: BorderRadius.circular(5), border: Border.all(color: const Color(0x88FFE3B0))),
                          child: Text('$z', textScaler: TextScaler.noScaling, style: s.marke.copyWith(fontSize: 15, height: 1, color: const Color(0xFFFFE3B0))),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: widget.wortHoehe,
                child: Column(
                  children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text(' $ist ', maxLines: 1, style: s.text.copyWith(fontSize: 14.5 * widget.schrift, height: 1.25, fontWeight: FontWeight.w600, color: const Color(0xFFFFF0D8)))),
                    if (widget.erklaere) Expanded(child: Text(widget.name.klingt.text, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: s.kursiv.copyWith(fontSize: 13.5 * widget.schrift, height: 1.1, color: const Color(0xFFFFD79A)))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _hoch(PointerEvent e) {
    if (e.pointer != _finger) return;
    _finger = null;
    widget.tisch.auf(widget.id);
  }
}
