import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'stift.dart';

const _blau = Color(0xFF1F5FA8), _gruen = Color(0xFF2F7F5B);

/// Eine Pfauenfeder mit ihrem Auge, von [von] in Richtung [w], so lang wie [lang].
void _feder(Stift s, Offset von, double w, double lang, double breit, double hell) {
  final q = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(lang * 0.5, -breit * 0.5, lang * 0.82, -breit)
    ..quadraticBezierTo(lang * 1.06, 0, lang * 0.82, breit)
    ..quadraticBezierTo(lang * 0.5, breit * 0.5, 0, 0)
    ..close();
  final e = von + Offset.fromDirection(w, lang * 0.84);
  s
    ..koerper(gedreht(q, w, von), ton(_gruen, hell), h: 0.08, kante: 0.04, glanz: 0.2)
    ..strich(von, e, const Color(0x99D8C27A), 0.09)
    ..kreis(e, breit * 0.72, const Color(0xFFC79A45))
    ..kreis(e, breit * 0.5, const Color(0xFF3FA8A0))
    ..kreis(e + Offset.fromDirection(w, breit * 0.06), breit * 0.28, const Color(0xFF182A66));
}

/// Ein Pfau von oben, der Schnabel nach rechts. [phase] sind Schritte, [kopf] ist die Neugier, [rad] geht von null (Schleppe) bis eins (Rad).
void malePfau(Stift s, {double phase = 0, double kopf = 1, double rad = 0}) {
  final a = math.sin(phase * math.pi * 2), wiegt = 0.05 * a, auf = Curves.easeOut.transform(rad.clamp(0.0, 1.0));
  // Zwei Füße mit je drei Zehen, sehr würdevoll gesetzt.
  for (final (y, v) in [(-0.7, a), (0.7, -a)]) {
    final m = Offset(0.2 + v * 0.85, y);
    for (final w in const [-0.5, 0.0, 0.5]) {
      s.strich(m, m + Offset.fromDirection(w, 0.85), const Color(0xFF7A6A52), 0.18);
    }
  }
  // Die Schleppe, oder das Rad: dieselben Federn, nur weiter auseinander.
  const n = 15;
  for (final reihe in const [0, 1]) {
    for (var i = 0; i < n; i++) {
      final u = (i - (n - 1) / 2) / ((n - 1) / 2), eng = u * 0.2 + wiegt * (1 + u.abs()), weit = u * 1.72;
      final w = math.pi + eng * (1 - auf) + weit * auf, lang = (reihe == 0 ? 5.4 : 4.1) * (1 - 0.16 * u.abs() * (1 - auf)) * (1 + 0.06 * auf);
      _feder(s, Offset(-0.9 + 0.5 * auf, u * 0.4), w + (reihe == 1 ? 0.06 : 0), lang, reihe == 0 ? 0.5 : 0.42, (i.isEven ? 0.04 : -0.08) + reihe * 0.1);
    }
  }
  final rumpf = Path()
    ..moveTo(1.7, 0)
    ..cubicTo(1.6, -0.95, 0.6, -1.2, -0.3, -1.1)
    ..cubicTo(-1.3, -1, -1.7, -0.5, -1.7, 0)
    ..cubicTo(-1.7, 0.5, -1.3, 1, -0.3, 1.1)
    ..cubicTo(0.6, 1.2, 1.6, 0.95, 1.7, 0)
    ..close();
  s.koerper(rumpf, _blau, h: 0.7, glanz: 0.35, tief: 0.3, kante: 0.08);
  for (final y in const [-1.0, 1.0]) {
    // Die Flügel, braun gebändert.
    s.koerper(Path()..moveTo(0.7, y * 0.5)..quadraticBezierTo(-0.2, y * 1.5, -1.9, y * 0.95)..quadraticBezierTo(-1, y * 0.3, 0.7, y * 0.5)..close(), const Color(0xFFB59468), h: 0.25, kante: 0.05);
    for (var i = 0; i < 4; i++) {
      s.strich(Offset(0.1 - i * 0.42, y * 0.62), Offset(-0.1 - i * 0.44, y * 1.02), const Color(0x99513A22), 0.1);
    }
  }
  final hals = 1.9 + 0.75 * kopf;
  s
    ..strang(Path()..moveTo(1.1, 0)..quadraticBezierTo(1.6, wiegt * 6, hals, wiegt * 3), _blau, 0.86, h: 0.35)
    ..koerper(kreisPfad(Offset(hals + 0.1, wiegt * 3), 0.56), ton(_blau, 0.08), h: 0.35, glanz: 0.4, kante: 0.05)
    ..koerper(vieleck([Offset(hals + 0.55, wiegt * 3 - 0.2), Offset(hals + 1.15, wiegt * 3), Offset(hals + 0.55, wiegt * 3 + 0.2)]), const Color(0xFFD8C9A0), h: 0.1, kante: 0.03);
  for (final y in const [-1.0, 1.0]) {
    s
      ..kreis(Offset(hals + 0.22, wiegt * 3 + y * 0.36), 0.17, const Color(0xFFF2F0EA))
      ..kreis(Offset(hals + 0.27, wiegt * 3 + y * 0.38), 0.09, const Color(0xFF120E14));
  }
  // Sein Krönchen.
  for (var i = -2; i < 3; i++) {
    final von = Offset(hals - 0.1, wiegt * 3), bis = von + Offset.fromDirection(math.pi + i * 0.34, 0.95);
    s
      ..strich(von, bis, const Color(0xFF16345C), 0.07)
      ..kreis(bis, 0.15, const Color(0xFF3FA8A0));
  }
}

