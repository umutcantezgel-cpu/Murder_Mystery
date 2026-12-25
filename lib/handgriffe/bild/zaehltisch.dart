import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/figure_painter.dart' show FigureLook, FigurePainter;
import '../../stil/tokens.dart' show MSchriftFamilie;
import '../kasse_spiel.dart' show Haufen, muenzsorten, rinnePlatz;
import 'fundstuecke.dart';
import 'geraet.dart' show maleHolz, maleSchraube;
import 'stift.dart';

/// Wo auf dem Tisch was liegt: Häufchen, Tuch und Zählbrett. Hochkant untereinander, quer nebeneinander.
class Kassenplan {
  Kassenplan(this.frei, this.g, this.anzahl) {
    hoch = frei.height > frei.width * 0.9;
    // Ganz unten stehen die Meldungen, aber ein bisschen Luft ist immer.
    final f = Rect.fromLTRB(frei.left, frei.top, frei.right, math.max(g.height - (hoch ? 26 : 12), frei.top + 24));
    if (hoch) {
      m = math.min(f.width / brettGroesse.width, f.height * 0.48 / brettGroesse.height);
      final w = f.width / anzahl;
      topf = math.min(1.15, math.min(w / 13.4, f.height * 0.16 / 13));
      _toepfe = [for (var i = 0; i < anzahl; i++) Offset(f.left + w * (i + 0.5), f.top + 6 * topf)];
      brett = Offset(f.center.dx, f.bottom - brettGroesse.height * m / 2);
      final oben = f.top + 14.4 * topf;
      tuch = Rect.fromLTRB(f.left, oben, f.right, brett.dy - brettGroesse.height * m / 2 - 2);
    } else {
      m = math.min(f.height / brettGroesse.height, f.width * 0.47 / brettGroesse.width);
      brett = Offset(f.right - brettGroesse.width * m / 2, f.center.dy);
      final spalten = f.height / anzahl >= 9.6 ? 1 : 2, zeilen = (anzahl / spalten).ceil(), h = f.height / zeilen;
      topf = math.min(1.15, h / 13.4);
      _toepfe = [for (var i = 0; i < anzahl; i++) Offset(f.left + 7.2 * topf + (i % spalten) * 14.6 * topf, f.top + h * (i ~/ spalten + 0.5) - 0.8 * topf)];
      tuch = Rect.fromLTRB(f.left + 14.8 * topf * spalten + 0.6, f.top, brett.dx - brettGroesse.width * m / 2 - 2, f.bottom);
    }
    schale = tuch.topRight + const Offset(-5.4, 5.2);
  }

  static const brettGroesse = Size(56, 40);

  /// Breite einer Rinne, die Mitte der untersten Münze und wie weit die nächste darüberliegt.
  static const rinne = 6.5, grund = 9.6, stufe = 2.85;

  final Rect frei;
  final Size g;
  final int anzahl;
  late final bool hoch;
  late final Rect tuch;
  late final Offset brett, schale;
  late final List<Offset> _toepfe;

  /// Maßstab des Bretts und der Münzen, und der der Behälter.
  late final double m, topf;

  Offset topfOrt(int i) => _toepfe[i];

  /// Wo die [k]te Münze (von unten, ab null) in der Rinne [i] liegt.
  Offset inRinne(int i, int k) => brett + Offset((i - 3.5) * rinne, grund - k * stufe + holz) * m;

  /// Quer liegt der Zettel über dem Brett, sonst stünden dort die Meldungen darauf.
  double get holz => hoch ? 0 : 6.6;
  double get zettel => hoch ? 0 : -33.2;

  /// Über welcher Rinne [p] ist.
  int? rinneBei(Offset p) {
    final q = (p - brett) / m;
    if (q.dy < -20 || q.dy > 20.5) return null;
    final i = (q.dx / rinne + 4).floor();
    return i < 0 || i > 7 ? null : i;
  }

  int? topfBei(Offset p) {
    for (final (i, o) in _toepfe.indexed) {
      final d = (p - o) / topf;
      if (d.dx.abs() < 7 && d.dy > -7 && d.dy < 8.6) return i;
    }
    return null;
  }

