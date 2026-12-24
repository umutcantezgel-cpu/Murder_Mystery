import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/figur_rig.dart' show FigurRig, Taetigkeit;
import '../../game/scene/figure_painter.dart';
import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz, maleSchraube;
import 'maschinen.dart';
import 'stift.dart';

/// Wirbelsturm am Blue Palm: Ein Laken zieht waagerecht im Wind, und Dottie hängt daran. Man selbst steht an der Hauswand.
class Sturmlaken extends Maschinenbild {
  Sturmlaken(Rect frei, Size g) : super(frei, g, const Size(50, 77), const Size(106, 54));

  double get _boden => hoch ? 62 : 43;
  double get _gross => hoch ? 20 : 19;

  /// Wo die Wand aufhört und der Himmel anfängt.
  double get _dach => hoch ? 25 : 9;
  Offset get _tuer => hoch ? const Offset(8.4, 57.6) : const Offset(13, 38.6);
  Offset get _dottie => hoch ? const Offset(39, 57) : const Offset(82, 38);
  Offset get _neben => _dottie + Offset(hoch ? -8.6 : -9.4, 2.4);
  Offset get _frank => _dottie + Offset(hoch ? 7 : 11, 3.6);
  Offset get _riegel => hoch ? const Offset(25, 33) : const Offset(53, 21);

  /// Hüfthöhe, dort fasst man jemanden an.
  Offset get _mitte => Offset(0, -_gross * 0.45);

