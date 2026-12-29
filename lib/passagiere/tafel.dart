import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import '../unruh/bild/holz.dart';
import 'abend.dart';
import 'aussage.dart';
import 'reise.dart';
import 'zeichen.dart';

/// Farben im Speisesaal.
abstract final class Saal {
  static const teppich = Color(0xFF0E4A54), teppichTief = Color(0xFF062A33), gold = Color(0xFFE2B95F), tuch = Color(0xFFF6EEDC), tuchTief = Color(0xFFD9CBAC);
  static const mit = Color(0xFF2F9E77), ohne = Color(0xFFD2492F), offen = Color(0xFFE2B95F), tinte = Color(0xFF14252B);
  static const stuhlHell = Color(0xFFE8C48C), stuhlDunkel = Color(0xFF4A2B1A);
}

/// Wo am runden Tisch wer sitzt. Platz null ist oben rechts von der Mitte, dann geht es im Uhrzeigersinn.
class Tafelmass {
  Tafelmass(this.flaeche, this.n) {
    final w = flaeche.width, h = flaeche.height;
    // Erst schätzen, wie groß die Bilder werden, dann den Tisch dazwischen ausmessen.
    var g = math.min(w, h) * 0.225;
    for (var i = 0; i < 4; i++) {
      final a = (w - g * 1.36) / 2, b = (h - g * 1.46) / 2, umfang = math.pi * (3 * (a + b) - math.sqrt((3 * a + b) * (a + 3 * b)));
      g = math.min(math.min(w, h) * 0.225, umfang / n * 0.74);
    }
    groesse = g.clamp(38.0, 128.0);
    mitte = Offset(w / 2, h / 2 - groesse * 0.12);
    halb = Size(math.min((w - groesse * 1.36) / 2, h * 0.62), (h - groesse * 1.46) / 2);
    _winkel = _gleichweit();
  }

  final Size flaeche;
  final int n;

  /// So breit ist das Bild einer Person.
  late final double groesse;
  late final Offset mitte;

  /// Halbmesser der Ellipse, auf der alle sitzen.
  late final Size halb;
  late final List<double> _winkel;

  Offset auf(double winkel, [double anteil = 1]) => mitte + Offset(math.cos(winkel) * halb.width, math.sin(winkel) * halb.height) * anteil;

  /// Auf einer Ellipse sitzen gleiche Winkel ungleich weit auseinander, darum wird am Rand entlang gemessen.
  List<double> _gleichweit() {
    const teile = 720;
    final weg = <double>[0];
    var vor = auf(-math.pi / 2);
    for (var i = 1; i <= teile; i++) {
      final p = auf(-math.pi / 2 + 2 * math.pi * i / teile);
      weg.add(weg.last + (p - vor).distance);
      vor = p;
    }
    return [
      for (var i = 0; i < n; i++)
        () {
          final soll = weg.last * (i + 0.5) / n, j = weg.indexWhere((x) => x >= soll);
          return -math.pi / 2 + 2 * math.pi * j / teile;
        }(),
    ];
  }

  double winkel(int platz) => _winkel[platz];
  Offset sitz(int platz) => auf(_winkel[platz]);

  /// Wo der Teller steht, auch der Anfang eines Fadens.
  Offset teller(int platz) => sitz(platz) + (mitte - sitz(platz)) * (groesse * 0.92 / (mitte - sitz(platz)).distance);

  /// Die Tischplatte.
  Rect get platte => Rect.fromCenter(center: mitte, width: (halb.width - groesse * 0.34) * 2, height: (halb.height - groesse * 0.34) * 2);
}

/// Der Speisesaal von oben: Teppich, Tisch, Stühle, Teller. Ändert sich an einem Abend nicht.
class Saalbild extends CustomPainter {
  const Saalbild({required this.n, this.wetter = Wetter.klar});
  final int n;
  final Wetter wetter;

