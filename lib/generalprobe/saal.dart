import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../zeitung/papier.dart' show Druckstrich, zeitungspapier;
import 'maeuse.dart';
import 'vorrat.dart';

/// Wer auf einem Platz sitzt. Ohne [klatscht] schläft die Maus, [leer] ist nur der Sitz.
typedef _Gast = ({int fell, Mausding? hat, bool klatscht, bool leer});

/// Schlägt eine Weile den Takt und bleibt dann stehen, damit nichts ewig läuft.
class _Takt extends StatefulWidget {
  const _Takt({required this.schlag, required this.bis, required this.builder});
  final Duration schlag;
  final int bis;
  final Widget Function(BuildContext context, int takt) builder;

  @override
  State<_Takt> createState() => _TaktState();
}

class _TaktState extends State<_Takt> {
  int _n = 0;
  Timer? _uhr;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_uhr != null) return;
    if (MediaQuery.disableAnimationsOf(context)) _n = widget.bis;
    _uhr = Timer.periodic(widget.schlag, (u) {
      if (_n >= widget.bis) return u.cancel();
      setState(() => _n++);
    });
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _n);
}

/// Zehn Mäuse nach einer Nummer. Erst schlafen alle, dann wacht eine nach der anderen auf und klatscht.
class Mausreihe extends StatelessWidget {
  const Mausreihe({super.key, required this.klatschen, required this.saat, this.stamm = const []});
  final int klatschen, saat;

  /// Woran man die Stammgäste erkennt, die schon kommen. Zwei davon sitzen dabei.
  final List<Mausding> stamm;

  static const plaetze = 10, _schlag = Duration(milliseconds: 110), _ruhe = 5, _takte = 46;

  @override
  Widget build(BuildContext context) {
    final w = RngRandom(Rng(saat ^ 0x4d61)), wach = [for (var i = 0; i < plaetze; i++) i]..shuffle(w), wo = [for (var i = 0; i < plaetze; i++) i]..shuffle(w), wer = [...stamm]..shuffle(w);
    final felle = [for (var i = 0; i < plaetze; i++) w.nextInt(5)], hat = {for (final (i, h) in wer.take(2).indexed) wo[i]: h};
    return Semantics(
      image: true,
      label: beifallswort(L.of(context), klatschen),
      child: LayoutBuilder(
        builder: (context, box) {
          final eine = box.maxWidth >= 560, b = math.min(box.maxWidth, eine ? 760.0 : 400.0), spalten = eine ? plaetze : plaetze ~/ 2, sitz = b / spalten;
          return Center(
            child: _Takt(
              schlag: _schlag,
              bis: _takte,
              builder: (context, n) => CustomPaint(
                size: Size(b, sitz * (eine ? 1.34 : 2.56)),
                painter: _Reihenmaler([
                  for (var i = 0; i < plaetze; i++) (fell: felle[i], hat: hat[i], klatscht: wach.indexOf(i) < math.min(klatschen, n >= _takte ? plaetze : n - _ruhe), leer: false),
                ], spalten: spalten, takt: n),
              ),
            ),
          );
        },
      ),
    );
  }
}

String beifallswort(L l, int n) => n >= Mausreihe.plaetze ? l.probe_klatschen_alle : l.probe_klatschen(n);

class _Reihenmaler extends CustomPainter {
  const _Reihenmaler(this.gaeste, {required this.spalten, required this.takt});
  final List<_Gast> gaeste;
  final int spalten, takt;

  @override
  void paint(Canvas c, Size s) {
    final sitz = s.width / spalten;
    for (final (i, g) in gaeste.indexed) {
      final m = Offset((i % spalten + 0.5) * sitz, sitz * (1.3 + (i ~/ spalten) * 1.24));
      maleSitz(c, m, sitz * 0.94, licht: g.klatscht ? 1 : 0.6);
      maleMaus(c, m - Offset(0, sitz * 0.02), sitz * 0.88, fell: g.fell, hat: g.hat, klatscht: (takt + i).isEven ? 1 : 0.1, schlaeft: !g.klatscht);
    }
  }

  @override
  bool shouldRepaint(_Reihenmaler alt) => alt.takt != takt || alt.spalten != spalten || alt.gaeste.length != gaeste.length;
}

/// Der ganze Saal von der Bühne aus: sechs Reihen zu zehn Plätzen, vorn die Stammgäste.
class Saalbild extends StatelessWidget {
  const Saalbild({super.key, required this.maeuse, required this.saat, this.stamm = const [], this.klatschen = true});
  final int maeuse, saat;
  final List<Mausding> stamm;

  /// Eine Weile klatschen, dann stehen.
  final bool klatschen;

  static const reihen = 6, jeReihe = 10, plaetze = reihen * jeReihe;
  static const verhaeltnis = 1.52;

