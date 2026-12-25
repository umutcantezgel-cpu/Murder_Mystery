import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show GestureBinding, PointerScrollEvent, PointerSignalEvent;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/fuehlbar.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'fahrt.dart';
import 'funk.dart';
import 'nacht.dart';

/// Das Rad am Wagendach: Ziehen, Mausrad oder Pfeile drehen den Rahmen. In der Mitte sieht man ihn
/// von oben, dahinter die Richtungen.
class PeilRad extends StatefulWidget {
  const PeilRad({super.key, required this.fahrt, required this.groesse, this.fokus, this.onStrich});
  final Fahrt fahrt;
  final double groesse;
  final FocusNode? fokus;

  /// Eingabetaste am Rad.
  final VoidCallback? onStrich;

  @override
  State<PeilRad> createState() => _PeilRadState();
}

class _PeilRadState extends State<PeilRad> {
  double? _griff;
  int _halten = 0, _raste = 0;

  void _dreh(double grad) {
    widget.fahrt.dreh(grad);
    final r = widget.fahrt.winkel ~/ 6;
    if (r == _raste) return;
    _raste = r;
    fuehle('rasten');
  }

  double _winkel(Offset p) => (p - Offset(widget.groesse / 2, widget.groesse / 2)).direction * 180 / math.pi;

  KeyEventResult _taste(FocusNode k, KeyEvent e) {
    if (e is KeyUpEvent) {
      _halten = 0;
      return KeyEventResult.ignored;
    }
    final hin = switch (e.logicalKey) { LogicalKeyboardKey.arrowLeft => -1, LogicalKeyboardKey.arrowRight => 1, _ => 0 };
    if (hin != 0) {
      _halten = e is KeyRepeatEvent ? _halten + 1 : 0;
      _dreh(hin * (_halten > 14 ? 4.0 : (_halten > 5 ? 2.0 : 1.0)));
      return KeyEventResult.handled;
    }
    if (e is KeyDownEvent && (e.logicalKey == LogicalKeyboardKey.enter || e.logicalKey == LogicalKeyboardKey.space || e.logicalKey == LogicalKeyboardKey.numpadEnter)) {
      widget.onStrich?.call();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context), d = widget.groesse;
    return Focus(
      focusNode: widget.fokus,
      onKeyEvent: _taste,
      child: ListenableBuilder(
        listenable: widget.fahrt,
        builder: (context, _) => Semantics(
          slider: true,
          label: l.peil_rad,
          value: l.peil_grad(widget.fahrt.winkel.round() % 180),
          increasedValue: l.peil_grad((widget.fahrt.winkel.round() + 2) % 180),
          decreasedValue: l.peil_grad((widget.fahrt.winkel.round() + 178) % 180),
          onIncrease: () => _dreh(2),
          onDecrease: () => _dreh(-2),
          child: MouseRegion(
            cursor: SystemMouseCursors.grab,
            child: Listener(
              onPointerSignal: (PointerSignalEvent e) {
                if (e is! PointerScrollEvent) return;
                GestureBinding.instance.pointerSignalResolver.register(e, (_) => _dreh(e.scrollDelta.dy > 0 ? 1.5 : -1.5));
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onPanDown: (e) => _griff = _winkel(e.localPosition),
                onPanUpdate: (e) {
                  final neu = _winkel(e.localPosition), alt = _griff ?? neu;
                  _griff = neu;
                  _dreh((neu - alt + 540) % 360 - 180);
                },
                child: CustomPaint(size: Size.square(d), painter: _RadMaler(widget.fahrt.winkel, f, s.marke.copyWith(fontSize: d * 0.095, height: 1, color: const Color(0xFFE9DCBE)), L.of(context).peil_himmel)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadMaler extends CustomPainter {
  _RadMaler(this.winkel, this.f, this.schrift, this.himmel);
  final double winkel;
  final MFarben f;
  final TextStyle schrift;

  /// N, O, S, W.
  final String himmel;

  @override
  void paint(Canvas c, Size g) {
    final r = g.width / 2, m = Offset(r, r);
    c
      ..drawCircle(m, r, Paint()..color = const Color(0xFF080C0E))
      ..drawCircle(m, r * 0.97, Paint()..shader = const RadialGradient(colors: [Color(0xFF2D3A3F), Color(0xFF172024)]).createShader(Rect.fromCircle(center: m, radius: r)));
    for (var i = 0; i < 72; i++) {
      final w = i * math.pi / 36, v = Offset(math.sin(w), -math.cos(w)), lang = i % 18 == 0 ? 0.13 : (i % 6 == 0 ? 0.09 : 0.05);
      c.drawLine(m + v * r * 0.94, m + v * r * (0.94 - lang), Paint()
        ..color = const Color(0xFFE9DCBE).withValues(alpha: i % 6 == 0 ? 0.9 : 0.4)
        ..strokeWidth = i % 18 == 0 ? 2.4 : 1.2);
    }
    for (var i = 0; i < 4; i++) {
      final w = i * math.pi / 2, t = TextPainter(text: TextSpan(text: himmel[i], style: schrift), textDirection: TextDirection.ltr)..layout();
      t.paint(c, m + Offset(math.sin(w), -math.cos(w)) * r * 0.7 - Offset(t.width / 2, t.height / 2));
      t.dispose();
    }
    // Der Rahmen von oben. In der Richtung, in die er zeigt, hört er nichts.
    c
      ..save()
      ..translate(r, r)
      ..rotate(winkel * math.pi / 180);
    for (final seite in const [-1.0, 1.0]) {
      c.drawPath(
        Path()..addPolygon([Offset(0, seite * r * 0.2), Offset(-r * 0.09, seite * r * 0.92), Offset(r * 0.09, seite * r * 0.92)], true),
        Paint()..color = const Color(0xFFFFF3D6).withValues(alpha: 0.2),
      );
    }
    final messing = Paint()..shader = const LinearGradient(colors: [Color(0xFF8A5A20), Color(0xFFF2C877), Color(0xFF8A5A20)]).createShader(Rect.fromLTRB(-r * 0.09, -r * 0.5, r * 0.09, r * 0.5));
    c
      ..drawLine(Offset(0, -r * 0.92), Offset(0, r * 0.92), Paint()
        ..color = f.akzentHell
        ..strokeWidth = 2.2)
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(-r * 0.075, -r * 0.5, r * 0.075, r * 0.5), Radius.circular(r * 0.075)), Paint()..color = const Color(0xFF05080A))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(-r * 0.052, -r * 0.48, r * 0.052, r * 0.48), Radius.circular(r * 0.05)), messing)
      ..drawCircle(Offset.zero, r * 0.15, Paint()..color = const Color(0xFF05080A))
      ..drawCircle(Offset.zero, r * 0.12, Paint()..color = const Color(0xFFC98A3E))
      ..drawCircle(Offset(-r * 0.03, -r * 0.03), r * 0.045, Paint()..color = const Color(0xAAFFF3D6))
      ..restore();
  }

  @override
  bool shouldRepaint(_RadMaler a) => a.winkel != winkel || a.himmel != himmel || a.f != f;
}

/// Der Ausschlag: ganz links ist es still.
class Zeiger extends StatelessWidget {
  const Zeiger({super.key, required this.wert, required this.breite});
  final double wert, breite;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    return Semantics(
      label: l.peil_zeiger,
      value: '${(wert * 100).round()} %',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: wert),
        duration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 90),
        builder: (context, w, _) => CustomPaint(
          size: Size(breite, breite * 0.62),
          painter: _ZeigerMaler(w, l.peil_still, l.peil_laut, s.marke.copyWith(fontSize: breite * 0.085, height: 1, color: const Color(0xFF3A2A1C)), Directionality.of(context)),
        ),
      ),
    );
  }
}

class _ZeigerMaler extends CustomPainter {
  const _ZeigerMaler(this.wert, this.links, this.rechts, this.schrift, this.richtung);
  final double wert;
  final String links, rechts;
  final TextStyle schrift;
  final TextDirection richtung;

