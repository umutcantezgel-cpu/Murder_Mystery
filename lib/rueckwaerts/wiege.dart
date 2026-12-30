import 'dart:math' as math;
import 'dart:ui';

import 'aufgabe.dart';
import 'farben.dart';

/// Wer weder in der einen noch in der anderen Rolle ist, sitzt am Bett und summt: Schließt sich der Ring um den Mond,
/// ist der richtige Augenblick. Drei Töne hintereinander machen das ganze Haus ein wenig ruhiger.
class WiegePosten extends Posten {
  WiegePosten(this.aufgabe, int rolle, Funk funk, this.summ) : super(rolle, funk);
  @override
  final Aufgabe aufgabe;

  /// Drei Töne saßen.
  final void Function() summ;

  static const takt = 1.6;
  int reihe = 0;
  double _seit = 9, _patzer = 9;
  int _getroffen = -1;
  final _noten = <(double, int)>[];

  double get _ring => (t % takt) / takt;

  @override
  void druck(Offset? wo) {
    // Der Schlag liegt am Ende des Takts, ein wenig davor und danach gilt auch noch.
    final schlag = ((t + 0.28) / takt).floor(), daneben = (t - schlag * takt).abs();
    if (schlag == _getroffen) return;
    if (daneben > 0.28) {
      reihe = 0;
      _patzer = 0;
      return funk.klang('hoppla', 0.4);
    }
    _getroffen = schlag;
    _seit = 0;
    _noten.add((t, reihe));
    funk.klang('summ_$reihe', 0.7);
    if (++reihe < 3) return;
    reihe = 0;
    summ();
  }

  @override
  void tick(double dt) {
    _seit += dt;
    _patzer += dt;
    _noten.removeWhere((n) => t - n.$1 > 3);
  }

  @override
  Object get hintenVon => 0;

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, 330, wand: const Color(0xFF26235A));
    c.schein(const Offset(200, 150), 230, const Color(0x55F3EBC6));
    // Das Bett von vorn.
    c.kasten(const Rect.fromLTRB(60, 214, 340, 400), Nacht.moebel, 18);
    c.kasten(const Rect.fromLTRB(72, 226, 328, 400), const Color(0xFFEDE6F6), 14);
    c.oval(const Rect.fromLTRB(120, 226, 280, 300), const Color(0xFFFFFFFF));
  }

  @override
  void male(Canvas c, Rect ganz) {
    final atem = math.sin(t * 2 * math.pi / takt / 2);
    gast(c, funk.wirt, Offset(200, 262 + atem * 2), gross: 0.62, miene: Miene.schlaf, hut: false, koerper: 60);
    nachtmuetzchen(c, Offset(200, 228 + atem * 2), 0.62);
    c.block(Rect.fromLTRB(66, 312 + atem * 3, 334, 420), const Color(0xFF5B70BA), rund: 22);
    for (var i = 0; i < 4; i++) {
      c.kasten(Rect.fromLTRB(84 + i * 62, 330 + atem * 3, 108 + i * 62, 354 + atem * 3), const Color(0xFF7C8FD4), 4);
    }
    // Mond und Ring.
    const m = Offset(200, 112);
    final an = klemm(1 - _seit * 2);
    c.kreis(m, 44 + an * 6, Color.lerp(Nacht.mond, Nacht.lampe, an)!);
    c.kreis(m + const Offset(-14, -10), 6, const Color(0x22000000));
    c.kreis(m + const Offset(12, 8), 9, const Color(0x1C000000));
    c.drawCircle(m, 46 + (1 - _ring) * 88, stift(Nacht.lampe.withValues(alpha: 0.25 + 0.75 * _ring), 3 + 4 * _ring));
    if (_patzer < 0.5) c.drawCircle(m, 52, stift(Nacht.rot, 6));
    for (var i = 0; i < 3; i++) {
      c.kreis(Offset(172 + i * 28, 190), 9, i < reihe ? Nacht.lampe : const Color(0x44FFFFFF));
    }
    for (final (wann, n) in _noten) {
      final s = t - wann, x = 200 + (n - 1) * 60 + math.sin(s * 3 + n) * 14, y = 190 - s * 46, f = Nacht.blass.withValues(alpha: klemm(1 - s / 3));
      c.kreis(Offset(x, y), 7, f);
      c.strich(Offset(x + 6, y), Offset(x + 6, y - 24), 3, f);
      c.strich(Offset(x + 6, y - 24), Offset(x + 16, y - 18), 3, f);
    }
  }
}

/// Eine Zipfelmütze, [m] ist die Stirn.
void nachtmuetzchen(Canvas c, Offset m, double gross, {double schwung = 0}) => c.um(m, 0, gross: gross, () {
  c.form(
    Path()
      ..moveTo(-52, 4)
      ..cubicTo(-46, -54, 6, -74, 44, -52)
      ..cubicTo(74, -40, 82, -10 + schwung, 84, 14 + schwung)
      ..cubicTo(70, -8, 60, -14, 52, 4)
      ..close(),
    const Color(0xFFB0413E),
  );
  c.block(const Rect.fromLTRB(-58, -6, 58, 14), const Color(0xFFF7ECD0), rund: 10, licht: const Offset(-3, -3));
  c.ball(Offset(84, 18 + schwung), 12, const Color(0xFFF7ECD0));
});