/// Ein Stück Krapfen, abgebrochen, mit Puderzucker und etwas Marmelade.
void maleKrapfenstueck(Stift s) {
  final z = s.z;
  s.c
    ..save()
    ..rotate(z.zwischen(-1, 1));
  s
    ..koerper(Path()..moveTo(-1.9, 0.6)..cubicTo(-2.1, -1.5, -0.3, -2.1, 1.1, -1.5)..quadraticBezierTo(0.9, -0.6, 1.6, -0.2)..quadraticBezierTo(0.9, 0.3, 1.2, 1.1)..cubicTo(0, 1.9, -1.7, 1.7, -1.9, 0.6)..close(), const Color(0xFFC98B45), h: 0.6, glanz: 0.35)
    ..koerper(s.klecks(const Offset(-0.5, -0.4), 1.1, 0.8, unruhe: 0.24), const Color(0xFFF6F0E6), h: 0.05, kante: 0)
    ..koerper(s.klecks(const Offset(0.95, 0), 0.5, 0.75, unruhe: 0.2), const Color(0xFFB3283A), h: 0.1, glanz: 0.6, kante: 0.03);
  for (var i = 0; i < 7; i++) {
    s.kreis(Offset(z.zwischen(-2.6, 2.6), z.zwischen(-2.2, 2.2)), z.zwischen(0.08, 0.2), const Color(0xFFD9A25C));
  }
  s.c.restore();
}

/// Ein Kübel mit einem Orangenbäumchen: Dahinter ist man unsichtbar.
void maleOrangenkuebel(Stift s) {
  final z = s.z;
  s
    ..hauch(const Offset(0.6, 0.8), 4.8, const Color(0x77000000))
    ..koerper(eckPfad(Offset.zero, 6.6, 6.6, 0.5), const Color(0xFFB4633E), h: 0.6)
    ..koerper(eckPfad(Offset.zero, 5.4, 5.4, 0.4), const Color(0xFF3A2618), h: 0.05);
  for (var i = 0; i < 26; i++) {
    final d = Offset.fromDirection(i * 2.4, 4.1 * math.sqrt(1 - i / 26)), w = z.zwischen(0, 6.2);
    s.koerper(gedreht(ovalPfad(Offset.zero, 2.1, 1.15), w, d), ton(const Color(0xFF3D6B36), z.zwischen(-0.24, 0.16)), h: 0.2, kante: 0.05);
  }
  for (var i = 0; i < 4; i++) {
    s.koerper(kreisPfad(Offset.fromDirection(i * 1.6 + z.zwischen(0, 0.7), z.zwischen(1, 3)), 0.78), const Color(0xFFE58A2C), h: 0.3, glanz: 0.5, kante: 0.06);
  }
}