  List<_Gast> _besetzung() {
    final w = RngRandom(Rng(saat ^ 0x5361)), vorn = [for (var i = plaetze - 1; i >= plaetze - jeReihe; i--) i]..shuffle(w);
    final hat = {for (final (i, h) in stamm.reversed.take(jeReihe).indexed) vorn[i]: h};
    // Die Stammgäste wachen als Erste auf.
    final rest = [for (var i = 0; i < plaetze; i++) if (!hat.containsKey(i)) i]..shuffle(w), wach = {...hat.keys, ...rest}.take(maeuse).toSet();
    return [for (var i = 0; i < plaetze; i++) (fell: w.nextInt(5), hat: hat[i], klatscht: wach.contains(i), leer: !wach.contains(i) && !hat.containsKey(i) && w.nextInt(3) > 0)];
  }

  @override
  Widget build(BuildContext context) {
    final gaeste = _besetzung();
    Widget bild(int phase) => AlsBild(child: SizedBox.expand(child: CustomPaint(painter: _Saalmaler(gaeste, phase))));
    return AspectRatio(
      aspectRatio: verhaeltnis,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(MMass.r6),
        // Zwei fertige Bilder im Wechsel, mehr braucht es nicht für sechzig Paar Pfoten.
        child: klatschen && maeuse > 0 ? _Takt(schlag: const Duration(milliseconds: 170), bis: 36, builder: (_, n) => IndexedStack(sizing: StackFit.expand, index: n % 2, children: [bild(0), bild(1)])) : bild(0),
      ),
    );
  }
}

class _Saalmaler extends CustomPainter {
  const _Saalmaler(this.gaeste, this.phase);
  final List<_Gast> gaeste;
  final int phase;

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c
      ..drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), const [Color(0xFF1C0B1B), Color(0xFF3B1530), Color(0xFF5A1F3C)], const [0, 0.45, 1]))
      // Der Rang mit goldener Kante.
      ..drawPath(
        Path()
          ..moveTo(0, h * 0.13)
          ..quadraticBezierTo(w / 2, h * 0.075, w, h * 0.13)
          ..lineTo(w, h * 0.2)
          ..quadraticBezierTo(w / 2, h * 0.145, 0, h * 0.2)
          ..close(),
        Paint()..color = const Color(0xFF6B2140),
      );
    for (final (y, b) in [(0.13, 0.008), (0.2, 0.005)]) {
      c.drawPath(
        Path()
          ..moveTo(0, h * y)
          ..quadraticBezierTo(w / 2, h * (y - 0.055), w, h * y),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * b
          ..color = const Color(0xFFC08A2B),
      );
    }
    for (final x in const [0.12, 0.31, 0.5, 0.69, 0.88]) {
      final m = Offset(w * x, h * (0.165 - 0.05 * (1 - math.pow((x - 0.5) * 2, 2))) );
      c
        ..drawCircle(m, w * 0.06, Paint()..shader = ui.Gradient.radial(m, w * 0.06, const [Color(0x66FFD98A), Color(0x00FFD98A)]))
        ..drawCircle(m, w * 0.009, Paint()..color = const Color(0xFFFFE9B8));
    }
    var y = h * 0.305;
    for (var r = 0; r < Saalbild.reihen; r++) {
      final sitz = w * (0.07 + 0.0305 * r / (Saalbild.reihen - 1)), links = w / 2 - sitz * (Saalbild.jeReihe - 1) / 2;
      for (var i = 0; i < Saalbild.jeReihe; i++) {
        // Die Reihen sind leicht gebogen.
        final m = Offset(links + i * sitz, y - sitz * 0.16 * (1 - math.pow((i - 4.5) / 4.5, 2))), g = gaeste[r * Saalbild.jeReihe + i];
        maleSitz(c, m, sitz * 0.95, licht: 0.35 + 0.65 * r / (Saalbild.reihen - 1));
        if (g.leer) continue;
        maleMaus(c, m, sitz * 0.9, fell: g.fell, hat: g.hat, klatscht: (phase + i + r).isEven ? 1 : 0.1, schlaeft: !g.klatscht);
      }
      y += sitz * 1.115;
    }
    // Das Licht der Bühne fällt von vorn in den Saal.
    c.drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.linear(Offset(0, h), Offset(0, h * 0.2), const [Color(0x40FFD27A), Color(0x00FFD27A)]));
  }

  @override
  bool shouldRepaint(_Saalmaler alt) => alt.phase != phase || !identical(alt.gaeste, gaeste);
}

/// Ein Stammgast in seinem Sitz. Solange er noch nicht kommt, hängt dort nur ein Schild.
class Stammplatz extends StatelessWidget {
  const Stammplatz(this.gast, {super.key, required this.bekannt, this.breite = 92});
  final Stammgast gast;
  final bool bekannt;
  final double breite;

