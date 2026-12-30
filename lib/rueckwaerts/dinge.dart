import 'dart:math' as math;
import 'dart:ui';

import 'farben.dart';

/// Was zurückgebracht wird. Jedes Ding steht mit der Unterkante auf null und ist rund 100 hoch.
/// Ohne [nr] ist es ein gut verschnürtes Paket: Bei den kleinen Aufträgen ist noch nicht einmal der Umriss verraten.
void maleDing(Canvas c, int? nr, Offset unten, double gross, {double t = 0}) => c.um(unten, 0, gross: gross, () {
  c.boden(Offset.zero, 110, 0.16, 0.35);
  switch (nr) {
    case 0:
      _kuckuck(c, t);
    case 1:
      _pferd(c, t);
    case 2:
      _tante(c);
    case 3:
      _taste(c);
    case 4:
      _zwerg(c);
    case 5:
      _globus(c, t);
    case 6:
      _ruder(c, t);
    case 7:
      _zeiger(c);
    case 8:
      _brautpaar(c);
    case 9:
      _fernrohr(c);
    case 10:
      _eisen(c);
    case 11:
      _pfeife(c);
    default:
      _paket(c);
  }
});

const _holz = Color(0xFF9A5F3A), _holzD = Color(0xFF6E3F28), _gold = Color(0xFFE5B24A), _goldD = Color(0xFFB07F2A);

void _kuckuck(Canvas c, double t) {
  final s = math.sin(t * 3) * 0.14;
  c.um(const Offset(0, -34), s, () {
    c.strich(Offset.zero, const Offset(0, 26), 3, _goldD);
    c.kreis(const Offset(0, 28), 7, _gold);
  });
  c.block(const Rect.fromLTRB(-32, -82, 32, -26), _holz, rund: 5, schatten: _holzD);
  c.form(Path()..addPolygon(const [Offset(-46, -76), Offset(0, -110), Offset(46, -76), Offset(38, -68), Offset(0, -94), Offset(-38, -68)], true), _holzD);
  c.kreis(const Offset(0, -46), 17, const Color(0xFFFDF6E3));
  c.strich(const Offset(0, -46), const Offset(0, -58), 3, Nacht.tinte);
  c.strich(const Offset(0, -46), const Offset(8, -43), 3, Nacht.tinte);
  c.kasten(const Rect.fromLTRB(-9, -82, 9, -67), Nacht.tinte, 4);
  c.ball(const Offset(0, -73), 7, const Color(0xFF5B9BD0));
  c.flaeche(Path()..addPolygon(const [Offset(5, -76), Offset(15, -73), Offset(5, -70)], true), Nacht.glut);
  for (final x in const [-24.0, 24.0]) {
    c.flaeche(Path()..addOval(Rect.fromCenter(center: Offset(x, -30), width: 18, height: 11)), const Color(0xFF6FB98A));
  }
}

void _pferd(Canvas c, double t) => c.um(const Offset(0, -4), math.sin(t * 2.4) * 0.09, () {
  c.zug(
    Path()
      ..moveTo(-56, -10)
      ..quadraticBezierTo(0, 22, 56, -10),
    8,
    const Color(0xFFB0413E),
  );
  for (final (x, o) in const [(-24.0, -8.0), (-14.0, 2.0), (16.0, -2.0), (26.0, 8.0)]) {
    c.strich(Offset(x, -44), Offset(x + o, -2), 8, const Color(0xFFD9CDBE));
  }
  c.form(
    Path()
      ..moveTo(-38, -62)
      ..cubicTo(-14, -72, 10, -64, 22, -70)
      ..lineTo(32, -98)
      ..lineTo(38, -106)
      ..lineTo(42, -98)
      ..lineTo(62, -82)
      ..lineTo(56, -72)
      ..lineTo(42, -76)
      ..cubicTo(42, -46, 26, -36, 0, -38)
      ..cubicTo(-26, -34, -42, -42, -38, -62)
      ..close(),
    const Color(0xFFF7F0E4),
    schatten: const Color(0xFFD9CDBE),
  );
  for (final (x, y) in const [(-22.0, -54.0), (-8.0, -46.0), (6.0, -56.0)]) {
    c.kreis(Offset(x, y), 5, const Color(0xFFB9A890));
  }
  c.zug(
    Path()
      ..moveTo(34, -98)
      ..quadraticBezierTo(16, -88, 20, -70),
    8,
    const Color(0xFF7A4A2E),
  );
  c.zug(
    Path()
      ..moveTo(-38, -58)
      ..quadraticBezierTo(-56, -50, -52, -30),
    7,
    const Color(0xFF7A4A2E),
  );
  c.block(const Rect.fromLTRB(-14, -72, 12, -58), const Color(0xFFB0413E), rund: 6, licht: const Offset(-3, -3));
  c.kreis(const Offset(46, -88), 3, Nacht.tinte);
});

