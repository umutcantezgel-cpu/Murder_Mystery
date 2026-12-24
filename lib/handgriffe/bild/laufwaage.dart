import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/figure_painter.dart';
import '../../stil/stil.dart' show MSchriftFamilie;
import '../waage_spiel.dart';
import 'geraet.dart' show maleHolz, maleSchraube;
import 'stift.dart';

/// Wo Balken, Brett und Rollen sind. Gerechnet wird in eigenen Maßen, [zu] und [her] rechnen um.
class Waageplan {
  Waageplan(Rect frei, Size g, this.zahl) {
    hoch = frei.height > frei.width;
    final b = hoch ? 50.0 : 106.0, h = hoch ? 77.0 : 54.0;
    m = math.min(frei.width / b, (hoch ? frei.height : g.height - frei.top - 2) / (hoch ? h : 64));
    o = Offset(frei.center.dx - b * m / 2, frei.top);
  }

  final int zahl;
  late final bool hoch;
  late final double m;
  late final Offset o;

  Offset zu(Offset p) => (p - o) / m;
  Offset her(Offset p) => p * m + o;

  Offset get angel => hoch ? const Offset(6.6, 12.6) : const Offset(8, 12);
  double get balken => hoch ? 41 : 54;
  double get zehnerSchritt => hoch ? 2.45 : 3.35;
  double get einerSchritt => hoch ? 3.2 : 4.3;
  double get _null => hoch ? 7 : 8;

  /// Die Stellen der Gewichte auf dem Balken, von der Angel aus.
  Offset zehner(int i) => Offset(_null + i * zehnerSchritt, -4.6);
  Offset einer(int i) => Offset(_null + i * einerSchritt, 4.6);

  /// Das Brett, auf dem gewogen wird.
  Rect get brett => hoch ? const Rect.fromLTRB(13, 47, 45, 49.6) : const Rect.fromLTRB(17, 38.6, 55, 41.2);
  double get boden => brett.bottom + 3;
  Size get rolle => hoch ? const Size(23, 8) : const Size(26, 8.6);
  Offset get platz => Offset(brett.center.dx + (hoch ? 0 : 1), brett.top - rolle.height / 2);

  double get _regal => hoch ? 49 : 39.5;

  /// Wie groß eine Rolle ist, die am Rand wartet, und wo sie steht.
  double get klein => hoch ? 0.64 : 0.84;
  Offset wartet(int i) {
    final weit = _regal / zahl;
    return Offset((hoch ? 0.5 : 66.5) + weit * (i + 0.5), hoch ? 60.5 : 20.5);
  }

  /// Der Anhänger unter der Rolle.
  Rect schild(int i) => Rect.fromCenter(center: wartet(i) + Offset(0, rolle.width * klein / 2 + 5.2), width: math.min(9.4, _regal / zahl - 0.6), height: 8.6);

  int? bei(Offset p) {
    for (var i = 0; i < zahl; i++) {
      final o = wartet(i);
      if (Rect.fromLTRB(o.dx - _regal / 2 / zahl, o.dy - rolle.width * klein / 2 - 1.5, o.dx + _regal / 2 / zahl, schild(i).bottom + 1).contains(p)) return i;
    }
    return null;
  }
}

/// Eine Waage für Säcke, Teppiche und alle, die nicht herunterwollen.
abstract final class Waagebild {
  static const _eisen = Color(0xFF3E5148), _messing = Color(0xFFD2A654), _tinte = Color(0xFF3A2E22);

  /// So weit neigt sich der Balken höchstens.
  static const neigung = 0.062;