  /// Verstreut [n] Dinge auf dem Tuch, jedes in einem eigenen Feld, damit keins ganz unter dem anderen liegt.
  List<Offset> streue(int n, int samen) {
    final r = Rect.fromLTRB(tuch.left + 1, tuch.top + 1, tuch.right - 1, tuch.bottom - 1), z = MaterialZufall(samen);
    // So große Felder wie möglich, und keins davon auf der Untertasse.
    var felder = <Offset>[], b = 1.0, h = 1.0;
    for (var weit = 14.0; weit > 1 && felder.length < n; weit -= 0.25) {
      final spalten = math.max(1, (r.width / weit).floor()), zeilen = math.max(1, (r.height / weit).floor());
      b = r.width / spalten;
      h = r.height / zeilen;
      felder = [
        for (var i = 0; i < spalten * zeilen; i++)
          if (Offset(r.left + b * (i % spalten + 0.5), r.top + h * (i ~/ spalten + 0.5)) case final o when (o - schale).distance > 7) o,
      ];
    }
    // Mischen mit dem eigenen Zufall: Dieselbe Aufgabe liegt überall gleich.
    for (var i = felder.length - 1; i > 0; i--) {
      final k = (z.naechste() * (i + 1)).floor(), t = felder[i];
      felder[i] = felder[k];
      felder[k] = t;
    }
    final spiel = math.max(0.0, math.min(b, h) / 2 - 2.6 * m);
    return [for (final f in felder.take(n)) f + Offset(z.zwischen(-1, 1), z.zwischen(-1, 1)) * math.min(spiel + 0.5, 3)];
  }

  // Der Gang, in dem jemand auf und ab geht.

  double get fusshoehe => hoch ? frei.top + frei.height * 0.5 : frei.top + frei.height * 0.62;
  double get gross => math.min((hoch ? frei.height * 0.36 : frei.height * 0.62) / 60, frei.width / math.max(1, personen) / 24);
  int personen = 4;
  Offset steht(int i) => Offset(frei.left + frei.width * (i + 0.5) / personen, fusshoehe);
  double get laufhoehe => fusshoehe + (hoch ? 21 : 13);
  double laufX(double t) => frei.left + 6 + (frei.width - 12) * t;

  int? personBei(Offset p) {
    for (var i = 0; i < personen; i++) {
      final o = steht(i);
      if ((p.dx - o.dx).abs() < math.min(frei.width / personen / 2, 13 * gross + 2) && p.dy > o.dy - 66 * gross && p.dy < o.dy + 6) return i;
    }
    return null;
  }

  // Die Sohle.

  Offset get sohle => Offset(frei.center.dx, frei.center.dy + 1);
  double get sohleMass => math.min(1.5, hoch ? math.min(frei.height / 62, frei.width / 34) : math.min(frei.height / 28, frei.width / 70));
  double get sohleDreh => hoch ? 0 : math.pi / 2;

  /// Ein Punkt der Sohle auf der Fläche.
  Offset vonSohle(Offset q) {
    final d = q * sohleMass;
    return sohle + (hoch ? d : Offset(-d.dy, d.dx));
  }

  Offset get klebestelle => vonSohle(const Offset(1.5, -10));
}

/// Der Tisch, an dem Kasse gemacht wird, von oben, und die Schuhe derer, die daran vorbeigehen.
abstract final class Zaehltisch {
  static const _gold = Color(0xFFDDB04C), _silber = Color(0xFFCDD0D4), _kupfer = Color(0xFFBE7444);

  /// Halbmesser der Münzen, so verschieden wie die echten.
  static const radien = [3.0, 2.72, 2.82, 2.6, 2.32, 2.46, 2.2, 1.95];

  static final _figuren = FigurePainter();

  static String wert(int i) => switch (muenzsorten[i]) { 200 => '2 €', 100 => '1 €', final n => '$n' };

  static void tisch(Canvas c, Rect r, Kassenplan p) {
    final s = Stift(c, 31);
    maleHolz(s, Path()..addRect(r), const Color(0xFF7C5636), h: 0);
    final t = Path()..addRRect(RRect.fromRectAndRadius(p.tuch, const Radius.circular(1.2)));
    s.koerper(t, const Color(0xFF3C6A54), h: 0.5, glanz: 0.07, tief: 0.2);
    s.koernung(t, 900, const Color(0x1CFFFFFF), const Color(0x24000000));
    c.drawPath(
      Path()..addRRect(RRect.fromRectAndRadius(p.tuch.deflate(0.9), const Radius.circular(0.7))),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.16
        ..color = const Color(0x59E8D9A8),
    );
    // Eine Untertasse für alles, was kein Geld ist.
    s
      ..koerper(kreisPfad(p.schale, 4.2), const Color(0xFFE9E2D2), h: 0.4, glanz: 0.3)
      ..linie(kreisPfad(p.schale, 3.7), const Color(0xFF5E7FA8), 0.18)
      ..koerper(kreisPfad(p.schale, 2.7), const Color(0xFFDDD4C1), h: 0, glanz: 0.02, tief: 0.02);
  }

