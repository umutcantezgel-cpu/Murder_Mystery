part of 'fundstuecke.dart';

/// Linke Sohle von oben, Spitze nach oben, etwa 8,6 breit und 22 lang.
Path _stiefelumriss() => Path()
  ..moveTo(-0.2, -11)
  ..cubicTo(2.6, -11, 4, -8.6, 4.1, -6)
  ..cubicTo(4.2, -3.4, 2.7, -1.2, 2.5, 1.2)
  ..cubicTo(2.4, 3, 3, 5, 3, 7)
  ..cubicTo(3, 9.6, 1.6, 11, -0.1, 11)
  ..cubicTo(-2.1, 11, -3.2, 9.4, -3.2, 7.2)
  ..cubicTo(-3.2, 5, -3.6, 3.2, -3.9, 1)
  ..cubicTo(-4.2, -1.4, -4.5, -3.6, -4.2, -6)
  ..cubicTo(-3.9, -8.8, -2.6, -11, -0.2, -11)
  ..close();

/// Nur der Absatz dieser Sohle, vorn gerade abgeschnitten.
Path _absatzumriss() => Path()
  ..moveTo(-3.1, 3.9)
  ..lineTo(2.8, 3.9)
  ..cubicTo(3, 5, 3, 6, 3, 7)
  ..cubicTo(3, 9.6, 1.6, 11, -0.1, 11)
  ..cubicTo(-2.1, 11, -3.2, 9.4, -3.2, 7.2)
  ..cubicTo(-3.2, 6, -3.2, 5, -3.1, 3.9)
  ..close();

/// Ein Stollen: ein Klötzchen, das sich nach innen verjüngt.
Path _stollen(double x, double y, double b, double h, double dreh) {
  final c = math.cos(dreh), s = math.sin(dreh);
  Offset o(double u, double v) => Offset(x + u * c - v * s, y + u * s + v * c);
  final p = [o(-b / 2, -h / 2), o(b / 2, -h * 0.38), o(b / 2, h * 0.38), o(-b / 2, h / 2)];
  return Path()..addPolygon(p, true);
}

/// Der fehlende Stollen: hinten, an der Außenkante.
const _luecke = 2;

/// Die Stollen am Rand des Absatzes, von vorn außen nach hinten und innen wieder vor.
Path _absatzstollen({required bool luecke}) {
  const rand = <(double, double, double)>[
    (-2.3, 4.9, 0), (-2.35, 6.6, 0), (-2.0, 8.4, -0.45), (-0.95, 9.75, -1.15),
    (0.75, 9.8, 4.35), (1.85, 8.5, 3.6), (2.15, 6.7, math.pi), (2.05, 5, math.pi),
  ];
  final p = Path();
  for (final (i, (x, y, w)) in rand.indexed) {
    if (!(luecke && i == _luecke)) p.addPath(_stollen(x, y, 1.5, 1.35, w), Offset.zero);
  }
  // In der Mitte zwei Winkel.
  for (final y in const [5.2, 7.2]) {
    p.addPolygon([Offset(-0.95, y + 0.75), Offset(-0.05, y - 0.35), Offset(0.85, y + 0.75), Offset(0.85, y + 1.4), Offset(-0.05, y + 0.35), Offset(-0.95, y + 1.4)], true);
  }
  return p;
}

/// Die Stollen unter dem Ballen.
Path _ballenstollen() {
  final p = Path();
  for (final (x, y, w) in const <(double, double, double)>[
    (-3.1, -0.1, 0), (-3.5, -1.9, 0), (-3.65, -3.7, 0), (-3.55, -5.5, 0.08), (-3.15, -7.3, 0.35), (-2.3, -8.9, 0.75), (-0.9, -10, 1.3),
    (0.75, -9.95, 1.95), (2.15, -8.8, 2.45), (3.05, -7.2, 2.85), (3.35, -5.4, math.pi), (3.1, -3.6, 3.35), (2.45, -1.9, 3.4), (1.95, -0.1, 3.25),
  ]) {
    p.addPath(_stollen(x, y, 1.5, 1.4, w), Offset.zero);
  }
  for (final y in const [-8.1, -6.1, -4.1, -2.1]) {
    p
      ..addPolygon([Offset(-1.9, y + 0.9), Offset(-0.3, y - 0.6), Offset(-0.3, y + 0.35), Offset(-1.9, y + 1.8)], true)
      ..addPolygon([Offset(1.6, y + 0.9), Offset(0.1, y - 0.6), Offset(0.1, y + 0.35), Offset(1.6, y + 1.8)], true);
  }
  return p;
}