/// Eine Rosenhecke im Winter: lauter Dornen und eine einzige Knospe.
void maleDornen(Stift s) {
  final z = s.z;
  s.hauch(Offset.zero, 4.6, const Color(0x55000000));
  for (var i = 0; i < 9; i++) {
    final von = Offset(z.zwischen(-3.6, 3.6), z.zwischen(-3.6, 3.6)), w = z.zwischen(0, 6.2), bis = von + Offset.fromDirection(w, z.zwischen(2.4, 4)), mitte = Offset.lerp(von, bis, 0.5)! + Offset.fromDirection(w + 1.57, z.zwischen(-1.1, 1.1));
    s.strang(Path()..moveTo(von.dx, von.dy)..quadraticBezierTo(mitte.dx, mitte.dy, bis.dx, bis.dy), ton(const Color(0xFF5B4A32), z.zwischen(-0.2, 0.16)), 0.4, h: 0.3);
    for (final u in const [0.2, 0.45, 0.7]) {
      final o = Offset.lerp(Offset.lerp(von, mitte, u), Offset.lerp(mitte, bis, u), u)!;
      s.strich(o, o + Offset.fromDirection(w + (u == 0.45 ? 1.4 : -1.4), 0.6), const Color(0xFF8A6E48), 0.16);
    }
  }
  s.koerper(kreisPfad(Offset(z.zwischen(-1.5, 1.5), z.zwischen(-1.5, 1.5)), 0.7), const Color(0xFFB4304A), h: 0.3, glanz: 0.4);
}

/// Eine steinerne Bank mit einem vergessenen Kissen.
void maleHofbank(Stift s) {
  s
    ..hauch(const Offset(0.4, 0.8), 5, const Color(0x66000000))
    ..koerper(eckPfad(Offset.zero, 9.2, 5.4, 0.5), const Color(0xFFB9B2A2), h: 0.8, glanz: 0.2)
    ..linie(eckPfad(Offset.zero, 8, 4.2, 0.4), const Color(0x55685F50), 0.18);
  s.koernung(eckPfad(Offset.zero, 9, 5.2), 40, const Color(0x55FFFFFF), const Color(0x55504838), r: 0.13);
  s.koerper(gedreht(eckPfad(Offset.zero, 2.9, 2.6, 0.7), 0.3, const Offset(-2.2, 0.2)), const Color(0xFFA8485A), h: 0.4, glanz: 0.25);
}

/// Eine von Orestes Tauben, von oben. Sie sieht den Pfau an und ist nicht beeindruckt.
void maleHoftaube(Stift s) {
  s
    ..hauch(const Offset(0.3, 0.5), 3.2, const Color(0x55000000))
    ..koerper(Path()..moveTo(1.6, 0)..cubicTo(1.4, -1.3, -0.6, -1.5, -2, -0.6)..lineTo(-3.6, -0.7)..lineTo(-3.6, 0.7)..lineTo(-2, 0.6)..cubicTo(-0.6, 1.5, 1.4, 1.3, 1.6, 0)..close(), const Color(0xFFAFB4C0), h: 0.6, glanz: 0.3);
  for (final y in const [-1.0, 1.0]) {
    s
      ..koerper(Path()..moveTo(0.9, y * 0.5)..quadraticBezierTo(0, y * 1.7, -2.4, y * 0.8)..quadraticBezierTo(-1, y * 0.3, 0.9, y * 0.5)..close(), const Color(0xFF8E94A4), h: 0.2, kante: 0.05)
      ..strich(Offset(-0.5, y * 0.75), Offset(-0.8, y * 1.25), const Color(0xFF454A5A), 0.24)
      ..strich(Offset(-1.2, y * 0.7), Offset(-1.5, y * 1.08), const Color(0xFF454A5A), 0.24);
  }
  s
    ..koerper(kreisPfad(const Offset(1.9, 0), 0.72), const Color(0xFF6E7C96), h: 0.3, glanz: 0.4)
    ..koerper(vieleck(const [Offset(2.5, -0.18), Offset(3.1, 0), Offset(2.5, 0.18)]), const Color(0xFFD8B87A), h: 0.1, kante: 0.03);
  for (final y in const [-1.0, 1.0]) {
    s
      ..kreis(Offset(2.05, y * 0.46), 0.17, const Color(0xFFE8883A))
      ..kreis(Offset(2.08, y * 0.48), 0.08, const Color(0xFF120E14));
  }
}