  @override
  late final teile = {
    'du': Maschinenteil(_tuer + const Offset(4, 0) + _mitte, weg: _neben - _tuer - const Offset(4, 0), griff: 9),
    'arm': Maschinenteil(_dottie + Offset(-3.4, -_gross * 0.52), griff: 7),
    'laken': Maschinenteil(_dottie + Offset(-4, -_gross * 1.16), weg: hoch ? const Offset(-16, -14) : const Offset(-24, -12), griff: 8),
    'alle': Maschinenteil(_neben + _mitte + const Offset(4, 0), weg: _tuer - _neben, griff: 12),
    'riegel': Maschinenteil(_riegel + const Offset(-4.4, 0), weg: const Offset(8.8, 0), griff: 7),
    'deck': Maschinenteil(Offset(hoch ? 26 : 50, _boden + (hoch ? 9 : 6)), griff: 8),
  };

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'du' => s.wert('du') < 1,
    'arm' => s.wert('arm') < 1,
    'laken' => s.wert('laken') < 1,
    'alle' => s.wert('laken') >= 1 && s.wert('alle') < 1,
    'riegel' => s.wert('alle') >= 1,
    _ => s.wert('du') < 1,
  };

  @override
  String klang(String teil) => switch (teil) {
    'laken' => 'folie',
    'riegel' => 'riegel',
    _ => 'stufe',
  };

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => {'quelle_haartrockner': (laut: s.wert('alle') >= 1 ? 0.12 : 0.4, tonhoehe: 0.55)};

  final _maler = FigurePainter();

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 591), z = s.z;
    _himmel(c, s, alles);
    // Die Hauswand im Regenlicht, türkise Bretter, ein zugenageltes Fenster.
    for (var y = _dach; y < _boden - 5; y += 3.1) {
      s.koerper(Path()..addRect(Rect.fromLTRB(alles.left - 1, y, alles.right + 1, y + 3)), misch(const Color(0xFF4F7C80), const Color(0xFF5F9092), z.naechste()), h: 0.1, glanz: 0.1, tief: 0.2, kante: 0.1);
    }
    c.drawRect(Rect.fromLTRB(alles.left, _boden - 5, alles.right, alles.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, _boden - 5), Offset(0, alles.bottom), const [Color(0xFF566870), Color(0xFF39474F), Color(0xFF1E282E)], const [0, 0.5, 1]));
    for (var x = alles.left, i = 0; x < alles.right; x += 9, i++) {
      s.strich(Offset(x, _boden - 5), Offset(x + (x - alles.center.dx) * 0.4, alles.bottom), const Color(0x55101820), 0.3);
    }
    for (final y in [_boden, _boden + 7]) {
      s.strich(Offset(alles.left, y), Offset(alles.right, y), const Color(0x55101820), 0.3);
    }
    s.koerper(Path()..addRect(Rect.fromLTRB(alles.left - 1, _boden - 6, alles.right + 1, _boden - 4.6)), const Color(0xFFE8DCC0), h: 0.3, tief: 0.3);
    // Das Dach mit seiner Rinne, die längst überläuft.
    s
      ..koerper(Path()..addRect(Rect.fromLTRB(alles.left - 1, _dach - 2.6, alles.right + 1, _dach + 0.4)), const Color(0xFFE8DCC0), h: 0.9, tief: 0.3)
      ..koerper(Path()..addRect(Rect.fromLTRB(alles.left - 1, _dach - 3.8, alles.right + 1, _dach - 2.4)), const Color(0xFF9A5A50), h: 0.4);
    c.drawRect(Rect.fromLTRB(alles.left, _dach, alles.right, _dach + 5), Paint()..shader = ui.Gradient.linear(Offset(0, _dach), Offset(0, _dach + 5), const [Color(0x77101C22), Color(0x00101C22)]));
    // Pfützen, in denen das Licht aus der Tür zittert.
    for (var i = 0; i < 7; i++) {
      final o = Offset(z.zwischen(alles.left + 4, alles.right - 4), z.zwischen(_boden + 1, alles.bottom - 3)), p = s.klecks(o, z.zwischen(3, 7), z.zwischen(0.6, 1.3));
      s.koerper(p, const Color(0xFF7C95A0), h: 0, glanz: 0.35, tief: 0.1);
    }
    // Das Fenster, mit Brettern vernagelt.
    final f = hoch ? const Offset(25, 44) : const Offset(52, 20);
    s.koerper(eckPfad(f, 16, 11, 0.6), const Color(0xFF22343A), h: 0.2, glanz: 0.2);
    for (final (dy, w) in const [(-3.4, 0.05), (0.4, -0.06), (3.8, 0.03)]) {
      maleHolz(s, gedreht(eckPfad(Offset.zero, 19, 2.6, 0.2), w, f + Offset(0, dy)), const Color(0xFFB08A58), h: 0.5);
      for (final d in const [-8.4, 8.4]) {
        maleSchraube(s, f + Offset(d, dy + d * w), 0.4);
      }
    }
    // Die Tür: Dahinter ist es warm.
    final t = Rect.fromLTRB(_tuer.dx - 5.4, _boden - 4.8 - _gross * 1.24, _tuer.dx + 5.4, _boden - 4.8);
    s
      ..koerper(Path()..addRect(t.inflate(1.2)), const Color(0xFFE8DCC0), h: 0.5)
      ..koerper(Path()..addRect(t), const Color(0xFFFFD890), h: 0, glanz: 0.2, tief: 0.2)
      ..hauch(t.center, 18, const Color(0x66FFC860));
    c
      ..save()
      ..clipRect(t);
    s
      ..koerper(eckPfad(t.bottomCenter - const Offset(-2, 4), 6, 8, 0.5), const Color(0xFFC05A5E), h: 0.3)
      ..koerper(eckPfad(t.bottomCenter - const Offset(-2, 8.6), 7, 1.4, 0.4), const Color(0xFFE9E2D0), h: 0.2);
    c.restore();
    // Eine Leine, an der bis vor Kurzem sehr viel hing.
    final m = _dottie + Offset(hoch ? 8.4 : 13, -3);
    s
      ..strang(Path()..moveTo(m.dx, m.dy + 3)..lineTo(m.dx, m.dy - _gross * 1.5), const Color(0xFFCFC7B4), 1.1, h: 0.5)
      ..strich(m + Offset(-2.4, -_gross * 1.46), m + Offset(2.4, -_gross * 1.46), const Color(0xFFCFC7B4), 0.9);
  }

  /// Der Wirbelsturm über dem Dach, und zwei Palmen, die sich das nicht länger ansehen wollen.
  void _himmel(Canvas c, Stift s, Rect alles) {
    c.drawRect(Rect.fromLTRB(alles.left, alles.top, alles.right, _dach), Paint()..shader = ui.Gradient.linear(alles.topCenter, Offset(alles.center.dx, _dach), const [Color(0xFF26333C), Color(0xFF5B7078), Color(0xFF8A9A92)], const [0, 0.65, 1]));
    for (var i = 0; i < 9; i++) {
      final y = _dach - 1 - i * (hoch ? 2.7 : 1.6), x = alles.left + s.z.naechste() * alles.width, b = s.z.zwischen(16, 34);
      s.linie(Path()..moveTo(x - b, y)..cubicTo(x - b / 3, y - 3, x + b / 3, y + 2, x + b, y - 1.6), Color.fromRGBO(24, 34, 42, 0.2 + 0.02 * i), s.z.zwischen(1.6, 3.4));
    }
    for (final (x, h, k) in hoch ? const [(41.0, 14.0, 1.0), (19.0, 9.0, 0.7)] : const [(90.0, 7.0, 0.9), (34.0, 5.0, 0.7)]) {
      final fuss = Offset(x, _dach), krone = Offset(x - h * 0.62, _dach - h);
      s.strang(Path()..moveTo(fuss.dx, fuss.dy)..quadraticBezierTo(x + h * 0.06, _dach - h * 0.7, krone.dx, krone.dy), const Color(0xFF5A4C3E), 1.5 * k, h: 0.2);
      // Alle Wedel zeigen dorthin, wohin der Wind will.
      for (var i = 0; i < 7; i++) {
        final w = -0.75 + i * 0.25, l = (9.5 - (i - 3).abs() * 0.8) * k, spitze = krone + Offset(-math.cos(w) * l, math.sin(w) * l + 1.2);
        final mitte = Offset.lerp(krone, spitze, 0.5)! + Offset(0, -1.6 * k);
        s.koerper(Path()..moveTo(krone.dx, krone.dy)..quadraticBezierTo(mitte.dx, mitte.dy - 0.9 * k, spitze.dx, spitze.dy)..quadraticBezierTo(mitte.dx, mitte.dy + 1.1 * k, krone.dx, krone.dy)..close(), misch(const Color(0xFF2F5A48), const Color(0xFF4E7F58), i / 6), h: 0.1, glanz: 0.1);
      }
    }
  }

  void _figur(Canvas c, LookDef look, Offset fuss, {required bool rechts, double lehnt = 0, double geht = 0, double takt = 0, double hebt = 0, Taetigkeit tut = Taetigkeit.keine, double t = 0}) {
    final k = _gross / FigurRig.hoehe;
    c
      ..save()
      ..translate(fuss.dx, fuss.dy - hebt)
      ..rotate(lehnt)
      ..scale(k);
    // Blick nach rechts oder links, ein wenig zu uns.
    _maler.standing(c, Offset.zero, FigureLook.fromLook(look), facing: rechts ? 0.1 : 1.47, walk: takt, moveAmt: geht, ruhe: t, shadow: hebt < 0.5, taetigkeit: tut, taetigkeitsGrad: tut == Taetigkeit.keine ? 0 : 1, taetigkeitsZeit: t);
    c.restore();
  }

  /// Das Laken von [a] aus, der Wind zieht nach links.
  void _laken(Canvas c, Offset a, double t, {double lang = 24, double frei = 0}) {
    final s = Stift(c, 592), oben = <Offset>[], unten = <Offset>[];
    for (var i = 0; i <= 16; i++) {
      final u = i / 16, w = math.sin(u * 7 - t * 9) * 1.9 * u + math.sin(u * 13 - t * 15) * 0.6 * u, h = 3 + 8.6 * math.sin(math.min(1, u * 1.5) * math.pi / 2);
      oben.add(a + Offset(-lang * u, -4.4 * u + w - h * 0.52 * (u < 0.02 && frei == 0 ? 0.1 : 1)));
      unten.add(a + Offset(-lang * u + 1.6 * math.sin(t * 6 + u * 3) * u, -4.4 * u + w * 1.2 + h * 0.48 * (u < 0.02 && frei == 0 ? 0.1 : 1)));
    }
    final p = vieleck([...oben, ...unten.reversed]);
    s.koerper(p, const Color(0xFFF4F1E8), h: 0.8, glanz: 0.14, tief: 0.24);
    c
      ..save()
      ..clipPath(p);
    for (var j = 1; j < 4; j++) {
      final falte = Path();
      for (var i = 0; i <= 16; i++) {
        final q = Offset.lerp(oben[i], unten[i], j / 4 + 0.05 * math.sin(i * 0.9 - t * 8 + j))!;
        i == 0 ? falte.moveTo(q.dx, q.dy) : falte.lineTo(q.dx, q.dy);
      }
      s
        ..linie(falte, const Color(0x335A6878), 0.9)
        ..linie(falte.shift(const Offset(0, -0.6)), const Color(0x99FFFFFF), 0.4);
    }
    // Das Zeichen des Motels, eine kleine blaue Palme.
    final o = Offset.lerp(oben[12], unten[12], 0.5)!;
    s
      ..strich(o + const Offset(0, 1.8), o + const Offset(0.4, -0.6), const Color(0xFF4F8FC0), 0.4)
      ..linie(Path()..moveTo(o.dx - 1.6, o.dy)..quadraticBezierTo(o.dx, o.dy - 2, o.dx + 0.4, o.dy - 0.6)..quadraticBezierTo(o.dx + 1, o.dy - 2, o.dx + 2.2, o.dy), const Color(0xFF4F8FC0), 0.4);
    c.restore();
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 593), t = l.ruhig ? 0.6 : l.t, haelt = math.max(spiel.wert('arm'), spiel.gedrueckt && spiel.jetzt?.teil == 'arm' ? 0.3 : 0.0), frei = spiel.wert('laken') >= 1, heim = spiel.wert('alle'), drin = heim >= 1;
    final du = l.gaeste.isNotEmpty ? l.gaeste[0] : const LookDef(), dottie0 = l.gaeste.length > 1 ? l.gaeste[1] : const LookDef(outfit: 'dress', hat: 'bun', build: 'small'), frank = l.gaeste.length > 2 ? l.gaeste[2] : const LookDef(build: 'tall');
    // Dottie trägt heute Zitronengelb.
    final dottie = LookDef(coat: '#F0C52E', skin: dottie0.skin, hair: dottie0.hair, hat: dottie0.hat, build: 'small', outfit: 'dress', gender: 'w', headColor: dottie0.headColor);
    if (!drin) {
      final boe = 0.5 + 0.5 * math.sin(t * 2.3) * math.sin(t * 0.9), schritte = spiel.wert('du') * 18 + heim * 18, laeuft = spiel.jetzt?.art == Bedienung.ziehen ? 1.0 : 0.0;
      final hebt = (1 - haelt) * (3.4 + 1.6 * math.sin(t * 5)) * (frei ? 0 : 1), dd = _dottie + (_tuer + const Offset(3, 0) - _dottie) * heim;
      final lehnt = (1 - haelt) * (-0.62 - 0.12 * math.sin(t * 4)) - 0.06, hand = dd + Offset(-3.2, -_gross * 0.84 - hebt);
      if (!frei) {
        // Je fester man zieht, desto weiter ist es aus der Hand.
        final zug = l.frei['laken'] ?? teile['laken']!.weg * spiel.wert('laken');
        _laken(c, hand + zug * 0.25, t, lang: hoch ? 25 : 34);
      }
      // Hat man sie am Arm, nimmt Frank den anderen.
      final fr = Offset.lerp(_frank, _dottie + const Offset(4.6, 1.6), spiel.wert('arm') >= 1 ? 1 : 0)!;
      _figur(c, frank, fr + (_tuer + const Offset(6, 1) - fr) * heim, rechts: false, lehnt: 0.12 * boe * (1 - haelt) + 0.1, geht: heim > 0 && heim < 1 ? 1 : 0, takt: schritte, tut: heim > 0 ? Taetigkeit.keine : Taetigkeit.geben, t: t);
      _figur(c, dottie, dd, rechts: false, lehnt: lehnt, hebt: hebt, geht: heim > 0 && heim < 1 ? 1 : 0, takt: schritte, t: t);
      if (!frei) {
        // Beide Hände am Saum, fest entschlossen.
        final g = _gross / 60, griff = hand + (l.frei['laken'] ?? teile['laken']!.weg * spiel.wert('laken')) * 0.12;
        for (final (a, b) in const [(-3.0, -34.0), (4.0, -33.0)]) {
          final sch = dd + Offset(0, -hebt) + _gedreht(Offset(a, b) * g, lehnt), ziel = griff + Offset(a * 0.12, a * 0.1);
          s
            ..strang(Path()..moveTo(sch.dx, sch.dy)..quadraticBezierTo((sch.dx + ziel.dx) / 2 - 0.6, (sch.dy + ziel.dy) / 2 + 0.8, ziel.dx, ziel.dy), const Color(0xFFE0B428), 1.7, h: 0.3, glanz: false)
            ..koerper(kreisPfad(ziel, 0.85), Color(int.parse(dottie.skin.substring(1), radix: 16) | 0xFF000000), h: 0.2);
        }
      }
      final ich = _tuer + const Offset(4, 0) + (_neben - _tuer - const Offset(4, 0)) * spiel.wert('du') + (_tuer - _neben) * heim;
      _figur(c, du, ich + Offset(0.3 * math.sin(l.t * 40) * (l.wackelt['du'] ?? 0), 0), rechts: heim == 0, lehnt: heim == 0 ? 0.1 + 0.08 * boe : -0.08, geht: laeuft * (spiel.wert('du') < 1 || heim > 0 ? 1 : 0), takt: schritte, tut: haelt > 0 && heim == 0 ? Taetigkeit.geben : Taetigkeit.keine, t: t);
    }
    // Losgelassen fliegt es über das Dach davon.
    if (frei) {
      final u = l.ruhig ? 1.0 : math.min(1.0, _flug(l.t) / 2.2);
      if (u < 1) {
        c
          ..save()
          ..translate(_dottie.dx - 6 - (hoch ? 26 : 50) * u, _dottie.dy - _gross - (hoch ? 62 : 46) * u * u)
          ..rotate(0.5 * u)
          ..scale(1 - 0.4 * u);
        _laken(c, Offset.zero, t, frei: 1);
        c.restore();
      }
    } else {
      _seit = null;
    }
    if (drin) {
      // Alle drin, Tür zu.
      final t = Rect.fromLTRB(_tuer.dx - 5.4, _boden - 4.8 - _gross * 1.24, _tuer.dx + 5.4, _boden - 4.8);
      maleHolz(s, Path()..addRect(t), const Color(0xFF7FB0A8), h: 0.4);
      s
        ..koerper(kreisPfad(Offset(t.center.dx, t.top + 6), 2.2), const Color(0xFFFFE2A0), h: 0.2, glanz: 0.4)
        ..koerper(kreisPfad(Offset(t.right - 1.6, t.center.dy + 2), 0.7), const Color(0xFFD8B45C), h: 0.4);
      _innen(c, spiel, l);
    }
    // Regen von rechts, Blätter, ein Hut.
    if (!l.ruhig) {
      final z = MaterialZufall(594), r = alles;
      for (var i = 0; i < 70; i++) {
        final x0 = z.naechste(), y0 = z.naechste(), v = z.zwischen(1.1, 1.7), u = (y0 + t * v) % 1, x = r.right - ((x0 + t * v * 0.9) % 1) * r.width, y = r.top + u * r.height;
        s.strich(Offset(x, y), Offset(x - 3.6, y + 2.6), Color.fromRGBO(214, 230, 240, drin ? 0.16 : 0.34), 0.16);
      }
      for (var i = 0; i < 5; i++) {
        final u = (t * 0.33 + i * 0.21) % 1, o = Offset(r.right + 4 - u * (r.width + 8), r.top + r.height * (0.2 + 0.13 * i) + 5 * math.sin(u * 9 + i));
        s.koerper(gedreht(Path()..moveTo(-1.6, 0)..quadraticBezierTo(0, -1.2, 1.8, 0)..quadraticBezierTo(0, 1, -1.6, 0)..close(), t * 7 + i, o), i.isEven ? const Color(0xFF5F8A4E) : const Color(0xFF8A9A4E), h: 0);
      }
    }
  }

  static Offset _gedreht(Offset p, double w) => Offset(p.dx * math.cos(w) - p.dy * math.sin(w), p.dx * math.sin(w) + p.dy * math.cos(w));

  double? _seit;

  /// Sekunden, seit das Laken frei ist.
  double _flug(double t) => t - (_seit ??= t);

  /// Von innen: die Tür, der Riegel, und draußen darf es jetzt toben.
  void _innen(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 595), o = _riegel, r = hoch ? 19.0 : 16.5, zu = spiel.wert('riegel'), wackel = l.ruhig || zu >= 1 ? 0.0 : 0.25 * math.sin(l.t * 31);
    c
      ..drawCircle(o + const Offset(0.6, 1.4), r + 0.8, Paint()..color = const Color(0x88000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2))
      ..drawCircle(o, r + 0.9, Paint()..color = const Color(0xFFF6EDD8))
      ..save()
      ..clipPath(kreisPfad(o, r));
    maleHolz(s, Path()..addRect(Rect.fromCircle(center: o, radius: r + 1)), const Color(0xFFC9A27A));
    // Tür links, Rahmen rechts; dazwischen pfeift es.
    maleHolz(s, Path()..addRect(Rect.fromLTRB(o.dx - r - 1, o.dy - r - 1, o.dx + 2 + wackel, o.dy + r + 1)), const Color(0xFF7FB0A8), h: 0.4);
    maleHolz(s, Path()..addRect(Rect.fromLTRB(o.dx + 2.8, o.dy - r - 1, o.dx + r + 1, o.dy + r + 1)), const Color(0xFFE8DCC0), h: 0.4);
    if (zu < 1) s.strich(Offset(o.dx + 2.4 + wackel, o.dy - r), Offset(o.dx + 2.4 + wackel, o.dy + r), const Color(0xFFBFD8E4), 0.5);
    s
      ..metall(eckPfad(o + Offset(-4.6 + wackel, 0), 11.6, 6.4, 0.8), const Color(0xFF8C9296), h: 0.4)
      ..metall(eckPfad(o + const Offset(7.6, 0), 4.6, 6.4, 0.8), const Color(0xFF8C9296), h: 0.4)
      ..koerper(eckPfad(o + const Offset(7.4, 0), 2.6, 3.2, 0.4), const Color(0xFF24282C), h: 0);
    for (final d in [Offset(-9.2 + wackel, -2.2), Offset(-9.2 + wackel, 2.2), Offset(0 + wackel, -2.2), Offset(0 + wackel, 2.2)]) {
      maleSchraube(s, o + d, 0.5);
    }
    final x = -4.4 + 8.8 * zu + wackel;
    s
      ..metall(eckPfad(o + Offset(x, 0), 12, 2.6, 1.2), const Color(0xFFD2D7DA), h: 0.6)
      ..koerper(kreisPfad(o + Offset(x, -0.4), 1.9), const Color(0xFFC05A5E), h: 1, glanz: 0.5);
    c.restore();
  }
}
