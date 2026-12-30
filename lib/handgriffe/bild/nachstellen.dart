import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart';
import '../../stil/schriften.dart';
import '../nachstellen_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'mime.dart';
import 'stift.dart';

/// Oben der aufgeschnittene Schlafwagen, darunter (quer rechts) wer gesteht, und die Zettel mit den Geständnissen.
class Nachstellplan {
  Nachstellplan(Rect frei, this.g, int n) : hoch = g.height > g.width * 0.9 {
    final Rect karten;
    if (hoch) {
      final oben = frei.top + 0.2, unten = g.height * 0.797, h = unten - oben;
      wagen = Rect.fromLTRB(1.2, oben, g.width - 1.2, oben + h * 0.43);
      buehne = Rect.fromLTRB(1.2, wagen.bottom + 0.6, g.width - 1.2, oben + h * 0.835);
      karten = Rect.fromLTRB(1.2, buehne.bottom + 0.7, g.width - 1.2, unten - 0.3);
    } else {
      final rechts = g.width - (g.width > 118 ? 11 : 6), oben = math.max(11.2, frei.top - 4), b = rechts - 2;
      wagen = Rect.fromLTRB(2, oben, 2 + b * 0.58, g.height * 0.8);
      buehne = Rect.fromLTRB(wagen.right + 0.8, oben, rechts, oben + (g.height * 0.9 - oben) * 0.72);
      karten = Rect.fromLTRB(buehne.left, buehne.bottom + 0.8, rechts, g.height * 0.9);
    }
    final b = math.min(karten.width / n, karten.height * 1.5);
    for (var i = 0; i < n; i++) {
      zettel.add(Rect.fromLTWH(karten.center.dx - n * b / 2 + i * b, karten.top, b, karten.height).deflate(0.35));
    }
    // Der Wagen hat ein eigenes Maß: hundert breit, null ist unten links auf dem Boden der Abteile.
    k = wagen.width / 100;
    boden = Offset(wagen.left, wagen.bottom - wagen.height * 0.13);
    hoehe = (boden.dy - wagen.top) / k - 7;
    figur = math.min(buehne.height * 0.98 / 1.18, buehne.width * 0.52);
  }

  /// So breit darf die Meldung quer sein, ohne die Zettel zu verdecken.
  static const teil = 0.53;

  final Size g;
  final bool hoch;
  late final Rect wagen, buehne;
  late final double k, hoehe, figur;
  late final Offset boden;
  final zettel = <Rect>[];

  /// Ein Punkt im Wagen, `y` nach oben gezählt.
  Offset imWagen(double x, double y) => boden + Offset(x, -y) * k;

  /// Wo das Bild der Figur oben links anfängt.
  Offset get figurOrt => Offset(buehne.left + buehne.width * 0.27 - figur / 2, buehne.bottom - figur * 1.12);

  /// Hier drückt man, wenn man nichts anderes trifft.
  Offset get griff => Offset(buehne.left + buehne.width * 0.6, buehne.center.dy);
  Rect get skala => Rect.fromLTRB(buehne.right - 5.4, buehne.top + 2, buehne.right - 1.8, buehne.bottom - 2);
}