/// Die ganze linke Sohle für die Spuren im Hof ([_stiefelumriss] und alle Stollen).
({Path umriss, Path stollen}) stiefelsohle({required bool luecke}) => (umriss: _stiefelumriss(), stollen: _ballenstollen()..addPath(_absatzstollen(luecke: luecke), Offset.zero));

/// Ein Profil, das sich eingedrückt hat: flach die Sohle, tief die Stollen.
void _eindruck(Stift s, Path umriss, Path tief) {
  final f = s.wahl(const Color(0xFF3A281A));
  s.c.drawPath(umriss, Paint()..color = f.withValues(alpha: 0.2)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.3));
  s.linie(umriss.shift(const Offset(0.14, 0.18)), const Color(0x44FFFFFF), 0.14);
  s.c.drawPath(tief, Paint()..color = f.withValues(alpha: 0.62)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.1));
  s.linie(tief.shift(const Offset(0.1, 0.13)), const Color(0x50FFFFFF), 0.11);
  s.koernung(umriss, 60, const Color(0x26C8A478), const Color(0x40000000));
}

/// Eine Karte, über die jemand mit rußiger Sohle gelaufen ist: [druck] ist, was die Sohle berührt.
void _sohlenkarte(Stift s, void Function(Color russ) druck) {
  final r = Rect.fromCenter(center: Offset.zero, width: 13, height: 25.6);
  final karte = Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.5)));
  s.koerper(karte, const Color(0xFFF1EADB), h: 0.35, glanz: 0.08, tief: 0.08);
  s.c.save();
  s.c.clipPath(karte);
  s.c.translate(0.2, -0.8);
  druck(const Color(0xFF2B2622));
  s.c.restore();
  // Unten steht ein Name, zu flüchtig zum Lesen.
  s.linie(Path()
    ..moveTo(-3.4, 11.5)
    ..cubicTo(-2.6, 10.4, -2.3, 12.2, -1.6, 11.3)
    ..cubicTo(-1, 10.7, -0.8, 12, 0, 11.4)
    ..cubicTo(0.8, 10.8, 1.2, 12.1, 3.2, 11.2), const Color(0xB0313A5A), 0.2);
}

/// Ruß druckt nicht satt: Papier blitzt durch.
void _gedruckt(Stift s, Path p, Color russ, {double satt = 0.86}) {
  s.c.drawPath(p, Paint()..color = russ.withValues(alpha: satt));
  s.koernung(p, 150, const Color(0x8CF1EADB), const Color(0x30000000));
}

