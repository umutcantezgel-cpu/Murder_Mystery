import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart' show PortraitPainter;
import '../handgriff.dart';
import '../zwilling_spiel.dart';
import 'geraet.dart' show maleText;
import 'stift.dart';

/// Wo auf dem Bildschirm was liegt: oben Bild und Nachbau, darunter die Farbscheibe und die Regler, ganz unten die Gesichter.
class Zwillingsplan {
  Zwillingsplan(Rect frei, this.g, ZwillingSpiel s) : hoch = g.height > g.width * 0.9 {
    final leute = s.leute.isNotEmpty, n = s.regler.length + 1;
    if (hoch) {
      gehaeuse = Rect.fromLTRB(1.4, frei.top - 0.7, g.width - 1.4, g.height - 23.4);
      final i = innen = gehaeuse.deflate(1.7), k = (i.height / 76).clamp(0.8, 1.2);
      vorlage = Rect.fromLTWH(i.left + 0.9, i.top + 4 * k, i.width - 1.8, 9.6 * k);
      bau = vorlage.shift(Offset(0, vorlage.height));
      final unten = leute ? i.bottom - 16 * k : i.bottom - 1, oben = bau.bottom + 4.6 * k;
      if (leute || n > 3) {
        final r = math.min((unten - oben) / 2 - 0.8, i.width * 0.24);
        scheibe = Rect.fromCircle(center: Offset(i.left + 1.2 + r, (oben + unten) / 2), radius: r);
        _bahnen(Rect.fromLTRB(scheibe.right + 2.2, oben, i.right - 0.8, unten), n);
      } else {
        // Ohne Gesichter ist Platz für eine große Scheibe und lange Bahnen darunter.
        final r = math.min((unten - oben - n * 7.4 * k) / 2 - 0.4, i.width * 0.36);
        scheibe = Rect.fromCircle(center: Offset(i.center.dx, oben + 0.4 + r), radius: r);
        _bahnen(Rect.fromLTRB(i.left + 2, scheibe.bottom + 0.8, i.right - 2, unten), n);
      }
      gesicht = math.min(5.5 * k, (i.width - 4) / 8.4);
      for (var j = 0; j < s.leute.length; j++) {
        gesichter.add(Offset(i.left + i.width * (j + 0.5) / s.leute.length, i.bottom - 9.4 * k));
      }
    } else {
      gehaeuse = Rect.fromLTRB(2, math.max(10.6, frei.top - 0.4), g.width - 10.4, g.height - 1.4);
      final i = innen = gehaeuse.deflate(1.5), k = i.height / 42;
      vorlage = Rect.fromLTWH(i.left + 0.9, i.top + 1 * k, i.width - 1.8, 8 * k);
      bau = vorlage.shift(Offset(0, vorlage.height));
      final oben = bau.bottom + 2 * k, unten = i.bottom - 0.6, r = math.min((unten - oben) / 2, i.width * 0.112), links = i.left + i.width * (leute ? 0.475 : 0.45);
      scheibe = Rect.fromCircle(center: Offset(i.right - 1.5 - r, (oben + unten) / 2), radius: r);
      _bahnen(Rect.fromLTRB(links, oben, scheibe.left - 3.4, unten), n);
      gesicht = math.min(4.7 * k, s.leute.isEmpty ? 9 : (links - 3.5 - i.left) / s.leute.length * 0.42);
      for (var j = 0; j < s.leute.length; j++) {
        gesichter.add(Offset(i.left + (links - 3.5 - i.left) * (j + 0.5) / s.leute.length, oben + 5.2 * k));
      }
    }
  }

  void _bahnen(Rect r, int n) {
    for (var j = 0; j < n; j++) {
      final y = r.top + r.height * (j + 0.5) / n;
      bahnen.add(Rect.fromLTRB(r.left + 6, y - math.min(4.4, r.height / n / 2), r.right - 6, y + math.min(4.4, r.height / n / 2)));
    }
  }

  /// So viel der Breite darf eine Meldung unten links einnehmen, wenn das Handy quer liegt.
  static const teil = 0.42;