/// Der Spiegel am Ziel: Er lehnt an der Wand, und davor liegt ein kleiner Teppich. Mehr braucht ein Pfau nicht.
void maleHofspiegel(Stift s) {
  s
    ..koerper(eckPfad(const Offset(0, 0.9), 8.6, 7.2, 0.3), const Color(0xFF8E2F3C), h: 0.2, glanz: 0.1)
    ..linie(eckPfad(const Offset(0, 0.9), 7.4, 6, 0.2), const Color(0xCCD9B45C), 0.22);
  for (var i = 0; i < 12; i++) {
    final x = -4 + i * 8 / 11;
    s.strich(Offset(x, 4.5), Offset(x, 5.1), const Color(0xFFD9B45C), 0.16);
  }
  final glas = eckPfad(const Offset(0, -3.4), 7.4, 1.9, 0.5);
  s
    ..metall(eckPfad(const Offset(0, -3.4), 8.8, 3.1, 0.9), const Color(0xFFC79B45), h: 0.6)
    ..koerper(glas, const Color(0xFFA9C2D2), h: 0, glanz: 0.7);
  s.c.drawPath(glas, Paint()..shader = ui.Gradient.linear(const Offset(-3.6, -4), const Offset(3.6, -2.6), const [Color(0xFFDDEBF2), Color(0xFF6E8CA4), Color(0xFFCFE2EC), Color(0xFF7E9AB0)], const [0, 0.4, 0.6, 1]));
  s.hauch(const Offset(0, -1), 5, const Color(0x33FFE6A8));
}

/// Der Hof bei Nacht: nasse Steinplatten im Fischgrät, darin ein paar Lachen, die den Himmel zeigen.
void maleHofboden(Canvas c, Rect r, double k, int samen) {
  final s = Stift(c, samen), z = s.z, u = k * 0.5;
  c.drawRect(r, Paint()..color = const Color(0xFF23262E));
  for (var j = -1; j * u < r.height + u * 2; j++) {
    for (var i = -1; i * u * 2 < r.width + u * 4; i++) {
      final o = Offset(r.left + i * u * 2 + (j % 4) * u * 0.5, r.top + j * u), p = eckPfad(o + Offset(u, u / 2), u * 2 - 2, u - 2, u * 0.08), f = misch(const Color(0xFF4C505C), const Color(0xFF636472), z.naechste());
      c
        ..drawPath(p, Paint()..color = f)
        ..drawPath(p, Paint()..shader = ui.Gradient.linear(o, o + Offset(u * 2, u), const [Color(0x2ACFE0FF), Color(0x00FFFFFF), Color(0x44000008)], const [0, 0.45, 1]));
    }
  }
  for (var i = 0; i < 7; i++) {
    final m = Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom)), p = s.klecks(m, k * z.zwischen(0.5, 1.1), k * z.zwischen(0.25, 0.5), ecken: 16, unruhe: 0.16);
    c
      ..drawPath(p, Paint()..color = const Color(0x55283C5A))
      ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = const Color(0x44C8DCFF));
  }
}

/// Das Wasser im Hof, so tief, dass kein Pfau hineingeht.
void maleHoflache(Canvas c, Path p, double k) {
  final r = p.getBounds();
  c
    ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = k * 0.16..color = const Color(0xFF8D8A84))
    ..drawPath(p, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF3C5C78), Color(0xFF12202F)]));
  for (var i = 0; i < 3; i++) {
    c.drawArc(Rect.fromCenter(center: r.center, width: r.width * (0.3 + i * 0.2), height: r.height * (0.3 + i * 0.2)), 3.4, 1.4, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = const Color(0x77CFE4FF));
  }
}
