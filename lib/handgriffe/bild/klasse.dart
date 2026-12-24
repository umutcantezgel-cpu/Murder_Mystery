import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'stift.dart';

/// Woran man ein Kind der sieben b erkennt, wenn man es scharf sieht.
enum Merkzeichen { heft, lachen, brille, umschlag, schluckauf, brot, pflaster, wolke, achseln, melden, schleife, schal, buch, kaugummi, stift, hut, gaehnen, kopfhoerer, apfel, winken }

/// Ein Platz in der Klasse: Von Weitem sieht man nur die Farbe, das Zeichen erst scharf.
class Klassenkind {
  const Klassenkind(this.id, this.hemd, this.haut, this.haar, this.zeichen, {this.zoepfe = false, this.lang = false, this.kappe = false});

  final String id;
  final Color hemd, haut, haar;
  final Merkzeichen zeichen;
  final bool zoepfe, lang, kappe;
}

const _hell = Color(0xFFF1CDB2), _mittel = Color(0xFFD9A67E), _dunkel = Color(0xFFA8714B), _tief = Color(0xFF7A4E33);
const _schwarz = Color(0xFF1B1412), _braun = Color(0xFF5B3B27), _blond = Color(0xFFDDB04C), _rot = Color(0xFFB9552C), _weiss = Color(0xFFEDE1C1);
const _signalrot = Color(0xFFD2482F), _blau = Color(0xFF3D6FB4), _gruen = Color(0xFF3C9A5F), _gelb = Color(0xFFD9A32E), _lila = Color(0xFF6B5AA8), _rosa = Color(0xFFE08FB0), _orange = Color(0xFFE8893A), _petrol = Color(0xFF2B7C8C);

/// Die sieben b, wie Herr Kessler sie vom Pult aus sieht: achtundzwanzig Kinder an ihren Plätzen.
///
/// Gemalt wird in eigenen Einheiten, ein Platz misst [platz]. Auf schmalen
/// Schirmen sitzen vier Kinder nebeneinander, auf breiten sieben.
class Klassenbild {
  const Klassenbild(this.spalten);

  final int spalten;

  static const platz = Size(10, 11.5);
  static const oben = 9.0, rand = 3.0;

  /// Jede Farbe kommt mehrmals vor, jedes Paar aus Farbe und Zeichen nur einmal.
  static const kinder = <Klassenkind>[
    Klassenkind('a1', _gruen, _mittel, _braun, Merkzeichen.melden),
    Klassenkind('jette', _orange, _hell, _braun, Merkzeichen.brille, lang: true),
    Klassenkind('milo', _orange, _hell, _braun, Merkzeichen.umschlag),
    Klassenkind('a4', _signalrot, _dunkel, _schwarz, Merkzeichen.schleife, lang: true),
    Klassenkind('a5', _gelb, _hell, _blond, Merkzeichen.kopfhoerer),
    Klassenkind('nuri', _blau, _dunkel, _schwarz, Merkzeichen.heft),
    Klassenkind('a7', _lila, _hell, _rot, Merkzeichen.winken, zoepfe: true),
    Klassenkind('a8', _rosa, _tief, _schwarz, Merkzeichen.buch, zoepfe: true),
    Klassenkind('a9', _blau, _hell, _blond, Merkzeichen.gaehnen),
    Klassenkind('kasimir', _lila, _hell, _braun, Merkzeichen.schluckauf),
    Klassenkind('a11', _orange, _mittel, _schwarz, Merkzeichen.hut),
    Klassenkind('a12', _petrol, _tief, _schwarz, Merkzeichen.apfel),
    Klassenkind('a13', _gruen, _hell, _rot, Merkzeichen.kaugummi, lang: true),
    Klassenkind('carla', _signalrot, _hell, _blond, Merkzeichen.lachen, zoepfe: true),
    Klassenkind('a15', _gelb, _dunkel, _schwarz, Merkzeichen.stift),
    Klassenkind('a16', _signalrot, _hell, _braun, Merkzeichen.gaehnen),
    Klassenkind('a17', _gruen, _tief, _schwarz, Merkzeichen.brille, zoepfe: true),
    Klassenkind('mailin', _rosa, _mittel, _schwarz, Merkzeichen.wolke, lang: true),
    Klassenkind('a19', _blau, _mittel, _braun, Merkzeichen.schal),
    Klassenkind('oskar', _orange, _hell, _rot, Merkzeichen.brot),
    Klassenkind('a21', _petrol, _hell, _blond, Merkzeichen.schleife, lang: true),
    Klassenkind('a22', _lila, _dunkel, _schwarz, Merkzeichen.buch),
    Klassenkind('fritzi', _gelb, _hell, _rot, Merkzeichen.pflaster, zoepfe: true),
    Klassenkind('a24', _blau, _tief, _schwarz, Merkzeichen.melden, lang: true),
    Klassenkind('bo', _gruen, _hell, _weiss, Merkzeichen.achseln, kappe: true),
    Klassenkind('a26', _rosa, _hell, _blond, Merkzeichen.kopfhoerer, lang: true),
    Klassenkind('a27', _signalrot, _mittel, _schwarz, Merkzeichen.stift),
    Klassenkind('a28', _orange, _dunkel, _schwarz, Merkzeichen.kaugummi, zoepfe: true),
  ];