  final Size g;
  final bool hoch;
  late final Rect gehaeuse, innen, vorlage, bau, scheibe;

  /// Die Bahn für die Helligkeit, dann eine je Regler. Links und rechts davon ist noch Platz für ein Bildchen.
  final bahnen = <Rect>[];
  final gesichter = <Offset>[];
  late final double gesicht;

  Offset knopf(int bahn, double teil) => Offset(bahnen[bahn].left + bahnen[bahn].width * teil, bahnen[bahn].center.dy);
  double teilBei(int bahn, Offset p) => ((p.dx - bahnen[bahn].left) / bahnen[bahn].width).clamp(0.0, 1.0);
  Offset inScheibe(Offset p) => (p - scheibe.center) / (scheibe.width / 2 * 0.94);
  Offset vonScheibe(Offset v) => scheibe.center + v * (scheibe.width / 2 * 0.94);
}

/// Malt Fatmas Handy mit dem Malprogramm, die beiden Leisten und alles zum Schieben.
class Zwillingsmaler {
  Zwillingsmaler(this.p, this.s, {required this.dichte, required this.vorlage, required this.bau, required LookDef Function(int i) look}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _stufe(c);
      _handy(c);
      if (p.hoch) {
        maleText(c, vorlage, Offset(p.vorlage.center.dx, p.vorlage.top - 2), 2.1, _leise);
        maleText(c, bau, Offset(p.bau.center.dx, p.bau.bottom + 2.1), 2.1, _leise);
      }
    });
    scheibe = rastere(p.scheibe.size * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(p.scheibe.width / 2, p.scheibe.height / 2);
      _scheibe(c, p.scheibe.width / 2);
    });
    for (var i = 0; i < s.leute.length; i++) {
      final px = p.gesicht * 2 * dichte * 1.3;
      buesten.add(rastere(Size.square(px), (c) => PortraitPainter(look: look(i), background: false, fein: true).paint(c, Size.square(px))));
    }
  }

  final Zwillingsplan p;
  final ZwillingSpiel s;
  final double dichte;

  /// Wie Bild und Nachbau heißen. Hochkant steht es darüber und darunter, quer blass in der Mitte der Leisten.
  final String vorlage, bau;
  late final ui.Image grund, scheibe;
  final buesten = <ui.Image>[];

  void dispose() {
    grund.dispose();
    scheibe.dispose();
    for (final b in buesten) {
      b.dispose();
    }
  }

  static const _leise = Color(0xFFA9ADBD), minze = Color(0xFF7FE0B4), gold = Color(0xFFFFCE73), _bahn = Color(0xFF3A3E4C), _knopf = Color(0xFFF4F1EA);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void bild(Canvas c, ui.Image b, Rect r) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);

  // ------------------------------------------------------------- Was still liegt

  /// Eine ausgetretene Steinstufe im Turm, von links fällt warmes Licht darauf.
  void _stufe(Canvas c) {
    final g = p.g, st = Stift(c, 23), kante = g.height * (p.hoch ? 0.9 : 0.955);
    c
      ..drawRect((Offset.zero & g).inflate(1), Paint()..color = const Color(0xFF4A4C56))
      ..drawRect(Rect.fromLTRB(-1, kante, g.width + 1, g.height + 1), Paint()..color = const Color(0xFF2B2C35));
    for (var i = 0; i < 260; i++) {
      final o = Offset(st.z.zwischen(0, g.width), st.z.zwischen(0, g.height)), r = st.z.zwischen(0.2, 1.5);
      c.drawOval(Rect.fromCenter(center: o, width: r * st.z.zwischen(1, 2.4), height: r), Paint()..color = (i.isEven ? const Color(0xFFFFFFFF) : const Color(0xFF14141C)).withValues(alpha: st.z.zwischen(0.015, 0.06)));
    }
    for (final (x, d) in const [(0.23, 1.0), (0.71, -1.0)]) {
      final r = Path()..moveTo(g.width * x, -1);
      var o = Offset(g.width * x, -1);
      while (o.dy < g.height) {
        o += Offset(st.z.zwischen(-1.6, 1.6) + d * 0.4, st.z.zwischen(2, 5));
        r.lineTo(o.dx, o.dy);
      }
      c
        ..drawPath(r, _z(const Color(0x66181820), 0.3))
        ..drawPath(r.shift(const Offset(0.25, 0.1)), _z(const Color(0x22FFFFFF), 0.14));
    }
    c
      ..drawLine(Offset(0, kante), Offset(g.width, kante), _z(const Color(0x55FFE2B8), 0.4))
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(Offset(g.width * 0.08, g.height * 0.1), g.longestSide * 1.05, const [Color(0x55FFC27A), Color(0x11FFB060), Color(0xB3080912)], const [0, 0.4, 1]));
  }

  void _handy(Canvas c) {
    final r = RRect.fromRectAndRadius(p.gehaeuse, const Radius.circular(4.4)), i = RRect.fromRectAndRadius(p.innen.inflate(0.5), const Radius.circular(3.2)), st = Stift(c, 5);
    st.koerper(Path()..addRRect(r), const Color(0xFF7E5B7C), h: 1.1, kante: 0.24, glanz: 0.3);
    c
      ..drawRRect(r.deflate(0.55), Paint()..color = const Color(0xFF0B0C10))
      ..drawRRect(i, Paint()..shader = ui.Gradient.linear(p.innen.topCenter, p.innen.bottomCenter, const [Color(0xFF1D2029), Color(0xFF14161D)]));
    // Ein Sticker von einer Eule und ein Sprung in der Ecke: Das Handy gehört jemandem, der es oft fallen lässt.
    final e = p.innen.bottomRight;
    for (final (a, l) in const [(3.4, 6.0), (3.75, 4.2), (4.15, 5.2), (4.5, 3.0)]) {
      final m = e + Offset.fromDirection(a, l * 0.55) + const Offset(0.3, 0.1);
      c.drawPath(Path()..moveTo(e.dx, e.dy)..lineTo(m.dx, m.dy)..lineTo(e.dx + math.cos(a) * l, e.dy + math.sin(a) * l), _z(const Color(0x40FFFFFF), 0.09));
    }
  }

  static void _scheibe(Canvas c, double r) {
    const ringe = 26, felder = 90;
    c.drawCircle(Offset.zero, r, Paint()..color = const Color(0xFF0A0B0F));
    for (var i = ringe - 1; i >= 0; i--) {
      final a = r * 0.94 * (i + 1) / ringe;
      for (var j = 0; j < felder; j++) {
        final w = j * math.pi * 2 / felder;
        c.drawArc(Rect.fromCircle(center: Offset.zero, radius: a), w - 0.004, math.pi * 2 / felder + 0.012, true, Paint()..color = ZwillingSpiel.farbeBei(Offset.fromDirection(w + math.pi / felder, (i + 0.5) / ringe), 1));
      }
    }
    c
      ..drawCircle(Offset.zero, r * 0.955, _z(const Color(0xFF0A0B0F), r * 0.05))
      ..drawCircle(Offset.zero, r * 0.985, _z(const Color(0x55FFFFFF), 0.14));
  }

  // -------------------------------------------------------------------- Leisten

  /// Drei mal fünf Kästchen je Ziffer, wie auf einem Handy mit Tasten.
  static const _punkte = {
    '0': 0x7B6F, '1': 0x2C97, '2': 0x73E7, '3': 0x73CF, '4': 0x5BC9, '5': 0x79CF, '6': 0x79EF, '7': 0x7249, '8': 0x7BEF, '9': 0x7BCF, ':': 0x0410, //
  };

  static double _klotz(Canvas c, String t, Offset o, double h, Color f) {
    final q = h / 5, m = Paint()..color = f;
    var x = o.dx;
    for (final z in t.split('')) {
      final b = _punkte[z] ?? 0;
      for (var i = 0; i < 15; i++) {
        if (b >> (14 - i) & 1 == 1) c.drawRect(Rect.fromLTWH(x + (i % 3) * q + q * 0.06, o.dy - h / 2 + (i ~/ 3) * q + q * 0.06, q * 0.88, q * 0.88), m);
      }
      x += q * 4;
    }
    return x - o.dx - q;
  }

  /// Wie groß die Ziffern bei dieser Reglerstellung sind. Mit Tasten ist ganz links ein Handy, das nur Klötzchen kann.
  static double groesse(double v) => 1.95 - 1.5 * v / 100;

  static String minuten(int m) => [(m ~/ 60) % 24, m % 60].map((x) => '$x'.padLeft(2, '0')).join(':');

  int get _ziel {
    final [h, m] = s.szene.text('uhr', '23:14').split(':');
    return int.parse(h) * 60 + int.parse(m);
  }

  String _uhr(double? v) {
    final r = s.der('uhr');
    return minuten(r == null || v == null ? _ziel : (_ziel + ((v - r.ziel) * 1.2).round() + 1440) % 1440);
  }

  /// Eine Leiste in [r]: der grüne Punkt, die Uhr, der Akku. [akku], [schrift] und so weiter von 0 bis 100.
  void leiste(Canvas c, Rect r, {required Color farbe, required double hell, required double schrift, required double akku, required double punkt, double? uhr, bool klotz = false}) {
    final h = r.height, y = r.center.dy, k = groesse(schrift), licht = 0.38 + 0.62 * hell, weiss = Color.lerp(const Color(0xFF000000), const Color(0xFFF1F3F0), licht)!;
    c
      ..save()
      ..clipRect(r)
      ..drawRect(r, Paint()..color = farbe);
    final d = h * (0.05 + 0.2 * punkt / 100);
    c.drawCircle(Offset(r.left + h * 0.42, y), d, Paint()..color = Color.lerp(const Color(0xFF000000), const Color(0xFF63E08A), licht)!);
    final links = r.left + h * 0.9, zahl = '${akku.round()}', zh = h * 0.42 * k;
    if (klotz) {
      _klotz(c, _uhr(uhr), Offset(links, y), h * 0.42, weiss);
    } else {
      maleText(c, _uhr(uhr), Offset(links, y - zh * 0.62), zh, weiss, mittig: false, zeile: 1.24);
    }
    // Der Akku ist überall gleich groß, nur die Zahl davor wächst mit der Schrift.
    final a = Rect.fromCenter(center: Offset(r.right - h * 0.72, y), width: h * 0.82, height: h * 0.4), rot = akku <= 5;
    c
      ..drawRRect(RRect.fromRectAndRadius(a, Radius.circular(h * 0.08)), _z(weiss.withValues(alpha: 0.75), h * 0.035))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(a.right + h * 0.04, y - h * 0.07, h * 0.05, h * 0.14), Radius.circular(h * 0.02)), Paint()..color = weiss.withValues(alpha: 0.75))
      ..drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(a.left + h * 0.05, a.top + h * 0.05, math.max(0.02, (a.width - h * 0.1) * akku / 100), a.height - h * 0.1), Radius.circular(h * 0.04)),
        Paint()..color = rot ? Color.lerp(const Color(0xFF000000), const Color(0xFFF0A24A), licht)! : weiss,
      );
    if (klotz) {
      final b = zahl.length * h * 0.336 - h * 0.084;
      _klotz(c, zahl, Offset(a.left - h * 0.18 - b, y), h * 0.42, weiss);
    } else {
      final tp = TextPainter(
        text: TextSpan(text: zahl, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 30, height: 1.24, fontWeight: FontWeight.w600, color: weiss)),
        textDirection: TextDirection.ltr,
      )..layout();
      c
        ..save()
        ..translate(a.left - h * 0.16 - tp.width * zh / 30, y - zh * 0.62)
        ..scale(zh / 30);
      tp.paint(c, Offset.zero);
      c.restore();
      tp.dispose();
    }
    c.restore();
  }

  bool istKlotz(double schrift) => s.szene.ja('tasten') && schrift < 15;

  /// Das Bild oben, der Nachbau darunter und die Naht dazwischen. [blitz] läuft einmal quer darüber, wenn alles passt.
  void leisten(Canvas c, double blitz) {
    double ziel(String w, double sonst) => s.der(w)?.ziel ?? sonst;
    double jetzt(String w, double sonst) => s.der(w)?.wert ?? sonst;
    final v = p.vorlage, b = p.bau, sch = s.szene.zahl('schrift', 60), ak = s.szene.zahl('akku', 47), pu = s.szene.zahl('punkt', 40);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(v.expandToInclude(b), const Radius.circular(1.1)))
      ..drawRect(v.expandToInclude(b), Paint()..color = ZwillingSpiel.farbeBei(s.farbe, s.hell));
    leiste(c, v, farbe: ZwillingSpiel.farbeBei(s.farbziel, s.hell), hell: s.hell, schrift: ziel('schrift', sch), akku: ziel('akku', ak), punkt: ziel('punkt', pu));
    final jetztSchrift = jetzt('schrift', sch);
    leiste(c, b, farbe: ZwillingSpiel.farbeBei(s.farbe, s.hell), hell: s.hell, schrift: jetztSchrift, akku: jetzt('akku', ak), punkt: jetzt('punkt', pu), uhr: s.der('uhr')?.wert, klotz: istKlotz(jetztSchrift));
    if (!p.hoch) {
      final blass = const Color(0xFFF1F3F0).withValues(alpha: 0.34 + 0.12 * s.hell);
      maleText(c, vorlage, v.center, v.height * 0.27, blass);
      maleText(c, bau, b.center, v.height * 0.27, blass);
    }
    // Die Naht: kleine Stiche, solange die Farbe nicht stimmt. Im Dunkeln sieht man sie kaum.
    final naht = math.min(1.0, s.farbabstand * 2.6) * (s.zuDunkel ? 0.12 : 1);
    if (naht > 0.01) {
      final f = Color.fromRGBO(255, 255, 255, 0.62 * naht);
      for (var x = v.left + 0.8; x < v.right - 0.4; x += 1.7) {
        c.drawLine(Offset(x, v.bottom - 0.4), Offset(x + 0.5, v.bottom + 0.4), _z(f, 0.17));
      }
    }
    if (blitz > 0 && blitz < 1) {
      final x = v.left - 8 + (v.width + 16) * blitz;
      c.drawRect(Rect.fromLTRB(x - 7, v.top, x + 7, b.bottom), Paint()..shader = ui.Gradient.linear(Offset(x - 7, 0), Offset(x + 7, 2), const [Color(0x00FFFFFF), Color(0x66FFFFFF), Color(0x00FFFFFF)], const [0, 0.5, 1]));
    }
    c.restore();
    if (s.alleSitzen) c.drawRRect(RRect.fromRectAndRadius(v.expandToInclude(b).inflate(0.25), const Radius.circular(1.3)), _z(minze.withValues(alpha: 0.75), 0.24));
  }

  // --------------------------------------------------------------------- Regler

  static void haken(Canvas c, Offset o, double r) => c.drawPath(Path()..moveTo(o.dx - r * 0.5, o.dy + r * 0.02)..lineTo(o.dx - r * 0.12, o.dy + r * 0.42)..lineTo(o.dx + r * 0.55, o.dy - r * 0.42), _z(const Color(0xFF12382A), r * 0.24));

  void _bildchen(Canvas c, String was, Offset o, bool ende) {
    final r = p.hoch ? 1.7 : 1.55;
    switch (was) {
      case 'hell':
        final f = ende ? gold : _leise, k = ende ? 0.62 : 0.4;
        c.drawCircle(o, r * k, Paint()..color = f);
        for (var i = 0; i < 8; i++) {
          final d = Offset.fromDirection(i * math.pi / 4);
          c.drawLine(o + d * r * (k + 0.24), o + d * r * (k + (ende ? 0.52 : 0.4)), _z(f, 0.3));
        }
      case 'schrift':
        maleText(c, 'A', o, r * (ende ? 1.15 : 2.3), _leise, zeile: 1.24);
      case 'akku':
        final a = Rect.fromCenter(center: o, width: r * 2.2, height: r * 1.2);
        c
          ..drawRRect(RRect.fromRectAndRadius(a, const Radius.circular(0.3)), _z(_leise, 0.22))
          ..drawRect(Rect.fromLTWH(a.right + 0.12, o.dy - 0.32, 0.3, 0.64), Paint()..color = _leise)
          ..drawRect(Rect.fromLTRB(a.left + 0.35, a.top + 0.35, ende ? a.right - 0.35 : a.left + 0.8, a.bottom - 0.35), Paint()..color = _leise);
      case 'punkt':
        c.drawCircle(o, r * (ende ? 0.85 : 0.35), Paint()..color = _leise);
      case 'uhr':
        c
          ..drawCircle(o, r, _z(_leise, 0.24))
          ..drawLine(o, o + Offset(0, -r * 0.62), _z(_leise, 0.24))
          ..drawLine(o, o + Offset.fromDirection(ende ? 0.5 : math.pi - 0.5, r * 0.45), _z(_leise, 0.24));
    }
  }

  void bahn(Canvas c, int i, {required bool haelt, required double puls}) {
    final b = p.bahnen[i], was = i == 0 ? 'hell' : s.regler[i - 1].was, wert = i == 0 ? s.hell : s.regler[i - 1].wert / 100, sitzt = i == 0 ? false : s.regler[i - 1].sitzt, o = p.knopf(i, wert), y = b.center.dy;
    final breit = p.hoch ? 1.1 : 1.0;
    _bildchen(c, was, Offset(b.left - 4.3, y), false);
    _bildchen(c, was, Offset(b.right + 4.3, y), true);
    c
      ..drawLine(Offset(b.left, y), Offset(b.right, y), _z(_bahn, breit))
      ..drawLine(Offset(b.left, y), o, _z(sitzt ? minze.withValues(alpha: 0.7) : (i == 0 ? gold.withValues(alpha: 0.85) : const Color(0xFF8E93A8)), breit));
    final r = (p.hoch ? 2.15 : 1.85) * (haelt ? 1.14 : 1 + 0.08 * puls);
    c
      ..drawCircle(o + const Offset(0.2, 0.45), r, Paint()
        ..color = const Color(0x88000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5))
      ..drawCircle(o, r, Paint()..color = sitzt ? minze : _knopf)
      ..drawCircle(o, r, _z(const Color(0x33000000), 0.12));
    if (sitzt) haken(c, o, r);
    if (puls > 0 && !sitzt) c.drawCircle(o, r + 0.7 + puls * 0.5, _z(gold.withValues(alpha: 0.5 * puls), 0.26));
  }

  void farbscheibe(Canvas c, {required bool haelt, required double puls}) {
    bild(c, scheibe, p.scheibe);
    if (s.hell < 0.98) c.drawCircle(p.scheibe.center, p.scheibe.width / 2 * 0.96, Paint()..color = Color.fromRGBO(6, 7, 10, 0.9 * math.pow(1 - s.hell, 0.8).toDouble()));
    final o = p.vonScheibe(s.farbe), r = (p.hoch ? 2.3 : 2.0) * (haelt ? 1.2 : 1);
    c
      ..drawCircle(o + const Offset(0.2, 0.4), r + 0.2, Paint()
        ..color = const Color(0x77000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5))
      ..drawCircle(o, r, Paint()..color = s.farbeSitzt ? minze : ZwillingSpiel.farbeBei(s.farbe, s.hell))
      ..drawCircle(o, r, _z(s.farbeSitzt ? minze : _knopf, 0.5));
    if (s.farbeSitzt) haken(c, o, r);
    if (puls > 0 && !s.farbeSitzt) c.drawCircle(o, r + 0.8 + puls * 0.5, _z(gold.withValues(alpha: 0.55 * puls), 0.28));
  }

  // ------------------------------------------------------------------ Gesichter

  /// Das Gesicht [i]. [wach] ist die Zeit, seit man seine Einstellung kennt, [puls] leuchtet, wenn man wählen soll.
  void gesicht(Canvas c, int i, {double? wach, double puls = 0, bool aus = false, double wackelt = 0}) {
    final q = s.leute[i], o = p.gesichter[i] + Offset(wackelt, 0), r = p.gesicht, ja = s.geschafft && q.richtig, kreis = Rect.fromCircle(center: o, radius: r);
    c
      ..drawCircle(o, r, Paint()..color = ja ? const Color(0xFF2C5A48) : const Color(0xFF343846))
      ..save()
      ..clipPath(Path()..addOval(kreis));
    bild(c, buesten[i], kreis.inflate(r * 0.06).shift(Offset(0, r * 0.12)));
    if (aus) c.drawRect(kreis, Paint()..color = const Color(0xB3161820));
    c.restore();
    c.drawCircle(o, r, _z(ja ? minze : (puls > 0 ? gold.withValues(alpha: 0.35 + 0.65 * puls) : const Color(0xFF565B6E)), ja ? 0.5 : 0.28 + 0.24 * puls));
    maleText(c, q.name, Offset(o.dx, o.dy + r + r * 0.42), p.hoch ? 2.0 : 1.8, aus ? const Color(0xFF7B7F90) : const Color(0xFFE6E3DC), breite: r * 2.9, zeilen: 1);
    if (wach == null && !ja) return;
    // Was man von diesem Handy weiß: eine winzige Leiste vor dem Gesicht.
    final t = ja ? 1.0 : Curves.easeOutBack.transform((wach! / 0.4).clamp(0.0, 1.0)), w = r * 2.15 * t, h = r * 0.56 * t, l = Rect.fromCenter(center: o + Offset(0, r * 0.74), width: w, height: h);
    if (t < 0.05) return;
    final schrift = q.was == 'schrift' ? (q.ab + q.bis) / 2 : 60.0, akku = q.was == 'akku' ? (q.ab + q.bis) / 2 : s.der('akku')?.ziel ?? 50.0, klotz = istKlotz(schrift), m = l.center;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(l, Radius.circular(h * 0.24)));
    c.drawRect(l, Paint()..color = ja ? ZwillingSpiel.farbeBei(s.farbziel, 1) : (klotz ? const Color(0xFF9DB08A) : const Color(0xFF11131A)));
    if (q.was == 'schrift') {
      // Nur die Uhr, daran sieht man es.
      klotz ? _klotz(c, _uhr(null), Offset(m.dx - h * 1.14, m.dy), h * 0.6, const Color(0xFF20301C)) : maleText(c, _uhr(null), m, h * 0.5 * groesse(schrift), const Color(0xFFF1F3F0), zeile: 1.24);
    } else {
      final a = Rect.fromCenter(center: m + Offset(h * 0.72, 0), width: h * 0.98, height: h * 0.5);
      maleText(c, '${akku.round()}', m - Offset(h * 0.5, 0), h * 0.62, const Color(0xFFF1F3F0), zeile: 1.24);
      c
        ..drawRRect(RRect.fromRectAndRadius(a, Radius.circular(h * 0.1)), _z(const Color(0xCCF1F3F0), h * 0.06))
        ..drawRect(Rect.fromLTWH(a.right + h * 0.06, m.dy - h * 0.1, h * 0.07, h * 0.2), Paint()..color = const Color(0xCCF1F3F0))
        ..drawRect(Rect.fromLTWH(a.left + h * 0.08, a.top + h * 0.08, math.max(h * 0.06, (a.width - h * 0.16) * akku / 100), a.height - h * 0.16), Paint()..color = akku <= 5 ? const Color(0xFFF0A24A) : const Color(0xFFF1F3F0));
    }
    c
      ..restore()
      ..drawRRect(RRect.fromRectAndRadius(l, Radius.circular(h * 0.24)), _z(ja ? minze : const Color(0xAAE6E3DC), 0.14));
  }
}
