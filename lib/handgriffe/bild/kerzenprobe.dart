import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';

/// Zwei gleiche Stundenkerzen auf einem Tischchen vor Bücherregalen: eine ist umgefallen und ging dabei aus, die andere ist
/// neu. Stehen sie nebeneinander, reicht ein Faden von der einen zur anderen, und man zählt die Striche darüber.
class Kerzenprobe extends Maschinenbild {
  Kerzenprobe(Rect frei, Size g) : super(frei, g, const Size(50, 80), const Size(106, 56));

  /// Eine Stunde sind sechzig Striche. Verbrannt sind zwanzig.
  static const verbrannt = 20;
  double get _strich => hoch ? 0.72 : 0.6;
  double get _dick => hoch ? 4.4 : 4.6;

  double get _platte => hoch ? 60 : 47;
  Offset get _alt => Offset(hoch ? 15 : 38, _platte - 2.2);
  Offset get _neu => Offset(hoch ? 33 : 64, _platte - 2.2);

  /// So hoch reicht der Stumpf.
  double get _rand => _alt.dy - _strich * (60 - verbrannt);
  double get _spitze => _neu.dy - _strich * 60;

  Offset get _liegt => hoch ? const Offset(15.4, 68) : const Offset(17, 50.5);
  Offset get _kiste => hoch ? const Offset(36, 75.4) : const Offset(90, 50);
  Offset get _garn => hoch ? const Offset(6, 35.7) : const Offset(17, 21.7);

  late final List<Offset> _russ = [
    for (var i = 2; i < 38; i += 3)
      for (final x in const [-1.2, 1.2]) Offset(_alt.dx + x, _alt.dy - _strich * i),
  ];

  @override
  late final teile = {
    'stumpf': Maschinenteil(_liegt, weg: _alt - _liegt - Offset(0, _strich * 20), griff: 7.5, naehe: 9),
    'neue': Maschinenteil(_kiste, weg: _neu - _kiste - Offset(0, _strich * 30), griff: 7.5, naehe: 9),
    'russ': Maschinenteil(Offset(_alt.dx, _alt.dy - _strich * 20), griff: 9, flecken: _russ),
    'faden': Maschinenteil(Offset(_alt.dx + _dick / 2, _rand), weg: Offset(_neu.dx + _dick / 2 - _alt.dx, 0), griff: 6.5),
    'zaehlen': Maschinenteil(Offset(_neu.dx + _dick / 2 + 3.4, _spitze), weg: Offset(0, _strich * verbrannt), griff: 7),
    'kante': Maschinenteil(Offset(_alt.dx, _rand + 0.6), griff: 6),
    'garn': Maschinenteil(_garn, griff: 5),
    'eule': Maschinenteil(hoch ? const Offset(44, 18.6) : const Offset(94, 19.6), griff: 6),
  };