  @override
  Widget build(BuildContext context) => AlsBild(child: CustomPaint(size: Size(breite, breite * 1.36), painter: _Platzmaler(gast.hat, bekannt)));
}

class _Platzmaler extends CustomPainter {
  const _Platzmaler(this.hat, this.bekannt);
  final Mausding hat;
  final bool bekannt;

  @override
  void paint(Canvas c, Size s) {
    final m = Offset(s.width / 2, s.height * 0.985);
    maleSitz(c, m, s.width * 0.98, licht: bekannt ? 1 : 0.5);
    if (bekannt) return maleMaus(c, m, s.width * 0.93, hat: hat);
    final b = s.width, wort = TextPainter(
      text: TextSpan(text: '?', style: MRohSchrift.titel.copyWith(fontSize: b * 0.3, height: 1, color: MDruck.tinte)),
      textDirection: TextDirection.ltr,
    )..layout();
    c
      ..save()
      ..translate(m.dx, m.dy - b * 0.4)
      ..rotate(hat.index.isEven ? 0.07 : -0.06)
      ..drawLine(Offset(-b * 0.13, -b * 0.17), Offset(0, -b * 0.4), Paint()..color = const Color(0xFFD9CDBB)..strokeWidth = b * 0.015)
      ..drawLine(Offset(b * 0.13, -b * 0.17), Offset(0, -b * 0.4), Paint()..color = const Color(0xFFD9CDBB)..strokeWidth = b * 0.015)
      ..drawRect(Rect.fromCenter(center: Offset(b * 0.01, b * 0.02), width: b * 0.44, height: b * 0.37), Paint()..color = const Color(0x66000000))
      ..drawRect(Rect.fromCenter(center: Offset.zero, width: b * 0.44, height: b * 0.37), Paint()..color = MDruck.karteikarte);
    wort.paint(c, Offset(-wort.width / 2, -wort.height / 2));
    c.restore();
    wort.dispose();
  }

  @override
  bool shouldRepaint(_Platzmaler alt) => alt.hat != hat || alt.bekannt != bekannt;
}

/// Der Ausschnitt aus dem Käseblatt. Eine Ecke fehlt, daran hat jemand geknabbert.
class Kaeseblatt extends StatelessWidget {
  const Kaeseblatt({super.key, required this.vorrat, required this.kritik, required this.stand});
  final Probenvorrat vorrat;
  final Kritik kritik;

  /// „47 von 60 Mäusen“, steht als Zahl des Abends unter der Überschrift.
  final String stand;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), text = MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17, height: 1.32, color: MDruck.tinte), leise = MDruckSchrift.leise.copyWith(fontSize: breit ? 16 : 14.5, height: 1.2, color: MDruck.tinteLeiseKlar);
    return Transform.rotate(
      angle: -0.009,
      child: AlsBild(
        rand: 14,
        child: PhysicalShape(
          clipper: const _Angeknabbert(),
          color: zeitungspapier,
          elevation: 6,
          child: Padding(
            padding: EdgeInsets.fromLTRB(breit ? 24 : 18, 14, breit ? 24 : 18, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 34),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(vorrat.blatt, style: TextStyle(fontFamily: MSchriftFamilie.aktentitel('schlosskeller'), fontSize: breit ? 42 : 35, height: 1.05, color: MDruck.tinte))),
                ),
                Padding(padding: const EdgeInsets.only(right: 34, top: 2), child: Text(vorrat.unter, textAlign: TextAlign.center, style: leise)),
                const Druckstrich(doppelt: true, luft: 8),
                Text(kritik.titel, textAlign: TextAlign.center, style: MRohSchrift.titel.copyWith(fontSize: breit ? 34 : 27, height: 1.08, color: MDruck.tinte)),
                Padding(padding: const EdgeInsets.only(top: 6, bottom: 8), child: Text(stand, textAlign: TextAlign.center, style: text.copyWith(fontWeight: FontWeight.w700, color: MDruck.rot))),
                Text(kritik.saetze.join(' '), style: text),
                const SizedBox(height: 10),
                Text(vorrat.kritiker, textAlign: TextAlign.end, style: leise.copyWith(fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Angeknabbert extends CustomClipper<Path> {
  const _Angeknabbert();

  @override
  Path getClip(Size s) {
    final w = s.width;
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(w - 52, 0);
    // Fünf kleine Bisse über die Ecke.
    var von = Offset(w - 52, 0);
    for (final bis in [Offset(w - 45, 13), Offset(w - 32, 17), Offset(w - 24, 29), Offset(w - 11, 33), Offset(w, 48)]) {
      p.arcToPoint(bis, radius: const Radius.circular(8.2), clockwise: false);
      von = bis;
    }
    p
      ..lineTo(von.dx, s.height)
      ..lineTo(0, s.height)
      ..close();
    return p;
  }

  @override
  bool shouldReclip(_Angeknabbert alt) => false;
}