/// Sohlen und Absätze: im Wachs, im Schnee und als Karte zum Vergleichen.
final Map<String, Fundstueck> _sohlen = {
  'stollenabsatz': Fundstueck(5, 5.8, (s) {
    s.c.scale(0.74);
    s.c.translate(0.1, -7.45);
    _eindruck(s, _absatzumriss(), _absatzstollen(luecke: false));
  }, spur: true),
  'stollenluecke': Fundstueck(5, 5.8, (s) {
    s.c.scale(0.74);
    s.c.translate(0.1, -7.45);
    _eindruck(s, _absatzumriss(), _absatzstollen(luecke: true));
  }, spur: true),
  'stiefelspur': Fundstueck(5, 12.6, (s) {
    s.c.scale(0.56);
    _eindruck(s, _stiefelumriss(), _ballenstollen()..addPath(_absatzstollen(luecke: false), Offset.zero));
  }, spur: true),
  // Wo ein Stollen fehlt, bleibt der Grund glatt und rund wie ein kleiner Mond.
  'glattstelle': Fundstueck(2.2, 2.2, (s) {
    final p = ovalPfad(Offset.zero, 1.7, 1.6);
    s.c.drawPath(p, Paint()..color = const Color(0x40FFF6DC)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.15));
    s.linie(Path()..addArc(p.getBounds(), 0.4, 2.6), const Color(0x99FFFFFF), 0.16);
    s.linie(Path()..addArc(p.getBounds(), 3.5, 2.6), const Color(0x66302418), 0.16);
  }, spur: true, eben: true),
  // Schmal und nach hinten abgeschrägt, mit einer Reihe Nägel.
  'cowboyabsatz': Fundstueck(4.2, 4.8, (s) {
    final f = s.wahl(const Color(0xFF3A281A));
    final p = Path()
      ..moveTo(-1.9, -2.1)
      ..quadraticBezierTo(0, -1.6, 1.9, -2.1)
      ..lineTo(1.35, 1.2)
      ..quadraticBezierTo(1, 2.2, 0, 2.2)
      ..quadraticBezierTo(-1, 2.2, -1.35, 1.2)
      ..close();
    s.c.drawPath(p, Paint()..color = f.withValues(alpha: 0.55)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.16));
    s.linie(p.shift(const Offset(0.12, 0.16)), const Color(0x4CFFFFFF), 0.13);
    s.koernung(p, 40, const Color(0x33C8A478), const Color(0x55000000));
    for (final (x, y) in const <(double, double)>[(-1.4, -1.5), (1.4, -1.5), (-1.2, -0.3), (1.2, -0.3), (-0.95, 0.9), (0.95, 0.9), (0, 1.65)]) {
      s.kreis(Offset(x, y), 0.17, f.withValues(alpha: 0.8));
    }
  }, spur: true),
  // Der Absatz der Postboten: in der Mitte ein Horn an seiner Schnur.
  'posthornabsatz': Fundstueck(5, 5.8, (s) {
    s.c.scale(0.74);
    s.c.translate(0.1, -7.45);
    final f = s.wahl(const Color(0xFF3A281A)), p = _absatzumriss();
    s.c.drawPath(p, Paint()..color = f.withValues(alpha: 0.42)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.25));
    s.linie(p.shift(const Offset(0.14, 0.18)), const Color(0x4CFFFFFF), 0.16);
    s.koernung(p, 60, const Color(0x26C8A478), const Color(0x40000000));
    final horn = Path()
      ..addOval(Rect.fromCircle(center: const Offset(-0.35, 7.5), radius: 1.05))
      ..moveTo(-1.75, 8.55)
      ..lineTo(1.1, 8.55);
    s.linie(horn, f.withValues(alpha: 0.95), 0.42);
    s.c.drawPath(Path()..addPolygon(const [Offset(0.9, 8.3), Offset(2.1, 7.6), Offset(2.1, 9.5), Offset(0.9, 8.8)], true), Paint()..color = f.withValues(alpha: 0.95));
    s.linie(horn.shift(const Offset(0.1, 0.14)), const Color(0x40FFFFFF), 0.12);
  }, spur: true),
  // Ein Hausschuh: glatt, vorn rund und ohne Absatz.
  'pantoffelspur': Fundstueck(5, 12, (s) {
    final f = s.wahl(const Color(0xFF3A281A));
    final p = Path()
      ..moveTo(0, -5.6)
      ..cubicTo(1.9, -5.6, 2.3, -3.6, 2.1, -2)
      ..cubicTo(1.9, -0.4, 1.4, 0.6, 1.5, 2.4)
      ..cubicTo(1.7, 4.6, 1.1, 5.6, 0, 5.6)
      ..cubicTo(-1.2, 5.6, -1.8, 4.6, -1.7, 2.4)
      ..cubicTo(-1.7, 0.6, -2.1, -0.4, -2.2, -2)
      ..cubicTo(-2.4, -3.8, -1.9, -5.6, 0, -5.6)
      ..close();
    s.c.drawPath(p, Paint()..color = f.withValues(alpha: 0.42)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.3));
    s.linie(p.shift(const Offset(0.14, 0.18)), const Color(0x4CFFFFFF), 0.14);
    s.koernung(p, 90, const Color(0x33C8A478), const Color(0x45000000));
  }, spur: true),
  // Eine Lache aus Kerzenwachs, breit genug für einen Tritt.
  'wachslache': Fundstueck(15, 14, (s) {
    const f = Color(0xFFEFE3C4);
    final p = s.klecks(Offset.zero, 6.4, 5.8, unruhe: 0.16);
    s.schatten(p, h: 0.5, staerke: 0.5);
    s.koerper(p, f, h: 0, glanz: 0.12, tief: 0.12);
    s.linie(p, ton(f, 0.55).withValues(alpha: 0.9), 0.34);
    s.linie(p, ton(f, -0.4).withValues(alpha: 0.5), 0.12);
    s.hauch(const Offset(-2.2, -2.4), 3.2, const Color(0x59FFFFFF));
    for (final (x, y, r) in const <(double, double, double)>[(-6.2, 4.6, 0.8), (6.4, -3.9, 0.6), (5.6, 5.4, 0.45), (-5.9, -4.8, 0.4)]) {
      final t = kreisPfad(Offset(x, y), r);
      s.koerper(t, f, h: 0.12, glanz: 0.3, tief: 0.1);
    }
  }),
  // Nur der Absatz einer Karte, mit der Lücke: liegt auf `sohlenkarte_luecke` genau über dem Druck.
  'absatzdruck': Fundstueck(6.4, 7.6, (s) {
    s.c.translate(0.1, -7.45);
    _gedruckt(s, _absatzstollen(luecke: true), s.wahl(const Color(0xFF2B2622)));
  }, spur: true, eben: true),
  // Vier Leute, vier Sohlen.
  'sohlenkarte_kreuz': Fundstueck(13.6, 26.2, (s) => _sohlenkarte(s, (russ) {
        final umriss = _stiefelumriss();
        s.c.save();
        s.c.clipPath(umriss);
        final kreuze = Path();
        for (var j = 0; j < 13; j++) {
          for (var i = 0; i < 6; i++) {
            final x = -4.6 + i * 1.8 + (j.isOdd ? 0.9 : 0), y = -10.4 + j * 1.75;
            // Zwischen Ballen und Absatz berührt der Schuh das Papier nicht.
            if (y > 1.1 && y < 4) continue;
            kreuze
              ..addPolygon([Offset(x - 0.7, y - 0.24), Offset(x + 0.7, y - 0.24), Offset(x + 0.7, y + 0.24), Offset(x - 0.7, y + 0.24)], true)
              ..addPolygon([Offset(x - 0.24, y - 0.7), Offset(x + 0.24, y - 0.7), Offset(x + 0.24, y + 0.7), Offset(x - 0.24, y + 0.7)], true);
          }
        }
        _gedruckt(s, kreuze, russ);
        s.c.restore();
      })),
  'sohlenkarte_glatt': Fundstueck(13.6, 26.2, (s) => _sohlenkarte(s, (russ) {
        final p = _stiefelumriss();
        _gedruckt(s, p, russ, satt: 0.66);
        s.c.save();
        s.c.clipPath(p);
        // Unter dem Ballen ist die Sohle blank gelaufen.
        s.hauch(const Offset(0, -5.4), 3, const Color(0x59F1EADB));
        s.hauch(const Offset(-0.1, 8), 1.9, const Color(0x40F1EADB));
        s.c.restore();
      })),
  'sohlenkarte_stollen': Fundstueck(13.6, 26.2, (s) => _sohlenkarte(s, (russ) => _gedruckt(s, _ballenstollen()..addPath(_absatzstollen(luecke: false), Offset.zero), russ))),
  'sohlenkarte_luecke': Fundstueck(13.6, 26.2, (s) => _sohlenkarte(s, (russ) => _gedruckt(s, _ballenstollen()..addPath(_absatzstollen(luecke: true), Offset.zero), russ))),
};
