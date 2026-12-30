import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart';
import '../../stil/schriften.dart';
import '../chorlieder.dart';
import '../dirigieren_spiel.dart';
import 'geraet.dart';
import 'mime.dart';
import 'nebelbild.dart';
import 'stift.dart';

/// Oben (quer links) der Bug mit fünf Herren und dem Nebel darüber, darunter das Pult und die Blätter.
class Dirigierplan {
  Dirigierplan(Rect frei, this.g, int n) : hoch = g.height > g.width * 0.9 {
    final Rect liste;
    if (hoch) {
      final oben = frei.top + 0.2, unten = g.height * 0.797, h = unten - oben;
      bild = Rect.fromLTRB(1.2, oben, g.width - 1.2, oben + h * 0.56);
      feld = Rect.fromLTRB(1.2, bild.bottom + 0.6, g.width - 1.2, oben + h * 0.85);
      liste = Rect.fromLTRB(1.2, feld.bottom + 0.6, g.width - 1.2, unten - 0.2);
    } else {
      final rechts = g.width - (g.width > 118 ? 11 : 6), oben = math.max(11.2, frei.top - 4), b = rechts - 2;
      bild = Rect.fromLTRB(2, oben, 2 + b * 0.55, g.height * 0.8);
      feld = Rect.fromLTRB(bild.right + 0.8, oben, rechts, oben + (g.height * 0.9 - oben) * 0.64);
      liste = Rect.fromLTRB(feld.left, feld.bottom + 0.8, rechts, g.height * 0.9);
    }
    final b = math.min(liste.width / n, liste.height * 1.3);
    for (var i = 0; i < n; i++) {
      blaetter.add(Rect.fromLTWH(liste.center.dx - n * b / 2 + i * b, liste.top, b, liste.height).deflate(0.35));
    }
    frage = Rect.fromLTWH(bild.left + 1, bild.top + 1, bild.width - 2, math.min(7, bild.height * 0.15));
    kopf = math.min(bild.width / 3.6, bild.height * 0.42);
    k = math.min((bild.width - 3) / 40, (bild.height - frage.height - kopf * 0.98 - 3) / 23);
    nebel = Offset(bild.center.dx, frage.bottom + 1 + 11.6 * k);
    pult = Rect.fromCenter(center: feld.center + Offset(0, feld.height * 0.02), width: math.min(feld.width * 0.86, feld.height * 1.9), height: feld.height * 0.86);
  }

  static const teil = 0.52;

  final Size g;
  final bool hoch;
  late final Rect bild, feld, frage, pult;
  late final Offset nebel;
  late final double k, kopf;
  final blaetter = <Rect>[];

  /// Wo der Taktstock hin muss, vom ersten Schlag im Takt an: unten, dann zur Seite, zuletzt oben.
  List<Offset> punkte(int takt) {
    final x = feld.center.dx, b = math.min(pult.width * 0.36, 17.0), oben = feld.top + feld.height * 0.2, unten = feld.bottom - feld.height * 0.17, mitte = feld.top + feld.height * 0.56;
    return switch (takt) {
      2 => [Offset(x, unten), Offset(x + b * 0.45, oben)],
      3 => [Offset(x, unten), Offset(x + b, mitte), Offset(x, oben)],
      _ => [Offset(x, unten), Offset(x - b, mitte), Offset(x + b, mitte), Offset(x, oben)],
    };
  }

  double get punktR => math.min(3.4, feld.height * 0.12);
}