void _tante(Canvas c) {
  c.block(const Rect.fromLTRB(-46, -112, 46, 0), _gold, rund: 6, schatten: _goldD);
  const innen = Rect.fromLTRB(-36, -102, 36, -10);
  c.verlauf(innen, const [Color(0xFF3B4A3F), Color(0xFF1F2A26)]);
  c.save();
  c.clipRect(innen);
  const tante = (haut: Color(0xFFE9C6A8), haar: Color(0xFFB9B3BE), frisur: Haar.dutt, bart: Bart.kein, hut: Kopfputz.haube, kleid: Color(0xFF2A2233), dame: true, monokel: false, brille: false, breit: 1.0);
  gast(c, tante, const Offset(0, -56), gross: 0.46, miene: Miene.streng, koerper: 140);
  c.restore();
  c.drawRect(innen, stift(_goldD, 2));
}

void _taste(Canvas c) {
  c.um(const Offset(0, -26), -0.18, () {
    c.block(const Rect.fromLTRB(-56, -14, 56, 14), const Color(0xFFFDF8EC), rund: 5, schatten: const Color(0xFFD8CDB4));
    c.kasten(const Rect.fromLTRB(20, -14, 56, 14), const Color(0xFFF0E6CE), 5);
    c.strich(const Offset(-50, 10), const Offset(50, 10), 1.6, const Color(0xFFC9BC9E));
  });
  for (final (x, y, d) in const [(-34.0, -74.0, -0.2), (12.0, -92.0, 0.15)]) {
    c.um(Offset(x, y), d, () {
      c.kreis(Offset.zero, 8, Nacht.blass);
      c.strich(const Offset(7, 0), const Offset(7, -28), 3.4, Nacht.blass);
      c.strich(const Offset(7, -28), const Offset(19, -21), 3.4, Nacht.blass);
    });
  }
}

void _zwerg(Canvas c) {
  c.block(const Rect.fromLTRB(-24, -50, 24, -10), const Color(0xFF5B9BD0), rund: 16);
  for (final x in const [-12.0, 12.0]) {
    c.block(Rect.fromCenter(center: Offset(x, -7), width: 24, height: 15), const Color(0xFF6E3F28), rund: 7, licht: const Offset(-3, -3));
  }
  c.ball(const Offset(0, -60), 18, const Color(0xFFF1BE9A));
  c.form(
    Path()
      ..moveTo(-19, -58)
      ..quadraticBezierTo(-20, -26, 0, -20)
      ..quadraticBezierTo(20, -26, 19, -58)
      ..quadraticBezierTo(0, -44, -19, -58)
      ..close(),
    const Color(0xFFFDF8EC),
  );
  c.form(Path()..addPolygon(const [Offset(-22, -66), Offset(22, -66), Offset(8, -112)], true), const Color(0xFFD9483B));
  c.ball(const Offset(0, -57), 5, const Color(0xFFE39A7C));
  c.kreis(const Offset(-7, -64), 2.4, Nacht.tinte);
  c.kreis(const Offset(7, -64), 2.4, Nacht.tinte);
  c.strich(const Offset(30, -74), const Offset(30, -2), 5, _holz);
  c.block(const Rect.fromLTRB(20, -92, 42, -72), const Color(0xFF9AA5B8), rund: 4, licht: const Offset(-3, -3));
  c.ball(const Offset(28, -42), 7, const Color(0xFFF1BE9A));
}

void _globus(Canvas c, double t) {
  c.oval(const Rect.fromLTRB(-26, -10, 26, 2), _holzD);
  c.kasten(const Rect.fromLTRB(-5, -26, 5, -4), _holz);
  c.drawArc(const Rect.fromLTRB(-48, -112, 40, -22), -math.pi * 0.35, math.pi * 1.2, false, stift(_goldD, 6));
  const m = Offset(0, -66);
  c.ball(m, 36, const Color(0xFF5B9BD0), schatten: const Color(0xFF3E75A8));
  c.save();
  c.clipPath(Path()..addOval(Rect.fromCircle(center: m, radius: 36)));
  final w = (t * 14) % 100;
  for (var i = -1; i < 2; i++) {
    final x = -40 + i * 100.0 + w;
    c.oval(Rect.fromLTRB(x, -96, x + 34, -66), const Color(0xFF8CC38A));
    c.oval(Rect.fromLTRB(x + 12, -72, x + 32, -40), const Color(0xFF8CC38A));
    c.oval(Rect.fromLTRB(x + 52, -86, x + 84, -58), const Color(0xFFE2CD84));
  }
  c.restore();
  c.oval(const Rect.fromLTRB(-20, -94, -6, -82), const Color(0x55FFFFFF));
}

void _ruder(Canvas c, double t) => c.um(const Offset(0, -54), math.sin(t * 0.9) * 0.4, () {
  for (var i = 0; i < 8; i++) {
    final w = i * math.pi / 4;
    c.strich(Offset(math.cos(w), math.sin(w)) * 10, Offset(math.cos(w), math.sin(w)) * 54, 7, _holz);
    c.kreis(Offset(math.cos(w), math.sin(w)) * 54, 6, _holzD);
  }
  c.drawCircle(Offset.zero, 36, stift(_holzD, 13));
  c.drawCircle(const Offset(-1, -1), 36, stift(_holz, 8));
  c.ball(Offset.zero, 12, _gold, schatten: _goldD);
});