  @override
  void paint(Canvas c, Size s) {
    final m = Tafelmass(s, n), g = m.groesse, alles = Offset.zero & s;
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(m.mitte, s.longestSide * 0.62, const [Color(0xFF17636D), Saal.teppich, Saal.teppichTief], const [0, 0.5, 1]));
    _teppich(c, s, m);
    for (var i = 0; i < n; i++) {
      _stuhl(c, m, i);
    }
    final p = m.platte;
    c
      ..drawOval(p.shift(Offset(0, g * 0.16)), Paint()..color = const Color(0x77000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, g * 0.14))
      ..drawOval(p, Paint()..shader = ui.Gradient.radial(p.center - Offset(0, p.height * 0.12), p.longestSide * 0.56, const [Color(0xFFFFFBF0), Saal.tuch, Saal.tuchTief], const [0, 0.72, 1]));
    final linie = Paint()..style = PaintingStyle.stroke;
    c
      ..drawOval(p.deflate(g * 0.05), linie..color = const Color(0x559C8455)..strokeWidth = 1.2)
      ..drawOval(p.deflate(g * 0.62), linie..color = Saal.gold.withValues(alpha: 0.6)..strokeWidth = g * 0.022)
      ..drawOval(p.deflate(g * 0.67), linie..color = Saal.gold.withValues(alpha: 0.35)..strokeWidth = g * 0.01);
    // Falten am Rand, wo das Tuch über die Kante fällt.
    for (var i = 0; i < n * 5; i++) {
      final w = 2 * math.pi * i / (n * 5), a = Offset(math.cos(w) * p.width / 2, math.sin(w) * p.height / 2);
      c.drawLine(p.center + a * 0.995, p.center + a * 0.955, linie..color = const Color(0x33806A3E)..strokeWidth = g * 0.018);
    }
    for (var i = 0; i < n; i++) {
      _gedeck(c, m, i);
    }
    if (wetter == Wetter.nebel) {
      c.drawRect(alles, Paint()..shader = ui.Gradient.radial(m.mitte, s.longestSide * 0.6, const [Color(0x00DDE8EA), Color(0x22DDE8EA), Color(0x88DDE8EA)], const [0, 0.55, 1]));
    }
  }

  /// Fächer wie auf den Teppichen großer Dampfer.
  void _teppich(Canvas c, Size s, Tafelmass m) {
    final r = m.groesse * 0.62, strich = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..color = const Color(0x30E2B95F);
    var reihe = 0;
    for (var y = 0.0; y < s.height + r; y += r * 0.5, reihe++) {
      for (var x = reihe.isOdd ? 0.0 : -r; x < s.width + r; x += r * 2) {
        for (final k in const [1.0, 0.66, 0.33]) {
          c.drawArc(Rect.fromCircle(center: Offset(x, y), radius: r * k), math.pi, math.pi, false, strich);
        }
      }
    }
  }

  void _stuhl(Canvas c, Tafelmass m, int i) {
    final p = m.sitz(i), g = m.groesse, nach = math.atan2(p.dy - m.mitte.dy, p.dx - m.mitte.dx), hell = i.isEven;
    c
      ..save()
      ..translate(p.dx, p.dy)
      ..rotate(nach);
    final lehne = Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: g * 0.6), -math.pi * 0.42, math.pi * 0.84);
    c
      ..drawPath(lehne.shift(Offset(g * 0.02, g * 0.05)), Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = g * 0.17..color = const Color(0x66000000))
      ..drawPath(lehne, Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = g * 0.15..color = hell ? Saal.stuhlHell : Saal.stuhlDunkel)
      ..drawPath(lehne, Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = g * 0.03..color = hell ? const Color(0x99FFFFFF) : const Color(0x55E8B070))
      ..restore();
  }

  void _gedeck(Canvas c, Tafelmass m, int i) {
    final p = m.teller(i), g = m.groesse, r = g * 0.24, nach = math.atan2(p.dy - m.mitte.dy, p.dx - m.mitte.dx);
    c
      ..drawCircle(p + Offset(0, r * 0.12), r, Paint()..color = const Color(0x33000000))
      ..drawCircle(p, r, Paint()..color = const Color(0xFFFFFFFF))
      ..drawCircle(p, r * 0.94, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.09..color = const Color(0xFF2C7F8C))
      ..drawCircle(p, r * 0.62, Paint()..color = const Color(0xFFF3EFE6))
      ..save()
      ..translate(p.dx, p.dy)
      ..rotate(nach);
    final silber = Paint()..color = const Color(0xFF9AA3A8)..strokeCap = StrokeCap.round..strokeWidth = math.max(1.2, r * 0.13);
    c
      ..drawLine(Offset(-r * 0.7, r * 1.3), Offset(r * 0.7, r * 1.3), silber)
      ..drawLine(Offset(-r * 0.7, -r * 1.3), Offset(r * 0.7, -r * 1.3), silber)
      ..restore();
  }

  @override
  bool shouldRepaint(Saalbild alt) => alt.n != n || alt.wetter != wetter;
}