class Dirigiermaler {
  Dirigiermaler(this.p, this.s, {required this.dichte, LookDef? leiter}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _grund(c);
    });
    vorn = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _reling(c);
    });
    wolke = rastere(Size(48, 30) * p.k * dichte, (c) {
      c
        ..scale(p.k * dichte)
        ..translate(24, 15)
        // Der weiche Rand muss ganz ins Bild passen, sonst sieht man eine Kante.
        ..scale(0.88);
      for (final (x, y, w, h, a) in const [(0.0, 0.0, 40.0, 21.0, 0.95), (-9.0, 2.0, 25.0, 17.0, 0.8), (10.0, 1.0, 25.0, 18.0, 0.8), (0.0, -3.6, 30.0, 15.0, 0.7), (3.0, 5.0, 34.0, 12.0, 0.6)]) {
        c.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h), Paint()..color = Color.fromRGBO(190, 208, 238, a)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.6));
      }
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 34, height: 17), Paint()..color = const Color(0xB3E3ECFB)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.4));
    });
    for (final (i, l) in _herren.indexed) {
      final x = i == 2 && leiter != null ? leiter : l;
      chor.add(Mime(x, p.kopf, dichte * 1.1, haut: parseHex(x.skin) ?? const Color(0xFFE0B89A)));
    }
  }

  final Dirigierplan p;
  final DirigierSpiel s;
  final double dichte;
  late final ui.Image grund, vorn, wolke;
  final chor = <Mime>[];

  void dispose() {
    grund.dispose();
    vorn.dispose();
    wolke.dispose();
    for (final m in chor) {
      m.dispose();
    }
  }

  static const _papier = Color(0xFFF5EDDA), _tinte = Color(0xFF2E2A3A);

  /// Vier Herren und in der Mitte einer, der immer ein kleines bisschen zu früh ist.
  static const _herren = [
    LookDef(coat: '#3d4a63', skin: '#f0cdb4', hair: '#e4e0d8', gender: 'm', build: 'slim', feature: 'Schnurrbart'),
    LookDef(coat: '#4a3d36', skin: '#8a5a3c', hair: '#8d8a86', gender: 'm', build: 'broad', feature: 'Brille'),
    LookDef(coat: '#2f3440', skin: '#eac2a4', hair: '#b9b2a6', gender: 'm', build: 'broad', feature: 'Vollbart'),
    LookDef(coat: '#4d5a45', skin: '#d9a47e', hair: '#cfc9bd', hat: 'cap', headColor: '#5c6650', gender: 'm', build: 'small'),
    LookDef(coat: '#5a4452', skin: '#f2d2bc', hair: '#a08a70', gender: 'm', build: 'tall', feature: 'Brille'),
  ];

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void bild(Canvas c, ui.Image b, Rect r, [double alpha = 1]) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  // ------------------------------------------------------------------ Der Bug

  double get _see => p.nebel.dy + 6 * p.k;

  void _grund(Canvas c) {
    final alles = Offset.zero & p.g, st = Stift(c, 2501), b = p.bild;
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(b.center, alles.longestSide * 0.7, const [Color(0xFF1D2745), Color(0xFF10152A), Color(0xFF07090F)], const [0, 0.55, 1]));
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.8)));
    c.drawRect(b, Paint()..shader = ui.Gradient.linear(b.topCenter, Offset(b.center.dx, _see), const [Color(0xFF0B1230), Color(0xFF243464)]));
    for (var i = 0; i < 70; i++) {
      st.kreis(Offset(st.z.zwischen(b.left, b.right), st.z.zwischen(b.top, _see)), st.z.zwischen(0.06, 0.2), Color.fromRGBO(255, 255, 255, st.z.zwischen(0.3, 0.95)));
    }
    // Das andere Ufer, mit drei Lichtern.
    final u = Path()..moveTo(b.left, _see);
    for (var x = b.left; x <= b.right; x += 2) {
      u.lineTo(x, _see - 2.2 - 1.2 * math.sin(x * 0.21) - 0.8 * math.sin(x * 0.57));
    }
    c.drawPath(u..lineTo(b.right, _see)..close(), Paint()..color = const Color(0xFF10182F));
    c.drawRect(Rect.fromLTRB(b.left, _see, b.right, b.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, _see), b.bottomCenter, const [Color(0xFF1C2A55), Color(0xFF0C1228)]));
    for (final x in const [0.14, 0.2, 0.83]) {
      final o = Offset(b.left + b.width * x, _see - 0.9);
      st.kreis(o, 0.24, const Color(0xFFFFE0A0));
      c.drawLine(o + const Offset(0, 1.2), o + const Offset(0, 5), _z(const Color(0x40FFE0A0), 0.35));
    }
    for (var i = 0; i < 40; i++) {
      final o = Offset(st.z.zwischen(b.left, b.right), st.z.zwischen(_see + 0.6, b.bottom)), l = st.z.zwischen(1, 4);
      c.drawLine(o, o + Offset(l, 0), _z(const Color(0x1FBFD2FF), 0.14));
    }
    c.restore();

    // Die Fläche für das Pult.
    final f = p.feld;
    c.drawRRect(RRect.fromRectAndRadius(f, const Radius.circular(0.8)), Paint()..shader = ui.Gradient.radial(f.center, f.longestSide * 0.7, const [Color(0xFF3A3350), Color(0xFF221F38), Color(0xFF15131F)], const [0, 0.6, 1]));
    final u2 = p.pult;
    st
      ..strich(Offset(u2.center.dx, u2.bottom - 1), Offset(u2.center.dx, f.bottom - 0.2), const Color(0xFF6E4A2E), 1.6)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(u2, const Radius.circular(1))), const Color(0xFF6E4A2E), h: 0.8, glanz: 0.12)
      ..koerper(Path()..addRect(Rect.fromLTRB(u2.left - 0.6, u2.bottom - 1.4, u2.right + 0.6, u2.bottom)), const Color(0xFF85603A), h: 0.6);
  }

  void _reling(Canvas c) {
    final st = Stift(c, 2510), b = p.bild, h = p.kopf * 0.34, y = b.bottom - h;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.8)));
    maleHolz(st, Path()..addRect(Rect.fromLTRB(b.left, y + h * 0.36, b.right, b.bottom)), const Color(0xFFE2DCCB), h: 0.4);
    for (final q in const [0.58, 0.8]) {
      st.strich(Offset(b.left, y + h * q), Offset(b.right, y + h * q), const Color(0x33403828), 0.16);
    }
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(b.left - 1, y, b.right + 1, y + h * 0.4), const Radius.circular(0.8))), const Color(0xFF8E5A34), h: 0.5, glanz: 0.24);
    // Ein Rettungsring mit einem Namen, den man nur halb lesen kann.
    final o = Offset(b.right - h * 1.25, y + h * 0.7), r = h * 0.62;
    st.koerper(Path()..addOval(Rect.fromCircle(center: o, radius: r))..addOval(Rect.fromCircle(center: o, radius: r * 0.56))..fillType = PathFillType.evenOdd, const Color(0xFFF2EEE4), h: 0.4);
    for (var i = 0; i < 4; i++) {
      c.drawArc(Rect.fromCircle(center: o, radius: r * 0.78), i * math.pi / 2 + 0.5, 0.56, false, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.42..color = const Color(0xFFC4532F));
    }
    c.restore();
  }

  static double auf(double t, double a, double b) {
    final x = ((t - a) / (b - a)).clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  /// Alles auf dem Schiff und darüber.
  void schiff(Canvas c, double t, {required double nebelDa, String? lied}) {
    final b = p.bild;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.8)));
    if (nebelDa > 0 && lied != null) {
      final w = Rect.fromCenter(center: p.nebel, width: 48 * p.k, height: 30 * p.k);
      bild(c, wolke, w.shift(Offset(0.5 * math.sin(t * 0.5), 0)), nebelDa);
      final x = auf(nebelDa, 0.3, 1);
      if (x > 0) {
        c
          ..saveLayer(w, Paint()..color = Color.fromRGBO(255, 255, 255, x))
          ..translate(p.nebel.dx, p.nebel.dy)
          ..scale(p.k);
        maleNebelbild(c, lied, t);
        // An den Rändern verliert es sich im Nebel.
        c.drawImageRect(wolke, Offset.zero & Size(wolke.width.toDouble(), wolke.height.toDouble()), const Rect.fromLTRB(-24, -15, 24, 15), Paint()..blendMode = BlendMode.dstIn);
        c.restore();
      }
    }
    _laterne(c, t);
    final n = chor.length, h = p.kopf, breit = (b.width - h * 0.86) / (n - 1), y = b.bottom - h * 1.14;
    final e = s.seitSchlag, wippt = s.lage == Chorlage.dirigieren && s.schlag > 0 ? math.exp(-e * 3.2) : 0.0, still = s.licht >= DirigierSpiel.warnt;
    for (final i in const [0, 4, 1, 3, 2]) {
      final m = chor[i], q = ruhe(m, t + i * 0.7)
        ..a = const Offset(20, 97)
        ..b = const Offset(66, 97);
      switch (s.lage) {
        case _ when still:
          // Fünf Herren sehen sich die Sterne an.
          q
            ..miene = 'hoch'
            ..kopf = const [-0.12, 0.1, 0.0, -0.1, 0.12][i]
            ..nick = -1.1
            ..mund = i.isEven ? 0.16 : 0;
        case Chorlage.dirigieren when s.schlag > 0 && e < 2:
          q
            ..weg = Offset(0, -2.6 * wippt * (i == 2 ? 1.3 : 1))
            ..kopf = 0.1 * math.sin((s.schlag + i * 0.5) * 1.7) * (0.4 + 0.6 * wippt)
            ..mund = 0.05
            ..lid = i == 0 || i == 3 ? 0.9 : (i == 4 ? 0.5 : 0)
            ..miene = 'froh';
        case Chorlage.dirigieren:
          q.miene = i == 2 ? 'froh' : 'ruhig';
        case Chorlage.nickt:
          q
            ..nick = 1.2 + 1.2 * math.sin(s.seit * 8 + i * 0.6) * (1 - auf(s.seit, 1.4, 2.2))
            ..miene = 'froh';
        case Chorlage.schuettelt:
          q
            ..weg = Offset(3.2 * math.sin(s.seit * 9 + i * 0.5) * (1 - auf(s.seit, 1.1, 1.8)), 0)
            ..miene = i == 2 ? 'schief' : 'traurig';
        case Chorlage.waehlen || Chorlage.fertig:
          q.miene = i == 2 || s.fertig ? 'froh' : 'ruhig';
      }
      m.male(c, Offset(b.left + h * 0.43 + breit * i - h / 2, y + (i.isOdd ? -0.05 : 0.03) * h), h, q, arme: false);
    }
    // Aus dem Summen steigen Noten.
    if (s.lage == Chorlage.dirigieren && s.schlag > 0 && !still && e < 1.4) {
      for (var i = 0; i < 3; i++) {
        final x = b.left + b.width * ((s.schlag * 0.37 + i * 0.31) % 1), a = (1 - e / 1.4) * 0.9;
        _note(c, Offset(x + math.sin(e * 4 + i), y - 0.6 - e * 5 - i), 0.9, Color.fromRGBO(255, 230, 170, a), hals: true);
      }
    }
    bild(c, vorn, Offset.zero & p.g);
    c.restore();
  }

  /// Hinter den Herren geht jemand mit einer Laterne vorbei. Mehr als das Licht sieht man nicht.
  void _laterne(Canvas c, double t) {
    if (s.licht < 0) return;
    final b = p.bild, x = s.licht / (DirigierSpiel.vorbei + 0.5), da = auf(s.licht, 0, 0.7) * (1 - auf(s.licht, DirigierSpiel.vorbei, DirigierSpiel.vorbei + 0.5));
    final o = Offset(b.right + 4 - (b.width + 8) * auf(x, 0.1, 1), b.bottom - p.kopf * 1.16 + 0.7 * math.sin(s.licht * 7)), r = p.kopf * 1.7;
    c.drawRect(b, Paint()..shader = ui.Gradient.radial(o, r * 1.5, [Color.fromRGBO(255, 206, 120, 0.62 * da), Color.fromRGBO(255, 190, 100, 0.2 * da), const Color(0x00FFB050)], const [0, 0.45, 1]));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(0.16 * math.sin(s.licht * 7))
      ..scale(p.kopf / 12);
    // Eine Handlaterne: Bügel, Dach, Glas, Fuß. Wer sie trägt, bleibt im Dunkeln.
    final glas = eckPfad(const Offset(0, 0.4), 2.9, 3.6, 0.9);
    c
      ..drawArc(const Rect.fromLTRB(-1.5, -4.6, 1.5, -1.4), math.pi, math.pi, false, _z(Color.fromRGBO(120, 92, 60, da), 0.26))
      ..drawPath(glas, Paint()..shader = ui.Gradient.radial(const Offset(0, 0.9), 2.6, [Color.fromRGBO(255, 250, 222, da), Color.fromRGBO(255, 214, 128, da), Color.fromRGBO(226, 150, 60, da)], const [0, 0.5, 1]))
      ..drawPath(Path()..moveTo(-2, -1.3)..lineTo(-0.7, -2.7)..lineTo(0.7, -2.7)..lineTo(2, -1.3)..close(), Paint()..color = Color.fromRGBO(74, 56, 42, da))
      ..drawPath(eckPfad(const Offset(0, 2.5), 3.8, 0.8, 0.3), Paint()..color = Color.fromRGBO(74, 56, 42, da));
    for (final x in const [-1.45, 0.0, 1.45]) {
      c.drawLine(Offset(x, -1.3), Offset(x, 2.2), _z(Color.fromRGBO(74, 56, 42, x == 0 ? da * 0.5 : da), 0.24));
    }
    c.restore();
  }

  /// Der Streifen mit der Frage.
  void frage(Canvas c, String text, double da) {
    if (da <= 0 || text.isEmpty) return;
    final r = p.frage.shift(Offset(0, -(1 - da) * p.frage.height * 1.4));
    c
      ..save()
      ..clipRect(p.bild);
    Stift(c, 2520).papier(Path()..addRect(r), _papier, h: 0.5, fasern: 20);
    maleText(c, text, r.center, math.min(2.7, r.height * 0.46), _tinte, breite: r.width - 2, schrift: MSchriftFamilie.papierHand, zeilen: 2, zeile: 1.02);
    c.restore();
  }

  // ------------------------------------------------------------------ Das Pult

  static void _note(Canvas c, Offset o, double r, Color f, {bool hals = true, bool leer = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.35);
    final q = Rect.fromCenter(center: Offset.zero, width: r * 1.5, height: r * 1.05);
    leer ? c.drawOval(q.deflate(r * 0.1), _z(f, r * 0.24)) : c.drawOval(q, Paint()..color = f);
    c.restore();
    if (hals) c.drawLine(o + Offset(r * 0.62, -r * 0.2), o + Offset(r * 0.62, -r * 2.7), _z(f, r * 0.2));
  }

  static double _zeile(int midi) {
    // Töne der Tonleiter auf Notenlinien, G ist die mittlere.
    const s = [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6];
    return (midi ~/ 12 * 7 + s[midi % 12]) - (55 ~/ 12 * 7 + 4) - 2.0;
  }

  void pult(Canvas c, double t, {required bool titel}) {
    final u = p.pult, i = s.blatt, st = Stift(c, 2530);
    if (i == null) return;
    final l = s.lied!, r = u.deflate(1.3), da = auf(s.seit, 0, 0.25);
    c
      ..save()
      ..translate(0, (1 - (s.schlag > 0 ? 1 : da)) * -2);
    st.papier(Path()..addRect(r), _papier, h: 0.5, fasern: 20);
    final kopf = r.height * 0.17;
    maleText(c, titel ? s.blaetter[i].titel : '. . .', Offset(r.center.dx, r.top + kopf * 0.72), math.min(kopf * 0.62, 2.5), _tinte.withValues(alpha: s.lage == Chorlage.dirigieren && s.schlag < s.ziel ? 0.2 : 1), breite: r.width - 2, schrift: MSchriftFamilie.papierHand, zeilen: 1, zeile: 1);
    // Zwei Zeilen Noten.
    final n = l.schlaege, halb = (n / 2).ceil(), zh = (r.height - kopf) / 2, abstand = zh * 0.105;
    for (var z = 0; z < 2; z++) {
      final m = r.top + kopf + zh * (z + 0.52);
      for (var k = -2; k <= 2; k++) {
        c.drawLine(Offset(r.left + 1, m + k * abstand), Offset(r.right - 1, m + k * abstand), _z(const Color(0x804A4358), 0.1));
      }
    }
    var ab = 0.0;
    for (final (d, a, _, _, _) in l.satz) {
      if (a > 0) {
        final z = ab < halb ? 0 : 1, x = r.left + 2 + (r.width - 4) * ((ab - z * halb + 0.25) / halb), m = r.top + kopf + zh * (z + 0.52), y = m - _zeile(a) * abstand / 2;
        final war = ab < s.schlag - 0.001;
        _note(c, Offset(x, y), abstand * 0.98, war ? const Color(0xFFC27A1E) : const Color(0xCC2E2A3A), leer: d >= 1.9);
      }
      ab += d;
    }
    c.restore();
  }

  /// Die Punkte in der Luft, der nächste leuchtet, und eine Linie zeigt den Weg dorthin.
  void punkte(Canvas c, double t, {required double puls}) {
    final l = s.lied;
    if (l == null || s.lage != Chorlage.dirigieren || s.schlag >= s.ziel) return;
    final o = p.punkte(l.takt), an = s.taktteil(s.schlag), vor = s.taktteil(s.schlag - 1), r = p.punktR, still = s.licht >= DirigierSpiel.warnt;
    final da = still ? 0.25 : 1.0;
    Path weg(int a, int b) {
      final m = Offset.lerp(o[a], o[b], 0.5)!, q = o[b] - o[a], quer = Offset(-q.dy, q.dx) * 0.16;
      return Path()..moveTo(o[a].dx, o[a].dy)..quadraticBezierTo((m + quer).dx, (m + quer).dy, o[b].dx, o[b].dy);
    }

    for (var i = 0; i < o.length; i++) {
      c.drawPath(weg(i, (i + 1) % o.length), _z(Color.fromRGBO(70, 60, 110, 0.35 * da), 0.5));
    }
    if (s.schlag > 0) c.drawPath(weg(vor, an), _z(Color.fromRGBO(224, 122, 40, 0.75 * da), 0.8));
    for (final (i, q) in o.indexed) {
      final dran = i == an;
      if (dran) c.drawCircle(q, r * (1.35 + 0.35 * puls), Paint()..color = Color.fromRGBO(255, 190, 80, 0.35 * da));
      c
        ..drawCircle(q, r, Paint()..color = (dran ? const Color(0xFFE88B2E) : const Color(0xFF8C84AE)).withValues(alpha: (dran ? 0.95 : 0.6) * da))
        ..drawCircle(q, r, _z(Color.fromRGBO(255, 248, 230, 0.9 * da), 0.3));
      maleText(c, '${i + 1}', q, r * 1.15, Color.fromRGBO(255, 252, 244, da), schrift: MSchriftFamilie.titel);
    }
  }

  /// Der Taktstock. [spitze] ist sein Ende, der Griff liegt weiter unten rechts.
  void stock(Canvas c, Offset spitze, List<Offset> spur) {
    for (var i = 1; i < spur.length; i++) {
      c.drawLine(spur[i - 1], spur[i], _z(Color.fromRGBO(255, 236, 190, 0.5 * i / spur.length), 0.9 * i / spur.length));
    }
    final st = Stift(c, 2540), griff = spitze + Offset(p.feld.height * 0.24, p.feld.height * 0.3);
    st
      ..strich(griff, spitze, const Color(0xFFFFF6E0), 0.5)
      ..koerper(ovalPfad(griff, 2.2, 1.9), const Color(0xFF8E5A34), h: 0.5);
  }

  // ------------------------------------------------------------------ Die Blätter

  void blatt(Canvas c, int i, double t, {required bool titel, required double glimmt}) {
    final b = s.blaetter[i], liegt = s.blatt == i, r = p.blaetter[i], st = Stift(c, 2550 + i);
    if (liegt) {
      c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.3), const Radius.circular(0.4)), _z(const Color(0x59F5EDDA), 0.24));
      // Der Titel bleibt hier zu lesen, auf dem Pult liegen die Punkte darüber.
      maleText(c, titel ? b.titel : '?', r.center, math.min(r.height * 0.155, r.width * 0.155), const Color(0xCCF5EDDA), breite: r.width - 1.4, schrift: MSchriftFamilie.papierHand, zeilen: 4, zeile: 1.0);
      return;
    }
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(const [-0.02, 0.015, -0.01, 0.02, -0.015, 0.02][i % 6])
      ..translate(-r.center.dx, -r.center.dy);
    if (glimmt > 0) c.drawRRect(RRect.fromRectAndRadius(r.inflate(0.6), const Radius.circular(0.7)), Paint()..color = Color.fromRGBO(255, 210, 110, glimmt));
    st.papier(Path()..addRect(r), b.fertig ? const Color(0xFFCFC6B2) : _papier, h: 0.4, fasern: 8);
    final f = b.fertig ? const Color(0x99584C40) : _tinte;
    if (titel) {
      maleText(c, b.titel, Offset(r.center.dx, r.top + r.height * 0.4), math.min(r.height * 0.155, r.width * 0.155), f, breite: r.width - 0.8, schrift: MSchriftFamilie.papierHand, zeilen: 4, zeile: 1.0);
    } else {
      maleText(c, '?', Offset(r.center.dx, r.top + r.height * 0.36), r.height * 0.4, f, schrift: MSchriftFamilie.titel);
    }
    final y = r.bottom - r.height * 0.14, l = chorlieder[b.lied];
    for (var k = -1; k <= 1; k++) {
      c.drawLine(Offset(r.left + 0.7, y + k * r.height * 0.05), Offset(r.right - 0.7, y + k * r.height * 0.05), _z(f.withValues(alpha: 0.4), 0.08));
    }
    for (final (k, n) in (l?.satz ?? const []).where((n) => n.$2 > 0).take(5).indexed) {
      _note(c, Offset(r.left + r.width * (0.18 + 0.16 * k), y - _zeile(n.$2) * r.height * 0.025), r.height * 0.05, f);
    }
    if (b.fertig) c.drawPath(Path()..moveTo(r.center.dx - 1.8, r.top + r.height * 0.42)..lineTo(r.center.dx - 0.5, r.top + r.height * 0.42 + 1.5)..lineTo(r.center.dx + 2.2, r.top + r.height * 0.42 - 2), _z(const Color(0xFF3E8A5A), 0.7));
    c.restore();
  }
}