class Nachstellmaler {
  Nachstellmaler(this.p, this.s, {required this.dichte, required LookDef Function(Gestaendnis g, {bool mit}) look}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _grund(c);
    });
    netz = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _netz(c);
    });
    for (final g in s.leute) {
      final l = look(g);
      leute.add(_mime(l, p.figur));
      if (g.art == Methode.uhr) andere[g.nr] = _mime(look(g, mit: true), p.figur);
    }
    for (final l in _schlaeft) {
      _schlaefer.add(_mime(l, 20 * p.k));
    }
    final x = fundstuecke[_was] ?? fundstuecke['koffer']!;
    _dingB = math.min(17, 12.5 * x.breite / x.hoehe);
    _dingH = _dingB * x.hoehe / x.breite;
    _ding = rastere(Size(_dingB, _dingH) * p.k * dichte, (c) {
      c
        ..scale(p.k * dichte)
        ..translate(_dingB / 2, _dingH / 2)
        ..scale(_dingB / x.breite);
      maleFundstueck(c, fundstuecke.containsKey(_was) ? _was : 'koffer', 9);
    });
    final so = fundstuecke['socken']!;
    _socke = rastere(const Size(8, 8) * p.k * dichte, (c) {
      c
        ..scale(p.k * dichte)
        ..translate(4, 4)
        ..scale(7 / math.max(so.breite, so.hoehe));
      maleFundstueck(c, 'socken', 5);
    });
  }

  Mime _mime(LookDef l, double b) => Mime(l, b, dichte * 1.15, haut: parseHex(l.skin) ?? const Color(0xFFE0B89A));

  final Nachstellplan p;
  final NachstellSpiel s;
  final double dichte;
  late final ui.Image grund, netz, _ding, _socke;
  late final double _dingB, _dingH;
  final leute = <Mime>[], _schlaefer = <Mime>[];
  final andere = <int, Mime>{};

  String get _was => s.szene['ding'] is String ? s.szene['ding']! as String : 'koffer';

  void dispose() {
    grund.dispose();
    netz.dispose();
    _ding.dispose();
    _socke.dispose();
    for (final m in [...leute, ..._schlaefer, ...andere.values]) {
      m.dispose();
    }
  }

  static const _messing = Color(0xFFCFA452), _papier = Color(0xFFF3EBD8), _tinte = Color(0xFF2E2A3A), _rot = Color(0xFFB8502E);

  /// Drei, die in dieser Nacht gut schlafen. Wenigstens fangen sie damit an.
  static const _schlaeft = [
    LookDef(coat: '#8fa0c4', skin: '#e8c0a4', hair: '#9a9a9a', hat: 'cap', headColor: '#c9d2e6', gender: 'm', build: 'broad'),
    LookDef(coat: '#c48f9f', skin: '#c99772', hair: '#2f221b', hat: 'bun', outfit: 'dress', gender: 'w'),
    LookDef(coat: '#9fae86', skin: '#f0cdb4', hair: '#b5642e', gender: 'm', build: 'slim'),
  ];

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void bild(Canvas c, ui.Image b, Rect r, [double alpha = 1]) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  static double auf(double t, double a, double b) {
    final x = ((t - a) / (b - a)).clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  // ----------------------------------------------------------------- Der Wagen

  static const _zelle = 19.0, _rand = 2.0;
  double get _abteil => _rand + 3 * _zelle;

  /// In den Wagen hinein: hundert breit, `y` nach unten, null auf dem Boden.
  void _hinein(Canvas c) => c
    ..translate(p.boden.dx, p.boden.dy)
    ..scale(p.k);

  void _grund(Canvas c) {
    final alles = Offset.zero & p.g, st = Stift(c, 2201);
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.wagen.center, alles.longestSide * 0.7, const [Color(0xFF232A40), Color(0xFF121624), Color(0xFF08090F)], const [0, 0.55, 1]));
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(p.wagen, const Radius.circular(0.8)));
    c.drawRect(p.wagen, Paint()..shader = ui.Gradient.linear(p.wagen.topCenter, p.wagen.bottomCenter, const [Color(0xFF0E1530), Color(0xFF26345A)]));
    _hinein(c);
    final h = p.hoehe;
    for (var i = 0; i < 26; i++) {
      st.kreis(Offset(st.z.zwischen(0, 100), -h - st.z.zwischen(1, 9)), st.z.zwischen(0.12, 0.3), const Color(0x99FFFFFF));
    }
    // Das Dach mit Schnee, darunter die aufgeschnittene Wand.
    st
      ..koerper(Path()..moveTo(-2, -h + 0.4)..lineTo(-2, -h - 1.6)..quadraticBezierTo(50, -h - 5.4, 102, -h - 1.6)..lineTo(102, -h + 0.4)..close(), const Color(0xFF3A4A44), h: 0.6)
      ..koerper(Path()..moveTo(-2, -h - 1.4)..quadraticBezierTo(20, -h - 6.4, 50, -h - 5.6)..quadraticBezierTo(82, -h - 6.6, 102, -h - 1.4)..quadraticBezierTo(50, -h - 4.4, -2, -h - 1.4)..close(), const Color(0xFFE2E9F3), h: 0.4, tief: 0.12)
      ..koerper(Path()..addRect(Rect.fromLTRB(-2, -h, 102, 1.6)), const Color(0xFF5A3A26), h: 0);
    for (var i = 0; i < 4; i++) {
      final r = Rect.fromLTRB(_rand + i * _zelle, -h + 1, i < 3 ? _rand + (i + 1) * _zelle - 1 : 98, 0);
      _zimmer(st, r, i);
    }
    // Räder und Gleis im Schnee.
    st.koerper(Path()..addRect(const Rect.fromLTRB(-2, 0, 102, 1.8)), const Color(0xFF6E4A2E), h: 0.4);
    for (final x in const [14.0, 24.0, 76.0, 86.0]) {
      st
        ..metall(kreisPfad(Offset(x, 4.6), 2.9), const Color(0xFF4A505C), h: 0.4)
        ..kreis(Offset(x, 4.6), 0.8, const Color(0xFF23272F));
    }
    c.drawRect(Rect.fromLTRB(-2, 6.4, 102, 40), Paint()..shader = ui.Gradient.linear(const Offset(0, 6), const Offset(0, 14), const [Color(0xFFDCE4F0), Color(0xFF93A2BE)]));
    c.restore();

    // Unten: der Speisewagen als Bühne.
    final b = p.buehne;
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.8))), const Color(0xFF6B3F30), h: 0.6, glanz: 0.06);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.8)));
    c.drawRect(b, Paint()..shader = ui.Gradient.radial(Offset(b.left + b.width * 0.4, b.top + b.height * 0.3), b.longestSide * 0.8, const [Color(0xFF96604A), Color(0xFF6E4234), Color(0xFF3C221C)], const [0, 0.5, 1]));
    for (var i = 0; i < 12; i++) {
      final x = b.left + b.width * (i + 0.5) / 12;
      st.strich(Offset(x, b.top), Offset(x, b.bottom), const Color(0x26200C08), 0.4);
    }
    maleHolz(st, Path()..addRect(Rect.fromLTRB(b.left, b.bottom - b.height * 0.1, b.right, b.bottom)), const Color(0xFF7E4E32), h: 0.5);
    c.restore();
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(alles.center, alles.longestSide * 0.7, const [Color(0x00000000), Color(0x00000000), Color(0x73030204)], const [0, 0.62, 1]));
  }

  void _zimmer(Stift st, Rect r, int i) {
    final c = st.c, f = i == 3 ? const Color(0xFF7D4F58) : const [Color(0xFF55688A), Color(0xFF6E6A8E), Color(0xFF5C7A74)][i];
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [ton(f, -0.18), ton(f, -0.42)]));
    for (var x = r.left + 1.4; x < r.right; x += 2.8) {
      st.strich(Offset(x, r.top), Offset(x, r.bottom), const Color(0x1AFFFFFF), 0.5);
    }
    // Ein Fenster in die Nacht.
    final w = i == 3 ? Rect.fromLTWH(r.right - 13, r.top + r.height * 0.3, 10, r.height * 0.3) : Rect.fromCenter(center: Offset(r.center.dx, r.top + r.height * 0.24), width: 10, height: r.height * 0.22);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(w.inflate(0.9), const Radius.circular(1))), const Color(0xFF8A5E38), h: 0.3);
    c.drawRRect(RRect.fromRectAndRadius(w, const Radius.circular(0.6)), Paint()..shader = ui.Gradient.linear(w.topCenter, w.bottomCenter, const [Color(0xFF17213F), Color(0xFF3C4E78)]));
    st.koerper(Path()..moveTo(w.left, w.bottom)..quadraticBezierTo(w.left + 3, w.bottom - 2, w.center.dx, w.bottom - 1)..quadraticBezierTo(w.right - 2, w.bottom - 2.2, w.right, w.bottom)..close(), const Color(0xFFDDE6F2), h: 0);
    if (i < 3) {
      // Die Bank, auf der jemand schläft.
      st.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(r.left + 0.6, r.bottom - r.height * 0.52, r.right - 0.6, r.bottom), const Radius.circular(1.6))), const Color(0xFF7A2F3A), h: 0.4, glanz: 0.1);
    } else {
      // Ein Stuhl, und darauf vertritt ein Kissen mit Hut den, um den es geht.
      final x = r.left + 16.0;
      for (final v in const [-4.6, 4.6]) {
        st.strich(Offset(x + v, -8.6), Offset(x + v * 1.1, -0.2), const Color(0xFF4C3020), 1.1);
      }
      st
        ..koerper(eckPfad(Offset(x - 5.6, -14), 1.3, 15, 0.5), const Color(0xFF6A4530), h: 0.3)
        ..koerper(eckPfad(Offset(x, -8.8), 12.4, 1.7, 0.6), const Color(0xFF7E5238), h: 0.4);
      c
        ..save()
        ..translate(x + 0.2, -15.2)
        ..scale(0.66)
        ..rotate(math.pi / 2 - 0.06);
      maleFundstueck(c, 'kissen', 4);
      c.restore();
    }
  }

  /// Die Ablage aus Schnur kommt vor dem, was darin liegt.
  void _netz(Canvas c) {
    final st = Stift(c, 2210);
    c.save();
    _hinein(c);
    final y = -p.hoehe * 0.72, x = _abteil + 3.6, b = 22.0;
    st
      ..strich(Offset(x, y), Offset(x + b, y), _messing, 0.8)
      ..strich(Offset(x, y - 5.4), Offset(x, y + 0.4), _messing, 0.7)
      ..strich(Offset(x + b, y - 5.4), Offset(x + b, y + 0.4), _messing, 0.7);
    for (var i = 0; i < 12; i++) {
      final u = x + b * i / 12, v = x + b * (i + 1) / 12;
      st
        ..linie(Path()..moveTo(u, y)..quadraticBezierTo((u + v) / 2, y - 2, v, y - 4.6), const Color(0xCCD9C08A), 0.24)
        ..linie(Path()..moveTo(v, y)..quadraticBezierTo((u + v) / 2, y - 2, u, y - 4.6), const Color(0xCCD9C08A), 0.24);
    }
    st.strich(Offset(x, y - 4.8), Offset(x + b, y - 4.8), const Color(0xFFD9C08A), 0.34);
    c.restore();
  }

  /// Alles im Wagen, das sich rührt. [zurueck] räumt nach einem Versuch wieder auf (eins: alles liegt oben).
  void wagen(Canvas c, double t, {required double zurueck}) {
    final st = Stift(c, 2220), wirkt = s.lage == Nachstellage.wirkt, e = wirkt ? s.seit : -1.0, klar = s.lage == Nachstellage.klar ? s.dran.wahr : s.fertig && s.leute.any((g) => g.wahr);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(p.wagen, const Radius.circular(0.8)));
    _hinein(c);
    for (var i = 0; i < 3; i++) {
      _schlaeferIn(c, st, i, t, s.weckt ? auf(e, NachstellSpiel.ankunft(i), NachstellSpiel.ankunft(i) + 0.16) * zurueck : 0);
    }
    // Was oben liegt: wackelt, fällt, oder tut gar nichts.
    final a = s.dran.art, x0 = _abteil + 14.6, oben = -p.hoehe * 0.72 - _dingH / 2 + 1.4, unten = -21.6 - _dingH * 0.3;
    var x = x0, y = oben, w = 0.0;
    final faellt = s.wirft || klar;
    final f = klar ? 1.0 : (faellt ? ((e - NachstellSpiel.faellt) / 0.42).clamp(0.0, 1.0) : 0.0), weg = faellt ? (klar ? 1.0 : zurueck) : 1.0;
    if (wirkt && e > 0.3 && e < 1.5 && f == 0) {
      final z = (a == Methode.pusten || a == Methode.gong ? 0.3 : 0.7) * s.stark * math.sin(e * 34) * (1 - auf(e, 0.9, 1.5));
      x += z;
      w = z * 0.05;
    }
    if (s.lage == Nachstellage.haelt && a == Methode.schnarchen) x += 0.3 * s.kraft * math.sin(t * 40);
    if (f > 0) {
      // Von oben auf den Hut, vom Hut auf den Boden.
      final g = klar ? 1.0 : auf(e, NachstellSpiel.faellt + 0.42, NachstellSpiel.faellt + 0.86);
      y = oben + (unten - oben) * f * f;
      y += (-_dingH * 0.42 - unten) * g * g;
      x += 9.6 * g;
      w = 0.5 * f + 1.1 * g;
      if (weg < 1) {
        x = x0;
        y = oben;
        w = 0;
      }
    }
    final hut = f >= 1 ? (klar ? 1.0 : auf(e, NachstellSpiel.faellt + 0.4, NachstellSpiel.faellt + 0.9)) * (weg < 1 ? 0 : 1) : 0.0;
    c
      ..save()
      ..translate(_abteil + 16 - 9 * hut, -23.4 - 7 * math.sin(hut * math.pi) + 21.4 * hut * hut)
      ..rotate(-2.6 * hut + (wirkt && s.stark > 0.6 && a != Methode.schnarchen ? 0.05 * math.sin(e * 22) * (1 - auf(e, 0.6, 1.3)) : 0));
    _melone(st);
    c
      ..restore()
      ..save()
      ..translate(x, y)
      ..rotate(w);
    bild(c, _ding, Rect.fromCenter(center: Offset.zero, width: _dingB, height: _dingH), weg);
    c.restore();
    // Vom Schnarchen löst sich immerhin eine Socke.
    if (wirkt && a == Methode.schnarchen && s.stark >= a.grenze && e > 0.6) {
      final q = ((e - 0.6) / 1.1).clamp(0.0, 1.0), sy = oben + 6 + (-31.5 - oben - 6) * q * q;
      c
        ..save()
        ..translate(_abteil + 17 + 1.6 * math.sin(e * 5) * (1 - q), sy)
        ..rotate(0.5 * math.sin(e * 5) * (1 - q));
      bild(c, _socke, const Rect.fromLTWH(-4, -4, 8, 8), zurueck);
      c.restore();
    }
    if (faellt && !klar && e > NachstellSpiel.faellt + 0.36 && e < NachstellSpiel.faellt + 0.9) {
      for (var i = 0; i < 7; i++) {
        final q = (e - NachstellSpiel.faellt - 0.36) / 0.54;
        c.drawLine(Offset(_abteil + 16, -25) + Offset.fromDirection(-0.2 - i * 0.46, 7 + 4 * q), Offset(_abteil + 16, -25) + Offset.fromDirection(-0.2 - i * 0.46, 9 + 5 * q), _z(Color.fromRGBO(255, 230, 170, 1 - q), 0.5));
      }
    }
    c.restore();
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(p.wagen, const Radius.circular(0.8)));
    bild(c, netz, Offset.zero & p.g);
    c.restore();
  }

  void _melone(Stift st) {
    const f = Color(0xFF2A2730);
    st
      ..koerper(Path()..moveTo(-4.4, 0)..cubicTo(-4.6, -6.6, 4.6, -6.6, 4.4, 0)..close(), f, h: 0.3, glanz: 0.3)
      ..koerper(ovalPfad(const Offset(0, 0), 13, 2.5), f, h: 0.3, glanz: 0.26)
      ..strich(const Offset(-4.3, -1.3), const Offset(4.3, -1.3), const Color(0xFF7A3440), 1);
  }

  void _schlaeferIn(Canvas c, Stift st, int i, double t, double wach) {
    final m = _schlaefer[i], x = _rand + i * _zelle, r = Rect.fromLTRB(x, -p.hoehe + 1, x + _zelle - 1, 0), atem = math.sin(t * 1.5 + i * 1.3);
    if (wach > 0) {
      // Jemand macht Licht.
      c.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.center.dx, r.top + 3), r.height, [Color.fromRGBO(255, 216, 140, 0.75 * wach), Color.fromRGBO(255, 190, 110, 0.12 * wach)]));
    }
    final h = ruhe(m, t)
      ..lid = wach > 0.4 ? 0 : 1
      ..kopf = (0.24 + 0.02 * atem) * (i.isEven ? 1 : -1) * (1 - wach)
      ..weg = Offset(0, 0.8 * atem * (1 - wach) - 5 * wach)
      ..nick = 1.2 * (1 - wach)
      ..mund = wach > 0.4 ? 0.6 : (0.1 + 0.1 * atem).clamp(0, 1)
      ..miene = wach > 0.4 ? 'staunt' : 'ruhig';
    final b = math.min(19.0, r.height * 0.5);
    c
      ..save()
      ..clipRect(r);
    m.male(c, Offset(r.center.dx - b / 2, -b * 1.22 - 3), b, h, arme: false);
    // Eine Decke bis unters Kinn.
    final d = Path()..moveTo(r.left, 0)..lineTo(r.left, -b * 0.5)..quadraticBezierTo(r.center.dx - 4, -b * 0.66 - wach, r.center.dx, -b * 0.6)..quadraticBezierTo(r.center.dx + 5, -b * 0.68 - wach, r.right, -b * 0.5)..lineTo(r.right, 0)..close();
    st.koerper(d, const [Color(0xFF9A5648), Color(0xFF4E6E8E), Color(0xFFB08A44)][i], h: 0.4, glanz: 0.1);
    for (var k = 1; k < 4; k++) {
      st.linie(Path()..moveTo(r.left, -b * 0.5 + k * b * 0.13)..quadraticBezierTo(r.center.dx, -b * 0.62 + k * b * 0.13, r.right, -b * 0.5 + k * b * 0.13), const Color(0x33FFF0D0), 0.5);
    }
    if (wach < 0.3) {
      for (var k = 0; k < 2; k++) {
        final q = (t * 0.32 + k / 2 + i * 0.27) % 1;
        maleText(c, 'z', Offset(r.center.dx + 3 + 4 * q, -b * 1.12 - 8 * q), 2.6 + 2 * q, Color.fromRGBO(220, 230, 255, 0.8 * math.sin(q * math.pi)), schrift: MSchriftFamilie.titel);
      }
    } else {
      final o = Offset(r.right - 3.6, -b * 1.05);
      st
        ..koerper(vieleck([o + const Offset(-1.1, -6.4) * wach, o + const Offset(1.1, -6.4) * wach, o + const Offset(0.5, -1.4) * wach, o + const Offset(-0.5, -1.4) * wach]), const Color(0xFFFFD66B), h: 0.3)
        ..koerper(kreisPfad(o + Offset(0, 0.5 * wach), 0.95 * wach), const Color(0xFFFFD66B), h: 0.3);
    }
    c.restore();
  }

  // ----------------------------------------------------------------- Die Bühne

  /// Wer gesteht, zeigt gleich noch, wie. [kraft] ist, wie fest gerade gehalten wird.
  void buehne(Canvas c, double t, {required double puls}) {
    final g = s.dran, m = leute[g.nr], st = Stift(c, 2300), b = p.buehne, e = s.lage == Nachstellage.wirkt ? s.seit : -1.0, k = s.lage == Nachstellage.haelt ? s.kraft : 0.0, q = s.stark;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.8)));
    final o = p.figurOrt, f = p.figur, h = ruhe(m, t);
    Offset bei(Offset x) => m.imBild(x, o, f);
    final tisch = b.bottom - b.height * 0.1;
    void figur({VoidCallback? davor}) => m.male(c, o, f, h, davor: davor);
    switch (g.art) {
      case Methode.gong:
        final gm = Offset(b.left + b.width * 0.66, b.top + b.height * 0.5), r = math.min(b.height * 0.3, b.width * 0.16), schlag = e < 0 ? 0.0 : auf(e, 0, 0.12), aus = schlag * (1 - auf(e, 0.5, 1.1)), schwingt = e < 0.12 ? 0.0 : math.sin(e * 22) * q * math.exp(-e * 1.4);
        st
          ..strich(gm + Offset(-r * 1.25, -r * 1.25), gm + Offset(r * 1.25, -r * 1.25), const Color(0xFF5A3826), r * 0.14)
          ..strich(gm + Offset(-r * 1.2, -r * 1.25), Offset(gm.dx - r * 1.3, tisch), const Color(0xFF5A3826), r * 0.13)
          ..strich(gm + Offset(r * 1.2, -r * 1.25), Offset(gm.dx + r * 1.3, tisch), const Color(0xFF5A3826), r * 0.13);
        c
          ..save()
          ..translate(gm.dx, gm.dy - r * 1.2)
          ..rotate(schwingt * 0.12)
          ..translate(0, r * 1.2);
        st
          ..strich(Offset(-r * 0.5, -r * 1.2), Offset(-r * 0.4, -r * 0.8), const Color(0xFFD9C08A), 0.3)
          ..strich(Offset(r * 0.5, -r * 1.2), Offset(r * 0.4, -r * 0.8), const Color(0xFFD9C08A), 0.3)
          ..metall(kreisPfad(Offset.zero, r), const Color(0xFFD0963A), h: 0.8);
        c
          ..drawCircle(Offset.zero, r * 0.74, _z(const Color(0x66633A10), r * 0.06))
          ..drawCircle(Offset.zero, r * 0.34, Paint()..color = const Color(0x40FFF0C0));
        c.restore();
        _wellen(c, gm, e, q);
        final holt = k * 14;
        h
          ..b = Offset.lerp(Offset(82 - holt * 0.6, 66 - holt), const Offset(103, 60), aus)!
          ..hb = Hand.faust.mit(w: 0.7 - 0.5 * k + 0.5 * aus, d: -1)
          ..eb = const Offset(0.9, 0.5)
          ..miene = e > 0.2 ? 'schief' : (k > 0 ? 'runter' : 'ruhig');
        figur();
        final hand = bei(h.b), w = -0.9 + 0.9 * aus - 0.5 * k, kopf = hand + Offset(math.cos(w), math.sin(w)) * f * 0.3;
        st
          ..strich(hand, kopf, const Color(0xFF8A5E38), f * 0.03)
          ..koerper(kreisPfad(kopf, f * 0.075), const Color(0xFFE6D8BC), h: 0.4);
      case Methode.schnarchen:
        final zug = k > 0 ? k : (e >= 0 ? q * (1 - auf(e, 1.0, 1.6)) : 0.12), takt = math.sin(t * (4 + 2 * zug));
        h
          ..lid = 1
          ..kopf = 0.3
          ..nick = 0.6 + 0.4 * takt * zug
          ..weg = Offset(0, -3 * math.max(0, takt) * zug)
          ..mund = math.max(0, takt) * (0.3 + 0.7 * zug)
          ..miene = 'ruhig';
        figur();
        for (var i = 0; i < 4; i++) {
          final x = (t * (0.4 + 0.5 * zug) + i / 4) % 1, mund = bei(Offset(56, m.masse.mund));
          maleText(c, 'Z', mund + Offset(f * (0.2 + 0.75 * x), -f * (0.1 + 0.5 * x) + math.sin(x * 9) * f * 0.05), f * (0.08 + 0.26 * zug * x + 0.05 * x), Color.fromRGBO(226, 234, 255, math.sin(x * math.pi) * (0.4 + 0.6 * zug)), schrift: MSchriftFamilie.titel);
        }
      case Methode.schreien:
        final ruf = e < 0 ? 0.0 : auf(e, 0, 0.1) * (1 - auf(e, 0.8, 1.1));
        h
          ..a = Offset.lerp(h.a, Offset(50 - m.masse.kopf - 3, m.masse.mund + 2), math.max(k, ruf))!
          ..b = Offset.lerp(h.b, Offset(50 + m.masse.kopf + 3, m.masse.mund + 2), math.max(k, ruf))!
          ..ha = Hand.mische(h.ha, Hand.flach.mit(w: 0.3), math.max(k, ruf))
          ..hb = Hand.mische(h.hb, Hand.flach.mit(w: -0.3, d: -1), math.max(k, ruf))
          ..ea = const Offset(0.9, 0.3)
          ..eb = const Offset(0.9, 0.3)
          ..weg = Offset(ruf * q * math.sin(e * 40), -4 * k)
          ..mund = ruf > 0 ? 0.35 + 0.65 * q : 0.2 * k
          ..lid = ruf * q > 0.6 ? 1 : 0
          ..miene = ruf > 0 ? 'staunt' : 'hoch';
        figur();
        _wellen(c, bei(Offset(50, m.masse.mund)) + Offset(f * 0.3, 0), e, q);
        for (var i = 0; i < 3 && ruf > 0; i++) {
          maleText(c, 'A', bei(Offset(50, m.masse.mund)) + Offset(f * (0.38 + 0.2 * e + (0.1 + 0.12 * q) * i), -f * (0.04 + 0.05 * i) + math.sin(e * 24 + i) * f * 0.02 * q), f * (0.05 + 0.34 * q) * (0.6 + 0.22 * i), Color.fromRGBO(255, 236, 200, ruf), schrift: MSchriftFamilie.titel);
        }
      case Methode.niesen:
        final knall = e < 0 ? 0.0 : auf(e, 0, 0.08) * (1 - auf(e, 0.35, 0.7));
        h
          ..weg = Offset(6 * knall * q, -5 * k + 7 * knall * q)
          ..nick = -1.4 * k + 2.4 * knall
          ..lid = k > 0.4 || knall > 0.2 ? 1 : 0
          ..mund = k > 0 ? 0.3 + 0.5 * k : knall * 0.7
          ..b = Offset.lerp(h.b, Offset(54, m.masse.mund - 2), k)!
          ..hb = Hand.mische(h.hb, Hand.zeigt.mit(w: -1.3, d: -1), k)
          ..miene = k > 0 || knall > 0 ? 'staunt' : 'schief';
        figur();
        _wellen(c, bei(Offset(56, m.masse.mund)), e, q);
        if (e >= 0 && e < 1.2) {
          final z = MaterialZufall(8), nase = bei(Offset(56, m.masse.mund - 3));
          for (var i = 0; i < 16; i++) {
            final w = z.zwischen(-0.5, 0.4), l = f * q * (0.3 + z.zwischen(0.2, 1)) * auf(e, 0, 0.9);
            c.drawCircle(nase + Offset(math.cos(w) * l, math.sin(w) * l + e * e * f * 0.1), f * 0.012, Paint()..color = Color.fromRGBO(210, 230, 250, 0.8 * (1 - e / 1.2)));
          }
        }
      case Methode.pusten:
        final blaest = e < 0 ? 0.0 : auf(e, 0, 0.15) * (1 - auf(e, 0.9, 1.2)), feder = Offset(b.left + b.width * 0.62, tisch - f * 0.1);
        h
          ..weg = Offset(0, -4 * k)
          ..nick = -0.7 * k + 0.8 * blaest
          ..hauch = blaest * q
          ..miene = k > 0 || blaest > 0 ? 'pustet' : 'ruhig';
        figur();
        final flug = e < 0 ? 0.0 : auf(e, 0.2, 1.8), fo = feder + Offset(f * 0.5 * q * flug + math.sin(e * 5) * f * 0.06 * flug, -f * 0.75 * q * math.sin(flug * math.pi));
        c
          ..save()
          ..translate(fo.dx, fo.dy)
          ..rotate(0.4 + flug * 4 * q)
          ..scale(f / 60);
        st
          ..koerper(Path()..moveTo(-6, 1)..quadraticBezierTo(0, -4, 7, -1)..quadraticBezierTo(1, 3, -6, 1)..close(), const Color(0xFFF2F4F8), h: 0.4)
          ..strich(const Offset(-8, 1.4), const Offset(6, -0.6), const Color(0xFFA9B2C2), 0.4);
        c.restore();
      case Methode.ball:
        final wirftJetzt = e < 0 ? 0.0 : auf(e, 0, 0.12);
        h
          ..b = Offset.lerp(Offset(84 - 14 * k, 74 - 18 * k), const Offset(98, 46), wirftJetzt * (1 - auf(e, 0.4, 0.9)))!
          ..hb = Hand.offen.mit(w: 0.2 + 0.5 * wirftJetzt, d: -1, spreiz: 0.6)
          ..eb = const Offset(0.9, 0.4)
          ..miene = k > 0 ? 'runter' : 'hoch';
        figur();
        if (e < 0.05) _wollball(st, bei(h.b) - Offset(0, f * 0.09), f * 0.075);
      case Methode.angel:
        final wurf = _wurf(e);
        h
          ..b = _haende(k, wurf)
          ..a = _haende(k, wurf) + const Offset(-8, 10)
          ..ha = Hand.faust.mit(w: 0.5)
          ..hb = Hand.faust.mit(w: 0.3 - 0.8 * k + 1.0 * wurf, d: -1)
          ..eb = const Offset(0.9, 0.5)
          ..miene = 'runter';
        final spitze = _spitze(m, k, wurf);
        st.strich(bei(h.a), spitze, const Color(0xFFB88A4E), f * 0.022);
        figur();
        // Die Schnur reicht bis in den Wagen, dort malt sie [weit].
        if (wurf < 0.05) c.drawPath(Path()..moveTo(spitze.dx, spitze.dy)..quadraticBezierTo(spitze.dx + f * 0.05, spitze.dy + f * 0.2, spitze.dx, spitze.dy + f * 0.34), _z(const Color(0xCCFFFFFF), 0.14));
      case Methode.teppich:
        final ruck = e < 0 ? 0.0 : auf(e, 0, 0.12) * (1 - auf(e, 0.8, 1.4)), hand = Offset(82 - 12 * k - 26 * ruck * q, 86 - 4 * k);
        h
          ..a = hand + const Offset(-10, 5)
          ..b = hand
          ..ha = Hand.faust.mit(w: 1.3)
          ..hb = Hand.faust.mit(w: 1.2, d: -1)
          ..weg = Offset(-5 * k - 10 * ruck * q, 0)
          ..kopf = -0.08 * k - 0.16 * ruck
          ..miene = k > 0.3 || ruck > 0 ? 'boese' : 'ruhig';
        final von = bei(hand) + Offset(-f * 0.02, 0), q2 = Path()..moveTo(von.dx, von.dy - f * 0.06)..quadraticBezierTo(von.dx + f * 0.3, tisch - f * (0.16 + 0.1 * k), b.right + 4, tisch - f * 0.05)..lineTo(b.right + 4, tisch + f * 0.05)..quadraticBezierTo(von.dx + f * 0.3, tisch - f * 0.02, von.dx, von.dy + f * 0.08)..close();
        st.koerper(q2, const Color(0xFF8A3E3A), h: 0.5, glanz: 0.12);
        c.drawPath(q2, _z(const Color(0xB3E0BE6E), 0.3));
        figur();
      case Methode.uhr:
        _uhrzeit(c, st, g, t);
      case Methode.kisten:
        _kistenstapel(c, st, g, t);
    }
    c.restore();
    if (!g.art.dauert) _skala(c, st, g, k > 0 ? k : (e >= 0 ? q * (1 - auf(e, 1.6, 2.4)) : 0), puls);
  }

  /// Die Angel: wie weit der Wurf ist, wo die Hände sind und wo die Spitze.
  static double _wurf(double e) => e < 0 ? 0 : auf(e, 0, 0.2) * (1 - auf(e, 1.5, 2.1));
  static Offset _haende(double k, double wurf) => Offset(74, 66 - 12 * k + 8 * wurf);
  Offset _spitze(Mime m, double k, double wurf) => m.imBild(_haende(k, wurf), p.figurOrt, p.figur) + Offset.fromDirection(-1.0 - 0.7 * k + 0.3 * wurf, p.figur * 0.78);

  void _wollball(Stift st, Offset m, double r) {
    st.koerper(kreisPfad(m, r), const Color(0xFF4E7A9A), h: 0.4);
    for (var i = 0; i < 4; i++) {
      st.linie(Path()..addArc(Rect.fromCenter(center: m, width: r * 1.7, height: r * (0.5 + i * 0.35)), 0.3 + i * 0.7, 2.6), const Color(0x99C9DEEC), r * 0.09);
    }
  }

  /// Schall: Ringe, die von [m] loslaufen.
  void _wellen(Canvas c, Offset m, double e, double q) {
    if (e < 0 || e > 1.6) return;
    for (var i = 0; i < 4; i++) {
      final x = e * 1.2 - i * 0.16;
      if (x <= 0 || x > 1) continue;
      c.drawCircle(m, p.figur * (0.2 + 1.9 * x), _z(Color.fromRGBO(255, 226, 160, (1 - x) * (0.25 + 0.6 * q)), 0.2 + 0.7 * q));
    }
  }

  /// Was über die Bühne hinaus bis in den Wagen reicht: Schall, Ball und Angelschnur.
  void weit(Canvas c, double t) {
    if (s.lage != Nachstellage.wirkt) return;
    final e = s.seit, q = s.stark, g = s.dran, st = Stift(c, 2350), ziel = p.imWagen(_abteil + 14.6, p.hoehe * 0.72 + 4), m = leute[g.nr];
    switch (g.art) {
      case Methode.ball:
        if (e < 0.05) return;
        final von = m.imBild(const Offset(98, 40), p.figurOrt, p.figur), x = ((e - 0.05) / 0.6).clamp(0.0, 1.0), trifft = q >= g.art.wirft, nach = trifft ? ziel : Offset.lerp(von, ziel, 0.3 + q * 0.8)!;
        final zurueck = auf(e, 0.65, 1.5), o = zurueck > 0 ? Offset.lerp(nach, Offset(nach.dx - p.wagen.width * 0.2, p.wagen.bottom - 2), zurueck)! : Offset.lerp(von, nach, x)! - Offset(0, math.sin(x * math.pi) * p.wagen.height * 0.24 * (p.hoch ? 0.3 : 1));
        _wollball(st, o, p.figur * 0.07 * (1 - 0.3 * x));
        if (q >= g.art.weckt && e > 0.6 && e < 1.4) maleText(c, 'RUMMS', p.wagen.center - Offset(0, p.wagen.height * 0.1), p.wagen.height * 0.24 * auf(e, 0.6, 0.75), const Color(0xFFFFE08A), schrift: MSchriftFamilie.titel);
      case Methode.angel:
        final wurf = auf(e, 0.02, 0.5) * (1 - auf(e, 1.2, 1.7)), h = _spitze(m, 0, _wurf(e)), nach = q >= g.art.wirft ? ziel : Offset.lerp(h, ziel, 0.35 + 0.7 * q)!, ende = Offset.lerp(h, nach, wurf)!;
        if (wurf <= 0.02) return;
        c.drawPath(Path()..moveTo(h.dx, h.dy)..quadraticBezierTo((h.dx + ende.dx) / 2, math.min(h.dy, ende.dy) - 3, ende.dx, ende.dy), _z(const Color(0xE6FFFFFF), 0.18));
        st.linie(Path()..addArc(Rect.fromCircle(center: ende + const Offset(0, 0.8), radius: 0.8), -0.4, 3.6), const Color(0xFFD9DEE8), 0.3);
      case Methode.gong || Methode.schreien || Methode.niesen:
        // Der Schall läuft durch den Wagen, von einem Schläfer zum nächsten.
        if (q < g.art.weckt) return;
        final x = p.imWagen(_zelle * ((e - 0.3) / 0.24) + 4, 0).dx;
        if (x > p.wagen.right || e < 0.3) return;
        for (var i = 0; i < 3; i++) {
          final u = x - i * 2.2;
          if (u < p.wagen.left) continue;
          c.drawPath(Path()..moveTo(u, p.wagen.top + p.wagen.height * 0.22)..quadraticBezierTo(u + 2.4, p.wagen.top + p.wagen.height * 0.5, u, p.wagen.top + p.wagen.height * 0.82), _z(Color.fromRGBO(255, 226, 160, 0.75 - i * 0.22), 0.5));
        }
      default:
        return;
    }
  }

  void _skala(Canvas c, Stift st, Gestaendnis g, double x, double puls) {
    final r = p.skala;
    st.metall(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.6))), const Color(0xFF6A5A44), h: 0.4);
    const n = 10;
    final h = (r.height - 1.4) / n;
    for (var i = 0; i < n; i++) {
      final an = x * n > i + 0.3, y = r.bottom - 0.7 - h * (i + 0.5), f = Color.lerp(const Color(0xFF7FB08A), const Color(0xFFE0752E), i / (n - 1))!, o = Rect.fromCenter(center: Offset(r.center.dx, y), width: r.width * (0.3 + 0.44 * i / (n - 1)), height: h * 0.62);
      c.drawRRect(RRect.fromRectAndRadius(o, const Radius.circular(0.4)), Paint()..color = an ? f : const Color(0x66160F0A));
    }
    if (puls > 0 && s.lage == Nachstellage.bereit) c.drawRRect(RRect.fromRectAndRadius(r.inflate(0.4), const Radius.circular(1.9)), _z(Color.fromRGBO(255, 220, 140, puls), 0.4));
  }

  /// Zwei gehen durch den Gang, und um die genannte Zeit begegnen sie sich.
  void _uhrzeit(Canvas c, Stift st, Gestaendnis g, double t) {
    final b = p.buehne, m = leute[g.nr], n = andere[g.nr]!, f = p.figur * 0.86, x = Curves.easeIn.transform(g.weit), stoss = g.weit >= 1 ? auf(s.lage == Nachstellage.klar && s.dran == g ? s.seit : 9, 0, 0.35) : 0.0, geht = s.lage == Nachstellage.haelt ? math.sin(t * 9) : 0.0;
    final links = b.left + b.width * (0.16 + 0.19 * x) - 1.6 * math.sin(stoss * math.pi), rechts = b.right - b.width * (0.12 + 0.24 * x) + 1.6 * math.sin(stoss * math.pi), y = b.bottom - f * 1.1;
    final hn = ruhe(n, t + 2)
      ..weg = Offset(0, -1.4 * geht.abs())
      ..miene = stoss > 0 ? 'staunt' : 'ruhig'
      ..a = const Offset(16, 92)
      ..b = const Offset(60, 92);
    n.male(c, Offset(rechts - f / 2, y), f, hn);
    final h = ruhe(m, t)
      ..weg = Offset(0, -1.4 * geht.abs())
      ..lid = 0
      ..miene = stoss > 0 ? 'staunt' : (x > 0.05 ? 'runter' : 'ruhig')
      ..a = const Offset(36, 94)
      ..b = const Offset(58, 88)
      ..hb = Hand.tasse.mit(w: -0.5, d: -1);
    m.male(c, Offset(links - f / 2, y), f, h);
    if (stoss > 0 && stoss < 1) {
      final o = Offset((links + rechts) / 2, y + f * 0.7);
      for (var i = 0; i < 8; i++) {
        c.drawLine(o + Offset.fromDirection(i * math.pi / 4, 2 + 2 * stoss), o + Offset.fromDirection(i * math.pi / 4, 3.4 + 4 * stoss), _z(Color.fromRGBO(255, 230, 160, 1 - stoss), 0.5));
      }
    }
    // Die Uhr über den beiden zählt die Minuten.
    final teile = g.um.split(':'), ziel = (int.tryParse(teile.first) ?? 0) * 60 + (int.tryParse(teile.last) ?? 0), jetzt = ziel - 12 * (1 - g.weit), r = math.min(b.height * 0.2, 6.0), o = Offset(b.center.dx, b.top + r + 1.2);
    st
      ..metall(kreisPfad(o, r), _messing, h: 0.6)
      ..koerper(kreisPfad(o, r * 0.84), const Color(0xFFF6EFDC), h: 0);
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6;
      st.strich(o + Offset.fromDirection(w, r * 0.66), o + Offset.fromDirection(w, r * 0.76), _tinte, r * (i % 3 == 0 ? 0.07 : 0.035));
    }
    // Hier will es jemand gewesen sein.
    final zw = ziel % 60 / 60 * 2 * math.pi - math.pi / 2;
    c.drawPath(vieleck([o + Offset.fromDirection(zw, r * 0.66), o + Offset.fromDirection(zw - 0.12, r * 0.98), o + Offset.fromDirection(zw + 0.12, r * 0.98)]), Paint()..color = _rot);
    st
      ..strich(o, o + Offset.fromDirection(jetzt / 720 * 2 * math.pi - math.pi / 2, r * 0.42), _tinte, r * 0.1)
      ..strich(o, o + Offset.fromDirection(jetzt % 60 / 60 * 2 * math.pi - math.pi / 2, r * 0.66), _tinte, r * 0.06)
      ..kreis(o, r * 0.08, _tinte);
  }

  /// Kisten zwischen jemandem und der Tür. Gehalten wandert eine nach der anderen nach hinten.
  void _kistenstapel(Canvas c, Stift st, Gestaendnis g, double t) {
    final b = p.buehne, m = leute[g.nr], n = g.zahl, f = p.figur * 0.94, tisch = b.bottom - b.height * 0.1, x = g.weit * n, weg = x.floor(), teil = x - weg, r = math.min(b.width * 0.42 / 3, (b.height * 0.84) / math.max(2, (n / 3).ceil() + 0.4));
    // Rechts die Tür, durch die man müsste.
    final tuer = Rect.fromLTRB(b.right - b.width * 0.17, b.top + b.height * 0.12, b.right - b.width * 0.03, tisch);
    maleHolz(st, Path()..addRect(tuer), const Color(0xFF8A6238), h: 0.5);
    st
      ..koerper(Path()..addRect(Rect.fromLTRB(tuer.left + 1, tuer.top + 1, tuer.right - 1, tuer.top + tuer.height * 0.4)), const Color(0xFF26345A), h: 0)
      ..kreis(Offset(tuer.left + 1.2, tuer.center.dy + tuer.height * 0.1), 0.6, _messing);
    Offset vorn(int i) => Offset(b.left + b.width * 0.42 + (i % 3) * r * 1.03 + r / 2, tisch - r / 2 - (i ~/ 3) * r * 0.98);
    Offset hinten(int i) => Offset(b.left + r * 0.3 + (i % 2) * r * 0.5, tisch - r * 0.4 - i * r * 0.36);
    // Wer oben liegt, wandert zuerst.
    void kiste(int i) {
      final j = n - 1 - i, d = j < weg ? 1.0 : (j == weg ? Curves.easeInOut.transform(teil.clamp(0, 1)) : 0.0);
      final o = Offset.lerp(vorn(i), hinten(j), d)! - Offset(0, math.sin(d * math.pi) * b.height * 0.36);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(math.sin(d * math.pi) * -0.2);
      final q = r * 0.98;
      maleHolz(st, Path()..addRect(Rect.fromCenter(center: Offset.zero, width: q, height: q)), [const Color(0xFFB98A52), const Color(0xFFA87844), const Color(0xFFC49A62)][i % 3], h: 0.4);
      st
        ..strich(Offset(-q * 0.4, -q * 0.4), Offset(q * 0.4, q * 0.4), const Color(0x8C6A4422), q * 0.08)
        ..strich(Offset(-q / 2 + 0.2, -q * 0.36), Offset(q / 2 - 0.2, -q * 0.36), const Color(0x8C6A4422), q * 0.05)
        ..strich(Offset(-q / 2 + 0.2, q * 0.36), Offset(q / 2 - 0.2, q * 0.36), const Color(0x8C6A4422), q * 0.05);
      c.restore();
    }

    for (var i = 0; i < n; i++) {
      if (n - 1 - i < weg) kiste(i);
    }
    final an = s.lage == Nachstellage.haelt && s.dran == g, h = ruhe(m, t), hebt = an ? math.sin(teil * math.pi) : 0.0;
    h
      ..a = Offset(26, 92 - 24 * hebt)
      ..b = Offset(80, 90 - 34 * hebt)
      ..ha = Hand.offen.mit(w: 0.6)
      ..hb = Hand.offen.mit(w: 0.3, d: -1)
      ..weg = Offset(3 * hebt, -2 * hebt)
      ..miene = g.weit >= 1 ? 'froh' : (an ? 'boese' : 'ruhig');
    final fort = g.weit >= 1 ? b.width * 0.24 * auf(s.dran == g && s.lage == Nachstellage.klar ? s.seit : 9, 0.1, 0.9) : 0.0;
    m.male(c, Offset(b.left + b.width * 0.24 - f / 2 + fort, b.bottom - f * 1.12), f, h);
    for (var i = 0; i < n; i++) {
      if (n - 1 - i >= weg) kiste(i);
    }
    // Und die Zeit läuft.
    final u = Rect.fromCenter(center: Offset(b.left + b.width * 0.62, b.top + 3), width: 13, height: 4);
    final teile = g.um.split(':'), jetzt = (int.tryParse(teile.first) ?? 0) * 60 + (int.tryParse(teile.last) ?? 0) + (g.weit * 10).round();
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(u, const Radius.circular(0.6))), const Color(0xFF241A14), h: 0.4);
    maleText(c, '${jetzt ~/ 60}:${'${jetzt % 60}'.padLeft(2, '0')}', u.center, 2.8, const Color(0xFFFFD98A), schrift: MSchriftFamilie.titel);
  }

  // ----------------------------------------------------------------- Die Zettel

  static void _zeichen(Canvas c, Stift st, Methode a, Offset m, double r, Color f) {
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(r);
    final z = _z(f, 0.17), v = Paint()..color = f;
    switch (a) {
      case Methode.gong:
        c
          ..drawCircle(const Offset(0, 0.1), 0.62, z)
          ..drawCircle(const Offset(0, 0.1), 0.2, v)
          ..drawLine(const Offset(-0.8, -0.8), const Offset(0.8, -0.8), z);
      case Methode.schnarchen:
        c.drawPath(Path()..moveTo(-0.7, -0.5)..lineTo(0.1, -0.5)..lineTo(-0.7, 0.6)..lineTo(0.1, 0.6)..moveTo(0.4, -0.8)..lineTo(0.85, -0.8)..lineTo(0.4, -0.2)..lineTo(0.85, -0.2), z);
      case Methode.schreien:
        c.drawOval(const Rect.fromLTRB(-0.9, -0.42, -0.2, 0.42), v);
        for (var i = 0; i < 3; i++) {
          c.drawArc(Rect.fromCircle(center: const Offset(-0.5, 0), radius: 0.6 + i * 0.36), -0.6, 1.2, false, z);
        }
      case Methode.niesen:
        c.drawPath(Path()..moveTo(-0.8, -0.6)..quadraticBezierTo(-0.1, -0.1, -0.2, 0.3)..lineTo(-0.7, 0.4), z);
        for (final (x, y) in const [(0.2, 0.2), (0.5, -0.1), (0.5, 0.5), (0.85, 0.2)]) {
          c.drawCircle(Offset(x, y), 0.11, v);
        }
      case Methode.pusten:
        for (final (y, l) in const [(-0.4, 0.5), (0.05, 0.9), (0.5, 0.6)]) {
          c.drawPath(Path()..moveTo(-0.9, y)..lineTo(-0.9 + l * 1.3, y)..quadraticBezierTo(-0.5 + l * 1.3, y, -0.6 + l * 1.3, y - 0.28), z);
        }
      case Methode.ball:
        c
          ..drawCircle(const Offset(0.3, -0.2), 0.46, v)
          ..drawPath(Path()..moveTo(-0.9, 0.8)..quadraticBezierTo(-0.7, 0.1, -0.3, -0.1), z);
      case Methode.angel:
        c.drawPath(Path()..moveTo(-0.9, 0.8)..lineTo(0.6, -0.8)..lineTo(0.6, 0.3)..arcToPoint(const Offset(0.2, 0.3), radius: const Radius.circular(0.2)), z);
      case Methode.teppich:
        c
          ..drawRect(const Rect.fromLTRB(-0.7, -0.4, 0.7, 0.4), z)
          ..drawRect(const Rect.fromLTRB(-0.36, -0.12, 0.36, 0.12), v);
        for (final x in const [-0.92, 0.92]) {
          for (final y in const [-0.3, 0.0, 0.3]) {
            c.drawLine(Offset(x, y), Offset(x * 0.8, y), _z(f, 0.1));
          }
        }
      case Methode.uhr:
        c
          ..drawCircle(Offset.zero, 0.76, z)
          ..drawPath(Path()..moveTo(0, -0.5)..lineTo(0, 0)..lineTo(0.32, 0.18), z);
      case Methode.kisten:
        for (final o in const [Offset(-0.46, 0.42), Offset(0.46, 0.42), Offset(0, -0.46)]) {
          c.drawRect(Rect.fromCenter(center: o, width: 0.8, height: 0.76), z);
        }
    }
    c.restore();
  }

  void zettel(Canvas c, int i, double t, {double puls = 0}) {
    final g = s.leute[i], dran = i == s.nr && !s.fertig, r = p.zettel[i].shift(Offset(0, dran ? -0.5 : 0)), st = Stift(c, 2400 + i);
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(const [-0.03, 0.02, -0.015, 0.03, -0.02][i % 5])
      ..translate(-r.center.dx, -r.center.dy);
    if (dran) c.drawRRect(RRect.fromRectAndRadius(r.inflate(0.5), const Radius.circular(0.6)), Paint()..color = Color.fromRGBO(255, 214, 120, 0.75 + 0.25 * puls));
    st.papier(Path()..addRect(r), g.fertig ? const Color(0xFFD9CFB8) : _papier, h: 0.4, fasern: 8);
    final z = math.min(r.height * 0.27, r.width * 0.3), f = g.fertig ? const Color(0x99584C40) : _tinte;
    _zeichen(c, st, g.art, Offset(r.center.dx, r.top + r.height * 0.38), z, f);
    maleText(c, g.name, Offset(r.center.dx, r.bottom - r.height * 0.17), math.min(r.height * 0.21, r.width * 0.2), f, breite: r.width - 0.4, schrift: MSchriftFamilie.papierHand, zeilen: 1, zeile: 1);
    if (g.fertig && !g.wahr) {
      st
        ..strich(r.topLeft + Offset(r.width * 0.14, r.height * 0.14), r.bottomRight - Offset(r.width * 0.12, r.height * 0.3), _rot, 0.5)
        ..strich(r.topRight + Offset(-r.width * 0.14, r.height * 0.12), r.bottomLeft + Offset(r.width * 0.12, -r.height * 0.32), _rot, 0.5);
    } else if (g.wahr) {
      final m = Offset(r.right - 1.6, r.top + 1.6);
      st.metall(Path()..addPolygon([for (var k = 0; k < 20; k++) m + Offset.fromDirection(k * math.pi / 10, k.isEven ? 1.9 : 1.5)], true), const Color(0xFFE0B84E), h: 0.4);
      c.drawPath(Path()..moveTo(m.dx - 0.8, m.dy)..lineTo(m.dx - 0.2, m.dy + 0.6)..lineTo(m.dx + 0.9, m.dy - 0.7), _z(const Color(0xFF5A3A10), 0.36));
    }
    c.restore();
  }

  /// Warum es nicht stimmt, mit dem Rotstift quer über die Bühne.
  void warum(Canvas c, String text, double da, {bool wahr = false}) {
    if (da <= 0 || text.isEmpty) return;
    final b = p.buehne, m = Offset(b.center.dx, b.bottom - b.height * 0.17), w = b.width - 5, hs = math.min(b.height * 0.095, 2.7);
    final tp = TextPainter(text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 30, height: 1.1, color: wahr ? const Color(0xFF3E7A4E) : _rot, fontWeight: FontWeight.w700)), textDirection: TextDirection.ltr, textAlign: TextAlign.center)..layout();
    // Zwei Zeilen werden etwa gleich lang.
    if (tp.width > (w - 2) / (hs / 30)) tp.layout(maxWidth: math.min((w - 2) / (hs / 30), tp.width * 0.58));
    final kk = hs / 30, r = Rect.fromCenter(center: m, width: tp.width * kk + 2.4, height: tp.height * kk + 1.4);
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(-0.02)
      ..scale(0.8 + 0.2 * da)
      ..translate(-m.dx, -m.dy);
    Stift(c, 9).papier(Path()..addRect(r), const Color(0xFFFFF8E6), h: 0.6, fasern: 10);
    c
      ..translate(m.dx - tp.width * kk / 2, m.dy - tp.height * kk / 2)
      ..scale(kk);
    tp.paint(c, Offset.zero);
    c.restore();
    tp.dispose();
  }
}
