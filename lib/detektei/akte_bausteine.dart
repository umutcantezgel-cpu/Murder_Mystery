import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../meta/meta_store.dart' show AkteStand;
import '../stil/mappe/material.dart' show MaterialZufall;
import '../stil/stil.dart';
import 'akten.dart';

/// Ton einer Akte in Worten (`spuk` → „Spuk“); unbekannte Töne erscheinen, wie sie in der Datei stehen.
String akteTonText(L l, String ton) => switch (ton) {
      'spuk' => l.detektei_ton_spuk,
      'noir' => l.detektei_ton_noir,
      'humor' => l.detektei_ton_humor,
      'abenteuer' => l.detektei_ton_abenteuer,
      _ => ton,
    };

/// Kürzel im Siegel einer Akte: das des Akten-Stils, sonst die ersten Buchstaben des Titels.
String akteSigel(AkteInfo akte) {
  final stil = AkteStil.fuer(akte.id);
  return stil.id.isEmpty ? akte.kuerzel : stil.sigel;
}

/// Enden, nach denen eine Akte als gelöst gilt.
const _geloesteEnden = {'ende_meister', 'ende_teilerfolg'};

/// Trägt die Akte den Stempel „Gelöst“?
bool akteGeloest(AkteStand? stand) => stand != null && stand.enden.any(_geloesteEnden.contains);

/// Samen aus den Zeichen einer Kennung (nie `String.hashCode`, das wechselt je Lauf).
int akteSamen(String id) => id.codeUnits.fold(11, (a, b) => (a * 31 + b) & 0xffffff);

/// Akzent einer Akte als Tinte auf Papier: dunkel genug zum Lesen.
Color akteTinte(AkteStil stil) => Color.lerp(stil.akzent, MRoh.tinte, 0.62)!;

/// Wie viele Blätter hinter einer Mappe der Breite [breite] hervorlugen: Auf breiten
/// Mappen hebt die Schräglage jedes weiteren Blatts dessen Kante über den Reiter, darum
/// dort nur eines (bis `MAktenmappe` die Blätter unter den Reiter legt).
int mappenBlaetter(double breite) => breite > 520 ? 1 : 2;

/// Das Bild einer Akte: ein nächtliches Tatortfoto in den Farben der Akte
/// (Gewölbe mit Kerze, Burg im Mond, Herrenhaus im Gewitter, Zug im Schnee,
/// Motel im Neonregen), mit Korn und Vignette. Füllt den verfügbaren Platz.
/// Unbekannte Akten zeigen ihr Siegel als Prägung; [siegel] ist dessen Durchmesser.
class AkteDeckel extends StatelessWidget {
  const AkteDeckel({super.key, required this.akte, this.siegel = 56});

  final AkteInfo akte;
  final double siegel;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _TatortMaler(AkteStil.fuer(akte.id), sigel: akteSigel(akte), siegel: siegel),
            child: const SizedBox.expand(),
          ),
        ),
      );
}

/// Malt das Tatortfoto einer Akte: Szene in den Farben der Akte, darüber
/// Lichtschein, Korn, Kratzer und Vignette wie bei einem alten Abzug.
class _TatortMaler extends CustomPainter {
  _TatortMaler(this.stil, {required this.sigel, required this.siegel});

  final AkteStil stil;
  final String sigel;
  final double siegel;