/// Worum es in dem Satz geht, den man gerade liest: Fäden über das Tuch, eine Tischhälfte oder die hellen Stühle.
class _Faeden extends CustomPainter {
  const _Faeden({required this.n, required this.satz, required this.weg});
  final int n;
  final Aussage? satz;

  /// Wie weit die Fäden schon gezogen sind.
  final double weg;

  @override
  void paint(Canvas c, Size s) {
    final a = satz;
    if (a == null) return;
    final m = Tafelmass(s, n), g = m.groesse;
    if (a.art == Satzart.vergleich) {
      void faerbe(List<int> wer, Color farbe) {
        for (final p in wer) {
          c.drawCircle(m.teller(p), g * 0.34, Paint()..color = farbe.withValues(alpha: 0.55 * weg));
        }
      }

      // Rot heißt: hier sitzen mehr. Steht es gleich, sind es nur zwei verschiedene Hälften.
      faerbe(a.plaetze, a.zahl == 0 ? Saal.gold : (a.zahl < 0 ? Saal.mit : Saal.ohne));
      faerbe(a.gegen, a.zahl == 0 ? const Color(0xFF2C7F8C) : (a.zahl > 0 ? Saal.mit : Saal.ohne));
      return;
    }
    final von = m.teller(a.wer), farbe = switch (a.art) {
      Satzart.zahl || Satzart.falsche => a.zahl == 0 ? Saal.mit : (a.zahl == a.plaetze.length ? Saal.ohne : Saal.gold),
      Satzart.gleich => a.zahl == 1 ? Saal.mit : Saal.gold,
      _ => Saal.gold,
    };
    final strich = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = math.max(2.4, g * 0.05)..color = Color.lerp(farbe, Saal.tinte, 0.25)!;
    if (a.art == Satzart.richtung || a.art == Satzart.abstandRechts) {
      // Ein Pfeil um die Tischmitte, in die Richtung, in der gezählt wird.
      final oval = m.platte.deflate(g * 0.9), los = m.winkel(a.wer), seiten = a.art == Satzart.abstandRechts || a.zahl > 0 ? const [1] : (a.zahl < 0 ? const [-1] : const [1, -1]);
      for (final r in seiten) {
        c.drawArc(oval, los + r * 0.12, r * 1.7 * weg, false, strich);
        final spitze = los + r * (0.12 + 1.7 * weg), p = oval.center + Offset(math.cos(spitze) * oval.width / 2, math.sin(spitze) * oval.height / 2), t = math.atan2(math.cos(spitze) * oval.height * r, -math.sin(spitze) * oval.width * r);
        for (final w in const [2.5, -2.5]) {
          c.drawLine(p, p + Offset(math.cos(t + w), math.sin(t + w)) * g * 0.2, strich);
        }
      }
    }
    for (final p in a.betrifft(n)) {
      if (p == a.wer) continue;
      final hin = m.teller(p), bogen = Path()..moveTo(von.dx, von.dy);
      final knick = Offset.lerp(Offset.lerp(von, hin, 0.5), m.mitte, 0.45)!;
      bogen.quadraticBezierTo(knick.dx, knick.dy, hin.dx, hin.dy);
      for (final teil in bogen.computeMetrics()) {
        c.drawPath(teil.extractPath(0, teil.length * weg), strich);
      }
      c.drawCircle(hin, g * 0.34 * weg, Paint()..style = PaintingStyle.stroke..strokeWidth = strich.strokeWidth..color = strich.color);
    }
  }