  int get reihen => (kinder.length / spalten).ceil();
  Size get groesse => Size(rand * 2 + spalten * platz.width, oben + reihen * platz.height + 1);

  /// Mitte des Gesichts von Platz [i].
  Offset ort(int i) => Offset(rand + (i % spalten + 0.5) * platz.width, oben + (i ~/ spalten) * platz.height + 4);

  /// Das Kind, das [p] am nächsten sitzt, oder `null` neben allen Plätzen.
  int? beiPunkt(Offset p) {
    final s = ((p.dx - rand) / platz.width).floor(), r = ((p.dy - oben + 1.5) / platz.height).floor();
    final i = r * spalten + s;
    return s < 0 || s >= spalten || r < 0 || i >= kinder.length ? null : i;
  }

  void male(Canvas c) {
    final s = Stift(c, 21), g = groesse;
    _raum(s, g);
    for (var i = 0; i < kinder.length; i++) {
      final o = ort(i);
      c
        ..save()
        ..translate(o.dx, o.dy);
      _kind(s, kinder[i], i);
      c.restore();
    }
  }

  void _raum(Stift s, Size g) {
    final weit = (Offset.zero & g).inflate(120);
    s.c.drawRect(weit, Paint()..shader = ui.Gradient.linear(const Offset(0, -20), Offset(0, g.height), const [Color(0xFFE8DDB9), Color(0xFFD9C695), Color(0xFFB98F5D)], const [0, 0.22, 1]));
    // Dielen, nach hinten schmaler.
    for (var i = 0; i < 26; i++) {
      final y = 7 + i * i * 0.13 + i * 1.1;
      s.strich(Offset(-120, y), Offset(g.width + 120, y), const Color(0x22643E1C), 0.16);
    }
    s.c.drawRect(Rect.fromLTRB(-120, 5.6, g.width + 120, 6.6), Paint()..color = const Color(0xFF9B7B4A));
    // Rückwand: Fenster und Zeichnungen.
    final felder = (g.width / 11).floor();
    for (var i = 0; i < felder; i++) {
      final x = (i + 0.5) * g.width / felder;
      if (i.isEven) {
        final r = Rect.fromCenter(center: Offset(x, 0.8), width: 6.4, height: 7);
        s.koerper(Path()..addRect(r.inflate(0.5)), const Color(0xFFF7F1DE), h: 0.2);
        s.c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF8EC6E2), Color(0xFFD8ECE8)]));
        s.strich(r.topCenter, r.bottomCenter, const Color(0xFFF7F1DE), 0.4);
      } else {
        for (var k = 0; k < 3; k++) {
          final r = Rect.fromLTWH(x - 3.8 + k * 2.7, 0.4 + (k.isOdd ? 0.7 : 0), 2.2, 2.8);
          s.c.drawRect(r, Paint()..color = const Color(0xFFFBF7EA));
          s.c.drawCircle(r.center, 0.7, Paint()..color = [_signalrot, _blau, _gruen, _gelb][(i + k) % 4]);
        }
      }
    }
  }

  static Path _oval(Offset m, double b, double h) => Path()..addOval(Rect.fromCenter(center: m, width: b, height: h));

  static void _kind(Stift s, Klassenkind k, int nr) {
    final c = s.c;
    const papier = Color(0xFFFBF8EE), strich = Color(0xFF3A2A22);
    s.hauch(const Offset(0.4, 7.2), 4.6, const Color(0x40281406));
    // Haare hinter dem Kopf.
    if (k.lang) s.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-2.5, -2.2, 2.5, 3.4), const Radius.circular(1.8))), k.haar, h: 0, kante: 0);
    if (k.zoepfe) {
      for (final x in const [-1.0, 1.0]) {
        s.koerper(_oval(Offset(2.7 * x, 1.0), 1.3, 3.0), k.haar, h: 0, kante: 0.08);
        c.drawCircle(Offset(2.45 * x, -0.4), 0.38, Paint()..color = _signalrot);
      }
    }
    // Schultern und Hals.
    c.drawRect(const Rect.fromLTRB(-0.7, 1.6, 0.7, 3.2), Paint()..color = ton(k.haut, -0.12));
    s.koerper(
      Path()
        ..moveTo(-3.6, 7)
        ..quadraticBezierTo(-3.6, 2.9, -0.9, 2.6)
        ..quadraticBezierTo(0, 3.3, 0.9, 2.6)
        ..quadraticBezierTo(3.6, 2.9, 3.6, 7)
        ..close(),
      k.hemd,
      h: 0.2,
      kante: 0.1,
    );
    // Kopf und Ohren.
    for (final x in const [-1.0, 1.0]) {
      c.drawCircle(Offset(2.15 * x, 0.2), 0.45, Paint()..color = ton(k.haut, -0.08));
    }
    s.koerper(_oval(Offset.zero, 4.2, 4.6), k.haut, h: 0, glanz: 0.12, tief: 0.12, kante: 0.08);
    // Haare vorn.
    final schopf = Path()
      ..moveTo(-2.2, 0.1)
      ..quadraticBezierTo(-2.7, -3, 0, -3)
      ..quadraticBezierTo(2.7, -3, 2.2, 0.1);
    nr % 3 == 0 ? (schopf..quadraticBezierTo(1.6, -1.5, -0.6, -1.4)..quadraticBezierTo(-1.7, -1.1, -2.2, 0.1)) : nr % 3 == 1 ? (schopf..quadraticBezierTo(1.8, -1.3, 0, -1.9)..quadraticBezierTo(-1.8, -1.3, -2.2, 0.1)) : (schopf..quadraticBezierTo(1.7, -1.0, 0.8, -1.2)..lineTo(0.2, -0.9)..lineTo(-0.5, -1.3)..lineTo(-1.2, -0.9)..quadraticBezierTo(-1.9, -1, -2.2, 0.1));
    s.koerper(schopf..close(), k.haar, h: 0, kante: 0.08);
    if (k.kappe) {
      s.koerper(Path()..addArc(const Rect.fromLTRB(-2.5, -3.5, 2.5, 0.9), math.pi, math.pi)..close(), k.hemd, h: 0.1, kante: 0.1);
      s.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-2.7, -1.6, 2.7, -0.9), const Radius.circular(0.35))), ton(k.hemd, -0.25), h: 0, kante: 0);
    }
    // Gesicht. Wer an der Wolke hängt, sieht zur Seite.
    final schief = k.zeichen == Merkzeichen.wolke ? 0.45 : 0.0, zu = k.zeichen == Merkzeichen.gaehnen || k.zeichen == Merkzeichen.lachen;
    for (final x in const [-0.85, 0.85]) {
      if (zu) {
        c.drawArc(Rect.fromCenter(center: Offset(x, 0.35), width: 0.9, height: 0.7), math.pi, math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.2..strokeCap = StrokeCap.round..color = strich);
      } else {
        c.drawOval(Rect.fromCenter(center: Offset(x, 0.2), width: 0.8, height: 0.9), Paint()..color = const Color(0xFFFFFFFF));
        c.drawCircle(Offset(x + schief * 0.5, 0.25 - schief * 0.4), 0.28, Paint()..color = strich);
      }
    }
    for (final x in const [-1.3, 1.3]) {
      s.hauch(Offset(x, 1.05), 0.6, const Color(0x40D2482F));
    }
    void mund(double breit, double tief) => c.drawArc(Rect.fromCenter(center: const Offset(0, 1.1), width: breit, height: tief), 0.15, math.pi - 0.3, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.18..strokeCap = StrokeCap.round..color = const Color(0xFF8A3A2C));
    void hand(Offset o, [double r = 0.75]) => s.koerper(_oval(o, r * 2, r * 2), k.haut, h: 0.12, kante: 0.06);
    void arm(Offset von, Offset bis) {
      s.strich(von, bis, ton(k.hemd, -0.1), 1.5);
      hand(bis);
    }

    // Tischplatte mit Blatt, davor die Kante.
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-4.6, 6.2, 4.6, 7.4), const Radius.circular(0.2))), const Color(0xFFD9B380), h: 0.3);
    s.koerper(vieleck(const [Offset(-1.6, 6.35), Offset(1.0, 6.35), Offset(1.3, 7.1), Offset(-1.8, 7.1)]), papier, h: 0.05, kante: 0);

    switch (k.zeichen) {
      case Merkzeichen.heft:
        mund(1.1, 0.5);
        s.koerper(Path()..addRect(const Rect.fromLTRB(-2.9, 3.7, 0.9, 6.3)), const Color(0xFF2B3E63), h: 0.25);
        c.drawRect(const Rect.fromLTRB(0.6, 3.85, 1.0, 6.2), Paint()..color = papier);
        s.koerper(Path()..addRect(const Rect.fromLTRB(-2.2, 4.2, 0.0, 5.0)), papier, h: 0, kante: 0);
        hand(const Offset(-1.1, 6.1), 0.65);
      case Merkzeichen.lachen:
        arm(const Offset(2.9, 5.2), const Offset(0.5, 1.75));
        hand(const Offset(-0.35, 1.6), 0.7);
      case Merkzeichen.brille:
        mund(1.2, 0.7);
        for (final x in const [-0.95, 0.95]) {
          c.drawCircle(Offset(x, 0.25), 0.86, Paint()..color = const Color(0x44BFE3F2));
          c.drawCircle(Offset(x, 0.25), 0.86, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.26..color = const Color(0xFF22303A));
        }
        s.strich(const Offset(-0.12, 0.15), const Offset(0.12, 0.15), const Color(0xFF22303A), 0.24);
      case Merkzeichen.umschlag:
        mund(1.0, 0.3);
        s.koerper(Path()..addRect(const Rect.fromLTRB(-2.4, 3.6, 2.2, 6.3)), const Color(0xFFF2E6C8), h: 0.25);
        s.linie(Path()..moveTo(-2.4, 3.6)..lineTo(-0.1, 5.2)..lineTo(2.2, 3.6), const Color(0xFF9A7F4E), 0.18);
        c.drawCircle(const Offset(-0.1, 5.2), 0.42, Paint()..color = const Color(0xFF9A2E2A));
        hand(const Offset(-2.4, 5.6), 0.65);
        hand(const Offset(2.2, 5.6), 0.65);
      case Merkzeichen.schluckauf:
        c.drawOval(Rect.fromCenter(center: const Offset(0, 1.4), width: 0.7, height: 0.9), Paint()..color = const Color(0xFF8A3A2C));
        for (final (x, y, r) in const [(2.7, -1.2, 0.35), (3.3, -2.2, 0.55), (3.9, -3.5, 0.8)]) {
          c.drawCircle(Offset(x, y), r, Paint()..color = const Color(0xDDFFFFFF));
          c.drawCircle(Offset(x, y), r, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.16..color = _lila);
        }
      case Merkzeichen.brot:
        s.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-1.5, 1.0, 1.7, 2.9), const Radius.circular(0.7))), const Color(0xFFC98B4A), h: 0.2);
        s.strich(const Offset(-1.3, 1.95), const Offset(1.5, 1.95), const Color(0xFF7DB354), 0.4);
        hand(const Offset(-1.6, 2.4), 0.65);
        hand(const Offset(1.8, 2.4), 0.65);
      case Merkzeichen.pflaster:
        mund(1.4, 0.6);
        c
          ..save()
          ..translate(1.15, 1.1)
          ..rotate(-0.5);
        s.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-0.95, -0.36, 0.95, 0.36), const Radius.circular(0.3))), const Color(0xFFF7DFA8), h: 0.05, kante: 0.12);
        c.drawRect(const Rect.fromLTRB(-0.3, -0.28, 0.3, 0.28), Paint()..color = const Color(0xFFE2B978));
        c.restore();
      case Merkzeichen.wolke:
        mund(0.8, 0.4);
        for (final (x, y, r) in const [(2.6, -2.7, 0.7), (3.5, -3.1, 0.95), (4.3, -2.7, 0.65)]) {
          c.drawCircle(Offset(x, y), r, Paint()..color = const Color(0xF2FFFFFF));
        }
        arm(const Offset(-3, 5.6), const Offset(-1.4, 2.1));
      case Merkzeichen.achseln:
        mund(0.9, 0.1);
        for (final x in const [-1.0, 1.0]) {
          arm(Offset(2.9 * x, 5.4), Offset(4.1 * x, 3.4));
        }
      case Merkzeichen.melden:
        mund(1.4, 0.9);
        arm(const Offset(2.9, 4.4), const Offset(3.6, -2.4));
      case Merkzeichen.winken:
        mund(1.5, 1.0);
        arm(const Offset(-2.9, 4.6), const Offset(-4.0, 0.4));
        for (var i = 0; i < 2; i++) {
          c.drawArc(Rect.fromCircle(center: const Offset(-4.0, 0.4), radius: 1.2 + i * 0.5), -2.6, 1.1, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.16..color = const Color(0x99402A1C));
        }
      case Merkzeichen.schleife:
        mund(1.3, 0.8);
        for (final x in const [-1.0, 1.0]) {
          s.koerper(vieleck([const Offset(0, -2.9), Offset(1.7 * x, -3.9), Offset(1.7 * x, -2.0)]), const Color(0xFFF4F0E2), h: 0.1);
        }
        c.drawCircle(const Offset(0, -2.9), 0.42, Paint()..color = const Color(0xFFD9CBA8));
      case Merkzeichen.schal:
        mund(1.2, 0.6);
        s.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-2.1, 2.2, 2.1, 3.7), const Radius.circular(0.7))), _signalrot, h: 0.15);
        s.koerper(Path()..addRect(const Rect.fromLTRB(0.5, 3.4, 1.7, 6)), _signalrot, h: 0.1);
        for (var y = 4.0; y < 6; y += 0.9) {
          c.drawRect(Rect.fromLTRB(0.5, y, 1.7, y + 0.35), Paint()..color = papier);
        }
      case Merkzeichen.buch:
        s.koerper(vieleck(const [Offset(-3, 1.6), Offset(0, 2.1), Offset(0, 5.4), Offset(-3, 4.9)]), const Color(0xFFA8452F), h: 0.2);
        s.koerper(vieleck(const [Offset(3, 1.6), Offset(0, 2.1), Offset(0, 5.4), Offset(3, 4.9)]), const Color(0xFF8E3826), h: 0.2);
        hand(const Offset(-3, 4), 0.6);
        hand(const Offset(3, 4), 0.6);
      case Merkzeichen.kaugummi:
        s.koerper(_oval(const Offset(0.1, 1.7), 2.3, 2.3), const Color(0xFFF29BC0), h: 0.1, glanz: 0.6);
      case Merkzeichen.stift:
        mund(1.2, 0.6);
        s.strich(const Offset(1.3, -1.3), const Offset(3.5, 0.5), const Color(0xFFF2C230), 0.5);
        s.strich(const Offset(3.5, 0.5), const Offset(3.85, 0.8), strich, 0.3);
      case Merkzeichen.hut:
        mund(1.2, 0.8);
        s.koerper(vieleck(const [Offset(-2.7, -1.7), Offset(2.7, -1.7), Offset(0.1, -5.0)]), papier, h: 0.15);
        s.strich(const Offset(-2.7, -1.7), const Offset(2.7, -1.7), const Color(0xFFCFC5AA), 0.3);
      case Merkzeichen.gaehnen:
        c.drawOval(Rect.fromCenter(center: const Offset(0, 1.35), width: 1.3, height: 1.5), Paint()..color = const Color(0xFF7A2E26));
        arm(const Offset(-2.9, 5), const Offset(-1.5, 2.3));
      case Merkzeichen.kopfhoerer:
        mund(1.2, 0.7);
        c.drawArc(const Rect.fromLTRB(-2.6, -3.4, 2.6, 2.6), math.pi, math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = const Color(0xFF20262C));
        for (final x in const [-1.0, 1.0]) {
          s.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(2.5 * x, 0.3), width: 1.0, height: 1.8), const Radius.circular(0.4))), const Color(0xFF20262C), h: 0.1);
        }
      case Merkzeichen.apfel:
        mund(1.3, 0.8);
        s.koerper(_oval(const Offset(-2.9, 5.2), 1.9, 1.8), const Color(0xFFC63A2C), h: 0.2, glanz: 0.4);
        s.strich(const Offset(-2.9, 4.4), const Offset(-2.6, 3.7), _braun, 0.24);
        hand(const Offset(-2.7, 6.0), 0.65);
    }
  }
}