  static void raum(Canvas c, Rect alles, Waageplan p) {
    final s = Stift(c, 621), z = s.z;
    // Speicherwand aus Brettern, dahinter ist Schneelicht.
    for (var x = alles.left - 1; x < alles.right; x += 6.2) {
      maleHolz(s, Path()..addRect(Rect.fromLTRB(x, alles.top - 1, x + 6.1, p.boden + 1)), misch(const Color(0xFF6B4E36), const Color(0xFF584030), z.naechste()), h: 0.1);
    }
    for (final y in [p.hoch ? 24.0 : 6.0, if (p.hoch) -6.0]) {
      maleHolz(s, Path()..addRect(Rect.fromLTRB(alles.left - 1, y, alles.right + 1, y + 2.4)), const Color(0xFF4E3626), h: 0.6);
    }
    c.drawRect(Rect.fromLTRB(alles.left, p.boden, alles.right, alles.bottom), Paint()..color = const Color(0xFF4A3424));
    for (var y = p.boden, i = 0; y < alles.bottom; y += 4 + i * 0.6, i++) {
      maleHolz(s, Path()..addRect(Rect.fromLTRB(alles.left - 1, y, alles.right + 1, y + 4 + i * 0.6)), misch(const Color(0xFF8A6844), const Color(0xFF745436), z.naechste()), h: 0.1);
    }
    c.drawRect(Rect.fromLTRB(alles.left, p.boden, alles.right, p.boden + 5), Paint()..shader = ui.Gradient.linear(Offset(0, p.boden), Offset(0, p.boden + 5), const [Color(0x77140A04), Color(0x00140A04)]));
    // Ein rundes Giebelfenster.
    final f = p.hoch ? const Offset(39, 31.4) : const Offset(58.6, 25);
    if (p.hoch) {
      s
        ..hauch(f, 15, const Color(0x55BFD6EA))
        ..koerper(kreisPfad(f, 5), const Color(0xFFE6DCC6), h: 0.5)
        ..koerper(kreisPfad(f, 4.1), const Color(0xFFBCD2E6), h: 0, glanz: 0.4, tief: 0.1)
        ..strich(f - const Offset(4, 0), f + const Offset(4, 0), const Color(0xFFE6DCC6), 0.6)
        ..strich(f - const Offset(0, 4), f + const Offset(0, 4), const Color(0xFFE6DCC6), 0.6)
        ..koerper(Path()..addArc(Rect.fromCircle(center: f, radius: 4.1), 0.5, 2.1)..close(), const Color(0xFFF6FAFF), h: 0);
    }
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.brett.center - const Offset(0, 12), alles.longestSide * 0.62, const [Color(0x22FFE2A8), Color(0x00000000), Color(0xAA0E0704)], const [0, 0.45, 1]));
    _gestell(s, p);
  }

  static void _gestell(Stift s, Waageplan p) {
    final a = p.angel, b = p.brett, grund = p.boden;
    // Räder, Wanne, Säule.
    for (final x in [b.left + 3, b.right - 3]) {
      s
        ..metall(kreisPfad(Offset(x, grund - 0.6), 2.4), const Color(0xFF2E3A34), h: 0.8)
        ..metall(kreisPfad(Offset(x, grund - 0.6), 0.9), _messing, h: 0.2);
    }
    s.koerper(eckPfad(Offset((a.dx + b.right) / 2 - 1, b.bottom + 0.9), b.right - a.dx + 6, 2.4, 0.8), _eisen, h: 1, glanz: 0.3);
    final saeule = vieleck([Offset(a.dx - 2.6, b.bottom + 1.4), Offset(a.dx - 1.5, a.dy + 9), Offset(a.dx - 1.7, a.dy - 7), Offset(a.dx + 1.7, a.dy - 7), Offset(a.dx + 1.5, a.dy + 9), Offset(a.dx + 2.6, b.bottom + 1.4)]);
    s
      ..koerper(saeule, _eisen, h: 1.2, glanz: 0.35, tief: 0.3)
      ..linie(Path()..moveTo(a.dx, a.dy + 11)..lineTo(a.dx, b.bottom - 2), const Color(0xFFC9A85C), 0.3)
      ..koerper(kreisPfad(a + const Offset(0, -8), 2.3), _eisen, h: 0.8, glanz: 0.4)
      ..metall(kreisPfad(a + const Offset(0, -8), 1), _messing, h: 0.3);
    for (final y in [a.dy + 10.0, b.bottom - 2.4]) {
      maleSchraube(s, Offset(a.dx, y), 0.6);
    }
    // Die Gabel, in der die Spitze des Balkens spielt.
    final g = a + Offset(p.balken, 0);
    s
      ..koerper(vieleck([g + const Offset(-0.6, 5), g + const Offset(1.2, 5), Offset(g.dx + 1.2, b.bottom), Offset(g.dx - 0.6, b.bottom)]), _eisen, h: 0.7, glanz: 0.3)
      ..linie(Path()..moveTo(g.dx - 1.6, g.dy - 5.2)..lineTo(g.dx + 1.6, g.dy - 5.2)..lineTo(g.dx + 1.6, g.dy + 5.2)..lineTo(g.dx - 1.6, g.dy + 5.2), _eisen, 1)
      ..koerper(eckPfad(g + const Offset(1.7, 0), 1.6, 2, 0.3), const Color(0xFFF2E9D4), h: 0.2)
      ..strich(g + const Offset(1, 0), g + const Offset(2.4, 0), const Color(0xFFB8482E), 0.4);
    if (!p.hoch) {
      // Auf dem Bord stehen die Rollen, die Anhänger hängen darunter.
      final y = p.wartet(0).dy + p.rolle.width * p.klein / 2 + 0.2, l = p.wartet(0).dx - 5, r = p.wartet(p.zahl - 1).dx + 5;
      for (final x in [l + 4, r - 4]) {
        s.koerper(vieleck([Offset(x - 0.7, y), Offset(x + 0.7, y), Offset(x + 0.3, y + 5), Offset(x - 0.3, y + 5)]), _eisen, h: 0.4);
      }
      maleHolz(s, Path()..addRect(Rect.fromLTRB(l, y, r, y + 1.8)), const Color(0xFFA67C4E), h: 0.9);
    }
    // Das Brett.
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.6))), const Color(0xFFB48A58), h: 1);
  }

  /// Der Balken mit seinen Strichen, um die Angel gezeichnet.
  static void balken(Canvas c, Waageplan p) {
    final s = Stift(c, 622), l = p.balken;
    for (final y in const [-4.6, 4.6]) {
      s.metall(eckPfad(Offset(l / 2 - 1, y), l - 4, 2.2, 0.4), const Color(0xFFDCC9A0), h: 0.6);
    }
    s
      ..metall(vieleck(const [Offset(-2, -1.4), Offset(4.6, -6.2), Offset(4.6, 6.2), Offset(-2, 1.4)]), _messing, h: 0.6)
      ..metall(vieleck([Offset(l - 3, -6.2), Offset(l + 1.8, -0.4), Offset(l + 1.8, 0.4), Offset(l - 3, 6.2)]), _messing, h: 0.6)
      ..metall(kreisPfad(Offset.zero, 1.7), const Color(0xFFB4B8BC), h: 0.4);
    void striche(int bis, Offset Function(int) wo, int mal, int jede) {
      for (var i = 0; i <= bis; i++) {
        final o = wo(i);
        s.strich(o + const Offset(0, -1), o + Offset(0, i % jede == 0 ? 0.9 : 0.3), _tinte, 0.24);
        if (i % jede == 0) _schrift(c, '${i * mal}', o + const Offset(0, 2.4), p.hoch ? 2.1 : 2.3, const Color(0xFFF6E8C8));
      }
    }

    striche(WaageSpiel.zehnerBis, p.zehner, 10, 2);
    striche(WaageSpiel.einerBis, p.einer, 1, 1);
  }

  static void _schrift(Canvas c, String t, Offset o, double g, Color f, {String familie = MSchriftFamilie.ui, FontWeight dick = FontWeight.w700, double? breit}) {
    final tp = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: familie, fontSize: g, height: 1, fontWeight: dick, color: f)), textDirection: TextDirection.ltr)..layout();
    final k = breit == null ? 1.0 : math.min(1.0, breit / tp.width);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
    c.restore();
    tp.dispose();
  }

  /// Ein Laufgewicht aus Messing, [o] ist seine Spitze am Balken.
  static void gewicht(Canvas c, Offset o, {required bool gross, bool fasst = false}) {
    final s = Stift(c, 623), k = gross ? 1.0 : 0.82;
    if (fasst) s.hauch(o + Offset(0, -2.6 * k), 5, const Color(0x66FFE8B0));
    s
      ..metall(eckPfad(o + const Offset(0, 0.1), 2.6 * k, 3, 0.4), _messing, h: 0.5)
      ..metall(kreisPfad(o + Offset(0, -5.2 * k), 0.9 * k), const Color(0xFFF0CC80), h: 0.5)
      ..metall(eckPfad(o + Offset(0, -2.9 * k), 4 * k, 3.4 * k, 0.6 * k), const Color(0xFFE2B864), h: 0.8)
      ..strich(o + Offset(-1.9 * k, -3.8 * k), o + Offset(1.9 * k, -3.8 * k), const Color(0x885A3A10), 0.2)
      ..strich(o + Offset(-1.9 * k, -2 * k), o + Offset(1.9 * k, -2 * k), const Color(0x885A3A10), 0.2)
      ..strich(o + const Offset(0, 1.1), o + const Offset(0, 0), const Color(0xFFB8482E), 0.3);
  }

  /// Eine Teppichrolle, liegend, um den Ursprung.
  static void teppich(Canvas c, Size g, Color f, int samen) {
    final s = Stift(c, 630 + samen), b = g.width, h = g.height, l = -b / 2, r = b / 2 - h * 0.2;
    final hell = ton(f, 0.35), dunkel = ton(f, -0.35), sand = const Color(0xFFE6CF9C);
    // Fransen links.
    for (var i = 0; i < 13; i++) {
      final y = -h / 2 + h * (i + 0.5) / 13;
      s.strich(Offset(l + 0.4, y), Offset(l - 1.1 + s.z.zwischen(-0.2, 0.3), y + s.z.zwischen(-0.2, 0.3)), sand, 0.22);
    }
    final koerper = Path()
      ..moveTo(l, -h / 2)
      ..lineTo(r, -h / 2)
      ..arcToPoint(Offset(r, h / 2), radius: Radius.elliptical(h * 0.2, h / 2))
      ..lineTo(l, h / 2)
      ..arcToPoint(Offset(l, -h / 2), radius: Radius.elliptical(h * 0.12, h / 2))
      ..close();
    s.koerper(koerper, f, h: 1, glanz: 0.12, tief: 0.34);
    c
      ..save()
      ..clipPath(koerper);
    void ring(double x, double w, Color k) => s.linie(Path()..addArc(Rect.fromCenter(center: Offset(x, 0), width: h * 0.36, height: h), -math.pi / 2, math.pi), k, w, rund: false);
    for (final x in [l + 0.4, r - 2.4]) {
      ring(x, 0.9, dunkel);
      ring(x + 0.8, 0.4, sand);
    }
    // Das Muster in der Mitte läuft um die Rolle herum.
    final n = 7, w = (b - 7) / n;
    for (var i = 0; i < n; i++) {
      final x = l + 3.4 + w * (i + 0.5);
      for (final (y, k) in const [(-0.36, 0.55), (0.0, 1.0), (0.36, 0.55)]) {
        final o = Offset(x + h * 0.17 * math.sqrt(1 - 4 * y * y * 0.9), y * h);
        final raute = vieleck([o + Offset(-w * 0.42, 0), o + Offset(0, -h * 0.15 * k), o + Offset(w * 0.42, 0), o + Offset(0, h * 0.15 * k)]);
        c.drawPath(raute, Paint()..color = (i.isEven ? hell : sand).withValues(alpha: 0.8));
        c.drawPath(raute, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.18..color = dunkel);
        s.kreis(o, 0.34 * k, dunkel);
      }
    }
    c.drawRect(Rect.fromLTRB(l - 1, -h / 2, r + 3, h / 2), Paint()..shader = ui.Gradient.linear(Offset(0, -h / 2), Offset(0, h / 2), const [Color(0x33FFFFFF), Color(0x00FFFFFF), Color(0x55140804)], const [0, 0.4, 1]));
    c.restore();
    // Zwei Schnüre und vorn die Schnecke.
    for (final x in [l + b * 0.24, l + b * 0.7]) {
      s.linie(Path()..addArc(Rect.fromCenter(center: Offset(x, 0), width: h * 0.36, height: h), -math.pi / 2, math.pi), const Color(0xFFD8C49A), 0.5);
    }
    final stirn = Rect.fromCenter(center: Offset(r, 0), width: h * 0.42, height: h);
    s.koerper(Path()..addOval(stirn), ton(f, 0.12), h: 0.2, tief: 0.2);
    final schnecke = Path();
    for (var i = 0; i <= 90; i++) {
      final a = i / 90, w = a * math.pi * 7, k = (1 - a) * 0.94;
      final o = Offset(r + math.cos(w) * stirn.width / 2 * k, math.sin(w) * h / 2 * k);
      i == 0 ? schnecke.moveTo(o.dx, o.dy) : schnecke.lineTo(o.dx, o.dy);
    }
    s.linie(schnecke, dunkel, 0.3);
  }

  /// Der Anhänger: Nummer, was im Buch steht, und mit Bleistift, was die Waage gesagt hat.
  static void schild(Canvas c, Rect r, Waagerolle rolle, {required String buch, required String waage, int? gewogen, bool marke = false, double t = 0}) {
    final s = Stift(c, 640 + rolle.nr);
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate((rolle.nr.isEven ? 1 : -1) * 0.02);
    final w = r.width, h = r.height, p = vieleck([Offset(-w / 2, -h / 2 + 1.4), Offset(-w / 2 + 1.4, -h / 2), Offset(w / 2 - 1.4, -h / 2), Offset(w / 2, -h / 2 + 1.4), Offset(w / 2, h / 2), Offset(-w / 2, h / 2)]);
    if (marke) c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = Color.fromRGBO(255, 214, 130, 0.5 + 0.4 * math.sin(t * 4)));
    s
      ..strich(Offset(0, -h / 2 + 0.8), Offset(0, -h / 2 - 2.2), const Color(0xFFD8C49A), 0.3)
      ..papier(p, const Color(0xFFF3E8CC), h: 0.5, fasern: 12)
      ..kreis(Offset(0, -h / 2 + 0.8), 0.4, const Color(0xFF8A7A5A));
    _schrift(c, '${rolle.nr}', Offset(0, -h / 2 + 2.5), 2.8, const Color(0xFF8A3A2E), familie: MSchriftFamilie.titel, dick: FontWeight.w400);
    _schrift(c, '$buch ${rolle.buch}', Offset(0, 0.7), 2, _tinte, breit: w - 0.9);
    s.strich(Offset(-w / 2 + 0.8, 2), Offset(w / 2 - 0.8, 2), const Color(0x553A2E22), 0.14);
    _schrift(c, gewogen == null ? '$waage …' : '$waage $gewogen', Offset(0, 3.1), 2, gewogen == null ? const Color(0x883A2E22) : const Color(0xFF2E4A78), familie: MSchriftFamilie.papierHand, breit: w - 0.9);
    c.restore();
  }

  static final _figuren = FigurePainter();

  /// Wer mit auf der Waage ist: ohne Rolle steht er, mit Rolle sitzt er darauf.
  static void mitfahrer(Canvas c, LookDef look, Offset boden, {required bool sitzt, required double hoch, required double t, bool winkt = false, double gross = 0.34}) {
    c
      ..save()
      ..translate(boden.dx, boden.dy)
      ..scale(gross);
    _figuren.standing(c, Offset.zero, FigureLook.fromLook(look), facing: math.pi / 4, ruhe: t, shadow: false, sitz: sitzt ? hoch / gross : null, kopf: sitzt ? math.pi / 4 : null, taetigkeit: winkt ? Taetigkeit.winken : Taetigkeit.keine, taetigkeitsGrad: winkt ? 1 : 0, taetigkeitsZeit: t);
    c.restore();
  }
}