  @override
  bool shouldRepaint(_Faeden alt) => alt.satz != satz || alt.weg != weg || alt.n != n;
}

/// Der Tisch zum Antippen.
class Tafel extends StatelessWidget {
  const Tafel({super.key, required this.abend, required this.wetter, required this.onTipp, this.mitte});
  final Abend abend;
  final Wetter wetter;
  final ValueChanged<int> onTipp;

  /// Was auf dem Tablett in der Mitte steht.
  final Widget? mitte;

  @override
  Widget build(BuildContext context) {
    final a = abend, n = a.n, wer = a.gewaehlt, saetze = wer == null ? const <Zusatz>[] : a.saetzeVon(wer), ruhig = MediaQuery.disableAnimationsOf(context), passt = a.passt();
    return LayoutBuilder(
      builder: (context, box) {
        final m = Tafelmass(box.biggest, n), g = m.groesse;
        final tisch = Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: AlsBild(child: CustomPaint(painter: Saalbild(n: n, wetter: wetter)))),
            if (wetter == Wetter.dunkel) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Schatten(a.gespraeche == null ? 0 : a.stand.gehoert.length / a.gespraeche!)))),
            Positioned.fill(
              child: TweenAnimationBuilder(
                key: ValueKey('faeden-$wer-${saetze.length}'),
                tween: Tween(begin: ruhig ? 1.0 : 0.0, end: 1.0),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOut,
                builder: (context, weg, _) => CustomPaint(painter: _Faeden(n: n, satz: saetze.lastOrNull?.satz, weg: weg)),
              ),
            ),
            if (mitte case final w?) Positioned.fromRect(rect: Rect.fromCenter(center: m.mitte, width: math.min(m.platte.width * 0.4, 190), height: math.min(m.platte.height * 0.36, 130)), child: Center(child: w)),
            for (var i = 0; i < n; i++)
              Positioned(
                left: m.sitz(i).dx - g * 0.66,
                top: m.sitz(i).dy - g * 0.5,
                width: g * 1.32,
                child: Platz(
                  key: ValueKey('platz-$i'),
                  abend: a,
                  platz: i,
                  groesse: g,
                  maske: wetter == Wetter.masken,
                  passt: [for (final e in passt.entries) if (e.key.satz.wer == i) e.value],
                  betroffen: saetze.isNotEmpty && saetze.last.satz.betrifft(n).contains(i),
                  // Oben nach außen, unten nach innen: So liegt kein Zeichen auf dem Namen daneben.
                  links: (m.sitz(i).dx >= m.mitte.dx) == (m.sitz(i).dy > m.mitte.dy + 1),
                  onTap: () => onTipp(i),
                ),
              ),
          ],
        );
        // Bei Sturm liegt das Schiff schief.
        return ClipRect(child: wetter == Wetter.sturm ? Transform.rotate(angle: -0.022, child: Transform.scale(scale: 1.03, child: tisch)) : tisch);
      },
    );
  }
}

class _Schatten extends CustomPainter {
  const _Schatten(this.anteil);
  final double anteil;
  @override
  void paint(Canvas c, Size s) => c.drawRect(
    Offset.zero & s,
    Paint()..shader = ui.Gradient.radial(s.center(Offset.zero), s.longestSide * 0.6, [Color.fromRGBO(2, 10, 14, 0.1 + 0.3 * anteil), Color.fromRGBO(2, 10, 14, 0.45 + 0.35 * anteil), Color.fromRGBO(2, 10, 14, 0.75 + 0.2 * anteil)], const [0, 0.5, 1]),
  );
  @override
  bool shouldRepaint(_Schatten alt) => alt.anteil != anteil;
}