  @override
  void paint(Canvas c, Size g) {
    final w = g.width, h = g.height, feld = RRect.fromRectAndRadius(Offset.zero & g, Radius.circular(w * 0.06)), m = Offset(w / 2, h * 1.08), r = h * 0.86;
    c
      ..drawRRect(feld, Paint()..color = const Color(0xFF080C0E))
      ..save()
      ..clipRRect(feld.deflate(w * 0.025))
      ..drawRRect(feld, Paint()..shader = const RadialGradient(center: Alignment(0, 0.2), radius: 0.9, colors: [Color(0xFFFFF0C8), Color(0xFFE2C48A)]).createShader(Offset.zero & g));
    Offset auf(double x, double weit) {
      final a = -math.pi / 2 + (x - 0.5) * 1.9;
      return m + Offset(math.cos(a), math.sin(a)) * weit;
    }

    // Das stille Ende ist grün: Dort soll der Zeiger hin.
    for (final (von, bis, farbe) in const [(0.0, 0.14, Color(0xFF2F7A56)), (0.14, 1.0, Color(0xFF6A5038))]) {
      final p = Path();
      for (var i = 0; i <= 24; i++) {
        final o = auf(von + (bis - von) * i / 24, r);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      c.drawPath(p, Paint()
        ..color = farbe
        ..style = PaintingStyle.stroke
        ..strokeWidth = von == 0 ? w * 0.045 : w * 0.014);
    }
    for (var i = 0; i <= 10; i++) {
      c.drawLine(auf(i / 10, r), auf(i / 10, r * (i.isEven ? 0.86 : 0.92)), Paint()
        ..color = const Color(0xFF3A2A1C)
        ..strokeWidth = i.isEven ? 2 : 1.2);
    }
    void wort(String t, double x) {
      final p = TextPainter(text: TextSpan(text: t, style: schrift), textDirection: richtung, maxLines: 1)..layout(maxWidth: w * 0.42);
      p
        ..paint(c, Offset(x == 0 ? w * 0.08 : w * 0.92 - p.width, h * 0.7))
        ..dispose();
    }

    wort(links, 0);
    wort(rechts, 1);
    final spitze = auf(wert.clamp(0.0, 1.0), r * 1.02);
    c
      ..drawLine(m + const Offset(2, 2), spitze + const Offset(2, 2), Paint()
        ..color = const Color(0x44000000)
        ..strokeWidth = 3)
      ..drawLine(m, spitze, Paint()
        ..color = const Color(0xFFB3261A)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round)
      ..restore()
      ..drawRRect(feld.deflate(w * 0.012), Paint()
        ..color = const Color(0xFF3D4A4F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.024);
  }

  @override
  bool shouldRepaint(_ZeigerMaler a) => a.wert != wert || a.links != links;
}

/// Was gerade durch den Kopfhörer kommt, zum Mitlesen. Je leiser ein Sender, desto mehr fehlt.
class Mitschrift extends StatefulWidget {
  const Mitschrift({super.key, required this.fahrt, required this.funk, required this.stimmen, required this.zeilen, required this.groesse});
  final Fahrt fahrt;
  final Funk funk;
  final Map<String, Stimme> stimmen;

  /// So viel Platz ist immer frei, damit nichts springt.
  final int zeilen;
  final double groesse;

  @override
  State<Mitschrift> createState() => _MitschriftState();
}

class _MitschriftState extends State<Mitschrift> {
  late final Timer _takt;
  String _stand = '';

  @override
  void initState() {
    super.initState();
    _takt = Timer.periodic(const Duration(milliseconds: 180), (_) => _sieh());
    widget.fahrt.addListener(_sieh);
    _stand = _lies();
  }

  @override
  void dispose() {
    _takt.cancel();
    widget.fahrt.removeListener(_sieh);
    super.dispose();
  }

  void _sieh() {
    final neu = _lies();
    if (neu != _stand && mounted) setState(() => _stand = neu);
  }

  List<(String? name, String text, double klar)> _was() {
    final f = widget.fahrt, alle = <(String?, String, double)>[];
    // Was ein Freund ansagt, bleibt stehen, bis der Strich gezogen ist: Der Plan daneben muss ganz zu sehen sein.
    if (f.freund case final x?) return [(widget.stimmen[x.wer]?.name.text, x.text.text, 1)];
    for (final s in f.nacht.sender) {
      final i = widget.funk.stelle(s).$1, z = s.zeilen[i], p = f.pegel(s) * widget.funk.huelle(s);
      if (p < 0.075 || z.andere != null || z.text.text.isEmpty) continue;
      final deutlich = ((p - 0.075) * 1.9).clamp(0.12, 1.0) * (1 - 0.35 * f.nacht.rauschen);
      alle.add((z.wer == null || deutlich < 0.45 ? null : widget.stimmen[z.wer]?.name.text, verrauscht(z.text.text, deutlich, i * 31 + (deutlich * 8).round()), deutlich));
    }
    return alle;
  }

  String _lies() => [for (final (n, t, k) in _was()) '$n|$t|${(k * 5).round()}'].join('\n');

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context), f = MFarben.von(context), l = L.of(context), was = _was(), d = widget.groesse;
    final leer = !widget.fahrt.aufSendung ? l.peil_vorher : l.peil_nichts;
    return Semantics(
      liveRegion: false,
      child: SizedBox(
        height: d * 1.32 * widget.zeilen + d * 0.5,
        width: double.infinity,
        child: was.isEmpty
            ? Text(leer, style: s.leise.copyWith(fontSize: d, height: 1.32))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (name, text, klar) in was.take(2))
                    Flexible(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            if (name != null) TextSpan(text: '$name  ', style: s.marke.copyWith(fontSize: d * 0.86, color: f.akzentHell)),
                            TextSpan(text: text),
                          ],
                        ),
                        maxLines: was.length > 1 ? math.max(1, widget.zeilen ~/ 2) : widget.zeilen,
                        overflow: TextOverflow.ellipsis,
                        style: s.text.copyWith(fontSize: d, height: 1.32, color: Color.lerp(f.papierLeise, f.papier, klar)),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Die Skala, wenn man die Welle erst suchen muss.
class Wellensucher extends StatelessWidget {
  const Wellensucher({super.key, required this.fahrt});
  final Fahrt fahrt;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    return ListenableBuilder(
      listenable: fahrt,
      builder: (context, _) => Row(
        children: [
          Text(l.peil_welle, style: s.marke.copyWith(fontSize: 15)),
          Expanded(
            child: MQuerRegler(
              child: Slider(
                min: Fahrt.skalaVon,
                max: Fahrt.skalaBis,
                divisions: ((Fahrt.skalaBis - Fahrt.skalaVon) / 2).round(),
                value: fahrt.welle!,
                semanticFormatterCallback: (w) => '${w.round()} kHz',
                onChanged: fahrt.stelleWelle,
              ),
            ),
          ),
          SizedBox(width: 74, child: Text('${fahrt.welle!.round()} kHz', textAlign: TextAlign.end, style: s.marke.copyWith(fontSize: 15))),
        ],
      ),
    );
  }
}
