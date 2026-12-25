import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../../ui/haptics.dart';
import '../bild/holz.dart';
import '../bild/kleinteile.dart';
import '../werke/glocke.dart';
import 'teile.dart';

/// Der große Klingelknopf. Wer ihn hält, sieht nach einem Augenblick im Fenster ein Bild.
class Glockenbild extends Werkbild<Glockenfach> {
  const Glockenbild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});
  @override
  State<Glockenbild> createState() => _GlockenbildState();
}

class _GlockenbildState extends State<Glockenbild> {
  /// So lange gedrückt ist nicht mehr kurz.
  static const _kurz = Duration(milliseconds: 420);
  final _uhr = Stopwatch();
  Timer? _fenster;
  bool _unten = false, _bild = false;

  @override
  void dispose() {
    _fenster?.cancel();
    super.dispose();
  }

  void _druecke() {
    if (_unten || widget.fach.fertig) return;
    Haptics.medium();
    Klang.instanz.spiele('knopf', laut: 0.8);
    _uhr
      ..reset()
      ..start();
    _fenster = Timer(_kurz, () {
      if (!mounted) return;
      Klang.instanz.spiele('schalter', laut: 0.6);
      setState(() => _bild = true);
    });
    setState(() => _unten = true);
  }

  void _lasse() {
    if (!_unten) return;
    _fenster?.cancel();
    _uhr.stop();
    Haptics.light();
    final lange = _bild || _uhr.elapsed >= _kurz;
    setState(() => _unten = _bild = false);
    widget.onTu([lange ? 1 : 0]);
  }

  /// Mit Tasten und Controller: einmal drückt, noch einmal lässt los.
  void _wechsle() => _unten ? _lasse() : _druecke();

  @override
  Widget build(BuildContext context) {
    final f = widget.fach, l = L.of(context), v = widget.vorrat, tasten = FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return LayoutBuilder(
      builder: (context, box) {
        final d = math.min(math.min(box.maxWidth * 0.8, 340.0), box.maxHeight - (tasten ? 150 : 104));
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              label: _bild ? v.wort('fensterbild', f.bild) : null,
              child: SizedBox(width: 96, height: 84, child: AlsBild(rand: 3, child: CustomPaint(key: const ValueKey('glocke-fenster'), painter: _Fenster(_bild ? f.bild : null)))),
            ),
            const SizedBox(height: 14),
            Semantics(
              button: true,
              enabled: !f.fertig,
              label: l.unruh_knopf(v.wort('knopffarbe', f.farbe), v.wort('knopfwort', f.wort)),
              excludeSemantics: true,
              onTap: f.fertig ? null : _wechsle,
              child: Listener(
                onPointerDown: (_) => _druecke(),
                onPointerUp: (_) => _lasse(),
                onPointerCancel: (_) => _lasse(),
                // Das Tippen selbst machen die Zeiger oben, hier geht es um Tastatur und Controller.
                child: Actions(
                  actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _wechsle())},
                  child: Focus(
                    key: const ValueKey('glocke-knopf'),
                    canRequestFocus: !f.fertig,
                    includeSemantics: false,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: SizedBox.square(
                        dimension: d,
                        child: AlsBild(
                          child: CustomPaint(
                            painter: _Knopf(knopffarben[f.farbe], _unten || f.fertig),
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: d * 0.2),
                                child: FittedBox(
                                  child: Text(v.wort('knopfwort', f.wort), style: MDruckSchrift.titel.copyWith(fontSize: 60, height: 1, color: f.farbe < 2 ? const Color(0xFFFFF6E4) : Holz.tinte)),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (tasten)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(l.unruh_knopf_tasten, textAlign: TextAlign.center, maxLines: 2, style: MSchrift.von(context).text.copyWith(fontSize: 16, height: 1.2)),
              ),
          ],
        );
      },
    );
  }
}

class _Knopf extends CustomPainter {
  const _Knopf(this.farbe, this.unten);
  final Color farbe;
  final bool unten;

  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero), r = s.width / 2, tief = unten ? r * 0.025 : 0.0, k = Offset(o.dx, o.dy + tief - r * 0.03);
    c
      ..drawCircle(o + Offset(0, r * 0.04), r * 0.97, Paint()..color = const Color(0x77000000))
      ..drawCircle(o, r * 0.96, messing(Rect.fromCircle(center: o, radius: r)))
      ..drawCircle(o, r * 0.8, Paint()..color = const Color(0xFF1E1209));
    for (var i = 0; i < 8; i++) {
      maleSchraube(c, o + Offset.fromDirection(i * math.pi / 4 + 0.39, r * 0.88), r * 0.032);
    }
    c
      ..drawCircle(k + Offset(0, unten ? 0 : r * 0.055), r * 0.74, Paint()..color = Color.lerp(farbe, Colors.black, 0.55)!)
      ..drawCircle(k, r * 0.74, Paint()..shader = ui.Gradient.radial(k - Offset(r * 0.25, r * 0.35), r * 1.15, [Color.lerp(farbe, Colors.white, unten ? 0.15 : 0.4)!, farbe, Color.lerp(farbe, Colors.black, 0.4)!], const [0, 0.45, 1]))
      ..drawArc(Rect.fromCircle(center: k, radius: r * 0.64), math.pi * 1.12, math.pi * 0.5, false, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.035..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 255, 255, unten ? 0.2 : 0.45));
  }

  @override
  bool shouldRepaint(_Knopf alt) => alt.unten != unten || alt.farbe != farbe;
}

class _Fenster extends CustomPainter {
  const _Fenster(this.bild);
  final int? bild;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s, innen = r.deflate(7);
    maleMessingschild(c, r, radius: 10, schrauben: false);
    c.drawRRect(
      RRect.fromRectAndRadius(innen, const Radius.circular(6)),
      Paint()..shader = ui.Gradient.radial(innen.center, innen.width * 0.7, bild == null ? const [Color(0xFF2B2018), Color(0xFF120B06)] : const [Color(0xFF4A6FA8), Color(0xFF16264A)]),
    );
    if (bild case final b?) maleFensterbild(c, innen.deflate(9), b, const Color(0xFFFFE7A3));
    maleKante(c, innen, radius: 6, versenkt: true);
  }

  @override
  bool shouldRepaint(_Fenster alt) => alt.bild != bild;
}