void _zeiger(Canvas c) => c.um(const Offset(0, -44), 0.62, () {
  c.form(
    Path()
      ..moveTo(-5, 40)
      ..lineTo(-7, -34)
      ..lineTo(-15, -38)
      ..lineTo(0, -76)
      ..lineTo(15, -38)
      ..lineTo(7, -34)
      ..lineTo(5, 40)
      ..close(),
    _gold,
    schatten: _goldD,
  );
  c.drawCircle(const Offset(0, 34), 13, stift(_goldD, 8));
});

void _brautpaar(Canvas c) {
  c.block(const Rect.fromLTRB(-46, -16, 46, 0), const Color(0xFFFDF0F4), rund: 8, schatten: const Color(0xFFE6C6D2));
  // Er.
  c.block(const Rect.fromLTRB(-30, -60, -4, -14), const Color(0xFF26222F), rund: 8);
  c.ball(const Offset(-17, -72), 13, const Color(0xFFF1BE9A));
  c.block(const Rect.fromLTRB(-29, -102, -5, -80), const Color(0xFF26222F), rund: 3);
  c.kasten(const Rect.fromLTRB(-34, -83, 0, -78), const Color(0xFF26222F), 2);
  // Sie.
  c.form(
    Path()
      ..moveTo(10, -60)
      ..lineTo(26, -60)
      ..quadraticBezierTo(32, -34, 42, -14)
      ..lineTo(-4, -14)
      ..quadraticBezierTo(6, -34, 10, -60)
      ..close(),
    const Color(0xFFFFFFFF),
    schatten: const Color(0xFFDCD6EA),
  );
  c.ball(const Offset(17, -72), 13, const Color(0xFFC98A62));
  c.zug(
    Path()
      ..moveTo(6, -80)
      ..quadraticBezierTo(20, -98, 32, -78)
      ..quadraticBezierTo(40, -50, 40, -34),
    7,
    const Color(0xCCFFFFFF),
  );
  c.strich(const Offset(-6, -46), const Offset(10, -46), 6, const Color(0xFFF1BE9A));
}

void _fernrohr(Canvas c) {
  for (final x in const [-30.0, 0.0, 30.0]) {
    c.strich(const Offset(0, -46), Offset(x, 0), 5, _holzD);
  }
  c.um(const Offset(0, -56), -0.5, () {
    c.block(const Rect.fromLTRB(-46, -9, 0, 9), _gold, rund: 4, schatten: _goldD);
    c.block(const Rect.fromLTRB(-6, -13, 44, 13), const Color(0xFF3F4C8E), rund: 5);
    c.block(const Rect.fromLTRB(40, -16, 54, 16), _gold, rund: 4, schatten: _goldD);
  });
  c.ball(const Offset(0, -50), 8, _goldD);
}

void _eisen(Canvas c) {
  c.block(const Rect.fromLTRB(-56, -14, 56, 0), const Color(0xFF7A2E4A), rund: 7);
  c.um(const Offset(0, -36), -0.35, () {
    c.zug(
      Path()
        ..moveTo(-50, 0)
        ..lineTo(36, 0)
        ..quadraticBezierTo(56, 0, 52, -22),
      13,
      _goldD,
    );
    c.zug(
      Path()
        ..moveTo(-50, -2)
        ..lineTo(36, -2)
        ..quadraticBezierTo(53, -2, 50, -22),
      7,
      _gold,
    );
  });
  c.funkel(const Offset(-24, -52), 12, Nacht.mond);
}

void _pfeife(Canvas c) {
  c.oval(const Rect.fromLTRB(-50, -12, 50, 2), const Color(0xFFFDF8EC));
  c.oval(const Rect.fromLTRB(-34, -10, 34, -2), const Color(0xFFDCD6EA));
  c.zug(
    Path()
      ..moveTo(-28, -34)
      ..cubicTo(-70, -40, -66, -80, -30, -78)
      ..cubicTo(0, -76, -4, -56, -28, -34),
    4,
    const Color(0xFFB0413E),
  );
  c.block(const Rect.fromLTRB(-4, -46, 44, -28), const Color(0xFFC9D3E6), rund: 4);
  c.ball(const Offset(-8, -28), 18, const Color(0xFFC9D3E6), schatten: const Color(0xFF93A0BC));
  c.kasten(const Rect.fromLTRB(4, -46, 14, -36), Nacht.tinte, 2);
  c.drawCircle(const Offset(-28, -34), 5, stift(const Color(0xFF93A0BC), 3));
}

void _paket(Canvas c) {
  c.block(const Rect.fromLTRB(-38, -62, 38, 0), const Color(0xFFC99A66), rund: 5, schatten: const Color(0xFFA3764A));
  c.strich(const Offset(0, -62), Offset.zero, 5, const Color(0xFFF7ECD0));
  c.strich(const Offset(-38, -32), const Offset(38, -32), 5, const Color(0xFFF7ECD0));
  schleife(c, const Offset(0, -64), 0, 0.7, const Color(0xFFD9483B));
}
