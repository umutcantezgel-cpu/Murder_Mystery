import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../../ui/haptics.dart';
import '../torte.dart';

/// Tausendstel, wie man sie als Prozent schreibt.
String prozent(L l, int tausendstel) {
  final s = (tausendstel / 10).toStringAsFixed(1);
  return l.localeName.startsWith('de') ? s.replaceAll('.', ',') : s;
}

/// „48,2 zu 51,8“, das kleinere Stück zuerst.
String teilung(L l, int antwort) => switch (Torte.anteil(antwort)) { final a => l.bunt_teilen_wert(prozent(l, math.min(a, 1000 - a)), prozent(l, math.max(a, 1000 - a))) };

/// Eine schiefe Torte, ein Schnitt: Wer trifft die Mitte?
class Tortenschnitt extends StatefulWidget {
  const Tortenschnitt({super.key, required this.torte, required this.onAntwort, required this.fertig});
  final Torte torte;
  final ValueChanged<int> onAntwort;
  final bool fertig;

  @override
  State<Tortenschnitt> createState() => TortenschnittState();
}

class TortenschnittState extends State<Tortenschnitt> with SingleTickerProviderStateMixin {
  late final _zug = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));
  late final ui.Picture _bild = malTorte(widget.torte);
  final _fokus = FocusNode(debugLabel: 'Torte');

  /// Wo der Finger angesetzt hat und wo er gerade ist, auf dem Teller gemessen.
  Punkt? _von, _bis;

  /// Der Schnitt mit den Tasten, solange er noch wandert, und der, der gilt.
  Schnitt? _probe, _fertig;
  int? _antwort;
  bool _daneben = false;

  @override
  void dispose() {
    _zug.dispose();
    _fokus.dispose();
    _bild.dispose();
    super.dispose();
  }

  bool get _frei => _antwort == null && !widget.fertig;

  /// Schneidet. Was die Torte verfehlt, zählt nicht.
  void schneide(Schnitt? s) {
    if (!_frei) return;
    if (s == null || !widget.torte.trifft(s)) {
      setState(() {
        _von = _bis = null;
        _daneben = s != null;
      });
      return;
    }
    setState(() {
      _fertig = s;
      _antwort = widget.torte.packe(s);
      _von = _bis = _probe = null;
      _daneben = false;
    });
    Klang.instanz
      ..spiele('bunt_torte')
      ..spiele(Torte.daneben(_antwort!) <= 20 ? 'erfolg' : 'butler_torte', laut: 0.7, nach: const Duration(milliseconds: 1050));
    Haptics.medium();
    if (MediaQuery.disableAnimationsOf(context)) {
      _zug.value = 1;
      widget.onAntwort(_antwort!);
    } else {
      unawaited(_zug.forward().whenComplete(() {
        if (mounted) widget.onAntwort(_antwort!);
      }));
    }
  }

  KeyEventResult _taste(FocusNode node, KeyEvent e) {
    if (!_frei || e is KeyUpEvent || !node.hasPrimaryFocus) return KeyEventResult.ignored;
    final s = _probe ?? (winkel: 0.0, stelle: 0.0);
    Schnitt? neu;
    switch (e.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        neu = (winkel: s.winkel, stelle: math.max(-0.8, s.stelle - 0.02));
      case LogicalKeyboardKey.arrowRight:
        neu = (winkel: s.winkel, stelle: math.min(0.8, s.stelle + 0.02));
      case LogicalKeyboardKey.arrowUp:
        neu = (winkel: math.max(-math.pi / 2, s.winkel - math.pi / 60), stelle: s.stelle);
      case LogicalKeyboardKey.arrowDown:
        neu = (winkel: math.min(math.pi / 2, s.winkel + math.pi / 60), stelle: s.stelle);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter || LogicalKeyboardKey.space when e is KeyDownEvent:
        if (_probe == null) {
          neu = s;
        } else {
          schneide(_probe);
          return KeyEventResult.handled;
        }
      default:
        return KeyEventResult.ignored;
    }
    setState(() => _probe = neu);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    return LayoutBuilder(
      builder: (context, box) {
        const unten = 58.0;
        final d = math.max(170.0, math.min(math.min(box.maxWidth, 560.0), box.maxHeight - unten));
        Punkt punkt(Offset o) => (x: o.dx / d * 2 * _rahmen - _rahmen, y: o.dy / d * 2 * _rahmen - _rahmen);
        final linie = switch ((_von, _bis)) { (final a?, final b?) => Torte.durch(a, b), _ => _probe };
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(
                focusNode: _fokus,
                autofocus: true,
                canRequestFocus: _frei,
                onKeyEvent: _taste,
                child: Semantics(
                  key: const ValueKey('teilen-torte'),
                  label: l.bunt_teilen_torte,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanDown: _frei ? (e) => setState(() => _von = punkt(e.localPosition)) : null,
                    onPanUpdate: _frei ? (e) => setState(() => _bis = punkt(e.localPosition)) : null,
                    onPanEnd: _frei ? (_) => schneide(switch ((_von, _bis)) { (final a?, final b?) => Torte.durch(a, b), _ => null }) : null,
                    onPanCancel: _frei ? () => setState(() => _von = _bis = null) : null,
                    child: SizedBox.square(
                      dimension: d,
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_zug, _fokus]),
                        builder: (context, _) => CustomPaint(
                          painter: _Tellermaler(widget.torte, _bild, probe: linie, schnitt: _fertig, zug: _zug.value, tasten: _probe != null, worte: _antwort == null ? null : (prozent(l, Torte.anteil(_antwort!)), prozent(l, 1000 - Torte.anteil(_antwort!)))),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: unten,
                child: Center(
                  child: AnimatedBuilder(
                    animation: _zug,
                    builder: (context, _) => Text(
                      _antwort != null
                          ? _zug.value < 0.74 ? '' : switch (Torte.daneben(_antwort!)) { 0 => l.bunt_teilen_genau, <= 15 => l.bunt_teilen_gut, <= 60 => l.bunt_teilen_geht, _ => l.bunt_teilen_streit }
                          : _daneben
                          ? l.bunt_teilen_daneben
                          : widget.fertig
                          ? ''
                          : _probe != null
                          ? (Eingabe.pad.value ? l.bunt_teilen_pad : l.bunt_teilen_tasten)
                          : l.bunt_teilen_zieh,
                      key: const ValueKey('teilen-wort'),
                      textAlign: TextAlign.center,
                      style: s.ueberschrift.copyWith(fontSize: breit ? 27 : 21, height: 1.1, color: MFarben.von(context).akzentHell),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Alle Schnitte auf einer Torte, die besten zuletzt, damit sie oben liegen.
class Schnittbild extends StatelessWidget {
  const Schnittbild({super.key, required this.torte, required this.schnitte});
  final Torte torte;
  final List<(Color, int)> schnitte;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Center(
      child: SizedBox.square(dimension: math.min(box.maxWidth, box.maxHeight.isFinite ? box.maxHeight : 340), child: AlsBild(child: CustomPaint(painter: _Allemaler(torte, schnitte)))),
    ),
  );
}

/// So weit reicht das Bild über den Teller hinaus.
const _rahmen = 1.06;

/// Wann das Messer durch ist und wann die Hälften auseinandergehen, so wie es in „bunt_torte“ klingt.
const _durch = 0.47, _auf = 0.59;

const _guesse = [
  // Oben, Schatten auf dem Guss, Seite.
  (Color(0xFFF6A6BC), Color(0xFFDE7796), Color(0xFFF3D9A6)),
  (Color(0xFFA9DCC3), Color(0xFF6FB695), Color(0xFFF1D7A2)),
  (Color(0xFF7A4630), Color(0xFF55301F), Color(0xFFC98D58)),
  (Color(0xFFFBE08A), Color(0xFFE5B94E), Color(0xFFF7E5BE)),
  (Color(0xFFC9B4E8), Color(0xFF9B82C6), Color(0xFFEFD6A8)),
  (Color(0xFFFFF4E2), Color(0xFFE3CDA9), Color(0xFFB9774A)),
];
const _streuselfarben = [Color(0xFFE2483D), Color(0xFF3F8FD2), Color(0xFFFFC83D), Color(0xFF4BAA5E), Color(0xFFFFFFFF)];

Path _pfad(List<Punkt> p) => Path()..addPolygon([for (final e in p) Offset(e.x, e.y)], true);

/// Die Torte samt Belag, aber ohne Teller. Einmal gemalt, liegt sie danach in zwei Hälften auf dem Bild.
ui.Picture malTorte(Torte t) {
  final r = ui.PictureRecorder(), c = Canvas(r), form = _pfad(t.rand);
  final (oben, tief, seite) = _guesse[t.guss];
  const hoch = 0.11;
  c
    ..drawPath(form.shift(const Offset(0.03, hoch + 0.045)), Paint()..color = const Color(0x1E5A3A20))
    ..drawPath(form.shift(const Offset(0.015, hoch + 0.02)), Paint()..color = const Color(0x305A3A20));
  for (var i = 7; i > 0; i--) {
    c.drawPath(form.shift(Offset(0, hoch * i / 7)), Paint()..color = i > 5 ? Color.lerp(seite, Colors.black, 0.28)! : (i == 4 ? Color.lerp(oben, Colors.white, 0.35)! : Color.lerp(seite, Colors.black, 0.1)!));
  }
  c
    ..drawPath(form, Paint()..color = oben)
    ..save()
    ..clipPath(form)
    ..drawPath(form, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = tief.withValues(alpha: 0.35))
    ..drawRect(const Rect.fromLTRB(-1.2, -1.2, 1.2, 1.2), Paint()..shader = ui.Gradient.linear(const Offset(-0.7, -0.9), const Offset(0.6, 0.9), const [Color(0x55FFFFFF), Color(0x00FFFFFF), Color(0x22000000)], const [0, 0.45, 1]))
    ..restore();
  for (final s in t.streusel) {
    final v = Offset(math.cos(s.dreh), math.sin(s.dreh)) * 0.024, m = Offset(s.wo.x, s.wo.y);
    c
      ..drawLine(m - v + const Offset(0.006, 0.01), m + v + const Offset(0.006, 0.01), Paint()..color = const Color(0x44000000)..strokeWidth = 0.02..strokeCap = StrokeCap.round)
      ..drawLine(m - v, m + v, Paint()..color = _streuselfarben[s.farbe]..strokeWidth = 0.02..strokeCap = StrokeCap.round);
  }
  // Sahnetupfen am Rand entlang, alle gleich weit auseinander.
  final sahne = t.guss == 5 ? const Color(0xFFF6A6BC) : const Color(0xFFFFFAF0);
  for (final m in form.computeMetrics()) {
    final n = (m.length / 0.15).round();
    for (var i = 0; i < n; i++) {
      final ort = m.getTangentForOffset(m.length * i / n);
      if (ort == null) continue;
      final quer = Offset(-ort.vector.dy, ort.vector.dx) * 0.06, a = ort.position + quer, b = ort.position - quer, p = t.drin((x: a.dx, y: a.dy)) ? a : b;
      c
        ..drawCircle(p + const Offset(0.012, 0.024), 0.06, Paint()..color = const Color(0x3A000000))
        ..drawCircle(p, 0.06, Paint()..color = Color.lerp(sahne, Colors.black, 0.08)!)
        ..drawCircle(p + const Offset(-0.008, -0.012), 0.046, Paint()..color = sahne)
        ..drawCircle(p + const Offset(-0.014, -0.022), 0.018, Paint()..color = Colors.white);
    }
  }
  for (final k in t.kirschen) {
    final p = Offset(k.x, k.y);
    c
      ..drawOval(Rect.fromCenter(center: p + const Offset(0.02, 0.05), width: 0.17, height: 0.12), Paint()..color = const Color(0x44000000))
      ..drawPath(Path()..moveTo(p.dx, p.dy - 0.05)..quadraticBezierTo(p.dx + 0.02, p.dy - 0.14, p.dx + 0.09, p.dy - 0.17), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.014..strokeCap = StrokeCap.round..color = const Color(0xFF4F7A3A))
      ..drawCircle(p, 0.075, Paint()..shader = ui.Gradient.radial(p + const Offset(-0.025, -0.03), 0.1, const [Color(0xFFFF6B5E), Color(0xFFC4202B), Color(0xFF7D0F1B)], const [0, 0.55, 1]))
      ..drawCircle(p + const Offset(-0.028, -0.03), 0.015, Paint()..color = const Color(0xDDFFFFFF));
  }
  return r.endRecording();
}

void _teller(Canvas c) {
  c
    ..drawOval(const Rect.fromLTRB(-1.0, -0.94, 1.0, 1.06), Paint()..color = const Color(0x66000000))
    ..drawCircle(Offset.zero, 1, Paint()..shader = ui.Gradient.linear(const Offset(-0.7, -0.7), const Offset(0.7, 0.8), const [Color(0xFFFFFFFF), Color(0xFFD9D2C6)]))
    ..drawCircle(Offset.zero, 0.965, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.014..color = const Color(0xFFD9A441));
  // Das Spitzendeckchen darunter.
  const n = 28;
  for (var i = 0; i < n; i++) {
    final w = i * 2 * math.pi / n, m = Offset(math.cos(w), math.sin(w));
    c
      ..drawCircle(m * 0.86, 0.082, Paint()..color = const Color(0xFFF7F3EA))
      ..drawCircle(m * 0.875, 0.026, Paint()..color = const Color(0xFFDDD5C6));
  }
  c.drawCircle(Offset.zero, 0.87, Paint()..color = const Color(0xFFF7F3EA));
}

/// Die Halbebene auf einer Seite des Schnitts, groß genug für den ganzen Teller.
Path _haelfte(Schnitt s, {required bool erste}) {
  final n = Offset(math.cos(s.winkel), math.sin(s.winkel)), quer = Offset(-n.dy, n.dx), m = n * s.stelle, v = erste ? 3.0 : -3.0;
  return Path()..addPolygon([m + quer * 3, m - quer * 3, m - quer * 3 + n * v, m + quer * 3 + n * v], true);
}

(Offset, Offset) _enden(Schnitt s, [double weit = 1]) {
  final n = Offset(math.cos(s.winkel), math.sin(s.winkel)), quer = Offset(-n.dy, n.dx), h = math.sqrt(math.max(0, weit * weit - s.stelle * s.stelle));
  return (n * s.stelle + quer * h, n * s.stelle - quer * h);
}

class _Tellermaler extends CustomPainter {
  const _Tellermaler(this.torte, this.bild, {required this.probe, required this.schnitt, required this.zug, required this.tasten, required this.worte});
  final Torte torte;
  final ui.Picture bild;
  final Schnitt? probe, schnitt;
  final double zug;
  final bool tasten;
  final (String, String)? worte;

  @override
  void paint(Canvas c, Size s) {
    final k = s.width / 2 / _rahmen;
    c
      ..save()
      ..translate(s.width / 2, s.height / 2)
      ..scale(k);
    _teller(c);
    if (schnitt case final x?) {
      final auf = Curves.easeOutBack.transform(((zug - _auf) / 0.3).clamp(0, 1)), n = Offset(math.cos(x.winkel), math.sin(x.winkel));
      for (final erste in [true, false]) {
        c
          ..save()
          ..translate(n.dx * (erste ? 0.055 : -0.055) * auf, n.dy * (erste ? 0.055 : -0.055) * auf)
          ..clipPath(_haelfte(x, erste: erste))
          ..drawPicture(bild);
        // Am Schnitt sieht man hinein.
        final (a, b) = _enden(x, 1.2);
        c
          ..clipPath(_pfad(torte.rand))
          ..drawLine(a, b, Paint()..color = Color.lerp(_guesse[torte.guss].$3, Colors.black, 0.18)!..strokeWidth = 0.05 * auf)
          ..restore();
      }
      if (zug < 0.54) {
        final (a, b) = _enden(x, 1.05);
        final t = (zug / _durch).clamp(0.0, 1.0);
        c.drawLine(Offset.lerp(a, b, math.max(0, t - 0.45))!, Offset.lerp(a, b, t)!, Paint()..color = Colors.white..strokeWidth = 0.03..strokeCap = StrokeCap.round);
      }
    } else {
      c.drawPicture(bild);
      if (probe case final x?) {
        final (a, b) = _enden(x, 1.04);
        final l = (b - a).distance, v = l == 0 ? Offset.zero : (b - a) / l;
        for (var i = 0.0; i < l; i += 0.09) {
          final p = a + v * i, q = a + v * math.min(l, i + 0.05);
          c
            ..drawLine(p + const Offset(0.008, 0.012), q + const Offset(0.008, 0.012), Paint()..color = const Color(0x88000000)..strokeWidth = 0.024..strokeCap = StrokeCap.round)
            ..drawLine(p, q, Paint()..color = tasten ? const Color(0xFFFFD54A) : Colors.white..strokeWidth = 0.02..strokeCap = StrokeCap.round);
        }
      }
    }
    c.restore();
    if ((schnitt, worte) case (final x?, (final eins, final zwei)) when zug > 0.74) {
      final deck = ((zug - 0.74) / 0.15).clamp(0.0, 1.0);
      for (final (erste, wort) in [(true, eins), (false, zwei)]) {
        final m = Torte.schwerpunkt(torte.stueck(x, erste: erste)), n = Offset(math.cos(x.winkel), math.sin(x.winkel)) * (erste ? 0.1 : -0.1);
        _schild(c, s.center(Offset.zero) + (Offset(m.x, m.y) + n) * k, '$wort %', s.width * 0.062, deck);
      }
    }
  }

  static void _schild(Canvas c, Offset m, String text, double g, double deck) {
    final t = TextPainter(text: TextSpan(text: text, style: MRohSchrift.titel.copyWith(fontSize: g, height: 1, color: Colors.white.withValues(alpha: deck))), textDirection: TextDirection.ltr)..layout();
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: t.width + g * 0.8, height: g * 1.6), Radius.circular(g * 0.3)), Paint()..color = const Color(0xFF241318).withValues(alpha: 0.88 * deck));
    t
      ..paint(c, m - Offset(t.width / 2, t.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(_Tellermaler alt) => alt.probe != probe || alt.schnitt != schnitt || alt.zug != zug || alt.torte != torte || alt.worte != worte;
}

class _Allemaler extends CustomPainter {
  const _Allemaler(this.torte, this.schnitte);
  final Torte torte;
  final List<(Color, int)> schnitte;

  @override
  void paint(Canvas c, Size s) {
    c
      ..translate(s.width / 2, s.height / 2)
      ..scale(s.width / 2 / _rahmen);
    _teller(c);
    final bild = malTorte(torte);
    c.drawPicture(bild);
    bild.dispose();
    for (final (farbe, x) in schnitte) {
      final (a, b) = _enden(Torte.schnitt(x), 0.98);
      c
        ..drawLine(a + const Offset(0.01, 0.016), b + const Offset(0.01, 0.016), Paint()..color = const Color(0x77000000)..strokeWidth = 0.036..strokeCap = StrokeCap.round)
        ..drawLine(a, b, Paint()..color = Colors.white..strokeWidth = 0.036..strokeCap = StrokeCap.round)
        ..drawLine(a, b, Paint()..color = farbe..strokeWidth = 0.024..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_Allemaler alt) => alt.torte != torte || alt.schnitte != schnitte;
}