  Color get _licht => stil.akzent2 ?? stil.akzentHell;
  Color get _schatten => Color.lerp(stil.hintergrund, Colors.black, 0.62)!;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRect(rect);
    // Grund: ein Nachthimmel bzw. Raum in den Farben der Akte.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          [Color.lerp(stil.hintergrund, stil.akzent, 0.32)!, Color.lerp(stil.hintergrund, stil.akzent, 0.1)!, _schatten],
          const [0, 0.55, 1],
        ),
    );
    final z = MaterialZufall(akteSamen(stil.id.isEmpty ? sigel : stil.id) + w.round());
    switch (stil.id) {
      case 'schlosskeller':
        _gewoelbekeller(canvas, w, h);
      case 'gewoelbe':
        _burg(canvas, w, h, z);
      case 'ravensmoor':
        _herrenhaus(canvas, w, h, z);
      case 'nachtexpress':
        _zug(canvas, w, h, z);
      case 'blue_palm':
        _motel(canvas, w, h, z);
      case 'sendeschluss':
        _fernsehstudio(canvas, w, h);
      case 'abendfrieden':
        _kleingarten(canvas, w, h, z);
      case 'siegel':
        _wuestengrab(canvas, w, h, z);
      case 'zartbitter':
        _schokoladenfabrik(canvas, w, h, z);
      case 'maskenball':
        _palazzo(canvas, w, h, z);
      default:
        _praegung(canvas, w, h);
    }
    // Korn und Staub des Abzugs.
    final korn = Paint();
    final n = (w * h / 24).clamp(60, 5000).toInt();
    for (var i = 0; i < n; i++) {
      korn.color = (z.naechste() < 0.5 ? Colors.black : Colors.white).withValues(alpha: z.zwischen(0.03, 0.11));
      canvas.drawCircle(Offset(z.naechste() * w, z.naechste() * h), z.zwischen(0.3, 0.9), korn);
    }
    final kratzer = Paint()
      ..strokeWidth = 0.6
      ..color = Colors.white.withValues(alpha: 0.08);
    for (var i = 0; i < 3; i++) {
      final x = z.naechste() * w;
      canvas.drawLine(Offset(x, z.zwischen(0, h * 0.4)), Offset(x + z.zwischen(-3, 3), z.zwischen(h * 0.5, h)), kratzer);
    }
    // Vignette und ein Hauch Sepia.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          rect.center,
          size.longestSide * 0.72,
          [Colors.transparent, Colors.black.withValues(alpha: 0.62)],
          const [0.45, 1],
        ),
    );
    canvas.drawRect(rect, Paint()..color = const Color(0x147A5A2A));
    canvas.restore();
  }

  /// Ein schwacher Lichtkegel an [mitte] mit Radius [r].
  void _schein(Canvas canvas, Offset mitte, double r, Color farbe, [double staerke = 0.55]) {
    canvas.drawCircle(
      mitte,
      r,
      Paint()..shader = ui.Gradient.radial(mitte, r, [farbe.withValues(alpha: staerke), farbe.withValues(alpha: 0)]),
    );
  }

  /// Schlosskeller: ein Gewölbegang mit Bögen, hinten eine Kerze auf der Tafel.
  void _gewoelbekeller(Canvas canvas, double w, double h) {
    final hinten = Offset(w * 0.5, h * 0.6);
    _schein(canvas, hinten, h * 0.75, _licht, 0.7);
    final wand = Paint()..color = _schatten;
    // Drei Bögen, die nach hinten kleiner werden.
    for (final (breite, oben, kampfer, deckung) in [(0.98, 0.04, 0.42, 1.0), (0.66, 0.2, 0.52, 0.75), (0.4, 0.33, 0.6, 0.55)]) {
      final l = w * (0.5 - breite / 2), r = w * (0.5 + breite / 2);
      final bogen = Path()
        ..moveTo(l, h)
        ..lineTo(l, h * kampfer)
        ..quadraticBezierTo(w * 0.5, h * (oben - (kampfer - oben) * 0.9), r, h * kampfer)
        ..lineTo(r, h)
        ..close();
      final rahmen = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Rect.fromLTWH(0, 0, w, h))
        ..addPath(bogen, Offset.zero);
      canvas.drawPath(rahmen, wand..color = _schatten.withValues(alpha: deckung));
    }
    // Boden und die lange Tafel.
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.82, w, h * 0.18),
      Paint()..shader = ui.Gradient.linear(Offset(0, h * 0.82), Offset(0, h), [_schatten.withValues(alpha: 0.6), _schatten]),
    );
    canvas.drawRect(Rect.fromLTWH(w * 0.3, h * 0.7, w * 0.4, h * 0.05), Paint()..color = _schatten);
    canvas.drawRect(Rect.fromLTWH(w * 0.33, h * 0.75, w * 0.02, h * 0.12), Paint()..color = _schatten);
    canvas.drawRect(Rect.fromLTWH(w * 0.65, h * 0.75, w * 0.02, h * 0.12), Paint()..color = _schatten);
    // Kerze mit Flamme.
    final kerze = Offset(w * 0.5, h * 0.66);
    canvas.drawRect(Rect.fromCenter(center: kerze, width: w * 0.022, height: h * 0.07), Paint()..color = Color.lerp(_licht, Colors.white, 0.4)!);
    _schein(canvas, kerze.translate(0, -h * 0.06), h * 0.14, Colors.white, 0.75);
    _schein(canvas, kerze.translate(0, -h * 0.06), h * 0.28, _licht, 0.5);
  }

  /// Gewölbe: Burg Schartenfels auf dem Berg im Mondlicht, Nebel im Tal.
  void _burg(Canvas canvas, double w, double h, MaterialZufall z) {
    final mond = Offset(w * 0.76, h * 0.24);
    final r = math.min(w, h) * 0.11;
    _schein(canvas, mond, r * 4, stil.akzentHell, 0.35);
    canvas.drawCircle(mond, r, Paint()..color = Color.lerp(stil.akzentHell, Colors.white, 0.55)!);
    final schatten = Paint()..color = _schatten;
    final berg = Path()
      ..moveTo(0, h * 0.86)
      ..quadraticBezierTo(w * 0.22, h * 0.62, w * 0.44, h * 0.62)
      ..quadraticBezierTo(w * 0.7, h * 0.64, w, h * 0.8)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    // Mauer mit Zinnen und zwei Türme.
    void zinnen(double l, double r, double oben, double unten) {
      final p = Path()..moveTo(l, unten);
      p.lineTo(l, oben);
      final schritt = (r - l) / 7;
      for (var x = l; x < r - 0.1; x += schritt) {
        p
          ..lineTo(x, oben - h * 0.03)
          ..lineTo(x + schritt * 0.5, oben - h * 0.03)
          ..lineTo(x + schritt * 0.5, oben)
          ..lineTo(math.min(x + schritt, r), oben);
      }
      p
        ..lineTo(r, unten)
        ..close();
      canvas.drawPath(p, schatten);
    }

    zinnen(w * 0.26, w * 0.62, h * 0.47, h * 0.66);
    zinnen(w * 0.3, w * 0.4, h * 0.27, h * 0.5);
    zinnen(w * 0.53, w * 0.6, h * 0.36, h * 0.5);
    canvas.drawPath(berg, schatten);
    final fenster = Paint()..color = Color.lerp(_licht, Colors.white, 0.3)!;
    canvas.drawRect(Rect.fromLTWH(w * 0.34, h * 0.34, w * 0.02, h * 0.04), fenster);
    canvas.drawRect(Rect.fromLTWH(w * 0.46, h * 0.53, w * 0.018, h * 0.035), fenster);
    _schein(canvas, Offset(w * 0.47, h * 0.55), h * 0.08, _licht, 0.5);
    // Eisnebel im Tal.
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.72, w, h * 0.2),
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, h * 0.72), Offset(0, h * 0.92), [
          stil.akzentHell.withValues(alpha: 0),
          stil.akzentHell.withValues(alpha: 0.22),
          stil.akzentHell.withValues(alpha: 0),
        ], const [
          0,
          0.5,
          1
        ]),
    );
  }

  /// Ravensmoor: das Herrenhaus im Gewitter, ein Blitz, Regenschnüre.
  void _herrenhaus(Canvas canvas, double w, double h, MaterialZufall z) {
    final blitz = Path()
      ..moveTo(w * 0.2, 0)
      ..lineTo(w * 0.16, h * 0.14)
      ..lineTo(w * 0.22, h * 0.15)
      ..lineTo(w * 0.15, h * 0.34);
    _schein(canvas, Offset(w * 0.18, h * 0.12), h * 0.5, stil.akzentHell, 0.4);
    canvas.drawPath(
      blitz,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, w * 0.008)
        ..color = Colors.white.withValues(alpha: 0.85),
    );
    final haus = Paint()..color = _schatten;
    final p = Path()
      ..moveTo(w * 0.1, h * 0.86)
      ..lineTo(w * 0.1, h * 0.52)
      ..lineTo(w * 0.27, h * 0.36)
      ..lineTo(w * 0.42, h * 0.52)
      ..lineTo(w * 0.45, h * 0.52)
      ..lineTo(w * 0.45, h * 0.4)
      ..lineTo(w * 0.5, h * 0.27)
      ..lineTo(w * 0.55, h * 0.4)
      ..lineTo(w * 0.55, h * 0.52)
      ..lineTo(w * 0.58, h * 0.52)
      ..lineTo(w * 0.73, h * 0.36)
      ..lineTo(w * 0.9, h * 0.52)
      ..lineTo(w * 0.9, h * 0.86)
      ..close();
    canvas.drawPath(p, haus);
    canvas.drawRect(Rect.fromLTWH(w * 0.2, h * 0.33, w * 0.03, h * 0.08), haus);
    canvas.drawRect(Rect.fromLTWH(w * 0.78, h * 0.34, w * 0.03, h * 0.08), haus);
    // Fenster: einige erleuchtet.
    final hell = Paint()..color = Color.lerp(stil.akzentHell, const Color(0xFFFFE2A0), 0.6)!;
    final dunkel = Paint()..color = Colors.black.withValues(alpha: 0.35);
    for (var reihe = 0; reihe < 2; reihe++) {
      for (var i = 0; i < 6; i++) {
        final x = w * (0.15 + i * 0.125);
        final y = h * (0.58 + reihe * 0.13);
        canvas.drawRect(Rect.fromLTWH(x, y, w * 0.035, h * 0.07), z.naechste() < 0.35 ? hell : dunkel);
      }
    }
    canvas.drawRect(Rect.fromLTWH(0, h * 0.84, w, h * 0.16), haus);
    final regen = Paint()
      ..strokeWidth = 0.7
      ..color = stil.akzentHell.withValues(alpha: 0.22);
    for (var i = 0; i < (w / 3).clamp(12, 120); i++) {
      final x = z.naechste() * w * 1.2, y = z.naechste() * h;
      canvas.drawLine(Offset(x, y), Offset(x - h * 0.05, y + h * 0.12), regen);
    }
  }

  /// Nachtexpress: Lok und Schlafwagen im Schneetreiben vor den Bergen.
  void _zug(Canvas canvas, double w, double h, MaterialZufall z) {
    final berge = Path()
      ..moveTo(0, h * 0.62)
      ..lineTo(w * 0.18, h * 0.32)
      ..lineTo(w * 0.34, h * 0.52)
      ..lineTo(w * 0.52, h * 0.26)
      ..lineTo(w * 0.74, h * 0.5)
      ..lineTo(w * 0.88, h * 0.36)
      ..lineTo(w, h * 0.46)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(berge, Paint()..color = Color.lerp(_schatten, stil.akzentHell, 0.16)!);
    final zug = Paint()..color = _schatten;
    // Schlafwagen mit gewölbtem Dach.
    canvas.drawRRect(RRect.fromLTRBR(w * 0.04, h * 0.5, w * 0.6, h * 0.78, Radius.circular(h * 0.05)), zug);
    // Lok mit Kessel, Führerhaus und Schornstein.
    canvas.drawRect(Rect.fromLTRB(w * 0.62, h * 0.56, w * 0.88, h * 0.78), zug);
    canvas.drawRect(Rect.fromLTRB(w * 0.62, h * 0.46, w * 0.72, h * 0.6), zug);
    canvas.drawRect(Rect.fromLTRB(w * 0.8, h * 0.46, w * 0.84, h * 0.57), zug);
    final licht = Paint()..color = Color.lerp(_licht, const Color(0xFFFFE6A8), 0.5)!;
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(Rect.fromLTWH(w * (0.08 + i * 0.085), h * 0.56, w * 0.05, h * 0.07), licht);
    }
    final lampe = Offset(w * 0.9, h * 0.64);
    _schein(canvas, lampe, h * 0.35, const Color(0xFFFFE6A8), 0.55);
    canvas.drawCircle(lampe, h * 0.02, Paint()..color = Colors.white);
    // Räder und Gleis.
    for (var i = 0; i < 7; i++) {
      canvas.drawCircle(Offset(w * (0.1 + i * 0.12), h * 0.8), h * 0.035, zug);
    }
    canvas.drawRect(Rect.fromLTWH(0, h * 0.83, w, h * 0.17), Paint()..color = Color.lerp(_schatten, Colors.white, 0.08)!);
    final schnee = Paint()..color = Colors.white.withValues(alpha: 0.7);
    for (var i = 0; i < (w * h / 260).clamp(20, 300); i++) {
      canvas.drawCircle(Offset(z.naechste() * w, z.naechste() * h), z.zwischen(0.5, 1.6), schnee);
    }
  }

  /// Blue Palm: das Motel mit Neonschild, Palmen im Sturm, Regen.
  void _motel(Canvas canvas, double w, double h, MaterialZufall z) {
    final dunkel = Paint()..color = _schatten;
    canvas.drawRect(Rect.fromLTRB(w * 0.04, h * 0.56, w * 0.7, h * 0.8), dunkel);
    final tuer = Paint()..color = Color.lerp(stil.akzent, Colors.white, 0.2)!.withValues(alpha: 0.55);
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(Rect.fromLTWH(w * (0.08 + i * 0.12), h * 0.63, w * 0.05, h * 0.12), i == 3 ? tuer : (Paint()..color = Colors.black.withValues(alpha: 0.4)));
    }
    // Neonschild am Mast.
    final rosa = stil.akzent2 ?? stil.akzentHell;
    canvas.drawRect(Rect.fromLTRB(w * 0.82, h * 0.42, w * 0.84, h * 0.8), dunkel);
    final schild = RRect.fromLTRBR(w * 0.72, h * 0.18, w * 0.94, h * 0.42, Radius.circular(h * 0.03));
    _schein(canvas, schild.center, h * 0.32, rosa, 0.45);
    canvas.drawRRect(schild, Paint()..color = Colors.black.withValues(alpha: 0.55));
    canvas.drawRRect(
      schild.deflate(h * 0.025),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, h * 0.018)
        ..color = rosa,
    );
    canvas.drawLine(
      Offset(w * 0.75, h * 0.3),
      Offset(w * 0.91, h * 0.3),
      Paint()
        ..strokeWidth = math.max(1, h * 0.014)
        ..color = stil.akzentHell,
    );
    // Palme: Stamm und Wedel.
    final stamm = Path()
      ..moveTo(w * 0.18, h * 0.82)
      ..quadraticBezierTo(w * 0.2, h * 0.5, w * 0.3, h * 0.24);
    canvas.drawPath(
      stamm,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, w * 0.022)
        ..strokeCap = StrokeCap.round
        ..color = _schatten,
    );
    final wedel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, w * 0.014)
      ..strokeCap = StrokeCap.round
      ..color = _schatten;
    final krone = Offset(w * 0.3, h * 0.24);
    for (final (dx, dy) in [(-0.18, 0.12), (-0.1, 0.18), (0.14, 0.14), (0.2, 0.06), (-0.16, -0.02), (0.04, -0.08)]) {
      final ende = krone.translate(w * dx, h * dy);
      canvas.drawPath(
        Path()
          ..moveTo(krone.dx, krone.dy)
          ..quadraticBezierTo(krone.dx + w * dx * 0.5, krone.dy - h * 0.08, ende.dx, ende.dy),
        wedel,
      );
    }
    canvas.drawRect(Rect.fromLTWH(0, h * 0.8, w, h * 0.2), Paint()..color = Color.lerp(_schatten, stil.akzent, 0.12)!);
    // Spiegelung des Neons auf dem nassen Boden.
    _schein(canvas, Offset(w * 0.83, h * 0.9), h * 0.16, rosa, 0.3);
    final regen = Paint()
      ..strokeWidth = 0.7
      ..color = Colors.white.withValues(alpha: 0.2);
    for (var i = 0; i < (w / 3).clamp(12, 120); i++) {
      final x = z.naechste() * w * 1.2, y = z.naechste() * h;
      canvas.drawLine(Offset(x, y), Offset(x - h * 0.06, y + h * 0.13), regen);
    }
  }

  /// Abendfrieden: Parzelle mit Laube und schnurgerader Hecke, Lampions, hinten das Gewitter.
  void _kleingarten(Canvas canvas, double w, double h, MaterialZufall z) {
    final m = math.min(w, h);
    final laterne = stil.akzent2 ?? _licht;
    // Wetterleuchten hinter dem Bahndamm.
    _schein(canvas, Offset(w * 0.8, h * 0.2), m * 0.6, const Color(0xFFB9CBE8), 0.34);
    for (final (x, y, r) in const [(0.68, 0.08, 0.3), (0.82, 0.02, 0.36), (0.97, 0.08, 0.32), (0.55, 0.0, 0.26)]) {
      _schein(canvas, Offset(w * x, h * y), m * r, _schatten, 0.8);
    }
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.84, 0)
        ..lineTo(w * 0.81, h * 0.11)
        ..lineTo(w * 0.85, h * 0.12)
        ..lineTo(w * 0.8, h * 0.28)
        ..lineTo(w * 0.83, h * 0.29)
        ..lineTo(w * 0.8, h * 0.42),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, m * 0.009)
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white.withValues(alpha: 0.75),
    );
    final dunkel = Paint()..color = _schatten;
    // Der Bahndamm und die Hecke, oben wie mit dem Lineal geschnitten.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.5)
        ..quadraticBezierTo(w * 0.5, h * 0.45, w, h * 0.5)
        ..lineTo(w, h * 0.7)
        ..lineTo(0, h * 0.7)
        ..close(),
      Paint()..color = _schatten.withValues(alpha: 0.6),
    );
    final hecke = Rect.fromLTRB(0, h * 0.56, w, h * 0.78);
    final gruen = Color.lerp(_schatten, stil.akzent, 0.26)!;
    canvas.drawRect(hecke, Paint()..color = gruen);
    final blatt = Paint();
    final blaetter = (w * h * 0.22 / (m * m * 0.0007)).clamp(80, 900).toInt();
    for (var i = 0; i < blaetter; i++) {
      final y = z.zwischen(hecke.top + m * 0.012, hecke.bottom);
      blatt.color = Color.lerp(gruen, z.naechste() < 0.35 ? stil.akzent : _schatten, z.zwischen(0.1, 0.45))!;
      canvas.drawCircle(Offset(z.naechste() * w, y), m * z.zwischen(0.007, 0.014), blatt);
    }
    canvas.drawRect(Rect.fromLTWH(0, hecke.top, w, m * 0.01), Paint()..color = Color.lerp(gruen, stil.akzentHell, 0.35)!);
    // Rasen und Kiesweg zur Laube.
    canvas.drawRect(
      Rect.fromLTRB(0, h * 0.78, w, h),
      Paint()..shader = ui.Gradient.linear(Offset(0, h * 0.78), Offset(0, h), [Color.lerp(_schatten, stil.akzent, 0.17)!, _schatten]),
    );
    final laube = Offset(w * 0.5 - m * 0.16, h * 0.8);
    canvas.drawPath(
      Path()
        ..moveTo(laube.dx - m * 0.05, laube.dy)
        ..lineTo(laube.dx + m * 0.06, laube.dy)
        ..quadraticBezierTo(laube.dx + m * 0.12, h * 0.9, laube.dx + m * 0.34, h)
        ..lineTo(laube.dx, h)
        ..quadraticBezierTo(laube.dx - m * 0.04, h * 0.9, laube.dx - m * 0.05, laube.dy)
        ..close(),
      Paint()..color = Color.lerp(_schatten, laterne, 0.24)!,
    );
    // Die Laube mit Vordach, Tür und warmem Fenster.
    final wand = Rect.fromLTRB(laube.dx - m * 0.27, laube.dy - m * 0.3, laube.dx + m * 0.27, laube.dy);
    canvas.drawRect(wand, Paint()..color = Color.lerp(_schatten, const Color(0xFF7A5236), 0.42)!);
    final fuge = Paint()
      ..strokeWidth = math.max(0.5, m * 0.004)
      ..color = Colors.black.withValues(alpha: 0.4);
    for (var y = wand.top + m * 0.04; y < wand.bottom; y += m * 0.04) {
      canvas.drawLine(Offset(wand.left, y), Offset(wand.right, y), fuge);
    }
    canvas.drawPath(
      Path()
        ..moveTo(wand.left - m * 0.06, wand.top + m * 0.02)
        ..lineTo(laube.dx, wand.top - m * 0.19)
        ..lineTo(wand.right + m * 0.06, wand.top + m * 0.02)
        ..close(),
      dunkel,
    );
    final warm = Color.lerp(laterne, Colors.white, 0.35)!;
    final fenster = Rect.fromLTWH(laube.dx + m * 0.09, wand.top + m * 0.08, m * 0.12, m * 0.1);
    _schein(canvas, fenster.center, m * 0.26, laterne, 0.6);
    canvas.drawRect(fenster, Paint()..color = warm);
    canvas.drawLine(fenster.topCenter, fenster.bottomCenter, fuge..strokeWidth = math.max(1, m * 0.009));
    canvas.drawLine(fenster.centerLeft, fenster.centerRight, fuge);
    canvas.drawRect(Rect.fromLTRB(laube.dx - m * 0.05, wand.top + m * 0.08, laube.dx + m * 0.05, laube.dy), dunkel);
    // Die Glocke, die stumm blieb, am Pfosten vor dem Weg.
    final pfosten = Offset(w * 0.5 + m * 0.3, h * 0.88);
    final holz = Paint()
      ..strokeWidth = m * 0.024
      ..strokeCap = StrokeCap.round
      ..color = Colors.black.withValues(alpha: 0.9);
    canvas.drawLine(pfosten, pfosten.translate(0, -m * 0.42), holz);
    canvas.drawLine(pfosten.translate(0, -m * 0.4), pfosten.translate(-m * 0.13, -m * 0.4), holz);
    final glocke = pfosten.translate(-m * 0.1, -m * 0.36);
    _schein(canvas, glocke.translate(0, m * 0.04), m * 0.16, laterne, 0.35);
    canvas.drawPath(
      Path()
        ..moveTo(glocke.dx - m * 0.022, glocke.dy)
        ..quadraticBezierTo(glocke.dx - m * 0.034, glocke.dy + m * 0.07, glocke.dx - m * 0.06, glocke.dy + m * 0.095)
        ..lineTo(glocke.dx + m * 0.06, glocke.dy + m * 0.095)
        ..quadraticBezierTo(glocke.dx + m * 0.034, glocke.dy + m * 0.07, glocke.dx + m * 0.022, glocke.dy)
        ..close(),
      Paint()..color = Color.lerp(laterne, _schatten, 0.22)!,
    );
    canvas.drawCircle(glocke.translate(0, m * 0.105), m * 0.015, Paint()..color = Color.lerp(laterne, _schatten, 0.4)!);
    // Zwei Schnüre mit Lampions quer über den Garten.
    final schnur = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.7, m * 0.005)
      ..color = Colors.black.withValues(alpha: 0.75);
    const farben = [Color(0xFFF2A14A), Color(0xFFE2695A), Color(0xFFF4D58A), Color(0xFF9CC479)];
    for (final (links, tief, rechts, anzahl, dicke) in [(0.1, 0.36, 0.2, 6, 0.036), (0.3, 0.5, 0.28, 3, 0.052)]) {
      final a = Offset(-w * 0.02, h * links), c = Offset(w * 0.5, h * tief), b = Offset(w * 1.02, h * rechts);
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(c.dx, c.dy, b.dx, b.dy),
        schnur,
      );
      for (var i = 0; i < anzahl; i++) {
        final t = (i + 0.5) / anzahl;
        final p = a * ((1 - t) * (1 - t)) + c * (2 * t * (1 - t)) + b * (t * t);
        final mitte = p.translate(0, m * dicke * 1.3), farbe = farben[(i + anzahl) % farben.length];
        _schein(canvas, mitte, m * dicke * 3.4, farbe, 0.5);
        canvas.drawOval(Rect.fromCenter(center: mitte, width: m * dicke * 1.9, height: m * dicke * 2.2), Paint()..color = Color.lerp(farbe, Colors.white, 0.18)!);
        final rippe = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.4, m * 0.003)
          ..color = Colors.black.withValues(alpha: 0.28);
        for (final s in const [-0.55, 0.0, 0.55]) {
          final y = mitte.dy + s * m * dicke;
          final halb = m * dicke * 0.95 * math.sqrt(1 - s * s * 0.8);
          canvas.drawLine(Offset(mitte.dx - halb, y), Offset(mitte.dx + halb, y), rippe);
        }
        canvas.drawRect(Rect.fromCenter(center: mitte.translate(0, -m * dicke * 1.1), width: m * dicke * 0.7, height: m * dicke * 0.25), dunkel);
      }
    }
  }

  /// Das rote Siegel: Lager im Tal des Mondes, im Fels die Grabtür mit dem heilen Siegel.
  void _wuestengrab(Canvas canvas, double w, double h, MaterialZufall z) {
    final m = math.min(w, h);
    final sand = stil.akzent2 ?? stil.akzentHell;
    // Sterne und der große Mond.
    final stern = Paint();
    for (var i = 0; i < 46; i++) {
      stern.color = Colors.white.withValues(alpha: z.zwischen(0.25, 0.8));
      canvas.drawCircle(Offset(z.naechste() * w, z.naechste() * h * 0.46), m * z.zwischen(0.0018, 0.005), stern);
    }
    final mond = Offset(w * 0.5 - m * 0.3, h * 0.2);
    _schein(canvas, mond, m * 0.55, sand, 0.4);
    canvas.drawCircle(mond, m * 0.1, Paint()..color = Color.lerp(sand, Colors.white, 0.6)!);
    // Ferne Dünen.
    void duene(double links, double hoch, double rechts, Color farbe) => canvas.drawPath(
          Path()
            ..moveTo(0, h * links)
            ..cubicTo(w * 0.25, h * hoch, w * 0.45, h * (hoch + 0.1), w, h * rechts)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          Paint()..color = farbe,
        );
    duene(0.56, 0.44, 0.6, Color.lerp(_schatten, sand, 0.2)!);
    duene(0.7, 0.6, 0.66, Color.lerp(_schatten, sand, 0.3)!);
    // Der Fels mit der Grabtür.
    final fuss = h * 0.84, tuer = Offset(w * 0.5 + m * 0.24, fuss);
    canvas.drawPath(
      Path()
        ..moveTo(tuer.dx - m * 0.4, fuss)
        ..lineTo(tuer.dx - m * 0.33, fuss - m * 0.3)
        ..lineTo(tuer.dx - m * 0.22, fuss - m * 0.4)
        ..lineTo(tuer.dx - m * 0.16, fuss - m * 0.6)
        ..lineTo(tuer.dx + m * 0.08, fuss - m * 0.66)
        ..lineTo(tuer.dx + m * 0.2, fuss - m * 0.58)
        ..lineTo(math.max(w, tuer.dx + m * 0.3), fuss - m * 0.7)
        ..lineTo(math.max(w, tuer.dx + m * 0.3), fuss)
        ..close(),
      Paint()..color = Color.lerp(_schatten, const Color(0xFF8A5A3A), 0.26)!,
    );
    final riss = Paint()
      ..strokeWidth = math.max(0.6, m * 0.005)
      ..color = Colors.black.withValues(alpha: 0.4);
    for (final (x, y, dx, dy) in const [(-0.28, 0.3, 0.04, 0.12), (-0.15, 0.55, 0.05, 0.1), (0.2, 0.54, -0.03, 0.14), (0.24, 0.3, 0.02, 0.16)]) {
      canvas.drawLine(tuer.translate(m * x, -m * y), tuer.translate(m * (x + dx), -m * (y - dy)), riss);
    }
    // Türrahmen aus hellem Stein, darin die versiegelte Platte.
    _schein(canvas, tuer.translate(0, -m * 0.2), m * 0.42, sand, 0.42);
    final stein = Paint()..color = Color.lerp(_schatten, sand, 0.62)!;
    canvas.drawPath(
      Path()
        ..moveTo(tuer.dx - m * 0.17, fuss)
        ..lineTo(tuer.dx - m * 0.145, fuss - m * 0.4)
        ..lineTo(tuer.dx + m * 0.145, fuss - m * 0.4)
        ..lineTo(tuer.dx + m * 0.17, fuss)
        ..close(),
      stein,
    );
    canvas.drawRect(Rect.fromLTRB(tuer.dx - m * 0.185, fuss - m * 0.45, tuer.dx + m * 0.185, fuss - m * 0.395), Paint()..color = Color.lerp(_schatten, sand, 0.78)!);
    final platte = Rect.fromLTRB(tuer.dx - m * 0.1, fuss - m * 0.345, tuer.dx + m * 0.1, fuss);
    canvas.drawRect(platte, Paint()..color = Color.lerp(_schatten, sand, 0.32)!);
    canvas.drawLine(platte.topCenter, platte.bottomCenter, riss);
    // Geflügelte Sonne im Sturz.
    final sonne = Offset(tuer.dx, fuss - m * 0.422);
    canvas.drawOval(Rect.fromCenter(center: sonne, width: m * 0.24, height: m * 0.018), Paint()..color = _schatten.withValues(alpha: 0.6));
    canvas.drawCircle(sonne, m * 0.018, Paint()..color = stil.akzent);
    // Kordel und das rote Siegel.
    final siegelMitte = Offset(tuer.dx, fuss - m * 0.19);
    canvas.drawLine(
      Offset(platte.left, siegelMitte.dy),
      Offset(platte.right, siegelMitte.dy),
      Paint()
        ..strokeWidth = math.max(1, m * 0.012)
        ..color = Color.lerp(sand, Colors.white, 0.2)!,
    );
    _schein(canvas, siegelMitte, m * 0.15, stil.akzent, 0.7);
    canvas.drawCircle(siegelMitte, m * 0.05, Paint()..color = const Color(0xFFB8321F));
    canvas.drawCircle(
      siegelMitte,
      m * 0.034,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.7, m * 0.007)
        ..color = const Color(0xFF6E1710),
    );
    // Vordergrund aus Sand.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.84)
        ..quadraticBezierTo(w * 0.5, h * 0.8, w, h * 0.85)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..shader = ui.Gradient.linear(Offset(0, h * 0.8), Offset(0, h), [Color.lerp(_schatten, sand, 0.42)!, Color.lerp(_schatten, sand, 0.1)!]),
    );
    // Zwei Zelte, von innen beleuchtet.
    void zelt(Offset fuss, double g) {
      _schein(canvas, fuss.translate(0, -g * 0.3), g * 1.0, _licht, 0.45);
      canvas.drawPath(
        Path()
          ..moveTo(fuss.dx - g * 0.62, fuss.dy)
          ..quadraticBezierTo(fuss.dx - g * 0.18, fuss.dy - g * 0.34, fuss.dx, fuss.dy - g * 0.8)
          ..quadraticBezierTo(fuss.dx + g * 0.18, fuss.dy - g * 0.34, fuss.dx + g * 0.62, fuss.dy)
          ..close(),
        Paint()..shader = ui.Gradient.radial(fuss.translate(0, -g * 0.12), g * 0.8, [Color.lerp(_licht, Colors.white, 0.35)!, Color.lerp(sand, _schatten, 0.42)!]),
      );
      canvas.drawPath(
        Path()
          ..moveTo(fuss.dx - g * 0.13, fuss.dy)
          ..lineTo(fuss.dx, fuss.dy - g * 0.52)
          ..lineTo(fuss.dx + g * 0.13, fuss.dy)
          ..close(),
        Paint()..color = _schatten.withValues(alpha: 0.85),
      );
    }

    zelt(Offset(w * 0.5 - m * 0.24, h * 0.79), m * 0.26);
    zelt(Offset(w * 0.5 - m * 0.46, h * 0.86), m * 0.36);
    // Eine elektrische Lampe auf dem Weg zum Grab.
    final lampe = Offset(w * 0.5 - m * 0.02, h * 0.9);
    _schein(canvas, lampe.translate(0, -m * 0.05), m * 0.22, _licht, 0.55);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: lampe.translate(0, -m * 0.035), width: m * 0.036, height: m * 0.06), Radius.circular(m * 0.012)), Paint()..color = Color.lerp(_licht, Colors.white, 0.5)!);
    canvas.drawRect(Rect.fromCenter(center: lampe, width: m * 0.055, height: m * 0.016), Paint()..color = _schatten);
    canvas.drawRect(Rect.fromCenter(center: lampe.translate(0, -m * 0.07), width: m * 0.045, height: m * 0.014), Paint()..color = _schatten);
  }

  /// Schokoladenfabrik: ein leerer Probierstuhl mitten im glatten Boden, dahinter Kupferkessel und Schnee.
  void _schokoladenfabrik(Canvas canvas, double w, double h, MaterialZufall z) {
    final m = math.min(w, h), karamell = stil.akzent2 ?? stil.akzentHell, boden = h * 0.66;
    const kakao = Color(0xFF2A140C), kupfer = Color(0xFFC46F3E);
    // Hohe Bogenfenster, dahinter die Nacht und der Schnee.
    for (final x in [w * 0.5 - m * 0.62, w * 0.5, w * 0.5 + m * 0.62]) {
      final f = Rect.fromCenter(center: Offset(x, h * 0.27), width: m * 0.34, height: h * 0.4);
      final glas = Path()..addRRect(RRect.fromRectAndCorners(f, topLeft: Radius.circular(m * 0.17), topRight: Radius.circular(m * 0.17)));
      canvas.drawPath(glas, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, [const Color(0xFF1C3140), Color.lerp(const Color(0xFF3C5E6B), stil.akzent, 0.25)!]));
      canvas.save();
      canvas.clipPath(glas);
      final flocke = Paint();
      for (var i = 0; i < 26; i++) {
        flocke.color = Colors.white.withValues(alpha: z.zwischen(0.35, 0.9));
        canvas.drawCircle(Offset(f.left + z.naechste() * f.width, f.top + z.naechste() * f.height), m * z.zwischen(0.003, 0.009), flocke);
      }
      canvas.restore();
      final sprosse = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, m * 0.012)
        ..color = _schatten;
      canvas.drawPath(glas, sprosse);
      canvas.drawLine(f.topCenter, f.bottomCenter, sprosse);
      canvas.drawLine(Offset(f.left, f.center.dy), Offset(f.right, f.center.dy), sprosse);
    }
    // Der Boden aus Schokolade: glatt wie ein Spiegel.
    canvas.drawRect(Rect.fromLTRB(0, boden, w, h), Paint()..shader = ui.Gradient.linear(Offset(0, boden), Offset(0, h), [Color.lerp(kakao, karamell, 0.22)!, kakao]));
    _schein(canvas, Offset(w * 0.5, h * 0.8), m * 0.62, karamell, 0.3);
    // Zwei Kupferkessel mit Deckel, Bauch und Hahn; ihr Spiegelbild liegt im Boden.
    void kessel(double x, double g) {
      final bauch = Rect.fromCenter(center: Offset(x, boden - g * 0.42), width: g * 1.1, height: g * 0.92);
      canvas.drawOval(Rect.fromCenter(center: Offset(x, boden + g * 0.3), width: g * 1.0, height: g * 0.5), Paint()..color = kupfer.withValues(alpha: 0.16));
      canvas.drawRect(Rect.fromLTRB(x - g * 0.4, boden - g * 0.12, x + g * 0.4, boden + g * 0.03), Paint()..color = _schatten);
      canvas.drawOval(
        bauch,
        Paint()..shader = ui.Gradient.radial(bauch.center.translate(-g * 0.2, -g * 0.18), g * 0.85, [Color.lerp(kupfer, Colors.white, 0.5)!, kupfer, Color.lerp(kupfer, _schatten, 0.78)!], const [0, 0.38, 1]),
      );
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, bauch.top + g * 0.13), width: g * 0.84, height: g * 0.09), Radius.circular(g * 0.045)), Paint()..color = Color.lerp(kupfer, Colors.white, 0.28)!);
      canvas.drawRect(Rect.fromCenter(center: Offset(x, bauch.top - g * 0.22), width: g * 0.1, height: g * 0.5), Paint()..color = Color.lerp(kupfer, _schatten, 0.35)!);
      final hahn = Offset(x + (x < w / 2 ? 1 : -1) * g * 0.5, boden - g * 0.28);
      canvas.drawCircle(hahn, g * 0.075, Paint()..color = stil.akzentHell);
      canvas.drawRect(Rect.fromLTWH(hahn.dx - g * 0.025, hahn.dy, g * 0.05, g * 0.14), Paint()..color = stil.akzent);
    }

    kessel(w * 0.5 - m * 0.46, m * 0.42);
    kessel(w * 0.5 + m * 0.47, m * 0.36);
    // Lampenkegel auf den leeren Stuhl.
    final fuss = Offset(w * 0.5, h * 0.82), g = m * 0.36;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.5 - m * 0.04, 0)
        ..lineTo(w * 0.5 + m * 0.04, 0)
        ..lineTo(w * 0.5 + m * 0.4, fuss.dy)
        ..lineTo(w * 0.5 - m * 0.4, fuss.dy)
        ..close(),
      Paint()..shader = ui.Gradient.linear(Offset(0, 0), Offset(0, fuss.dy), [_licht.withValues(alpha: 0.34), _licht.withValues(alpha: 0)]),
    );
    canvas.drawOval(Rect.fromCenter(center: fuss, width: g * 1.7, height: g * 0.34), Paint()..color = _licht.withValues(alpha: 0.3));
    void stuhl(double richtung, double deckkraft) {
      final holz = Paint()..color = Color.lerp(_schatten, Colors.black, 0.4)!.withValues(alpha: deckkraft);
      double y(double v) => fuss.dy - richtung * g * v;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(Offset(fuss.dx - g * 0.26, y(1.12)), Offset(fuss.dx + g * 0.26, y(0.56))), Radius.circular(g * 0.12)), holz);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(Offset(fuss.dx - g * 0.19, y(1.04)), Offset(fuss.dx + g * 0.19, y(0.62))), Radius.circular(g * 0.08)), Paint()..color = stil.signal.withValues(alpha: 0.85 * deckkraft));
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(Offset(fuss.dx - g * 0.32, y(0.5)), Offset(fuss.dx + g * 0.32, y(0.38))), Radius.circular(g * 0.05)), holz);
      for (final x in const [-0.28, 0.2]) {
        canvas.drawRect(Rect.fromPoints(Offset(fuss.dx + g * x, y(0.4)), Offset(fuss.dx + g * (x + 0.08), y(0))), holz);
      }
    }

    stuhl(-1, 0.28);
    stuhl(1, 1);
    // Glanzlichter auf dem Boden, der noch niemanden kennt.
    final glanz = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1, m * 0.008)
      ..color = Colors.white.withValues(alpha: 0.2);
    for (final (x, y, l) in const [(-0.56, 0.75, 0.16), (0.36, 0.77, 0.2), (-0.34, 0.92, 0.22), (0.18, 0.95, 0.26)]) {
      canvas.drawLine(Offset(w * 0.5 + m * x, h * y), Offset(w * 0.5 + m * (x + l), h * y), glanz);
    }
  }

  /// Letzter Tanz: die goldene Sonnenmaske liegt allein im Licht, dahinter Spitzbogenfenster, Mond und eine Gondel.
  void _palazzo(Canvas canvas, double w, double h, MaterialZufall z) {
    final m = math.min(w, h), gold = stil.akzent, lagune = stil.akzent2 ?? stil.akzentHell, boden = h * 0.64;
    canvas.drawRect(Rect.fromLTRB(0, 0, w, boden), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, boden), [_schatten, Color.lerp(_schatten, stil.hintergrund, 0.75)!]));
    // Drei venezianische Fenster auf den Kanal hinaus.
    final fenster = [for (final x in const [-0.62, 0.0, 0.62]) Rect.fromCenter(center: Offset(w * 0.5 + m * x, h * 0.31), width: m * 0.44, height: h * 0.52)];
    Path spitz(Rect f) => Path()
      ..moveTo(f.left, f.bottom)
      ..lineTo(f.left, f.top + f.height * 0.36)
      ..cubicTo(f.left, f.top + f.height * 0.2, f.center.dx - f.width * 0.08, f.top + f.height * 0.17, f.center.dx, f.top)
      ..cubicTo(f.center.dx + f.width * 0.08, f.top + f.height * 0.17, f.right, f.top + f.height * 0.2, f.right, f.top + f.height * 0.36)
      ..lineTo(f.right, f.bottom)
      ..close();
    final wasser = h * 0.43;
    for (final f in fenster) {
      canvas.save();
      canvas.clipPath(spitz(f));
      canvas.drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, Offset(f.center.dx, wasser), [const Color(0xFF141C52), Color.lerp(const Color(0xFF4A5AA8), lagune, 0.3)!]));
      final mond = Offset(w * 0.5 + m * 0.64, h * 0.2);
      _schein(canvas, mond, m * 0.4, stil.akzentHell, 0.45);
      canvas.drawCircle(mond, m * 0.062, Paint()..color = const Color(0xFFFFF4D6));
      // Das andere Ufer mit seinen Lichtern.
      final ufer = Path()..moveTo(0, wasser);
      var x = 0.0;
      while (x < w) {
        final b = m * z.zwischen(0.08, 0.17), hoch = h * z.zwischen(0.05, 0.12);
        ufer
          ..lineTo(x, wasser - hoch)
          ..lineTo(x + b, wasser - hoch);
        x += b;
      }
      ufer
        ..lineTo(w, wasser)
        ..close();
      canvas.drawPath(ufer, Paint()..color = const Color(0xFF161B45));
      canvas.drawRect(Rect.fromLTRB(f.left, wasser, f.right, f.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, wasser), Offset(0, f.bottom), [Color.lerp(const Color(0xFF2A3A86), lagune, 0.35)!, const Color(0xFF0D1138)]));
      final licht = Paint()..color = gold.withValues(alpha: 0.75);
      for (var i = 0; i < 7; i++) {
        final p = Offset(f.left + z.naechste() * f.width, wasser - h * z.zwischen(0.015, 0.06));
        canvas.drawRect(Rect.fromCenter(center: p, width: m * 0.012, height: m * 0.018), licht);
        canvas.drawRect(Rect.fromLTWH(p.dx - m * 0.004, wasser + h * 0.012, m * 0.008, h * z.zwischen(0.02, 0.07)), Paint()..color = gold.withValues(alpha: 0.28));
      }
      canvas.restore();
    }
    // Die Gondel fährt durch das mittlere Fenster.
    canvas.save();
    canvas.clipPath(spitz(fenster[1]));
    final g = Offset(w * 0.5, wasser + h * 0.06);
    canvas.drawPath(
      Path()
        ..moveTo(g.dx - m * 0.2, g.dy - m * 0.075)
        ..quadraticBezierTo(g.dx - m * 0.16, g.dy + m * 0.028, g.dx, g.dy + m * 0.028)
        ..quadraticBezierTo(g.dx + m * 0.15, g.dy + m * 0.028, g.dx + m * 0.19, g.dy - m * 0.05)
        ..quadraticBezierTo(g.dx + m * 0.12, g.dy - m * 0.004, g.dx, g.dy - m * 0.002)
        ..quadraticBezierTo(g.dx - m * 0.14, g.dy - m * 0.006, g.dx - m * 0.2, g.dy - m * 0.075)
        ..close(),
      Paint()..color = const Color(0xFF05061A),
    );
    final mensch = Paint()..color = const Color(0xFF05061A);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(g.dx + m * 0.09, g.dy - m * 0.1, m * 0.03, m * 0.09), Radius.circular(m * 0.012)), mensch);
    canvas.drawCircle(Offset(g.dx + m * 0.105, g.dy - m * 0.115), m * 0.014, mensch);
    canvas.drawLine(Offset(g.dx + m * 0.07, g.dy - m * 0.12), Offset(g.dx + m * 0.15, g.dy + m * 0.05), mensch..strokeWidth = m * 0.008);
    canvas.restore();
    // Rahmen und Vierpässe.
    final rahmen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, m * 0.018)
      ..color = Color.lerp(_schatten, lagune, 0.3)!;
    for (final f in fenster) {
      canvas.drawPath(spitz(f), rahmen);
      canvas.drawLine(Offset(f.center.dx, f.top + f.height * 0.36), f.bottomCenter, rahmen..strokeWidth = math.max(1, m * 0.01));
      for (final (dx, dy) in const [(-0.04, 0.0), (0.04, 0.0), (0.0, -0.04), (0.0, 0.04)]) {
        canvas.drawCircle(Offset(f.center.dx + m * dx * 0.7, f.top + f.height * 0.26 + m * dy * 0.7), m * 0.024, rahmen);
      }
    }
    // Ein Boden aus Marmor, hell und dunkel im Wechsel, nach hinten enger.
    canvas.drawRect(Rect.fromLTRB(0, boden, w, h), Paint()..color = const Color(0xFF14133A));
    const reihen = 5;
    for (var r = 0; r < reihen; r++) {
      final o = boden + (h - boden) * math.pow(r / reihen, 1.6), u = boden + (h - boden) * math.pow((r + 1) / reihen, 1.6);
      for (var k = -9; k < 9; k++) {
        if ((k + r).isEven) continue;
        double x(int n, double y) => w * 0.5 + n * m * 0.17 * (0.55 + 1.5 * (y - boden) / (h - boden));
        canvas.drawPath(Path()..addPolygon([Offset(x(k, o), o), Offset(x(k + 1, o), o), Offset(x(k + 1, u), u), Offset(x(k, u), u)], true), Paint()..color = Color.lerp(const Color(0xFF14133A), lagune, 0.34)!);
      }
    }
    // Ein Lichtkegel, und darin liegt die Sonne.
    final mitte = Offset(w * 0.5, h * 0.76), r = m * 0.15;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.5 - m * 0.03, 0)
        ..lineTo(w * 0.5 + m * 0.03, 0)
        ..lineTo(w * 0.5 + m * 0.42, h * 0.86)
        ..lineTo(w * 0.5 - m * 0.42, h * 0.86)
        ..close(),
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h * 0.86), [_licht.withValues(alpha: 0.3), _licht.withValues(alpha: 0)]),
    );
    _schein(canvas, mitte, m * 0.55, gold, 0.55);
    canvas.drawOval(Rect.fromCenter(center: mitte.translate(m * 0.01, r * 1.25), width: r * 3.4, height: r * 0.7), Paint()..color = Colors.black.withValues(alpha: 0.5));
    final strahl = Paint()..shader = ui.Gradient.radial(mitte, r * 1.95, [Color.lerp(gold, Colors.white, 0.35)!, Color.lerp(gold, const Color(0xFF8A4A10), 0.55)!]);
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8, l = i.isEven ? 1.9 : 1.5, br = i.isEven ? 0.13 : 0.1;
      Offset p(double winkel, double weit) => mitte + Offset(math.cos(winkel), math.sin(winkel)) * r * weit;
      canvas.drawPath(Path()..addPolygon([p(a - br, 0.92), p(a, l), p(a + br, 0.92)], true), strahl);
    }
    canvas.drawCircle(mitte, r, Paint()..shader = ui.Gradient.radial(mitte.translate(-r * 0.3, -r * 0.35), r * 1.5, [const Color(0xFFFFF3C4), gold, Color.lerp(gold, const Color(0xFF7A3E0C), 0.6)!], const [0, 0.45, 1]));
    // Das Gesicht lächelt. Die Augen sind leer.
    final loch = Paint()..color = const Color(0xFF14102E);
    for (final s in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(mitte.dx + s * r * 0.16, mitte.dy - r * 0.08)
          ..quadraticBezierTo(mitte.dx + s * r * 0.38, mitte.dy - r * 0.42, mitte.dx + s * r * 0.64, mitte.dy - r * 0.12)
          ..quadraticBezierTo(mitte.dx + s * r * 0.4, mitte.dy + r * 0.08, mitte.dx + s * r * 0.16, mitte.dy - r * 0.08)
          ..close(),
        loch,
      );
    }
    final zug = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * 0.07
      ..color = const Color(0xFF7A3E0C);
    canvas.drawPath(
      Path()
        ..moveTo(mitte.dx - r * 0.36, mitte.dy + r * 0.42)
        ..quadraticBezierTo(mitte.dx, mitte.dy + r * 0.72, mitte.dx + r * 0.36, mitte.dy + r * 0.42),
      zug,
    );
    canvas.drawPath(
      Path()
        ..moveTo(mitte.dx - r * 0.02, mitte.dy - r * 0.05)
        ..quadraticBezierTo(mitte.dx + r * 0.14, mitte.dy + r * 0.22, mitte.dx - r * 0.04, mitte.dy + r * 0.24),
      zug..strokeWidth = r * 0.05,
    );
    // Ein loses Band und Konfetti.
    canvas.drawPath(
      Path()
        ..moveTo(mitte.dx + r * 0.9, mitte.dy + r * 0.3)
        ..cubicTo(mitte.dx + r * 1.9, mitte.dy + r * 0.2, mitte.dx + r * 1.5, mitte.dy + r * 1.3, mitte.dx + r * 2.7, mitte.dy + r * 0.95),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.1
        ..color = stil.signal,
    );
    final farben = [stil.signal, lagune, gold, Colors.white];
    for (var i = 0; i < 34; i++) {
      final p = Offset(w * 0.5 + m * z.zwischen(-0.9, 0.9), boden + (h - boden) * z.zwischen(0.12, 0.98));
      if ((p - mitte).distance < r * 1.9) continue;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(z.zwischen(0, 3));
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: m * 0.018, height: m * 0.01), Paint()..color = farben[i % 4].withValues(alpha: 0.7));
      canvas.restore();
    }
  }

  /// Sendeschluss: der Fernseher mit dem Testbild im dunklen Studio, davor ein
  /// Regenschirm, oben das Rotlicht.
  void _fernsehstudio(Canvas canvas, double w, double h) {
    final rot = stil.akzent2 ?? stil.akzentHell;
    final dunkel = Paint()..color = _schatten;
    final m = math.min(w, h);
    // Truhe und Bildröhre; das Bild ist auch im Quadrat und im Querformat ganz zu sehen.
    final mitte = Offset(w * 0.5 - m * 0.05, h * 0.49);
    final truhe = Rect.fromCenter(center: mitte, width: m * 0.84, height: m * 0.6);
    final roehre = Rect.fromLTWH(truhe.left + m * 0.05, truhe.top + m * 0.05, m * 0.57, m * 0.46);
    // Der Boden fängt das Licht der Röhre.
    canvas.drawRect(Rect.fromLTRB(0, h * 0.82, w, h), Paint()..color = Color.lerp(_schatten, stil.akzent, 0.1)!);
    _schein(canvas, roehre.center, m * 0.85, stil.akzent, 0.42);
    _schein(canvas, Offset(roehre.center.dx, h * 0.92), m * 0.42, stil.akzent, 0.28);
    // Schräge Beine und Gehäuse.
    final bein = Paint()
      ..strokeWidth = math.max(1.5, m * 0.028)
      ..strokeCap = StrokeCap.round
      ..color = _schatten;
    for (final s in const [-1.0, 1.0]) {
      canvas.drawLine(Offset(mitte.dx + s * m * 0.28, truhe.bottom - m * 0.02), Offset(mitte.dx + s * m * 0.34, h * 0.9), bein);
    }
    final gehaeuse = RRect.fromRectAndRadius(truhe, Radius.circular(m * 0.05));
    canvas.drawRRect(gehaeuse, Paint()..color = Color.lerp(_schatten, const Color(0xFF6B4A33), 0.34)!);
    canvas.drawRRect(
      gehaeuse,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.8, m * 0.008)
        ..color = stil.akzentHell.withValues(alpha: 0.22),
    );
    // Lautsprecherschlitze und zwei Drehknöpfe rechts neben der Röhre.
    final rechts = roehre.right + (truhe.right - roehre.right) / 2;
    final schlitz = Paint()
      ..strokeWidth = math.max(0.8, m * 0.009)
      ..color = Colors.black.withValues(alpha: 0.6);
    for (var i = 0; i < 6; i++) {
      final y = roehre.top + m * (0.03 + i * 0.032);
      canvas.drawLine(Offset(rechts - m * 0.06, y), Offset(rechts + m * 0.06, y), schlitz);
    }
    for (final y in const [0.3, 0.4]) {
      canvas.drawCircle(Offset(rechts, roehre.top + m * y), m * 0.035, Paint()..color = Color.lerp(stil.akzentHell, _schatten, 0.45)!);
    }
    // Das Testbild: Raster, Graustufen und der große Kreis.
    final schirm = RRect.fromRectAndRadius(roehre, Radius.circular(m * 0.09));
    canvas.save();
    canvas.clipRRect(schirm);
    canvas.drawRect(
      roehre,
      Paint()..shader = ui.Gradient.radial(roehre.center, m * 0.42, [Color.lerp(stil.akzentHell, Colors.white, 0.35)!, stil.akzent, Color.lerp(stil.akzent, _schatten, 0.55)!], const [0, 0.6, 1]),
    );
    final raster = Paint()
      ..strokeWidth = math.max(0.5, m * 0.004)
      ..color = Colors.white.withValues(alpha: 0.35);
    final feld = roehre.height / 8;
    for (var x = roehre.center.dx % feld; x < roehre.right; x += feld) {
      canvas.drawLine(Offset(x, roehre.top), Offset(x, roehre.bottom), raster);
    }
    for (var y = roehre.top; y < roehre.bottom; y += feld) {
      canvas.drawLine(Offset(roehre.left, y), Offset(roehre.right, y), raster);
    }
    final kreis = roehre.height * 0.42;
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: roehre.center, radius: kreis)));
    canvas.drawRect(roehre, Paint()..color = Color.lerp(stil.akzentHell, Colors.white, 0.5)!);
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(
        Rect.fromLTWH(roehre.center.dx - kreis + i * kreis / 3, roehre.center.dy - kreis * 0.42, kreis / 3 + 0.5, kreis * 0.5),
        Paint()..color = Color.lerp(const Color(0xFF0E141B), const Color(0xFFE8F1F5), i / 5)!,
      );
    }
    canvas.drawRect(Rect.fromLTWH(roehre.center.dx - kreis, roehre.center.dy + kreis * 0.2, kreis * 2, kreis * 0.2), Paint()..color = const Color(0xFF16202A));
    canvas.restore();
    canvas.drawCircle(
      roehre.center,
      kreis,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, m * 0.012)
        ..color = const Color(0xFF16202A).withValues(alpha: 0.8),
    );
    // Gewölbtes Glas: ein Lichtbogen oben links.
    canvas.drawOval(
      Rect.fromLTWH(roehre.left - roehre.width * 0.1, roehre.top - roehre.height * 0.55, roehre.width * 0.9, roehre.height * 0.85),
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );
    canvas.restore();
    // Geschlossener Schirm, an die Truhe gelehnt.
    canvas.save();
    canvas.translate(truhe.right + m * 0.13, h * 0.9);
    canvas.rotate(-0.16);
    final laenge = m * 0.66;
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(-m * 0.05, -laenge * 0.66)
        ..quadraticBezierTo(0, -laenge * 0.74, m * 0.05, -laenge * 0.66)
        ..close(),
      dunkel,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, -laenge * 0.66)
        ..lineTo(0, -laenge * 0.94)
        ..arcToPoint(Offset(m * 0.085, -laenge * 0.94), radius: Radius.circular(m * 0.0425))
        ..lineTo(m * 0.085, -laenge * 0.88),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(1.4, m * 0.02)
        ..color = _schatten,
    );
    canvas.restore();
    // Rotlicht über der Studiotür.
    final lampe = Offset(math.min(w * 0.13, truhe.left * 0.7 + m * 0.07), h * 0.1);
    _schein(canvas, lampe, m * 0.34, rot, 0.6);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: lampe, width: m * 0.17, height: m * 0.075), Radius.circular(m * 0.02)), Paint()..color = Color.lerp(rot, Colors.white, 0.3)!);
  }

  /// Unbekannte Akte: das Siegel als Prägung in zwei Ringen.
  void _praegung(Canvas canvas, double w, double h) {
    final m = Offset(w / 2, h / 2);
    final r = math.min(siegel, math.min(w, h) * 0.8) / 2;
    _schein(canvas, Offset(w * 0.9, h * 0.1), w, _licht, 0.3);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = stil.akzentHell.withValues(alpha: 0.8)
      ..strokeWidth = 2;
    canvas.drawCircle(m, r, Paint()..color = const Color(0x33000000));
    canvas.drawCircle(m, r, ring);
    canvas.drawCircle(m, r - 5, ring..color = stil.akzentHell.withValues(alpha: 0.4));
    final tp = TextPainter(
      text: TextSpan(
        text: sigel,
        style: TextStyle(fontFamily: MRohSchrift.anzeige, fontSize: r * 0.72, letterSpacing: 1, color: stil.akzentHell),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    tp.paint(canvas, m - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _TatortMaler alt) => alt.stil.id != stil.id || alt.sigel != sigel || alt.siegel != siegel;
}
