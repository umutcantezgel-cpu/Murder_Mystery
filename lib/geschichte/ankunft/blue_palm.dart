import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Blue Palm, Juli 1986: eine Straße, die sich in der Hitze hinlegt, ein Rezept, ein Koffer mit einem einzigen Buch und
/// ein rosa Schild, das man ein bisschen anstoßen muss.
class AnkunftBluePalm extends Ankunftsbild {
  AnkunftBluePalm(super.look);

  static const _strasse = 0, _rezept = 1, _koffer = 2, _schild = 3;

  @override
  List<String> get atmo => const ['atmo_pool', 'atmo_pool', 'atmo_pool', 'atmo_neon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 0.5,
      tat: Tat.halten((l) => l.auftakt_losgehen, Icons.directions_walk_rounded, dauer: 7.5, klang: (n) => Klang.instanz.spiele('schritt_kies', varianten: 5, laut: 0.45, spuerbar: false)),
    ),
    Augenblick(zeile: 1, nach: 0.6, klang: () => Klang.instanz.spiele('zettel', varianten: 3, laut: 0.6)),
    Augenblick(zeile: 2, nach: 1.4, tat: Tat.tippen((l) => l.ankunft_bp_koffer, Icons.luggage_rounded, mal: 1, klang: (_) => Klang.instanz.spiele('ding_koffer', laut: 0.8))),
    Augenblick(
      zeile: 3,
      nach: 1.8,
      klang: () => Klang.instanz.einmal('ankunft_neon1', laut: 1),
      tat: Tat.tippen((l) => l.ankunft_bp_klopfen, Icons.back_hand_outlined, mal: 3, pause: 0.8, klang: (n) {
        Klang.instanz.spiele('tisch_blech', varianten: 3, laut: 0.5);
        Klang.instanz.spiele('schalter', varianten: 3, laut: 0.5, nach: const Duration(milliseconds: 160));
        // Einmal leuchtet der ganze Name, keine zwei Sekunden lang.
        if (n == 3) Klang.instanz.einmal('ankunft_neon2', laut: 1);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  static const _weg = 150.0;
  static final _palmenFern = aufnahme(_malePalmenFern);
  static final _rand = aufnahme(_maleRand);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 74), t = a.zeit, weg = _weg * a.anteil(_strasse), schmal = s.width < s.height;
    verlauf(c, Rect.fromLTRB(0, -b.hoch - 1, b.breit, 1), const [Color(0xFF2BA8C0), Color(0xFF7FD6CF), Color(0xFFFFE3B0), Color(0xFFFFB48A)], const [0, 0.45, 0.82, 1]);
    final sonne = Offset(b.breit * 0.3, -b.hoch * 0.72);
    schein(c, sonne, 40, const Color(0xFFFFFCE0), 0.85);
    c.drawCircle(sonne, 6.4, Paint()..color = const Color(0xFFFFFEF2));
    // Das Meer, darauf ein Streifen Glitzern.
    c.drawRect(Rect.fromLTRB(0, -9, b.breit, 1), Paint()..color = const Color(0xFF2C97AE));
    for (var i = 0; i < 26; i++) {
      final x = (wuerfel(i) * b.breit + math.sin(t + i) * 0.8), y = -8.6 + 5 * wuerfel(i + 8);
      c.drawLine(Offset(x, y), Offset(x + 1.5 + 3 * wuerfel(i + 3), y), strich(const Color(0xFFFFFFFF).withValues(alpha: 0.35 + 0.35 * math.sin(t * 3 + i * 1.7)), 0.3));
    }
    void ebene(double anteil, double wieder, ui.Picture p) {
      c
        ..save()
        ..translate(-((weg * anteil) % wieder), 0)
        ..drawPicture(p)
        ..restore();
    }

    ebene(0.3, 90, _palmenFern);
    // Die Straße legt sich hin: Sie hängt zwischen den Masten durch und atmet.
    _dieStrasse(c, b, weg, t);
    c
      ..save()
      ..translate(-weg, 0)
      ..drawPicture(_rand);
    _pelikan(c, const Offset(96, -20.6), t);
    c.restore();
    final x = b.breit * (schmal ? 0.24 : 0.3), schildX = x + (schmal ? 38 : 48) + _weg - weg;
    _motel(c, Offset(schildX + 34, 0));
    _dasSchild(c, Offset(schildX, 1), a, t);
    _dich(c, Offset(x, _boden(x, weg, t) + 1.2), a, weg, t);
    _flimmern(c, b, t);
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
    if (a.i == _rezept || a.i == _koffer && a.her(_koffer) < 0.6) _maleRezept(c, s, a);
    if (a.i == _koffer) _maleKoffer(c, s, a);
  }

  /// So tief hängt die Straße an dieser Stelle durch.
  static double _boden(double x, double weg, double t) => 1.7 * math.sin((x + weg) * 0.075) + 0.35 * math.sin(t * 1.4 + (x + weg) * 0.2);

  static void _dieStrasse(Canvas c, Buehne b, double weg, double t) {
    Path kante(double ab, double tiefer) {
      final p = Path()..moveTo(-2, ab + _boden(-2, weg, t) * tiefer);
      for (var x = 0.0; x <= b.breit + 3; x += 3) {
        p.lineTo(x, ab + _boden(x, weg, t) * tiefer);
      }
      return p;
    }

    Path flaeche(double ab, double tiefer) => kante(ab, tiefer)
      ..lineTo(b.breit + 3, b.tief + 1)
      ..lineTo(-2, b.tief + 1)
      ..close();
    c
      ..drawPath(flaeche(-3, 0.4), Paint()..color = const Color(0xFFF0D6A0))
      ..drawPath(flaeche(1, 1), Paint()..color = const Color(0xFF6E6478))
      ..drawPath(kante(1, 1), strich(const Color(0xFFD9CFE0), 0.6));
    // Der Mittelstreifen fließt mit.
    for (var i = 0; i < 14; i++) {
      final x = ((i * 14.0 - weg) % (14 * 14)) - 14;
      if (x > b.breit) continue;
      final y = 7 + _boden(x, weg, t);
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + 4, y + 0.6 + 0.4 * math.sin(t * 2 + i), x + 8, 7 + _boden(x + 8, weg, t)), strich(const Color(0xFFFFD35C), 1.2));
    }
    c.drawPath(flaeche(15, 1), Paint()..color = const Color(0xFFE9C98C));
  }

  static void _palme(Canvas c, Offset o, double g, Color f, Color blatt, [double neigt = 1]) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g * neigt, g)
      ..drawPath(Path()..moveTo(-1.3, 0)..cubicTo(-0.6, -12, 1.4, -22, 5, -33)..lineTo(6.6, -32.6)..cubicTo(3.6, -22, 1.6, -12, 1.5, 0)..close(), Paint()..color = f);
    for (final (w, l) in const [(-2.9, 14.0), (-2.4, 13.0), (-1.85, 11.0), (-1.2, 11.0), (-0.7, 13.0), (-0.15, 14.0), (0.4, 11.0), (-3.5, 11.0)]) {
      final z = Offset(math.cos(w), math.sin(w)) * l, m = const Offset(5.8, -33);
      c.drawPath(Path()..moveTo(m.dx, m.dy)..quadraticBezierTo(m.dx + z.dx * 0.55, m.dy + z.dy * 0.7 - 5, m.dx + z.dx, m.dy + z.dy + 4)..quadraticBezierTo(m.dx + z.dx * 0.5, m.dy + z.dy * 0.6 - 1, m.dx, m.dy)..close(), Paint()..color = blatt);
    }
    c.restore();
  }

  static void _malePalmenFern(Canvas c) {
    for (var i = 0; i < 6; i++) {
      final x = i * 45.0;
      _palme(c, Offset(x + 6, -3), 0.62, const Color(0xFF7A5F78), const Color(0xFF3F8C86), i.isEven ? 1 : -1);
      _palme(c, Offset(x + 14, -3), 0.46, const Color(0xFF7A5F78), const Color(0xFF4E9C92), i.isEven ? -1 : 1);
    }
  }

  static void _maleRand(Canvas c) {
    // Masten mit schlaffen Drähten.
    for (var i = -1; i < 7; i++) {
      final x = 20 + i * 42.0;
      c
        ..drawRect(Rect.fromLTRB(x - 0.6, -42, x + 0.6, 0), Paint()..color = const Color(0xFF6B4F4A))
        ..drawRect(Rect.fromLTRB(x - 4, -40, x + 4, -39), Paint()..color = const Color(0xFF6B4F4A));
      for (final dx in const [-3.4, 3.4]) {
        c.drawPath(Path()..moveTo(x + dx, -40)..quadraticBezierTo(x + dx + 21, -30, x + dx + 42, -40), strich(const Color(0x994A3B44), 0.25));
      }
    }
    _palme(c, const Offset(56, 0), 1.06, const Color(0xFF9A6E52), const Color(0xFF1F8F78));
    _palme(c, const Offset(128, 0), 1.18, const Color(0xFF9A6E52), const Color(0xFF259C80), -1);
    // Briefkasten und Flamingo.
    c
      ..drawRect(const Rect.fromLTRB(33.4, -9, 34.6, 1), Paint()..color = const Color(0xFFF4EFE2))
      ..drawRRect(RRect.fromLTRBAndCorners(30.6, -13.4, 38, -8.6, topLeft: const Radius.circular(2.4), topRight: const Radius.circular(2.4)), Paint()..color = const Color(0xFF3E9FB8))
      ..drawRect(const Rect.fromLTRB(36.6, -15.6, 37.2, -11), Paint()..color = const Color(0xFFE2453C))
      ..drawRect(const Rect.fromLTRB(36.6, -15.6, 39, -14), Paint()..color = const Color(0xFFE2453C));
    for (final (x, g) in const [(72.0, 1.0), (79.0, 0.8), (150.0, 0.9)]) {
      c
        ..save()
        ..translate(x, 0.6)
        ..scale(g)
        ..drawLine(const Offset(0, 0), const Offset(0, -6), strich(const Color(0xFF4A3B44), 0.35))
        ..drawPath(Path()..moveTo(-4, -8)..quadraticBezierTo(0, -11.6, 3.4, -8)..quadraticBezierTo(0, -4.6, -4, -8)..close(), Paint()..color = const Color(0xFFFF7FA3))
        ..drawPath(Path()..moveTo(2.6, -8.4)..cubicTo(6, -10, 1.6, -13, 4.4, -15), strich(const Color(0xFFFF7FA3), 0.9))
        ..drawLine(const Offset(4.4, -15), const Offset(6, -14), strich(const Color(0xFF3B2A33), 0.7))
        ..restore();
    }
    // Der Pfahl, auf dem der Pelikan wohnt.
    c.drawRect(const Rect.fromLTRB(94.6, -13, 97.4, 1), Paint()..color = const Color(0xFF7A5A4A));
  }

  static void _pelikan(Canvas c, Offset o, double t) {
    final nickt = math.sin(t * 0.9) * 0.08;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawPath(Path()..moveTo(-6, 5)..cubicTo(-5, -1, 2, -2, 3.6, 2)..cubicTo(4, 6, 0, 8, -6, 5)..close(), Paint()..color = const Color(0xFFF7F1E4))
      ..drawPath(Path()..moveTo(-6.6, 5.2)..cubicTo(-4, 1.6, 0, 1.6, 1, 4)..quadraticBezierTo(-2, 6.4, -6.6, 5.2)..close(), Paint()..color = const Color(0xFFD9CDB8))
      ..drawLine(const Offset(-0.4, 7), const Offset(-0.4, 8), strich(const Color(0xFFF2A341), 0.6))
      ..translate(2.6, 1)
      ..rotate(nickt)
      ..drawPath(Path()..moveTo(-1, 1)..cubicTo(2.6, -1, -1, -5, 1.4, -7), strich(const Color(0xFFF7F1E4), 1.7))
      ..drawPath(Path()..moveTo(1.4, -7.8)..lineTo(10, -4.4)..quadraticBezierTo(5, -2.6, 2, -5.6)..close(), Paint()..color = const Color(0xFFF2A341))
      ..drawCircle(const Offset(1.6, -7.2), 0.3, Paint()..color = const Color(0xFF23202A))
      ..restore();
  }

  static void _flimmern(Canvas c, Buehne b, double t) {
    for (var i = 0; i < 8; i++) {
      final y = -1 - i * 1.6, p = Path()..moveTo(0, y);
      for (var x = 0.0; x <= b.breit + 3; x += 3) {
        p.lineTo(x, y + 0.6 * math.sin(x * 0.33 + t * (4 + i * 0.7) + i * 2));
      }
      c.drawPath(p, strich(const Color(0x24FFFFFF), 0.6));
    }
  }

  void _dich(Canvas c, Offset o, Ankunftsstand a, double weg, double t) {
    final klopft = a.i == _schild && a.mal > 0 ? stoss(a.seit, 0.45) : 0.0, wischt = a.i == _strasse && a.tempo < 0.1 ? stoss(t % 4 - 1, 1.4) : 0.0;
    c
      ..save()
      ..translate(o.dx, o.dy);
    _du.male(
      c,
      weg: weg,
      tempo: a.i == _strasse ? a.tempo : 0,
      licht: 1,
      zeit: t,
      hand: klopft > 0 ? Offset(5 + 4 * klopft, -20) : wischt > 0.05 ? Offset(2 + 1.6 * wischt, -13 - 12 * wischt) : null,
      beugt: klopft * 0.1,
      inDerAnderen: a.i == _koffer ? null : (c) => c
        ..drawRRect(RRect.fromLTRBR(-5, 0.6, 5, 8, const Radius.circular(0.9)), Paint()..color = const Color(0xFF3F7F8C))
        ..drawRect(const Rect.fromLTRB(-5, 3.6, 5, 4.4), Paint()..color = const Color(0xFF2B5C68))
        ..drawArc(const Rect.fromLTRB(-1.4, -0.8, 1.4, 1.8), math.pi, math.pi, false, strich(const Color(0xFF2B5C68), 0.6)),
      amKopf: (c) => c
        // Sonnenbrille, und eine Schweißperle.
        ..drawRRect(RRect.fromLTRBR(0.7, -0.9, 2.3, 0.2, const Radius.circular(0.4)), Paint()..color = const Color(0xFF17131A))
        ..drawLine(const Offset(-0.6, -0.7), const Offset(0.9, -0.6), strich(const Color(0xFF17131A), 0.25))
        ..drawCircle(Offset(1.2, 0.8 + 1.4 * ((t * 0.5) % 1)), 0.28, Paint()..color = Color.fromRGBO(190, 236, 250, 1 - (t * 0.5) % 1)),
    );
    c.restore();
  }

  // ------------------------------------------------------------------ Das Motel und sein Schild

  static void _motel(Canvas c, Offset o) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRect(const Rect.fromLTRB(-14, -22, 90, 1), Paint()..color = const Color(0xFFFFC2B0))
      ..drawRect(const Rect.fromLTRB(-17, -25, 92, -22), Paint()..color = const Color(0xFF2FA8A0))
      ..drawRect(const Rect.fromLTRB(-14, -2.6, 90, 1), Paint()..color = const Color(0xFFE79C90));
    for (var i = 0; i < 5; i++) {
      final x = -8.0 + i * 19;
      c
        ..drawRect(Rect.fromLTRB(x, -15.6, x + 6.4, 1), Paint()..color = const Color(0xFF2FA8A0))
        ..drawCircle(Offset(x + 5.2, -7), 0.4, Paint()..color = const Color(0xFFFFE08A))
        ..drawRect(Rect.fromLTRB(x + 8.4, -15.6, x + 16, -7), Paint()..color = const Color(0xFF9BE3E0))
        ..drawPath(Path()..moveTo(x + 8.4, -15.6)..lineTo(x + 16, -15.6)..lineTo(x + 8.4, -9)..close(), Paint()..color = const Color(0x55FFFFFF))
        ..drawRect(Rect.fromLTRB(x + 7.8, -7, x + 16.6, -6), Paint()..color = const Color(0xFFFFF3E0));
    }
    c.restore();
  }

  /// „Blue Pa…“: Nur die ersten sieben Zeichen leuchten. Nach dem dritten Klopfen einmal alle.
  void _dasSchild(Canvas c, Offset o, Ankunftsstand a, double t) {
    final worte = zitat(3).split(' '), klopft = a.i == _schild && a.mal > 0 ? stoss(a.seit, 0.5) : 0.0, ganz = a.i == _schild ? a.fertigHer(_schild) : -1.0;
    final wackelt = klopft * 0.035 * math.sin(t * 46);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(wackelt)
      ..drawRect(const Rect.fromLTRB(-1.3, -32, 1.3, 0), Paint()..color = const Color(0xFFF4EFE2))
      ..drawRect(const Rect.fromLTRB(9.4, -32, 12, 0), Paint()..color = const Color(0xFFF4EFE2))
      ..drawRect(const Rect.fromLTRB(-3, -1, 14, 1), Paint()..color = const Color(0xFFC9BFB0));
    // Tafel mit Pfeil.
    c
      ..drawPath(Path()..moveTo(-9, -31)..lineTo(24, -31)..lineTo(24, -28)..lineTo(33, -28)..lineTo(28, -22)..lineTo(12, -22)..lineTo(12, -27)..lineTo(-9, -27)..close(), Paint()..color = const Color(0xFFFFD35C))
      ..drawRRect(RRect.fromLTRBR(-11, -56, 25, -29, const Radius.circular(3)), Paint()..color = const Color(0xFFD6437F))
      ..drawRRect(RRect.fromLTRBR(-9.6, -54.6, 23.6, -30.4, const Radius.circular(2.2)), Paint()..color = const Color(0xFFFF7FAE))
      ..drawRRect(RRect.fromLTRBR(-9.6, -54.6, 23.6, -30.4, const Radius.circular(2.2)), strich(const Color(0xFFFFC2D8), 0.5));
    var n = 0;
    final alles = ganz >= 0 && ganz < 1.9 && !(ganz < 0.35 && (ganz * 22).floor().isOdd);
    for (final (i, wort) in worte.indexed) {
      final gross = 9.4, y = -48.6 + i * 7.7;
      const stil = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1);
      // Buchstabe für Buchstabe, damit jeder für sich ausfallen kann.
      final breiten = [for (final z in wort.split('')) schreibe(c, z, Offset.zero, gross: gross, farbe: const Color(0xFFFFFFFF), stil: stil, alpha: 0).width + 0.45];
      var x = 1.6 - breiten.fold(0.0, (p, w) => p + w) / 2;
      for (final (k, z) in wort.split('').indexed) {
        final an = alles || n < 6 && (n != 5 || math.sin(t * 13) + math.sin(t * 7.3) > -1.1) || klopft > 0.1 && wuerfel((t * 16).floor() + n * 7) > 0.55;
        final m = Offset(x + breiten[k] / 2, y);
        if (an) schein(c, m, 7, const Color(0xFF7DF3FF), 0.5);
        schreibe(c, z, m, gross: gross, farbe: an ? const Color(0xFFF2FFFF) : const Color(0xFFB03A6C), stil: stil);
        x += breiten[k];
        n++;
      }
    }
    if (alles) schein(c, const Offset(7, -42), 38, const Color(0xFFFFB3E0), 0.55);
    // Die Palme daneben leuchtet, wie sie will.
    final p = math.sin(t * 2.2) > -0.4 || alles;
    _palme(c, const Offset(14, -32.4), 0.48, p ? const Color(0xFFFFF1B8) : const Color(0xFF8C6A78), p ? const Color(0xFF6BFFB8) : const Color(0xFF4E7F74));
    c.restore();
  }

  // ------------------------------------------------------------------ Rezept und Koffer

  /// Drei Verordnungen: nicht arbeiten, nicht fragen, viel Wasser.
  static void _maleRezept(Canvas c, Size s, Ankunftsstand a) {
    final geht = a.i == _koffer ? sanft(a.her(_koffer), 0, 0.45) : 0.0, auf = Curves.easeOutBack.transform((a.her(_rezept) / 0.6).clamp(0.0, 1.0)), schmal = s.width < s.height;
    final h = schmal ? s.height * 0.4 : s.height * 0.6;
    c
      ..drawRect(Offset.zero & s, Paint()..color = Color.fromRGBO(20, 10, 24, 0.42 * auf.clamp(0, 1) * (1 - geht)))
      ..save()
      ..translate(s.width / 2, s.height * (schmal ? 0.32 : 0.38) + s.height * (1 - auf + geht))
      ..rotate(0.03)
      ..scale(h / 100);
    const r = Rect.fromLTRB(-36, -50, 36, 50), tinte = Color(0xFF2F5C8C), rot = Color(0xFFD9403C);
    c
      ..drawRect(r.shift(const Offset(1.6, 2.4)), Paint()..color = const Color(0x66000000))
      ..drawRect(r, Paint()..color = const Color(0xFFFDFBF3))
      ..drawRect(const Rect.fromLTRB(-36, -50, 36, -36), Paint()..color = const Color(0xFF7FD6CF))
      // Kreuz und Schlange im Kopf, dann drei Zeilen.
      ..drawRect(const Rect.fromLTRB(-30, -45, -22, -42.4), Paint()..color = Colors.white)
      ..drawRect(const Rect.fromLTRB(-27.3, -47.7, -24.7, -39.7), Paint()..color = Colors.white);
    for (var i = 0; i < 3; i++) {
      c.drawLine(Offset(-14, -45.6 + i * 2.6), Offset(i == 2 ? 10 : 26, -45.6 + i * 2.6), strich(const Color(0xCCFFFFFF), 0.8));
    }
    for (var i = 0; i < 3; i++) {
      final da = sanft(a.her(_rezept), 0.8 + i * 1.5, 1.25 + i * 1.5), y = -21.0 + i * 25;
      if (da <= 0) continue;
      c
        ..save()
        ..translate(-14, y)
        ..scale(0.6 + 0.4 * da);
      switch (i) {
        case 0:
          // Eine Lupe.
          c
            ..drawCircle(const Offset(-1.6, -1.6), 6, strich(tinte, 1.7))
            ..drawLine(const Offset(3, 3), const Offset(9, 9), strich(tinte, 2.6));
        case 1:
          schreibe(c, '?', const Offset(0, 0), gross: 20, farbe: tinte, stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
        default:
          c
            ..drawPath(Path()..moveTo(-6, -9)..lineTo(6, -9)..lineTo(4.6, 9)..lineTo(-4.6, 9)..close(), strich(tinte, 1.4))
            ..drawPath(Path()..moveTo(-5.4, -3 + math.sin(a.zeit * 3) * 0.6)..quadraticBezierTo(0, -4.4, 5.4, -3 - math.sin(a.zeit * 3) * 0.6)..lineTo(4.4, 8.2)..lineTo(-4.4, 8.2)..close(), Paint()..color = const Color(0xFF7CCBE8));
      }
      c.restore();
      if (i < 2) {
        final z = sanft(a.her(_rezept), 1.2 + i * 1.5, 1.5 + i * 1.5);
        if (z > 0) c.drawLine(Offset(-25, y + 10), Offset(-25 + 22 * z, y + 10 - 20 * z), strich(rot, 2.2));
      } else {
        for (var k = 0; k < 3; k++) {
          c.drawPath(Path()..moveTo(6.0 + k * 9, y + 4)..quadraticBezierTo(2.4 + k * 9, y + 1, 6.0 + k * 9, y - 5)..quadraticBezierTo(9.6 + k * 9, y + 1, 6.0 + k * 9, y + 4)..close(), Paint()..color = const Color(0xFF7CCBE8));
        }
      }
      if (i < 2) {
        // Daneben, was man stattdessen tut: Liegestuhl und Kaffee.
        c
          ..save()
          ..translate(17, y);
        if (i == 0) {
          c
            ..drawPath(Path()..moveTo(-11, 7)..lineTo(6, 7)..lineTo(12, -6), strich(const Color(0xFFE79C3C), 1.8))
            ..drawLine(const Offset(-8, 7), const Offset(-8, 11), strich(const Color(0xFFE79C3C), 1.4))
            ..drawLine(const Offset(6, 7), const Offset(6, 11), strich(const Color(0xFFE79C3C), 1.4))
            ..drawCircle(const Offset(-6, -6), 4, Paint()..color = const Color(0xFFFFD35C));
        } else {
          c
            ..drawPath(Path()..moveTo(-7, -4)..lineTo(6, -4)..quadraticBezierTo(5, 7, 1, 7)..lineTo(-2, 7)..quadraticBezierTo(-6, 7, -7, -4)..close(), Paint()..color = const Color(0xFFD6437F))
            ..drawArc(const Rect.fromLTRB(3.4, -3, 10, 4), -1.4, 3, false, strich(const Color(0xFFD6437F), 1.4))
            ..drawPath(Path()..moveTo(-1, -7)..quadraticBezierTo(1.4, -9.4, -1, -12)..quadraticBezierTo(-3.4, -14.6, -1, -17), strich(const Color(0x882F5C8C), 0.9));
        }
        c.restore();
      }
    }
    // Die Unterschrift kann niemand lesen.
    c.drawPath(Path()..moveTo(6, 43)..cubicTo(10, 37, 12, 47, 16, 41)..cubicTo(18, 38, 20, 46, 24, 41)..lineTo(31, 40), strich(tinte, 0.8));
    c.restore();
  }

  void _maleKoffer(Canvas c, Size s, Ankunftsstand a) {
    final da = Curves.easeOutBack.transform(((a.her(_koffer) - 0.35) / 0.6).clamp(0.0, 1.0)), auf = a.anteil(_koffer), schmal = s.width < s.height;
    if (da <= 0) return;
    final b = schmal ? s.width * 0.86 : s.height * 0.84;
    c
      ..drawRect(Offset.zero & s, Paint()..color = Color.fromRGBO(20, 10, 24, 0.42 * da.clamp(0, 1)))
      ..save()
      ..translate(s.width / 2, s.height * (schmal ? 0.38 : 0.47) + s.height * (1 - da))
      ..scale(b / 100);
    const leder = Color(0xFF3F7F8C), dunkel = Color(0xFF2B5C68), futter = Color(0xFFF0C9B0), metall = Color(0xFFE6D9B0);
    final klapp = math.cos(auf * math.pi * 0.82);
    c.drawOval(const Rect.fromLTRB(-46, 20, 46, 28), Paint()..color = const Color(0x55000000));
    if (klapp < 0) {
      // Der offene Deckel steht hinten hoch.
      final h = 36 * -klapp;
      c
        ..drawRRect(RRect.fromLTRBR(-42, -16 - h, 42, -10, const Radius.circular(3)), Paint()..color = dunkel)
        ..drawRRect(RRect.fromLTRBR(-39, -13.6 - h * 0.94, 39, -11, const Radius.circular(2)), Paint()..color = futter);
      for (var i = 0; i < 5; i++) {
        c.drawLine(Offset(-30.0 + i * 15, -13 - h * 0.9), Offset(-30.0 + i * 15, -11), strich(const Color(0x33A85C45), 0.7));
      }
    }
    c
      ..drawPath(Path()..moveTo(-42, -12)..lineTo(42, -12)..lineTo(44, 4)..lineTo(-44, 4)..close(), Paint()..color = futter)
      ..drawPath(Path()..moveTo(-42, -12)..lineTo(42, -12)..lineTo(41, -8)..lineTo(-41, -8)..close(), Paint()..color = const Color(0x33A85C45));
    if (auf > 0.4) {
      // Nur ein Buch, und zwischen den Seiten ein schmaler Papierstreifen.
      final hoch = sanft(auf, 0.5, 1) * 9 + (a.fertigHer(_koffer) >= 0 ? 0.6 * math.sin(a.zeit * 2) : 0);
      c
        ..save()
        ..translate(0, 1 - hoch)
        ..rotate(-0.06);
      schein(c, const Offset(0, -6), 34, const Color(0xFFFFF1C4), 0.6 * sanft(auf, 0.5, 1));
      c
        ..drawRRect(RRect.fromLTRBR(-15.4, -21, 16.2, 11.4, const Radius.circular(1.2)), Paint()..color = const Color(0xFF43261B))
        ..drawRect(const Rect.fromLTRB(-14, 8, 15.4, 10.4), Paint()..color = const Color(0xFFEFE3C6))
        ..drawRRect(RRect.fromLTRBR(-15.4, -21, 15, 8.4, const Radius.circular(1.2)), Paint()..color = const Color(0xFF7A3B2A))
        ..drawRect(const Rect.fromLTRB(-15.4, -21, -11.4, 8.4), Paint()..color = const Color(0xFF5C2A1E))
        ..drawRRect(RRect.fromLTRBR(-7.6, -15, 11.6, -3.6, const Radius.circular(0.8)), Paint()..color = const Color(0xFFEFE3C6));
      schreibe(c, 'Brandt', const Offset(2, -10.6), gross: 6, farbe: const Color(0xFF2B2430), stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1));
      schreibe(c, 'II', const Offset(2, -5.8), gross: 3.2, farbe: const Color(0xFF7A3B2A), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
      c
        ..drawPath(Path()..moveTo(6, 9)..lineTo(9.4, 9)..lineTo(9.8, 18)..lineTo(8, 17)..lineTo(6.6, 18.2)..close(), Paint()..color = const Color(0xFFFBF6E6))
        ..restore();
    }
    // Vorderwand mit Schlössern, davor der zugeklappte Deckel.
    c
      ..drawRRect(RRect.fromLTRBAndCorners(-44, 3, 44, 24, bottomLeft: const Radius.circular(3), bottomRight: const Radius.circular(3)), Paint()..color = leder)
      ..drawRect(const Rect.fromLTRB(-44, 3, 44, 5.4), Paint()..color = metall);
    if (klapp >= 0) {
      c
        ..drawRRect(RRect.fromLTRBAndCorners(-44, 4 - 24 * klapp, 44, 5, topLeft: const Radius.circular(3), topRight: const Radius.circular(3)), Paint()..color = leder)
        ..drawRect(const Rect.fromLTRB(-44, 3, 44, 4.4), Paint()..color = dunkel);
    }
    for (final x in const [-26.0, 26.0]) {
      c
        ..drawRRect(RRect.fromLTRBR(x - 3.4, 1.6, x + 3.4, 9, const Radius.circular(0.8)), Paint()..color = metall)
        ..drawCircle(Offset(x, 6.4), 0.9, Paint()..color = const Color(0xFF6B5A3A));
    }
    c
      ..drawPath(Path()..moveTo(-9, 11)..quadraticBezierTo(0, 19, 9, 11), strich(dunkel, 2.4))
      // Ein Aufkleber: Palme.
      ..drawCircle(const Offset(-14, 14), 5, Paint()..color = const Color(0xFFFFD35C));
    _palme(c, const Offset(-15, 18), 0.2, const Color(0xFF7A3B2A), const Color(0xFF1F8F78));
    c.restore();
  }
}