  @override
  double get lappen => 4.4;

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'russ' || 'kante' || 'faden' => s.wert('stumpf') >= 1 && (teil != 'faden' || s.wert('neue') >= 1),
    'zaehlen' => Maschinenbild.getan('faden', s),
    'garn' => s.wert('faden') <= 0,
    'stumpf' || 'neue' => s.wert(teil) < 1,
    _ => true,
  };

  @override
  String klang(String teil) => switch (teil) {
    'faden' => 'tau',
    'kante' => 'hand_kratzen',
    'zaehlen' => 'stift',
    _ => 'hand_beschlag',
  };

  @override
  String wischklang(String teil) => 'hand_tuch';

  @override
  String antwort(String teil) => 'stiftfall';

  static const _wachs = Color(0xFFF1E6C9), _messing = Color(0xFFD3A344), _rot = Color(0xFFA83226);

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 1901), z = s.z;
    // Bücher bis unter die Decke. Der Graf hat sie nach Farben sortiert, weil es schöner aussieht.
    c.drawRect(alles, Paint()..color = const Color(0xFF2A1A12));
    const bunt = [Color(0xFF7E2F2A), Color(0xFF8E5A2A), Color(0xFF9C8436), Color(0xFF3F6A4A), Color(0xFF2F5870), Color(0xFF4A3F74), Color(0xFF733A5C)];
    final brett = hoch ? 15.0 : 16.0;
    var reihe = 0;
    for (var y = _platte - 6; y > alles.top - brett; y -= brett) {
      var x = alles.left;
      while (x < alles.right) {
        final b = z.zwischen(1.6, 3.4), h = brett * z.zwischen(0.62, 0.86), f = misch(bunt[((x - alles.left) / alles.width * bunt.length + reihe).floor() % bunt.length], const Color(0xFF1C1210), z.zwischen(0.2, 0.42));
        if (z.zwischen(0, 1) > 0.07) {
          final r = Rect.fromLTRB(x, y - h, x + b - 0.12, y);
          s.koerper(Path()..addRect(r), f, h: 0, glanz: 0.14, tief: 0.4);
          c
            ..drawRect(Rect.fromLTRB(r.left + 0.3, r.top + h * 0.16, r.right - 0.3, r.top + h * 0.2), Paint()..color = const Color(0x66E3BC62))
            ..drawRect(Rect.fromLTRB(r.left + 0.3, r.bottom - h * 0.2, r.right - 0.3, r.bottom - h * 0.16), Paint()..color = const Color(0x55E3BC62));
        }
        x += b;
      }
      maleHolz(s, Path()..addRect(Rect.fromLTRB(alles.left, y, alles.right, y + 1.5)), const Color(0xFF5A3A24), h: 0.6);
      reihe += 2;
    }
    c.drawRect(alles, Paint()..color = const Color(0x5C120A08));
    s.hauch(Offset(_neu.dx, _platte - 24), hoch ? 26 : 38, const Color(0x40FFC46A));
    // Eine Eule aus Messing hält Bücher fest. Ob sie zusieht, weiß man nicht.
    final e = teile['eule']!.ort;
    s
      ..metall(ovalPfad(e + const Offset(0, 1), 7, 8.6), ton(_messing, -0.2), h: 0.8)
      ..metall(vieleck([e + const Offset(-3, -2.6), e + const Offset(-2.6, -5), e + const Offset(-0.9, -3.4)]), ton(_messing, -0.1), h: 0)
      ..metall(vieleck([e + const Offset(3, -2.6), e + const Offset(2.6, -5), e + const Offset(0.9, -3.4)]), ton(_messing, -0.1), h: 0);
    for (final x in const [-1.5, 1.5]) {
      s
        ..kreis(e + Offset(x, -1.2), 1.2, const Color(0xFFF2E3B0))
        ..kreis(e + Offset(x, -1.2), 0.6, const Color(0xFF1C120A));
    }
    s.koerper(vieleck([e + const Offset(-0.5, -0.4), e + const Offset(0.5, -0.4), e + const Offset(0, 0.9)]), const Color(0xFF8A5A24), h: 0);
    for (var i = 0; i < 3; i++) {
      s.linie(Path()..addArc(Rect.fromCenter(center: e + Offset(0, 1.6 + i * 1.1), width: 4.4 - i * 0.6, height: 1.6), 0.3, 2.5), const Color(0x885A3A12), 0.2);
    }
    // Das Tischchen.
    maleHolz(s, Path()..addRect(Rect.fromLTRB(alles.left, _platte - 1.4, alles.right, alles.bottom)), const Color(0xFF7A4A2C), h: 0);
    s
      ..hauch(Offset((_alt.dx + _neu.dx) / 2, _platte + 4), 26, const Color(0x44FFD08A))
      ..strich(Offset(alles.left, _platte - 1.3), Offset(alles.right, _platte - 1.3), const Color(0x88FFD9A0), 0.3);
    // Wachs von heute Abend, drei Tropfen, in einer Reihe.
    for (final (x, y, r) in hoch ? const [(33.0, 65.0, 0.9), (31.0, 66.2, 0.6), (29.8, 67.0, 0.4)] : const [(29.0, 51.4, 1.0), (26.6, 52.2, 0.7), (24.8, 52.8, 0.4)]) {
      s.koerper(s.klecks(Offset(x, y), r * 1.5, r * 0.8, unruhe: 0.12), _wachs, h: 0.2, glanz: 0.5);
    }
    // Zwei Halter, beide gleich.
    for (final o in [_alt, _neu]) {
      s
        ..metall(ovalPfad(o + const Offset(0, 2.2), 13, 3.4), _messing, h: 0.9)
        ..metall(ovalPfad(o + const Offset(0, 1.6), 10, 2.2), ton(_messing, 0.1), h: 0)
        ..metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o + const Offset(0, 0.4), width: _dick + 1.6, height: 2.8), const Radius.circular(0.5))), _messing, h: 0.3)
        ..linie(Path()..addArc(Rect.fromCenter(center: o + const Offset(7.4, 1.6), width: 3.4, height: 3), -2.4, 4.6), ton(_messing, -0.1), 0.8);
    }
    // Der Kasten, in dem noch elf neue liegen.
    final k = _kiste;
    s
      ..koerper(gedreht(eckPfad(Offset.zero, 21, 8, 0.6), 0.02, k + const Offset(0, 1.8)), const Color(0xFF3E2A44), h: 0.9, glanz: 0.2)
      ..koerper(gedreht(eckPfad(Offset.zero, 19.4, 6.2, 0.4), 0.02, k + const Offset(0, 1.6)), const Color(0xFF1F1424), h: 0);
    for (var i = 0; i < 2; i++) {
      s.koerper(gedreht(eckPfad(Offset.zero, 18.6, 2.2, 0.8), 0.02, k + Offset(0, 3.2 - i * 0.2 - (i == 1 ? 2.6 : 0))), ton(_wachs, -0.24), h: 0.2, glanz: 0.3);
    }
  }

  /// Eine stehende Kerze, der Fuß bei null. [von] sind die Striche, die schon verbrannt sind.
  void _kerze(Stift s, {required int von, bool kerbe = false, bool licht = true}) {
    final b = _dick / 2, o = -_strich * (60 - von), koerper = Path()..moveTo(-b, 0)..lineTo(-b, o + 0.4);
    if (von > 0) {
      koerper
        ..quadraticBezierTo(-b * 0.7, o - 0.4, -b * 0.2, o + 0.1)
        ..quadraticBezierTo(b * 0.2, o + 0.4, kerbe ? b * 0.34 : b * 0.7, o - 0.1);
      if (kerbe) {
        // Hier fehlt ein Stück, wie mit dem Fingernagel herausgehoben.
        koerper
          ..lineTo(b * 0.44, o + 0.9)
          ..lineTo(b * 0.72, o + 1.9)
          ..lineTo(b, o + 2.5);
      } else {
        koerper.lineTo(b, o + 0.3);
      }
    } else {
      koerper.quadraticBezierTo(0, o - 1.1, b, o + 0.4);
    }
    koerper
      ..lineTo(b, 0)
      ..quadraticBezierTo(0, 0.7, -b, 0)
      ..close();
    s.koerper(koerper, _wachs, h: 0.8, glanz: licht ? 0.5 : 0.3, tief: 0.26);
    s.c
      ..save()
      ..clipPath(koerper);
    for (var i = von; i <= 60; i++) {
      final y = -_strich * (60 - i), zehn = i % 10 == 0, fuenf = i % 5 == 0;
      if (i == 0 || i == 60) continue;
      s.linie(Path()..moveTo(-b, y)..quadraticBezierTo(0, y + 0.5, zehn ? b : (fuenf ? b * 0.3 : -b * 0.24), y + (zehn ? 0 : (fuenf ? 0.42 : 0.46))), zehn ? _rot : const Color(0xCC4A3A28), zehn ? 0.32 : (fuenf ? 0.2 : 0.14));
    }
    s
      ..linie(Path()..moveTo(-b * 0.62, 0)..lineTo(-b * 0.62, o + 1), const Color(0x66FFFFFF), 0.5)
      ..c.restore();
    if (kerbe) {
      s
        ..linie(Path()..moveTo(b * 0.34, o)..lineTo(b * 0.44, o + 0.9)..lineTo(b * 0.72, o + 1.9)..lineTo(b, o + 2.5), const Color(0xAA8C7440), 0.22)
        ..koerper(vieleck([Offset(b * 0.44, o + 0.9), Offset(b * 0.72, o + 1.9), Offset(b, o + 2.5), Offset(b * 0.8, o + 1.2)]), ton(_wachs, 0.3), h: 0, kante: 0);
    }
    s.strich(Offset(0, o + 0.2), Offset(von > 0 ? 0.5 : 0.05, o - (von > 0 ? 1.2 : 1.7)), const Color(0xFF2A2018), 0.34);
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final sauber = Maschinenbild.getan('russ', spiel), wisch = spiel.sauber['russ'] ?? const <int>{};
    // Der Stumpf: erst liegt er da, beim Aufheben richtet er sich auf.
    final w = spiel.wert('stumpf'), an = teile['stumpf']!, bei = wo('stumpf', spiel, l), weit = w >= 1 ? 1.0 : (1 - (bei - an.ort - an.weg).distance / an.weg.distance).clamp(0.0, 1.0), dreh = (1 - Curves.easeInOut.transform(weit)) * 1.53;
    c
      ..save()
      ..translate(bei.dx, bei.dy)
      ..rotate(dreh)
      ..translate(0, _strich * 20);
    _kerze(Stift(c, 1910), von: verbrannt, kerbe: true);
    if (!sauber) {
      final s = Stift(c, 1911);
      for (final (i, f) in _russ.indexed) {
        if (wisch.contains(i)) continue;
        s.hauch(f - _alt, 1.7, const Color(0x99302418));
      }
    }
    c.restore();
    // Die neue kommt aus dem Kasten.
    final n = teile['neue']!, o = wo('neue', spiel, l), nah = spiel.wert('neue') >= 1 ? 1.0 : (1 - (o - n.ort - n.weg).distance / n.weg.distance).clamp(0.0, 1.0), k = 0.5 + 0.5 * Curves.easeOut.transform(nah);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate((1 - Curves.easeInOut.transform(nah)) * -1.55)
      ..scale(1, k)
      ..translate(0, _strich * 30);
    _kerze(Stift(c, 1912), von: 0);
    c.restore();
    _faden(c, spiel, l);
    _zaehler(c, spiel, l);
    final j = spiel.jetzt?.teil;
    if (j == 'kante' && !l.ruhig) {
      final o = Offset(_alt.dx + _dick * 0.4, _rand + 1), p = 0.5 + 0.5 * math.sin(l.t * 3);
      Stift(c, 1913).linie(kreisPfad(o, 2.6 + 0.5 * p), Color.fromRGBO(255, 214, 130, 0.4 + 0.4 * p), 0.3);
    }
  }

  void _faden(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 1920), w = spiel.wert('faden'), g = _garn;
    if (w <= 0) {
      // Eine Rolle Garn im Regal. In diesem Haus liegt überall eine.
      s
        ..koerper(eckPfad(g, 4, 5.2, 0.5), const Color(0xFFB03A3A), h: 0.7, glanz: 0.3)
        ..koerper(eckPfad(g + const Offset(0, -2.8), 5.4, 0.9, 0.4), const Color(0xFFC79A62), h: 0.3)
        ..koerper(eckPfad(g + const Offset(0, 2.8), 5.4, 0.9, 0.4), const Color(0xFFC79A62), h: 0.3);
      for (var i = 0; i < 6; i++) {
        s.strich(g + Offset(-2, -2 + i * 0.8), g + Offset(2, -1.8 + i * 0.8), const Color(0x66300A0A), 0.14);
      }
      if (!da('faden', spiel)) return;
    }
    final t = teile['faden']!, a = Offset(_alt.dx - _dick / 2 - 0.6, _rand), b = wo('faden', spiel, l), durch = (1 - w) * 2.6;
    s
      ..schatten(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo((a.dx + b.dx) / 2, a.dy + durch * 2, b.dx, b.dy)..lineTo(b.dx, b.dy + 0.2)..close(), h: 0.3, staerke: 0.3)
      ..linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo((a.dx + b.dx) / 2, a.dy + durch * 2, b.dx, b.dy), const Color(0xFFD64A40), 0.42)
      ..kreis(a, 0.7, const Color(0xFFB03A3A));
    if (!Maschinenbild.getan('faden', spiel)) {
      final p = l.ruhig ? 0.5 : 0.5 + 0.5 * math.sin(l.t * 3);
      s
        ..hauch(b, 3.4, Color.fromRGBO(255, 210, 120, 0.25 + 0.25 * p))
        ..kreis(b, 1, const Color(0xFFD64A40))
        ..linie(kreisPfad(t.ort + t.weg, 1.6), const Color(0x66FFE0A0), 0.24);
    } else {
      s.kreis(b, 0.7, const Color(0xFFB03A3A));
    }
  }

  /// Ein Zeiger aus Messing fährt an den Strichen entlang und zählt mit.
  void _zaehler(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    if (!da('zaehlen', spiel)) return;
    final s = Stift(c, 1930), o = wo('zaehlen', spiel, l), fertig = Maschinenbild.getan('zaehlen', spiel), n = fertig ? verbrannt : (spiel.wert('zaehlen') * verbrannt).round().clamp(0, verbrannt), x = _neu.dx + _dick / 2;
    // Was schon gezählt ist, leuchtet.
    if (n > 0) {
      c.drawRect(Rect.fromLTRB(_neu.dx - _dick / 2, _spitze, x, _spitze + n * _strich), Paint()..color = const Color(0x55FFB43C));
      s
        ..strich(Offset(x + 1, _spitze), Offset(x + 1, _spitze + n * _strich), const Color(0xFFFFC35C), 0.34)
        ..strich(Offset(x + 0.3, _spitze), Offset(x + 1.6, _spitze), const Color(0xFFFFC35C), 0.34);
    }
    s
      ..metall(vieleck([Offset(x + 0.2, o.dy), Offset(x + 2.4, o.dy - 1.1), Offset(x + 2.4, o.dy + 1.1)]), ton(_messing, 0.2), h: 0.5)
      ..metall(ovalPfad(Offset(x + 6.2, o.dy), 7.8, 6), _messing, h: 0.8)
      ..koerper(ovalPfad(Offset(x + 6.2, o.dy), 6.6, 4.9), const Color(0xFFF6EFDC), h: 0);
    final p = TextPainter(text: TextSpan(text: '$n', style: TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: 3.9, height: 1, color: n == verbrannt ? _rot : const Color(0xFF2E2014))), textDirection: TextDirection.ltr)..layout();
    p.paint(c, Offset(x + 6.2 - p.width / 2, o.dy - p.height / 2));
    p.dispose();
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final o = ecke + Offset(hoch ? 25 : 52, _platte - 14) * m;
    c.drawRect(Rect.fromLTWH(0, 0, g.width, g.height), Paint()..shader = ui.Gradient.radial(o, g.longestSide * 0.62, const [Color(0x00000000), Color(0x22080302), Color(0xB4080302)], const [0, 0.5, 1]));
  }
}
