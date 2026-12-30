import 'dart:math' as math;
import 'dart:ui';

import 'figure_painter.dart';
import 'sitzgelegenheit.dart';

/// Viele Leute auf einmal: sechzig Arbeiter, die vor dem Lagertor im Sand sitzen. Jeder einzeln gezeichnet kostete so viel
/// wie sechzig Figuren. Darum stehen alle Fassungen einmal auf einem Bogen, und auf die Karte kommen nur Ausschnitte davon.
abstract final class Menge {
  /// Hier hinein passt eine Fassung (Bildpunkte bei Zoom 1, Füße in der Mitte).
  static const _feld = Rect.fromLTRB(-20, -62, 44, 26);
  static const _dichte = 3.0, _jeZeile = 8;

  /// Wohin sie sehen: geradeaus, ein wenig nach links, ein wenig nach rechts.
  static const _kopf = [0.0, -0.75, 0.75];

  static const _stoffe = ['weiß', 'beige', 'hellgrau', 'taubenblau', 'elfenbein', 'khaki', 'stahlblau', 'aschgrau'];
  static const _westen = ['', ', dunkle Weste', '', ', graue Weste', ', braune Weste', '', '', ', dunkelblaue Weste'];
  static const _haut = [Color(0xFF8E5E40), Color(0xFFA9714C), Color(0xFF7A4E34), Color(0xFFB98563)];
  static const _haar = [Color(0xFF17130F), Color(0xFF241A14), Color(0xFF8B8783), Color(0xFF17130F), Color(0xFFC9C5BE)];

  /// So viele verschiedene Leute gibt es. Der letzte ist der Junge mit den Zweigen.
  static const leute = 16, junge = leute - 1;

  static final _maler = FigurePainter();
  static Image? _bogen;

  static FigureLook _look(int i) => FigureLook(
        coat: const Color(0xFF6B5A48),
        skin: _haut[i * 3 % _haut.length],
        hair: i == junge ? _haar[0] : _haar[const [0, 1, 0, 2, 0, 1, 0, 0, 4, 1, 0, 2, 0, 1, 0, 0][i]],
        hatColor: const Color(0xFFEDE6D6),
        hat: 'none',
        build: i == junge ? 'child' : const ['normal', 'slim', 'normal', 'broad', 'normal'][i % 5],
        kleidung: 'Langes Gewand, ${_stoffe[i % _stoffe.length]}${_westen[(i * 5 + i ~/ 8) % _westen.length]}',
      );

  /// Sie sitzen mit dem Blick zum Lager, also nach Westen.
  static void _einer(Canvas c, int i, int kopf) {
    const blick = math.pi;
    // Die Morgensonne steht hinter dem Felsen, ihr Schatten fällt lang nach vorn.
    final schatten = Path()
      ..moveTo(-9, 1)
      ..lineTo(9, -4)
      ..lineTo(38, 13)
      ..quadraticBezierTo(41, 19, 32, 21)
      ..close();
    c.drawPath(schatten, Paint()..color = const Color(0x4D3A2413)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6));
    _maler.standing(c, Offset.zero, _look(i), facing: blick, kopf: blick + _kopf[kopf], sitz: Sitzgelegenheit.boden.hoehe, ruhe: i * 1.7);
    if (i != junge) return;
    // Trockene Zweige für den Professor.
    const zweige = [(-24.0, -22.0), (-20.0, -26.0), (-15.0, -27.5), (-26.0, -17.0), (-11.0, -26.0)];
    for (final (n, (x, y)) in zweige.indexed) {
      final holz = Paint()
        ..color = n.isEven ? const Color(0xFF7A5A34) : const Color(0xFF94713F)
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round;
      final spitze = Offset(x * 0.72, y * 0.92), mitte = Offset.lerp(const Offset(-8, -9), spitze, 0.6)!;
      c
        ..drawLine(const Offset(-7, -6), spitze, holz)
        ..drawLine(mitte, mitte + Offset(n.isEven ? -2.6 : 2.4, -3.2), holz..strokeWidth = 0.7);
    }
    c.drawCircle(const Offset(-7.6, -8), 1.5, Paint()..color = _haut[i * 3 % _haut.length]);
  }

  static Image? _hole() {
    if (_bogen != null) return _bogen;
    final rec = PictureRecorder(), c = Canvas(rec)..scale(_dichte);
    final zahl = leute * _kopf.length;
    for (var n = 0; n < zahl; n++) {
      final ecke = Offset(n % _jeZeile * _feld.width, n ~/ _jeZeile * _feld.height);
      c
        ..save()
        ..clipRect(ecke & _feld.size)
        ..translate(ecke.dx - _feld.left, ecke.dy - _feld.top);
      _einer(c, n ~/ _kopf.length, n % _kopf.length);
      c.restore();
    }
    final bild = rec.endRecording();
    try {
      _bogen = bild.toImageSync((_jeZeile * _feld.width * _dichte).ceil(), ((zahl / _jeZeile).ceil() * _feld.height * _dichte).ceil());
    } catch (_) {
      // Dann eben jeder für sich.
    } finally {
      bild.dispose();
    }
    return _bogen;
  }

  static final _pinsel = Paint()..filterQuality = FilterQuality.low;

  static Rect feld(Offset o) => _feld.shift(o);

  /// Setzt Nummer [i] mit den Füßen nach [o]. Ab und zu sieht jemand zur Seite, zum Nachbarn oder über die Schulter.
  static void male(Canvas c, Offset o, int i, double zeit) {
    final wer = i % leute, takt = zeit / 3.4 + i * 0.37, runde = takt.floor();
    final kopf = zeit == 0 ? 0 : const [0, 0, 1, 0, 0, 2, 0][(runde * 5 + i * 3) % 7];
    final bogen = _hole();
    if (bogen == null) {
      c
        ..save()
        ..translate(o.dx, o.dy);
      _einer(c, wer, kopf);
      return c.restore();
    }
    final n = wer * _kopf.length + kopf;
    c.drawImageRect(bogen, Rect.fromLTWH(n % _jeZeile * _feld.width * _dichte, n ~/ _jeZeile * _feld.height * _dichte, _feld.width * _dichte, _feld.height * _dichte), _feld.shift(o), _pinsel);
  }

  /// Gerade Reihen hintereinander: [reihen] mal [je] Leute ab ([x], [y]), jede Reihe entlang der y-Achse.
  static Iterable<(double, double)> reihen(double x, double y, {required int reihen, required int je, double abstand = 1.15, double luecke = 0.86}) sync* {
    for (var r = 0; r < reihen; r++) {
      for (var i = 0; i < je; i++) {
        // Niemand sitzt ganz genau auf dem Strich.
        yield (x + r * abstand + ((r * 7 + i * 5) % 5 - 2) * 0.03, y + i * luecke + ((r * 3 + i * 11) % 7 - 3) * 0.025);
      }
    }
  }
}
