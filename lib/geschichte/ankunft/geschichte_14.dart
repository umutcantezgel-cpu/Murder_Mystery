import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'theater.dart';
import 'winter.dart';

/// Die Maske bleibt auf: ein Kuchen, der heute rund ist, eine Frage, für die man tanzen muss, ein Kostüm wie echt, und
/// einer ohne Maske.
class AnkunftMaske extends Ankunftsbild {
  AnkunftMaske(super.look);

  static const _krapfen = 0, _kasse = 1, _treppe = 2;

  @override
  List<String> get atmo => const ['atmo_salon', 'atmo_salon', 'atmo_schnee', 'atmo_salon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 1.8,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g14_beissen, Icons.bakery_dining_rounded, mal: 3, pause: 0.7, ab: 1.4, klang: (n) {
        Klang.instanz.spiele('hand_teig', varianten: 3, laut: 0.6);
        if (n == 2) Klang.instanz.spiele('hand_platsch', varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 380));
      }),
    ),
    Augenblick(
      zeile: 1,
      nach: 1.8,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g14_fragen, Icons.theater_comedy_rounded, mal: 3, pause: 2.3, ab: 1.4, klang: (_) {
        Klang.instanz.spiele('bunt_tusch', varianten: 2, laut: 0.45, nach: const Duration(milliseconds: 450));
        for (var i = 0; i < 4; i++) {
          Klang.instanz.spiele('schritt_holz', varianten: 5, laut: 0.4, nach: Duration(milliseconds: 700 + 360 * i), spuerbar: false);
        }
      }),
    ),
    Augenblick(
      zeile: 2,
      nach: 2.2,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g14_hinauf, Icons.stairs_rounded, dauer: 6, ab: 0.5, klang: (z) {
        if (z.isOdd) Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.5, spuerbar: false);
        if (z == 13) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.8);
      }),
    ),
    Augenblick(
      zeile: 3,
      nach: 2,
      tat: Tat.halten((l) => l.ankunft_g14_walter, Icons.mail_outline_rounded, dauer: 4.5, ab: 0.6, klang: (z) {
        if (z % 3 == 1) Klang.instanz.spiele('schritt_teppich', varianten: 5, laut: 0.5, spuerbar: false);
        if (z == 19) Klang.instanz.spiele('blatt', varianten: 4, laut: 0.7);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false);
  static const _gold = Color(0xFFD7AE5C);

  static final _eule = Mensch('#7a5a3a', '#b48a5e', '#6b4f35', kopf: 'kopftuch', tuch: '#6b4f35', kleid: true),
      _schneemann = Mensch('#f1f4f7', '#f7f9fb', '#e6ebf0', breit: 1.24),
      _wetter = Mensch('#6f93b8', '#f3d9a0', '#f2c230', kleid: true),
      _brief = Mensch('#d3bf97', '#e8c39c', '#2b1f1a', kopf: 'kopftuch', tuch: '#2b1f1a', kleid: true),
      _pirat = Mensch('#24426b', '#efc9a6', '#5b3a22', breit: 0.8, hoch: 0.74);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 64), schmal = s.width < s.height;
    switch (a.i) {
      case _krapfen:
        _buffet(c, b, a, schmal);
      case _kasse:
        _regel(c, b, a, schmal);
      case _treppe:
        _draussen(c, b, a, schmal);
      default:
        _ohneMaske(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Wer hier wer ist

  static void _alsEule(Canvas c) {
    for (final x in const [-1.6, 1.4]) {
      c.drawPath(Path()..moveTo(x - 1, -2.6)..lineTo(x - 0.4, -5.2)..lineTo(x + 1.2, -2.9)..close(), Paint()..color = const Color(0xFF5A402A));
    }
    c
      ..drawCircle(const Offset(0.4, -0.4), 1.7, Paint()..color = const Color(0xFFF1E0B8))
      ..drawCircle(const Offset(2.6, -0.4), 1.4, Paint()..color = const Color(0xFFF1E0B8))
      ..drawCircle(const Offset(0.7, -0.4), 0.8, Paint()..color = const Color(0xFF1B1620))
      ..drawCircle(const Offset(2.7, -0.4), 0.7, Paint()..color = const Color(0xFF1B1620))
      ..drawPath(Path()..moveTo(1.2, 0.6)..lineTo(2.4, 0.6)..lineTo(1.9, 2)..close(), Paint()..color = const Color(0xFFE0A030));
  }

  static void _alsSchneemann(Canvas c) {
    c
      ..drawCircle(const Offset(0, -0.4), 3.6, Paint()..color = const Color(0xFFF7F9FB))
      ..drawPath(Path()..moveTo(2.4, -0.8)..lineTo(6.6, 0.2)..lineTo(2.4, 0.8)..close(), Paint()..color = const Color(0xFFE8812E))
      ..drawCircle(const Offset(1.7, -1.6), 0.45, Paint()..color = const Color(0xFF1B1620))
      ..drawRect(const Rect.fromLTRB(-3.6, -4, 3.4, -3), Paint()..color = const Color(0xFF241C28))
      ..drawRect(const Rect.fromLTRB(-2.4, -8, 2.2, -3.4), Paint()..color = const Color(0xFF241C28))
      ..drawRect(const Rect.fromLTRB(-2.4, -4.8, 2.2, -4), Paint()..color = const Color(0xFFC0392B));
    for (var i = 0; i < 4; i++) {
      c.drawCircle(Offset(0.8 + i * 0.6, 1.2 + 0.3 * math.sin(i * 1.0)), 0.22, Paint()..color = const Color(0xFF1B1620));
    }
  }

  static void _alsWetter(Canvas c, double t) {
    c
      ..save()
      ..translate(-1.4, -1.8)
      ..rotate(t * 0.4);
    for (var i = 0; i < 9; i++) {
      final w = i * 2 * math.pi / 9;
      c.drawLine(Offset(math.cos(w), math.sin(w)) * 3.4, Offset(math.cos(w), math.sin(w)) * 5, strich(const Color(0xFFFFC93C), 0.8));
    }
    c
      ..restore()
      ..drawCircle(const Offset(2, -3.6), 1.7, Paint()..color = const Color(0xFFE8EEF4))
      ..drawCircle(const Offset(4, -3.2), 1.3, Paint()..color = const Color(0xFFD3DEE8))
      ..drawCircle(const Offset(0.4, -3), 1.2, Paint()..color = const Color(0xFFD3DEE8));
    for (var i = 0; i < 3; i++) {
      final v = (t * 0.9 + i / 3) % 1;
      c.drawLine(Offset(1.4 + i * 1.3, -1.8 + 4 * v), Offset(1.2 + i * 1.3, -1 + 4 * v), strich(const Color(0xFF6FA8C6).withValues(alpha: 1 - v), 0.35));
    }
  }

  /// Zwischen Hals und Knie ein Briefumschlag, mit Marke und Klappe.
  static void _alsBrief(Canvas c, Offset o, bool links) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRect(const Rect.fromLTRB(-6, -19, 6, -6), Paint()..color = const Color(0xFFF1E6D2))
      ..drawPath(Path()..moveTo(-6, -19)..lineTo(0, -12.4)..lineTo(6, -19), strich(const Color(0xFFB9A67E), 0.45))
      ..drawPath(Path()..moveTo(-6, -6)..lineTo(-1.4, -12), strich(const Color(0xFFB9A67E), 0.35))
      ..drawPath(Path()..moveTo(6, -6)..lineTo(1.4, -12), strich(const Color(0xFFB9A67E), 0.35))
      ..drawRect(Rect.fromLTWH(links ? -5.2 : 2.6, -10.2, 2.6, 3.2), Paint()..color = const Color(0xFFC0503C))
      ..restore();
  }

  void _gast(Canvas c, int wer, Offset o, double t, {bool links = false, double weg = 0, double tempo = 0, double nickt = 0, Offset? hand, Offset? andere}) {
    switch (wer) {
      case 0:
        _eule.male(c, o, zeit: t, links: links, weg: weg, tempo: tempo, nickt: nickt, hand: hand, andere: andere, amKopf: _alsEule);
      case 1:
        _schneemann.male(c, o, zeit: t, links: links, weg: weg, tempo: tempo, nickt: nickt, hand: hand, andere: andere, amKopf: _alsSchneemann);
      case 2:
        _wetter.male(c, o, zeit: t, links: links, weg: weg, tempo: tempo, nickt: nickt, hand: hand, andere: andere, amKopf: (c) => _alsWetter(c, t));
      case 3:
        _brief.male(c, o, zeit: t, links: links, weg: weg, tempo: tempo, nickt: nickt, hand: hand, andere: andere);
        _alsBrief(c, o, links);
      default:
        _pirat.male(c, o, zeit: t, links: links, weg: weg, tempo: tempo, nickt: nickt, hand: hand, andere: andere, hutDafuer: (c) => c
          ..drawRect(const Rect.fromLTRB(-2.9, -3.6, 3.6, -2.2), Paint()..color = const Color(0xFF17131A))
          ..drawPath(Path()..moveTo(-3.2, -3.4)..quadraticBezierTo(-3.4, -5.6, 0, -5.4)..quadraticBezierTo(3, -5.6, 2.8, -3.4)..close(), Paint()..color = const Color(0xFFF7F0DF))
          ..drawCircle(const Offset(1.6, -4.2), 0.5, Paint()..color = _gold));
    }
  }

  // ------------------------------------------------------------------ Der Kuchen ist heute rund

  void _buffet(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal;
    Theater.foyer(c, b, t);
    // Hinten feiert schon jemand.
    if (!schmal) {
      _gast(c, 1, Offset(m - 60, 0), t, nickt: 0.05 * math.sin(t * 2));
      _gast(c, 2, Offset(m - 45, 0.4), t + 3, links: true);
      _gast(c, 0, Offset(m + 48, 0), t + 1, nickt: 0.04 * math.sin(t * 2.4));
      _gast(c, 3, Offset(m + 63, 0.4), t + 6, links: true);
    }
    Theater.konfetti(c, b, t, zahl: schmal ? 16 : 34);
    // Das Buffet, ganz nah.
    c
      ..drawRect(Rect.fromLTRB(-1, -13, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFFE9DDC4))
      ..drawRect(Rect.fromLTRB(-1, -13, b.breit + 1, -11), Paint()..color = const Color(0xFFF7F0DF));
    for (var x = m % 11 - 11; x < b.breit; x += 11) {
      c.drawPath(Path()..moveTo(x, -4)..quadraticBezierTo(x + 5.5, 2, x + 11, -4), strich(const Color(0xFFD0BF9E), 0.6));
    }
    // Eine Pyramide aus Krapfen, daneben noch eine.
    for (final (x, g) in schmal ? const [(19.0, 0.62), (-20.0, 0.5)] : const [(38.0, 1.0), (-40.0, 0.8)]) {
      for (var y = 0; y < 5; y++) {
        for (var k = 0; k < 5 - y; k++) {
          _einKrapfen(c, Offset(m + x + (k - (4 - y) / 2) * 7.2 * g, -14.2 - (2.4 + y * 4.7) * g), 3.9 * g, saat: y * 5 + k);
        }
      }
    }
    // Und einer ist für dich.
    final o = Offset(m, schmal ? -29 : -30), r = schmal ? 14.0 : 15.5, w = stoss(a.seit, 0.3);
    c
      ..drawOval(Rect.fromCenter(center: Offset(m, o.dy + r * 0.86), width: r * 3, height: r * 0.62), Paint()..color = const Color(0x33402018))
      ..drawOval(Rect.fromCenter(center: Offset(m, o.dy + r * 0.74), width: r * 2.9, height: r * 0.62), Paint()..color = const Color(0xFFFBF7EE))
      ..drawOval(Rect.fromCenter(center: Offset(m, o.dy + r * 0.72), width: r * 2.3, height: r * 0.42), strich(const Color(0xFF9AB4C4), 0.4));
    if (n >= 2) {
      // Die Füllung geht ihren eigenen Weg.
      final v = n == 2 ? Curves.easeIn.transform(((a.seit - 0.3) / 0.7).clamp(0.0, 1.0)) : 1.0, p = Offset(o.dx + r * 0.36, o.dy + r * 0.1);
      if (v > 0) {
        c
          ..drawPath(Path()..moveTo(p.dx - 1.6, p.dy)..quadraticBezierTo(p.dx - 1.2, p.dy + 5 * v, p.dx - 1, p.dy + 7 * v)..arcToPoint(Offset(p.dx + 1.6, p.dy + 7 * v), radius: const Radius.circular(1.4), clockwise: false)..quadraticBezierTo(p.dx + 1.4, p.dy + 4 * v, p.dx + 2.6, p.dy)..close(), Paint()..color = const Color(0xFFB0283C))
          ..drawOval(Rect.fromCenter(center: Offset(p.dx + 0.6, o.dy + r * 0.76), width: 9 * v, height: 2.6 * v), Paint()..color = const Color(0xFFB0283C));
      }
    }
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(1 + 0.05 * w, 1 - 0.05 * w);
    _angebissen(c, r, n);
    c.restore();
    // Puderzucker, der sich nicht an den Teller hält.
    if (n > 0 && a.seit < 1.4) {
      for (var i = 0; i < 26; i++) {
        final v = a.seit / 1.4, p = o + Offset((wuerfel(i) - 0.5) * r * (1.6 + 2.4 * v), -r * 0.6 - r * v * (0.3 + wuerfel(i + 7)) + r * 1.6 * v * v);
        c.drawCircle(p, 0.35 + 0.4 * wuerfel(i + 3), Paint()..color = Colors.white.withValues(alpha: 0.8 * (1 - v)));
      }
    }
  }

  static void _einKrapfen(Canvas c, Offset o, double r, {int saat = 0}) {
    c
      ..drawOval(Rect.fromCenter(center: o, width: r * 2, height: r * 1.5), Paint()..color = const Color(0xFFB9703A))
      ..drawRect(Rect.fromCenter(center: o + Offset(0, r * 0.06), width: r * 1.98, height: r * 0.24), Paint()..color = const Color(0xFFF0D49A));
    switch (saat % 5) {
      case 3:
        c.drawArc(Rect.fromCenter(center: o, width: r * 1.8, height: r * 1.42), math.pi, math.pi, true, Paint()..color = const Color(0xFF5A3222));
      case 4:
        c.drawArc(Rect.fromCenter(center: o, width: r * 1.8, height: r * 1.42), math.pi, math.pi, true, Paint()..color = const Color(0xFFE88AA8));
      default:
        for (var i = 0; i < 7; i++) {
          c.drawCircle(o + Offset((wuerfel(saat * 9 + i) - 0.5) * r * 1.4, -r * (0.2 + 0.4 * wuerfel(saat * 7 + i))), r * 0.1, Paint()..color = const Color(0xCCFFFFFF));
        }
    }
  }

  /// Ein großer Krapfen, aus dem [n] Bisse fehlen.
  static void _angebissen(Canvas c, double r, int n) {
    const bisse = [Offset(0.98, -0.42), Offset(0.96, 0.18), Offset(0.42, -0.86)];
    Path rand(double mehr) {
      final p = Path();
      for (var i = 0; i <= 120; i++) {
        final w = i * 2 * math.pi / 120, d = Offset(math.cos(w), 0.8 * math.sin(w));
        var l = 1.0;
        for (final o in bisse.take(n)) {
          // Der Strahl aus der Mitte endet, wo er den Biss trifft.
          final q = Offset(o.dx, o.dy * 0.86), lang = d.distance, e = d / lang, vor = q.dx * e.dx + q.dy * e.dy, quer = (q - e * vor).distance, br = 0.44 + mehr + 0.02 * math.sin(i * 1.7);
          if (vor > 0 && quer < br) l = math.min(l, (vor - math.sqrt(br * br - quer * quer)) / lang);
        }
        final o = d * (r * l);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      return p..close();
    }

    final form = rand(0);
    c
      ..drawPath(form, Paint()..color = const Color(0xFFF3DCA6))
      ..save()
      ..clipPath(form);
    // Innen gelb und luftig, außen braun, in der Mitte rot.
    c
      ..drawOval(Rect.fromCenter(center: Offset(r * 0.16, 0), width: r * 0.92, height: r * 0.5), Paint()..color = const Color(0xFFB0283C))
      ..drawOval(Rect.fromCenter(center: Offset(r * 0.02, -r * 0.05), width: r * 0.4, height: r * 0.16), Paint()..color = const Color(0xFFD0485A));
    for (var i = 0; i < 26; i++) {
      c.drawCircle(Offset((wuerfel(i) - 0.4) * r * 1.7, (wuerfel(i + 30) - 0.5) * r * 1.3), r * 0.035, Paint()..color = const Color(0x66C79A5C));
    }
    c.restore();
    // Die Kruste deckt alles zu, was noch keiner gebissen hat: so weit von jedem Biss weg, dass man das Innere sieht.
    c
      ..save()
      ..clipPath(form);
    c
      ..clipPath(rand(0.3))
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * 1.6), Paint()..shader = const RadialGradient(center: Alignment(-0.3, -0.5), radius: 0.9, colors: [Color(0xFFD9914E), Color(0xFFB06A34), Color(0xFF8A4C24)]).createShader(Rect.fromCircle(center: Offset.zero, radius: r)))
      ..drawRect(Rect.fromLTRB(-r, r * 0.02, r, r * 0.26), Paint()..color = const Color(0xFFF0D49A));
    for (var i = 0; i < 80; i++) {
      final w = wuerfel(i) * math.pi, d = math.sqrt(wuerfel(i + 50)) * 0.86;
      c.drawCircle(Offset(-math.cos(w) * d * r, -math.sin(w) * d * r * 0.78 - 0.4), r * (0.02 + 0.045 * wuerfel(i + 90)), Paint()..color = const Color(0xE6FFFFFF));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Eine einzige Regel

  void _regel(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, f = n > 0 ? a.seit : 99.0;
    Theater.foyer(c, b, t, weg: 14);
    // Die Kasse mit ihrem Schild.
    final kx = m + (schmal ? 12.0 : 42.0), kasse = Rect.fromLTRB(kx - 13, -34, kx + 13, 0);
    c
      ..drawRect(kasse.inflate(1.6), Paint()..color = const Color(0xFF5A2A20))
      ..drawRect(kasse, Paint()..color = const Color(0xFF7A3F2C))
      ..drawRect(Rect.fromLTRB(kx - 9.6, -30, kx + 9.6, -14), Paint()..color = const Color(0xFFFFD78C))
      ..drawRect(Rect.fromLTRB(kx - 9.6, -30, kx + 9.6, -14), strich(_gold, 0.8));
    schein(c, Offset(kx, -22), 26, const Color(0xFFFFD489), 0.4);
    for (var i = -3; i <= 3; i++) {
      c.drawLine(Offset(kx + i * 2.6, -30), Offset(kx + i * 2.6, -18.6), strich(_gold, 0.35));
    }
    c.drawRect(Rect.fromLTRB(kx - 14.6, -14, kx + 14.6, -12.4), Paint()..color = _gold);
    final schild = Offset(kx - (schmal ? 0.0 : 0.0), -43.6), sb = schmal ? 34.0 : 38.0;
    c
      ..drawLine(schild + Offset(-sb / 2 + 3, -7), schild + const Offset(0, -12), strich(const Color(0xFF2A1018), 0.3))
      ..drawLine(schild + Offset(sb / 2 - 3, -7), schild + const Offset(0, -12), strich(const Color(0xFF2A1018), 0.3))
      ..drawRect(Rect.fromCenter(center: schild + const Offset(0.6, 0.8), width: sb, height: 15.4), Paint()..color = const Color(0x55000000))
      ..drawRect(Rect.fromCenter(center: schild, width: sb, height: 15.4), Paint()..color = const Color(0xFFF7F0DF))
      ..drawRect(Rect.fromCenter(center: schild, width: sb - 1.6, height: 13.8), strich(const Color(0xFFB2333C), 0.4));
    schreibe(c, zitat(_kasse), schild, gross: 2.35, farbe: const Color(0xFF2A2024), breite: sb - 4);
    // Gäste, die sich nicht fragen lassen. Wer gefragt ist, tanzt.
    final tanz = f < 2.1, wer = n - 1, mitte = Offset(m - (schmal ? 8 : 16), 3.4);
    for (var i = 0; i < 5; i++) {
      if (tanz && i == wer) continue;
      final x = schmal ? const [-27.0, -17.0, 26.0, -36.0, 17.0][i] : const [-58.0, -42.0, 18.0, 66.0, -70.0][i], y = i.isEven ? 0.6 : 1.6;
      _gast(c, i, Offset(m + x, y - 0.8 * math.sin(t * 5 + i * 2).abs()), t + i * 2, links: x > 0, nickt: 0.06 * math.sin(t * 2.5 + i));
    }
    if (tanz) {
      // Einmal rundherum, im Dreivierteltakt.
      final hin = sanft(f, 0, 0.4), weg = sanft(f, 1.7, 2.1), dreh = math.cos((f - 0.4).clamp(0.0, 1.4) / 1.4 * 4 * math.pi), hoch = -1.6 * math.sin(f * 9).abs() * hin * (1 - weg), x0 = schmal ? const [-27.0, -17.0, 26.0][wer] : const [-58.0, -42.0, 18.0][wer], o = Offset.lerp(Offset(m + x0, 1), mitte, hin * (1 - weg))!;
      final ab = 5.4 * dreh;
      void duTanzt() {
        c
          ..save()
          ..translate(mitte.dx - ab, mitte.dy + hoch)
          ..scale(dreh >= 0 ? 1 : -1, 1);
        _du.male(c, weg: t * 14, tempo: 0.5, licht: 1, zeit: t, nickt: -0.06, hand: const Offset(7.6, -20), andere: const Offset(6, -13));
        c.restore();
      }

      if (dreh.sign > 0) duTanzt();
      _gast(c, wer, Offset(o.dx + ab * hin * (1 - weg), o.dy + hoch), t, links: dreh >= 0, weg: t * 14, tempo: 0.5, hand: const Offset(7.6, -20), andere: const Offset(6, -13));
      if (dreh.sign <= 0) duTanzt();
      for (var i = 0; i < 3; i++) {
        final v = ((f - 0.4) * 0.7 + i / 3) % 1;
        if (f > 0.4) schreibe(c, i.isEven ? '♪' : '♫', mitte + Offset(-9 + i * 9.0 + 2 * math.sin(v * 6), -28 - 10 * v), gross: 4.4, farbe: const Color(0xFFFFE9B0), alpha: 1 - v);
      }
    } else {
      c
        ..save()
        ..translate(mitte.dx, mitte.dy);
      _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.14);
      c.restore();
    }
    if (n > 0) blase(c, mitte + const Offset(4, -27), l.ankunft_g14_werSindSie, f < 1 ? sanft(f, 0, 0.18) * (1 - sanft(f, 0.8, 1)) : 0, gross: schmal ? 3 : 3.4);
    Theater.konfetti(c, b, t, zahl: schmal ? 18 : 40);
  }

  // ------------------------------------------------------------------ Ein sehr gutes Kostüm

  void _draussen(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, w = a.weit, x = m + (schmal ? 8.0 : 26.0), start = schmal ? -6.0 : m - 66;
    // Der Weg zur Tür: gerade heran, dann drei Stufen.
    final ziel = x - 13, ex = start + (ziel - start) * w, stufe = ((ex - (x - 27)) / 14).clamp(0.0, 1.0), ey = 1.6 - 5.0 * stufe;
    Winter.himmel(c, b);
    Winter.zeile(c, b, 90, hoch: 30, wand: const Color(0xFF29345A), licht: 0.4, saat: 4);
    c
      ..save()
      ..translate(0, -5);
    Theater.kammerspiele(c, l, x, t, uhr: 9 + 2 / 3);
    c.restore();
    for (var i = 0; i < 3; i++) {
      c
        ..drawRect(Rect.fromLTRB(x - 14 - i * 5, -5.0 + i * 1.8, x + 14 + i * 5, 1.4), Paint()..color = mische(const Color(0xFF8A7F86), Colors.black, 0.12 * i))
        ..drawRect(Rect.fromLTRB(x - 14 - i * 5, -5.2 + i * 1.8, x + 14 + i * 5, -4.6 + i * 1.8), Paint()..color = Winter.weiss);
    }
    Winter.boden(c, b, 30, ab: 1);
    if (!schmal) Winter.laterne(c, Offset(m - 36, 1.4), zeit: t);
    Winter.spuren(c, b, 0, start - 4, math.min(ex, x - 26), 2.4);
    // Der Schneemann geht gerade hinaus und kennt gute Arbeit, wenn er sie sieht.
    final klopft = w > 0.62, kf = klopft ? sanft(w, 0.62, 0.68) : 0.0, sx = ex + (klopft ? 6.5 : 6.5 + (0.62 - w) * 60);
    if (w > 0.2) _gast(c, 1, Offset(math.min(sx, x + 22), 1.6 - 5 * ((math.min(sx, x + 22) - (x - 27)) / 14).clamp(0.0, 1.0)), t, links: true, weg: -sx, tempo: klopft ? 0 : a.tempo * 0.7, hand: klopft ? Offset(5.4 + 1.4 * stoss((w - 0.64) * 12, 0.7), -20.4) : null, nickt: 0.05 * kf);
    c
      ..save()
      ..translate(ex, ey);
    _du.male(c, weg: ex, tempo: a.tempo, licht: 0.7 + 0.3 * stufe, zeit: t, nickt: klopft ? -0.08 : 0.06, beugt: 0.05 * stoss((w - 0.64) * 9, 0.6));
    c.restore();
    blase(c, Offset(math.min(sx, x + 22) - 1, ey - 29), zitat(_treppe), kf, gross: schmal ? 2.9 : 3.4, links: schmal);
    // Von drinnen fällt immer wieder etwas Buntes heraus.
    Theater.konfetti(c, (e: b.e, y0: b.y0, breit: b.breit, hoch: 34, tief: b.tief), t, zahl: 14);
    schnee(c, b, t, flocken: 70, wind: -5, tempo: 9);
  }

  // ------------------------------------------------------------------ Einer hat keine Maske

  void _ohneMaske(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, w = a.weit, wx = m + (schmal ? 14.0 : 22.0), von = schmal ? -6.0 : m - 58, ex = von + (wx - 12 - von) * w;
    Theater.foyer(c, b, t, weg: 22);
    // Die Uhr über der Tür zum Saal: zwanzig vor zehn.
    final u = Offset(m - (schmal ? 12 : 18), -47);
    c
      ..drawRect(Rect.fromLTRB(u.dx - 12, -36, u.dx + 12, 0), Paint()..color = const Color(0xFF2A0F18))
      ..drawPath(Path()..moveTo(u.dx - 13, -37)..lineTo(u.dx - 2, -37)..quadraticBezierTo(u.dx - 5, -16, u.dx - 13, -9)..close(), Paint()..color = const Color(0xFFB2333C))
      ..drawPath(Path()..moveTo(u.dx + 13, -37)..lineTo(u.dx + 2, -37)..quadraticBezierTo(u.dx + 5, -16, u.dx + 13, -9)..close(), Paint()..color = const Color(0xFFA32A34))
      ..drawRect(Rect.fromLTRB(u.dx - 14, -39, u.dx + 14, -36), Paint()..color = _gold)
      ..drawCircle(u, 5.4, Paint()..color = _gold)
      ..drawCircle(u, 4.6, Paint()..color = const Color(0xFFF7F0DF));
    Offset zu(double teil, double r) => u + Offset(math.sin(teil * 2 * math.pi), -math.cos(teil * 2 * math.pi)) * r;
    for (var i = 0; i < 12; i++) {
      c.drawLine(zu(i / 12, 3.7), zu(i / 12, 4.2), strich(const Color(0xFF2A2024), 0.25));
    }
    c
      ..drawLine(u, zu((9 + 2 / 3) / 12, 2.4), strich(const Color(0xFF2A2024), 0.7))
      ..drawLine(u, zu(2 / 3, 3.6), strich(const Color(0xFF2A2024), 0.5));
    schein(c, u, 14, const Color(0xFFFFE9B0), 0.3);
    // Ringsum wird getanzt.
    if (!schmal) _gast(c, 4, Offset(m - 62, 0.4 - 1.6 * math.sin(t * 5).abs()), t, hand: Offset(5, -24 + 2 * math.sin(t * 5)));
    for (final (i, x) in (schmal ? const [-22.0, 29.0] : const [-38.0, 54.0]).indexed) {
      final dreh = math.cos(t * 2.4 + i * 2), hoch = -1.2 * math.sin(t * 5 + i).abs(), p = i * 2, q = i * 2 + 1;
      final o = Offset(m + x, 0.2 + hoch);
      _gast(c, dreh > 0 ? p : q, o + Offset(-4.6 * dreh.abs(), 0), t + i, hand: const Offset(7, -19), weg: t * 12, tempo: 0.4);
      _gast(c, dreh > 0 ? q : p, o + Offset(4.6 * dreh.abs(), 0), t + i + 4, links: true, hand: const Offset(7, -19), weg: t * 12, tempo: 0.4);
    }
    Theater.konfetti(c, b, t, zahl: schmal ? 16 : 36);
    // Und mittendrin steht Walter und sieht aus wie Walter.
    schein(c, Offset(wx, -15), 26, const Color(0xFFFFF0C0), 0.35);
    final gibt = sanft(w, 0.88, 1);
    Leute.walter.male(c, Offset(wx, 2.4), zeit: t, links: true, nickt: w > 0.6 ? 0.02 : 0.14 * math.sin(t * 0.8), hand: Offset(4.4 + 2.6 * gibt, -14 - 4 * gibt), andere: const Offset(1, -12), inDerHand: gibt > 0
        ? (c) => c
            ..drawRect(const Rect.fromLTRB(-1, -2.6, 4.6, 1.2), Paint()..color = const Color(0xFFF7F0DF))
            ..drawPath(Path()..moveTo(-1, -2.6)..lineTo(1.8, -0.4)..lineTo(4.6, -2.6), strich(const Color(0xFFB9A67E), 0.3))
        : null);
    c
      ..drawLine(Offset(wx + 1.4, -18), Offset(wx - 4.4, -7), strich(const Color(0xFF5E3620), 0.8))
      ..drawRRect(RRect.fromLTRBR(wx - 1, -9.6, wx + 8, -2.4, const Radius.circular(1)), Paint()..color = const Color(0xFF8A5230))
      ..drawRect(Rect.fromLTRB(wx + 2.8, -7.4, wx + 4.2, -5.4), Paint()..color = _gold);
    c
      ..save()
      ..translate(ex, 3.2);
    _du.male(c, weg: ex, tempo: a.tempo, licht: 1, zeit: t, nickt: gibt > 0 ? 0.1 : 0, hand: gibt > 0.4 ? const Offset(5.6, -15) : null);
    c.restore();
  }
}