  /// Das Zählbrett um den Nullpunkt: acht Rinnen, daneben eingebrannt, die wievielte Münze man gerade sieht.
  static void brett(Canvas c) {
    final s = Stift(c, 32);
    const b = Kassenplan.brettGroesse;
    maleHolz(s, eckPfad(const Offset(0, -3.6), b.width, b.height - 7.4, 1.4), const Color(0xFFB98A54), h: 1);
    for (final e in const [Offset(-26.6, -18.4), Offset(26.6, -18.4), Offset(-26.6, 11.2), Offset(26.6, 11.2)]) {
      maleSchraube(s, e, 0.5);
    }
    for (var i = 0; i < 8; i++) {
      final x = (i - 3.5) * Kassenplan.rinne, r = Rect.fromLTRB(x - 2.95, -14.4, x + 2.95, 12.4);
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(2.6)),
        Paint()..shader = const LinearGradient(colors: [Color(0xFF4E3218), Color(0xFF8D6438), Color(0xFF6E4A28)], stops: [0, 0.72, 1]).createShader(r),
      );
      s.linie(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(2.6))), const Color(0x99301C0C), 0.16);
      _text(c, wert(i), Offset(x, -17), 2.5, const Color(0xFF3A2210), MSchriftFamilie.ui, FontWeight.w800, breite: 6);
      if (i > 0) s.strich(Offset(x - Kassenplan.rinne / 2, -19), Offset(x - Kassenplan.rinne / 2, 12.6), const Color(0x4D301C0C), 0.14);
    }
  }

  /// Die Zahl neben einer Rinne: So viele liegen bis hierher.
  static void stand(Canvas c, int i, int n, {bool hell = false}) {
    if (n == 0) return;
    final o = Offset((i - 3.5) * Kassenplan.rinne, Kassenplan.grund - (n - 1) * Kassenplan.stufe);
    c
      ..drawCircle(o + const Offset(2.1, -2.1), 1.28, Paint()..color = const Color(0xE6241710))
      ..drawCircle(
        o + const Offset(2.1, -2.1),
        1.28,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.16
          ..color = hell ? const Color(0xFFFFD682) : const Color(0x99E8D9A8),
      );
    _text(c, '$n', o + const Offset(2.1, -2.1), 1.75, const Color(0xFFFFF1CE), MSchriftFamilie.ui, FontWeight.w800, breite: 2.6);
  }

  /// Der Streifen vom Zettel unter dem Brett: in jeder Rinne die Zahl, die dort liegen müsste.
  static void zettel(Canvas c, Haufen h, {int? marke, required double t, bool passt = false}) {
    final s = Stift(c, 33), p = Path()..addRect(const Rect.fromLTRB(-27.4, 13.4, 27.4, 19.8));
    s.papier(p, const Color(0xFFF3EAD2), h: 0.3, fasern: 90);
    for (var i = 0; i < 8; i++) {
      final x = (i - 3.5) * Kassenplan.rinne;
      if (i > 0) s.strich(Offset(x - Kassenplan.rinne / 2, 13.8), Offset(x - Kassenplan.rinne / 2, 19.4), const Color(0x594A6A9A), 0.1);
      if (marke == i) {
        final a = 0.55 + 0.45 * math.sin(t * 5);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, 16.6), width: 6, height: 5.8), const Radius.circular(0.8)), Paint()..color = const Color(0xFFFFC531).withValues(alpha: 0.35 + 0.4 * a));
      }
      _text(c, '${h.soll[i]}', Offset(x, 16.7), 4.4, h.soll[i] == 0 ? const Color(0x8A2C4F86) : const Color(0xFF23447C), MSchriftFamilie.papierHand, FontWeight.w700, breite: 5.4);
    }
    if (passt) haken(c, const Offset(24.6, 13.6), 1.5);
  }

  static void haken(Canvas c, Offset o, double g) => Stift(c, 1).linie(
    Path()
      ..moveTo(o.dx - 1.2 * g, o.dy)
      ..lineTo(o.dx - 0.3 * g, o.dy + 1 * g)
      ..lineTo(o.dx + 1.5 * g, o.dy - 1.5 * g),
    const Color(0xFF3F8A4C),
    0.62 * g,
  );

  /// Eine Münze um den Nullpunkt.
  static void muenze(Canvas c, int i) {
    final s = Stift(c, 60 + i), r = radien[i], v = muenzsorten[i];
    final aussen = v == 200 ? _silber : v >= 10 ? _gold : _kupfer, innen = v == 200 ? _gold : v == 100 ? _silber : aussen;
    s.metall(kreisPfad(Offset.zero, r), aussen, h: 0.3, kante: 0.1);
    for (var k = 0; k < 44; k++) {
      final d = Offset.fromDirection(k / 44 * 2 * math.pi);
      s.strich(d * r * 0.955, d * r * 0.995, ton(aussen, -0.42), 0.07);
    }
    s.linie(kreisPfad(Offset.zero, r * 0.88), ton(aussen, -0.3), 0.08);
    if (v >= 100) {
      s.metall(kreisPfad(Offset.zero, r * 0.68), innen, h: 0, kante: 0.1);
    } else {
      s.hauch(Offset(-r * 0.3, -r * 0.35), r * 0.7, const Color(0x59FFFFFF));
    }
    final z = v >= 100 ? '${v ~/ 100}' : '$v', gross = r * (v >= 100 ? 1.02 : 1.12);
    _text(c, z, const Offset(0.1, 0.12), gross, ton(innen, 0.6), MSchriftFamilie.ui, FontWeight.w900, breite: r * 1.6);
    _text(c, z, Offset.zero, gross, ton(innen, -0.68), MSchriftFamilie.ui, FontWeight.w900, breite: r * 1.6);
  }

  /// Ein Geldschein, von hübscher Hand gezeichnet und ganz bestimmt nicht echt.
  static void schein(Canvas c, int euro) {
    final s = Stift(c, euro), f = switch (euro) { 5 => const Color(0xFF9AA39A), 10 => const Color(0xFFC98A7A), 20 => const Color(0xFF7F9FC4), _ => const Color(0xFFD9A860) };
    s.papier(s.blatt(17, 8.6), misch(f, const Color(0xFFF4EBD6), 0.35), h: 0.35);
    s
      ..linie(eckPfad(Offset.zero, 15.6, 7.3, 0.4), f, 0.2)
      ..linie(ovalPfad(const Offset(2.6, 0), 5, 5.6), ton(f, -0.25), 0.18)
      ..linie(ovalPfad(const Offset(2.6, 0), 3.8, 4.4), ton(f, -0.1), 0.12);
    // Statt einer Brücke steht darauf ein Zwerg.
    s
      ..koerper(vieleck(const [Offset(1.5, 0), Offset(2.6, -2.1), Offset(3.7, 0)]), ton(f, -0.35), h: 0)
      ..koerper(ovalPfad(const Offset(2.6, 0.9), 2.1, 2.2), ton(f, 0.25), h: 0);
    _text(c, '$euro', const Offset(-4.6, 0.1), 4, ton(f, -0.5), MSchriftFamilie.ui, FontWeight.w900, breite: 6);
  }

  /// Worin das Geld bis eben lag, um den Nullpunkt, etwa zwölf breit und neun hoch. [leer]: Der Inhalt liegt auf dem Tuch.
  static void behaelter(Canvas c, String was, {required bool leer, int samen = 1}) {
    final s = Stift(c, 40 + samen);
    void inhalt(Rect r, int n) {
      if (leer) return;
      for (var i = 0; i < n; i++) {
        final k = (s.z.naechste() * 8).floor().clamp(0, 7);
        c
          ..save()
          ..translate(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, r.bottom))
          ..scale(0.62);
        muenze(c, k);
        c.restore();
      }
    }

    switch (was) {
      case 'korb':
        final p = ovalPfad(Offset.zero, 12, 9.4);
        s.koerper(p, const Color(0xFFB98548), h: 0.8);
        for (var i = 0; i < 34; i++) {
          final d = i / 34 * 2 * math.pi, a = Offset(math.cos(d) * 5.9, math.sin(d) * 4.6), b = Offset(math.cos(d + 0.16) * 4.7, math.sin(d + 0.16) * 3.5);
          s.strich(a, b, i.isEven ? const Color(0xFF7E5426) : const Color(0xFFE0B476), 0.34);
        }
        s.koerper(ovalPfad(Offset.zero, 9.2, 6.8), const Color(0xFF6B4520), h: 0, glanz: 0, tief: 0.3);
        // Ein kariertes Tüchlein.
        final t = ovalPfad(const Offset(0, 0.2), 8.4, 6);
        s.koerper(t, const Color(0xFFEFE6D4), h: 0.1);
        c
          ..save()
          ..clipPath(t);
        for (var i = -4; i < 5; i++) {
          s
            ..strich(Offset(i * 1.1, -4), Offset(i * 1.1, 4), const Color(0x73C4574A), 0.42)
            ..strich(Offset(-5, i * 1.1), Offset(5, i * 1.1), const Color(0x73C4574A), 0.42);
        }
        c.restore();
        inhalt(const Rect.fromLTRB(-2.6, -1.6, 2.6, 1.8), 11);
      case 'kasse':
        s
          ..koerper(eckPfad(Offset.zero, 12, 9, 0.9), const Color(0xFF3E6E8E), h: 0.9, glanz: 0.3)
          ..koerper(eckPfad(const Offset(0, 0.4), 10.6, 7, 0.5), const Color(0xFF22303A), h: 0, glanz: 0.02);
        for (var i = 0; i < 4; i++) {
          final x = -3.9 + i * 2.6;
          s.koerper(ovalPfad(Offset(x, 0.4), 2.3, 6), const Color(0xFF4A5A66), h: 0, glanz: 0, tief: 0.2);
        }
        if (!leer) {
          for (var i = 0; i < 4; i++) {
            for (var k = 0; k < 4; k++) {
              c
                ..save()
                ..translate(-3.9 + i * 2.6, 2.4 - k * 1.05)
                ..scale(0.4);
              muenze(c, const [0, 2, 4, 6][i]);
              c.restore();
            }
          }
        }
        s
          ..metall(eckPfad(const Offset(0, -4.2), 3.2, 1.3, 0.5), const Color(0xFFB9BEC2), h: 0.2)
          ..kreis(const Offset(0, -4.2), 0.3, const Color(0xFF1E1A18));
      case 'umschlag':
        s.papier(s.blatt(12, 8), const Color(0xFFE3CFA4), h: 0.5);
        final klappe = vieleck(const [Offset(-6, -4), Offset(6, -4), Offset(0, 1.1)]);
        s.koerper(klappe, const Color(0xFFD8C08E), h: leer ? 0 : 0.3, glanz: 0.2);
        if (leer) s.koerper(vieleck(const [Offset(-5.7, -4), Offset(5.7, -4), Offset(0, -8.4)]), const Color(0xFFE8D6AE), h: 0.4);
        if (!leer) {
          c
            ..save()
            ..translate(0, 0.9)
            ..scale(0.55);
          muenze(c, 1);
          c.restore();
        }
      case 'glas':
        s
          ..koerper(kreisPfad(Offset.zero, 4.7), const Color(0xFF9FB7B4), h: 0.8, glanz: 0.4)
          ..koerper(kreisPfad(Offset.zero, 4.1), const Color(0xFF4A5F60), h: 0, glanz: 0, tief: 0.2);
        inhalt(const Rect.fromLTRB(-2.2, -2.2, 2.2, 2.2), 13);
        s.glas(kreisPfad(Offset.zero, 4.7), const Color(0xFFDDEDEA), h: 0, dichte: 0.12);
      case 'schwein':
        final f = const Color(0xFFE3A3A0);
        s
          ..koerper(ovalPfad(const Offset(-5.2, 0), 2.6, 3), f, h: 0.5)
          ..koerper(ovalPfad(Offset.zero, 11, 8.2), f, h: 0.8, glanz: 0.3)
          ..koerper(vieleck(const [Offset(-4.4, -3.2), Offset(-2.2, -3.4), Offset(-3.6, -1.6)]), ton(f, -0.14), h: 0.2)
          ..koerper(vieleck(const [Offset(-4.4, 3.2), Offset(-2.2, 3.4), Offset(-3.6, 1.6)]), ton(f, -0.14), h: 0.2)
          ..linie(Path()..moveTo(5.4, 0)..cubicTo(7, -1.4, 6.4, 1.6, 7.4, 0.4), ton(f, -0.2), 0.45)
          ..koerper(eckPfad(const Offset(0.8, 0), 0.7, 3.6, 0.3), const Color(0xFF4A2A28), h: 0);
        for (final y in const [-0.6, 0.6]) {
          s.kreis(Offset(-5.8, y), 0.28, const Color(0xFF7A4442));
        }
        if (!leer) {
          c
            ..save()
            ..translate(0.8, -0.2)
            ..rotate(math.pi / 2)
            ..scale(0.55, 0.16);
          muenze(c, 2);
          c.restore();
        }
      case 'dose':
        s
          ..koerper(kreisPfad(Offset.zero, 4.9), const Color(0xFFC7A24E), h: 0.9, glanz: 0.4)
          ..koerper(kreisPfad(Offset.zero, 4.3), const Color(0xFF5B4A2A), h: 0, glanz: 0, tief: 0.3);
        for (var i = 0; i < 10; i++) {
          final d = Offset.fromDirection(i / 10 * 2 * math.pi, 4.6);
          s.kreis(d, 0.24, const Color(0xFF7E3E36));
        }
        inhalt(const Rect.fromLTRB(-2.2, -2.2, 2.2, 2.2), 12);
      case 'hut':
        s
          ..koerper(ovalPfad(Offset.zero, 12.6, 10), const Color(0xFF6B6352), h: 0.7, glanz: 0.2)
          ..koerper(ovalPfad(Offset.zero, 8, 6.4), const Color(0xFF3A3428), h: 0, glanz: 0.02, tief: 0.3)
          ..linie(ovalPfad(Offset.zero, 8.4, 6.8), const Color(0xFF9A7A3A), 0.6);
        inhalt(const Rect.fromLTRB(-2.4, -1.6, 2.4, 1.6), 9);
      default:
        // Der Zahlteller mit den Gumminoppen, wie an jeder Kasse.
        s
          ..koerper(eckPfad(Offset.zero, 12, 9, 1.8), const Color(0xFF3B3A3E), h: 0.7, glanz: 0.3)
          ..koerper(eckPfad(Offset.zero, 10.2, 7.2, 1.2), const Color(0xFF8C3F52), h: 0, glanz: 0.06);
        for (var y = -2; y <= 2; y++) {
          for (var x = -4; x <= 4; x++) {
            s.kreis(Offset(x * 1.12, y * 1.36), 0.24, const Color(0xFFB4657A));
          }
        }
        inhalt(const Rect.fromLTRB(-3, -1.8, 3, 1.8), 9);
    }
  }

  /// Das Schildchen unter einem Behälter. [cent] steht darauf, sobald gezählt ist.
  static void schild(Canvas c, String name, {required bool geprueft, required bool stimmt, required String cent, double leuchtet = 0}) {
    final s = Stift(c, 51);
    if (leuchtet > 0) s.hauch(const Offset(0, -2), 9, const Color(0xFFFFD682).withValues(alpha: 0.4 * leuchtet));
    s.papier(eckPfad(const Offset(0, 6.6), 12.6, 3.4, 0.3), const Color(0xFFF3EAD2), h: 0.25, fasern: 12);
    _text(c, geprueft && !stimmt ? cent : name, const Offset(0, 6.7), 2.3, geprueft && !stimmt ? const Color(0xFFB0561C) : const Color(0xFF3A2C1E), MSchriftFamilie.papierHand, FontWeight.w700, breite: 11.6);
    if (geprueft && stimmt) haken(c, const Offset(5.4, 5), 1.05);
  }

  // Der Gang.

  static void gang(Canvas c, Kassenplan p, Rect r) {
    final s = Stift(c, 71), kante = p.fusshoehe - (p.hoch ? 9 : 6);
    // Bretterwand mit Fußleiste, davor Dielen und ein Läufer.
    final wand = Rect.fromLTRB(r.left, r.top, r.right, kante);
    c.drawRect(wand, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF4F6658), Color(0xFF7D9680)]).createShader(wand));
    for (var x = r.left; x < r.right; x += 7.5) {
      s
        ..strich(Offset(x, wand.top), Offset(x, kante), const Color(0x4D1E2C22), 0.24)
        ..strich(Offset(x + 0.3, wand.top), Offset(x + 0.3, kante), const Color(0x2EFFFFFF), 0.12);
    }
    final boden = Rect.fromLTRB(r.left, kante, r.right, r.bottom);
    maleHolz(s, Path()..addRect(boden), const Color(0xFF8F6A46), h: 0);
    for (var y = kante + 5; y < r.bottom; y += 6) {
      s.strich(Offset(r.left, y), Offset(r.right, y), const Color(0x40301C0C), 0.18);
    }
    s.koerper(Path()..addRect(Rect.fromLTRB(r.left - 1, kante - 1.6, r.right + 1, kante + 0.4)), const Color(0xFFE4DCC6), h: 0.4);
    final l = Rect.fromLTRB(p.frei.left - 2, p.laufhoehe - 3.6, p.frei.right + 2, p.laufhoehe + 3.4), lp = Path()..addRRect(RRect.fromRectAndRadius(l, const Radius.circular(0.5)));
    s.koerper(lp, const Color(0xFF4A6A8E), h: 0.3, glanz: 0.08);
    s.koernung(lp, 500, const Color(0x1FFFFFFF), const Color(0x26000000));
    for (final y in [l.top + 0.8, l.bottom - 0.8]) {
      s.strich(Offset(l.left + 0.4, y), Offset(l.right - 0.4, y), const Color(0xB3E8D9A8), 0.24);
    }
  }

  static void person(Canvas c, LookDef look, Offset boden, double gross, {required double t, double schritt = 0, double geht = 0, double blick = math.pi / 4, bool zeigt = false}) {
    c
      ..save()
      ..translate(boden.dx, boden.dy)
      ..scale(gross);
    _figuren.standing(c, Offset.zero, FigureLook.fromLook(look), facing: blick, walk: schritt, moveAmt: geht, ruhe: t);
    c.restore();
  }

  static void name(Canvas c, String t, Offset o, double breite, {bool hell = false}) {
    final s = Stift(c, 52), b = math.min(breite, 13.0);
    s.papier(eckPfad(o, b, 3.4, 0.3), hell ? const Color(0xFFFFE9A8) : const Color(0xFFF3EAD2), h: 0.25, fasern: 12);
    _text(c, t, o + const Offset(0, 0.1), 2.4, const Color(0xFF3A2C1E), MSchriftFamilie.papierHand, FontWeight.w700, breite: b - 1);
  }

  /// Wen man schon gehen gehört hat, der bekommt ein kleines Ohr.
  static void gehoert(Canvas c, Offset o) {
    final s = Stift(c, 53);
    s
      ..koerper(kreisPfad(o, 1.7), const Color(0xFF3F8A4C), h: 0.2)
      ..linie(Path()..moveTo(o.dx - 0.55, o.dy + 0.2)..cubicTo(o.dx - 0.8, o.dy - 1.3, o.dx + 1, o.dy - 1.3, o.dx + 0.75, o.dy)..cubicTo(o.dx + 0.6, o.dy + 0.6, o.dx + 0.2, o.dy + 0.5, o.dx + 0.1, o.dy + 1)..quadraticBezierTo(o.dx - 0.4, o.dy + 1.3, o.dx - 0.5, o.dy + 0.8), const Color(0xFFFFFFFF), 0.3);
  }

  /// Ein Geräusch zum Lesen: Es steht da, wo es herkommt, und verfliegt.
  static void laut(Canvas c, String t, Offset o, double alter, {required bool metall}) {
    if (t.isEmpty || alter > 1) return;
    final a = math.sin(math.min(1, alter * 1.15) * math.pi), f = metall ? const Color(0xFFFFE08A) : const Color(0xFFF1E8D4);
    c
      ..save()
      ..translate(o.dx, o.dy - 3.4 * alter)
      ..rotate(-0.08 + 0.1 * alter);
    // Acht Mal versetzt in Dunkel, das gibt einen Rand, der auf jedem Boden zu lesen ist.
    c.saveLayer(const Rect.fromLTRB(-10, -4, 10, 4), Paint()..color = Color.fromRGBO(0, 0, 0, a));
    for (var i = 0; i < 8; i++) {
      _text(c, t, Offset.fromDirection(i * math.pi / 4, 0.34), 4, const Color(0xFF1A120C), MSchriftFamilie.papierHand, FontWeight.w700, breite: 17);
    }
    _text(c, t, Offset.zero, 4, f, MSchriftFamilie.papierHand, FontWeight.w700, breite: 17);
    c.restore();
    c.restore();
  }

  // Die Sohle.

  /// Eine Schuhsohle von unten um den Nullpunkt, die Spitze oben, gut zwanzig breit und fünfzig hoch.
  static void sohle(Canvas c, String art) {
    final s = Stift(c, 81);
    final p = Stift.weich(const [Offset(-1, -25.5), Offset(5.4, -24), Offset(9.6, -17), Offset(9.8, -8), Offset(7, 0), Offset(5.8, 7), Offset(7.6, 14), Offset(7.4, 21.5), Offset(3, 25.4), Offset(-3.6, 25), Offset(-7.2, 20.5), Offset(-7, 13), Offset(-6.2, 6), Offset(-8.4, -3), Offset(-9.6, -12), Offset(-7.4, -21)]);
    final f = switch (art) { 'holz' => const Color(0xFFB88A58), 'leder' => const Color(0xFF9B6A42), 'stiefel' => const Color(0xFF3C4A3E), _ => const Color(0xFFB9A98C) };
    s
      ..koerper(p, ton(f, -0.45), h: 1.6)
      ..koerper(gedreht(p.transform(Matrix4.diagonal3Values(0.92, 0.95, 1).storage), 0), f, h: 0, glanz: 0.14);
    c
      ..save()
      ..clipPath(p.transform(Matrix4.diagonal3Values(0.9, 0.94, 1).storage));
    switch (art) {
      case 'stiefel':
        for (var y = -23.0; y < 24; y += 4.2) {
          if (y > -1 && y < 8) continue;
          for (final d in const [-1.0, 1.0]) {
            s.koerper(vieleck([Offset(d * 1, y + 1.6), Offset(d * 8.6, y - 1), Offset(d * 8.6, y + 1.4), Offset(d * 1, y + 3.6)]), ton(f, 0.12), h: 0.3);
          }
        }
      case 'leder':
        s.linie(p.transform(Matrix4.diagonal3Values(0.82, 0.88, 1).storage), const Color(0xFFE6C99A), 0.22);
        s.koerper(eckPfad(const Offset(0.2, 18.6), 13, 12, 3), const Color(0xFF3A2A20), h: 0.5);
        for (final o in const [Offset(-3.6, 14.6), Offset(3.8, 14.6), Offset(-3.8, 21.6), Offset(4, 21.6), Offset(0.1, 23)]) {
          s.metall(kreisPfad(o, 0.4), const Color(0xFFC9B070), h: 0);
        }
        for (var i = 0; i < 16; i++) {
          final o = Offset(s.z.zwischen(-6, 6), s.z.zwischen(-22, 6));
          s.strich(o, o + Offset(s.z.zwischen(-1, 1), s.z.zwischen(0.6, 2.6)), const Color(0x2E2A1608), 0.12);
        }
      case 'holz':
        for (var i = 0; i < 26; i++) {
          final x = s.z.zwischen(-9, 9);
          s.linie(Path()..moveTo(x, -25)..cubicTo(x + 1, -8, x - 1, 8, x + 0.4, 25), i.isEven ? const Color(0x33402008) : const Color(0x26FFE8C0), 0.16);
        }
        s.koerper(eckPfad(const Offset(0, 4), 18, 4.6, 0.6), ton(f, -0.35), h: 0, glanz: 0);
      default:
        // Hausschuh mit Waffelsohle.
        for (var i = -14; i < 15; i++) {
          s
            ..strich(Offset(-24, i * 3.0), Offset(24, i * 3.0 + 24), const Color(0x59503E28), 0.42)
            ..strich(Offset(-24, i * 3.0 + 24), Offset(24, i * 3.0), const Color(0x59503E28), 0.42);
        }
    }
    s.koernung(p, 120, const Color(0x33E8D8B8), const Color(0x33201408));
    c.restore();
  }

  /// Das Kaugummi zwischen Sohle und Münze. [zug] ist der Weg der Münze von der Stelle [ab] weg.
  static void kaugummi(Canvas c, Offset ab, Offset zug, double g) {
    final s = Stift(c, 82), weit = zug.distance, f = const Color(0xFFE79FB4);
    s.koerper(s.klecks(ab, 4.7 * g, 4.1 * g, unruhe: 0.2), f, h: 0.2, glanz: 0.3);
    if (weit < 0.5) return;
    final quer = Offset(-zug.dy, zug.dx) / weit, duenn = (1.1 / (1 + weit / (9 * g))) * g;
    for (final k in const [-1.0, -0.3, 0.4, 1.0]) {
      final a = ab + quer * k * 2 * g, b = ab + zug + quer * k * 1.3 * g, m = Offset.lerp(a, b, 0.5)! - quer * k * math.min(1.6 * g, weit * 0.1);
      s.strang(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy), f, duenn * (k.abs() < 0.5 ? 1.2 : 0.8), h: 0.3);
    }
  }

  static void fund(Canvas c, String was, int samen, double g) {
    final f = fundstuecke[was] ?? fundstuecke['knopf']!, k = g / math.max(f.breite, f.hoehe);
    c
      ..save()
      ..scale(k);
    maleFundstueck(c, was, samen, farbe: was == 'muenze' ? const Color(0xFF4E8FB8) : null);
    c.restore();
  }

  static final _worte = <(String, double, String, int), TextPainter>{};

  /// Ein Wort um [o], so klein wie nötig, damit es in [breite] passt.
  static void _text(Canvas c, String t, Offset o, double gross, Color f, String schrift, FontWeight dick, {required double breite}) {
    if (_worte.length > 260) {
      for (final p in _worte.values) {
        p.dispose();
      }
      _worte.clear();
    }
    // Gemessen wird zehnmal so groß, sonst rundet die Schrift.
    final p = _worte[(t, gross, schrift, f.toARGB32())] ??= TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontFamily: schrift, fontSize: gross * 10, height: 1, fontWeight: dick, color: f)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final k = math.min(0.1, breite / p.width);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    p.paint(c, Offset(-p.width / 2, -p.height / 2));
    c.restore();
  }

  /// Wie viele Münzen eine Rinne fasst, steht im Spiel; hier passt genau so viel hin.
  static const platz = rinnePlatz;
}