/// Jemand am Tisch: Gesicht, Tischkarte mit Namen, und als kleines Zeichen, was gesagt wurde.
class Platz extends StatelessWidget {
  const Platz({super.key, required this.abend, required this.platz, required this.groesse, required this.passt, this.maske = false, this.betroffen = false, this.links = false, required this.onTap});
  final Abend abend;
  final int platz;
  final double groesse;

  /// Je Satz, ob er zu den eigenen Zeichen passt.
  final List<bool?> passt;
  final bool maske, betroffen;

  /// Auf welcher Seite das Zeichen für das Gesagte sitzt.
  final bool links;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), a = abend, g = groesse, p = a.person(platz), gehoert = a.gehoert(platz), ohne = a.stand.ohneKarte.contains(platz), mit = a.stand.mitKarte.contains(platz), z = a.stand.zeichen[platz];
    final dran = a.gewaehlt == platz, sucht = a.sucht != null, aus = a.ausgesucht.contains(platz), darf = a.darf(platz), saetze = a.saetzeVon(platz);
    final farbe = ohne || z == Zeichen.ohne ? Saal.ohne : (mit || z == Zeichen.karte ? Saal.mit : const Color(0xFFF6E3B4));
    final streit = passt.contains(false), sagt = [
      a.name(platz),
      if (gehoert) a.berufsname(platz) else l.pass_stumm_noch,
      if (ohne) l.pass_ohne else if (mit) l.pass_mit else if (z != null) l.pass_du_glaubst(switch (z) { Zeichen.karte => l.pass_mit, Zeichen.ohne => l.pass_ohne, Zeichen.fraglich => l.pass_fraglich }),
      if (streit) l.pass_passt_nicht,
    ].join(', ');
    final bild = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: g,
          height: g,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: farbe,
            boxShadow: [if (dran || aus) BoxShadow(color: Saal.gold, blurRadius: g * 0.22, spreadRadius: g * 0.05) else const BoxShadow(color: Color(0x88000000), blurRadius: 6, offset: Offset(0, 3))],
          ),
          padding: EdgeInsets.all(g * (dran || aus || betroffen ? 0.065 : 0.045)),
          child: AlsBild(child: Portrait(look: p.look, size: g, circle: true, stimmung: ohne ? PortraitStimmung.erschrocken : PortraitStimmung.freundlich)),
        ),
        if (maske && !ohne && !mit) Positioned(left: g * 0.2, right: g * 0.2, top: g * 0.3, height: g * 0.24, child: CustomPaint(painter: _Maske(platz))),
        if (!gehoert && !ohne && !mit && !sucht) Positioned(right: links ? null : -g * 0.08, left: links ? -g * 0.08 : null, top: -g * 0.06, child: _kreis(Icons.chat_bubble_rounded, null, Saal.tinte, const Color(0xFFFFF7E2))),
        if (gehoert)
          Positioned(
            right: links ? null : -g * 0.12,
            left: links ? -g * 0.12 : null,
            top: -g * 0.08,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (a.heiser(platz))
                  _kreis(Icons.voice_over_off_rounded, null, const Color(0xFFFFF7E2), const Color(0xFF55707A))
                else if (saetze.isNotEmpty)
                  switch (a.willFragen(platz) ? (bild: Icons.help_rounded, text: null) : kurzform(saetze.last.satz)) {
                    (:final bild, :final text) => _kreis(bild, text, streit ? const Color(0xFFFFF7E2) : Saal.tinte, streit ? Saal.ohne : (passt.isNotEmpty && !passt.contains(null) ? const Color(0xFF9EDDBE) : const Color(0xFFFFF7E2))),
                  },
              ],
            ),
          ),
        if (ohne || mit || z != null)
          Positioned(
            left: -g * 0.08,
            bottom: g * 0.02,
            child: _kreis(ohne || z == Zeichen.ohne ? Icons.no_accounts_rounded : (mit || z == Zeichen.karte ? Icons.confirmation_number_rounded : Icons.question_mark_rounded), null, const Color(0xFFFFFFFF), ohne || z == Zeichen.ohne ? Saal.ohne : (mit || z == Zeichen.karte ? Saal.mit : const Color(0xFF7A6A45)), stark: ohne || mit),
          ),
      ],
    );
    return Opacity(
      opacity: sucht && !darf ? 0.45 : 1,
      child: Semantics(
        button: true,
        selected: dran || aus,
        label: sagt,
        excludeSemantics: true,
        onTap: onTap,
        child: MTipp(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              bild,
              Transform.translate(
                offset: Offset(0, -g * 0.1),
                child: Container(
                  constraints: BoxConstraints(minWidth: g * 0.9, maxWidth: g * 1.32),
                  padding: EdgeInsets.symmetric(horizontal: g * 0.07, vertical: g * 0.015),
                  decoration: BoxDecoration(color: dran ? const Color(0xFFFFE9AE) : const Color(0xFFFFFBEF), borderRadius: BorderRadius.circular(3), boxShadow: const [BoxShadow(color: Color(0x77000000), blurRadius: 3, offset: Offset(0, 1.5))]),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (gehoert) Padding(padding: const EdgeInsets.only(right: 3), child: Icon(berufsbild(a.tisch.berufe[platz]), size: math.max(14, g * 0.23), color: const Color(0xFF2C7F8C))),
                        Text(a.name(platz), maxLines: 1, style: MRohSchrift.titel.copyWith(fontSize: math.max(14.5, g * 0.24), height: 1.18, color: Saal.tinte)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kreis(IconData? bild, String? text, Color farbe, Color grund, {bool stark = false}) {
    final h = math.max(20.0, groesse * 0.36);
    return Container(
      height: h,
      constraints: BoxConstraints(minWidth: h),
      padding: EdgeInsets.symmetric(horizontal: bild != null && text != null ? h * 0.16 : 0),
      decoration: BoxDecoration(color: grund, borderRadius: BorderRadius.circular(h), border: Border.all(color: stark ? const Color(0xFFFFFFFF) : const Color(0x55000000), width: stark ? 2 : 1), boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 3, offset: Offset(0, 1))]),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (bild != null) Icon(bild, size: h * 0.66, color: farbe),
          if (text != null) Text(text, style: MRohSchrift.titel.copyWith(fontSize: h * 0.72, height: 1.05, color: farbe)),
        ],
      ),
    );
  }
}

/// Eine Augenmaske für den Maskenball, jede in einer anderen Farbe.
class _Maske extends CustomPainter {
  const _Maske(this.nr);
  final int nr;

  @override
  void paint(Canvas c, Size s) {
    const farben = [Color(0xFF7A2A6B), Color(0xFF1F5C8A), Color(0xFFB4532A), Color(0xFF2B6E4E), Color(0xFFA8872B), Color(0xFF3B2F5E)];
    final w = s.width, h = s.height;
    final form = Path()
      ..moveTo(0, h * 0.1)
      ..quadraticBezierTo(w * 0.25, -h * 0.1, w * 0.5, h * 0.22)
      ..quadraticBezierTo(w * 0.75, -h * 0.1, w, h * 0.1)
      ..quadraticBezierTo(w * 0.98, h * 0.95, w * 0.7, h * 0.92)
      ..quadraticBezierTo(w * 0.56, h * 0.9, w * 0.5, h * 0.62)
      ..quadraticBezierTo(w * 0.44, h * 0.9, w * 0.3, h * 0.92)
      ..quadraticBezierTo(w * 0.02, h * 0.95, 0, h * 0.1)
      ..close()
      ..addOval(Rect.fromCenter(center: Offset(w * 0.28, h * 0.48), width: w * 0.2, height: h * 0.34))
      ..addOval(Rect.fromCenter(center: Offset(w * 0.72, h * 0.48), width: w * 0.2, height: h * 0.34))
      ..fillType = PathFillType.evenOdd;
    c
      ..drawPath(form, Paint()..color = farben[nr % farben.length])
      ..drawPath(form, Paint()..style = PaintingStyle.stroke..strokeWidth = math.max(1, w * 0.03)..color = Holz.messingHell);
  }

  @override
  bool shouldRepaint(_Maske alt) => alt.nr != nr;
}
