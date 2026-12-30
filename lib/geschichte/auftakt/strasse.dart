import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/schriften.dart';
import 'fussgaenger.dart';

/// Die Straße, in der jede Laterne ein wenig schief steht. Alles in einer Einheit, in der ein Mensch 26 hoch ist; der
/// Bürgersteig liegt bei null, nach oben wird es negativ.
abstract final class Strassenplan {
  static const start = 22.0, garten = 148.0, brief = 303.0, tuer = 455.0;

  /// Hier bleibst du stehen: vor dem Fenster mit dem Brief und vor der Haustür.
  static const amBrief = 279.0, anDerTuer = 449.0;

  /// Stelle und Neigung (im Bogenmaß).
  static const laternen = <(double, double)>[(62, 0.09), (196, -0.075), (252, 0.055), (352, -0.11), (412, 0.07)];

  /// Pfützen: hier spritzt es.
  static const pfuetzen = <(double, double)>[(44, 15), (92, 20), (212, 17), (268, 12), (376, 22)];
}

/// Was sich auf der Straße gerade bewegt. Der Maler hört darauf, neu gebaut wird dafür nichts.
class Strassenstand extends ChangeNotifier {
  double x = Strassenplan.start, tempo = 0, zeit = 0;

  /// Wie hell jede Laterne steht, 0 bis 1.
  final licht = List<double>.filled(Strassenplan.laternen.length, 0);
  double gartenLicht = 0, briefLicht = 0, tuerLicht = 0;

  /// Zuletzt in eine Pfütze getreten: wo und wann.
  double platschX = 0, platschZeit = -9;

  /// Wo die Katze auf dem Sims sitzt.
  double katze = 118;
  bool katzeLaeuft = false;

  double lichtBei(double wo) {
    var h = 0.0;
    for (final (i, (lx, _)) in Strassenplan.laternen.indexed) {
      h = math.max(h, licht[i] * (1 - ((wo - lx).abs() / 34).clamp(0.0, 1.0)));
    }
    h = math.max(h, gartenLicht * (1 - ((wo - Strassenplan.garten).abs() / 44).clamp(0.0, 1.0)));
    h = math.max(h, briefLicht * (1 - ((wo - Strassenplan.brief).abs() / 34).clamp(0.0, 1.0)));
    return math.max(h, tuerLicht * (1 - ((wo - Strassenplan.tuer).abs() / 36).clamp(0.0, 1.0)));
  }

  void vor(double sekunden, {required bool geht, required double bis}) {
    zeit += sekunden;
    final soll = geht && x < bis - 0.05 ? 1.0 : 0.0;
    tempo += (soll - tempo) * (1 - math.exp(-sekunden * (soll > tempo ? 5 : 9)));
    if (tempo < 0.01) tempo = 0;
    final vorher = x;
    // Kurz vor dem Ziel wird sie langsamer, statt stehen zu bleiben wie vor einer Wand.
    x = math.min(bis, x + 21 * tempo * sekunden * ((bis - x) / 6).clamp(0.12, 1.0));
    for (final (i, (lx, _)) in Strassenplan.laternen.indexed) {
      final an = x > lx - 30;
      licht[i] += ((an ? 1.0 : 0.0) - licht[i]) * (1 - math.exp(-sekunden * 3.2));
    }
    double auf(double jetzt, bool an) => jetzt + ((an ? 1.0 : 0.0) - jetzt) * (1 - math.exp(-sekunden * 2.2));
    gartenLicht = auf(gartenLicht, x > Strassenplan.garten - 52);
    briefLicht = auf(briefLicht, x > Strassenplan.brief - 46);
    tuerLicht = auf(tuerLicht, x > Strassenplan.tuer - 50);
    for (final (p, w) in Strassenplan.pfuetzen) {
      if (vorher < p && x >= p || vorher < p + w * 0.45 && x >= p + w * 0.45) {
        platschX = x;
        platschZeit = zeit;
      }
    }
    // Die Katze hält Abstand und bleibt am Briefkasten sitzen.
    katzeLaeuft = x > katze - 34 && katze < 430;
    if (katzeLaeuft) katze = math.min(430, katze + sekunden * 34);
    notifyListeners();
  }
}

/// Zeichnet die ganze Straße: Himmel, Dächer, Häuser, Laternen, dich und den Regen.
class Strassenmaler extends CustomPainter {
  Strassenmaler(this.stand, {required this.figur, required this.faden, this.boden = 0.68, this.breitEinheiten = 62}) : super(repaint: stand);

  final Strassenstand stand;
  final Fussgaenger figur;

  /// Farbe des roten Fadens, der den Weg zeigt.
  final Color faden;

  /// Wie weit unten der Bürgersteig liegt (Teil der Höhe).
  final double boden;

  /// So viele Einheiten soll man auf schmalen Schirmen nebeneinander sehen.
  final double breitEinheiten;

  static const _nacht = Color(0xFF0B0A10), _dach = Color(0xFF15141D), _warm = Color(0xFFF2C46B), _glut = Color(0xFFFFE3A6);

  static ui.Picture? _daecher, _haeuser;

  static ui.Picture _bild(void Function(Canvas c) male) {
    final r = ui.PictureRecorder();
    male(Canvas(r));
    return r.endRecording();
  }

  @override
  void paint(Canvas c, Size s) {
    final e = math.min(s.height / 92, s.width / breitEinheiten), y0 = s.height * boden;
    // Du gehst im linken Drittel; am Anfang und am Ende bleibt die Kamera stehen.
    final sicht = s.width / e, kamera = (stand.x - sicht * 0.36).clamp(-6.0, math.max(-6.0, 520.0 - sicht)).toDouble();
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..drawRect(
        Offset.zero & s,
        Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, y0), const [Color(0xFF12121D), Color(0xFF282A40), Color(0xFF5A4A52)], const [0, 0.5, 1]),
      )
      ..translate(0, y0)
      ..scale(e);
    void ebene(double anteil, VoidCallback male) {
      c
        ..save()
        ..translate(-kamera * anteil, 0);
      male();
      c.restore();
    }

    ebene(0.35, () => c.drawPicture(_daecher ??= _bild(_maleDaecher)));
    ebene(1, () {
      c.drawPicture(_haeuser ??= _bild(_maleHaeuser));
      _fenster(c);
      _garten(c, stand.gartenLicht);
      _briefFenster(c, stand.briefLicht);
      _tuer(c, stand.tuerLicht);
    });
    // Nasses Pflaster: dunkel, mit den Lichtern darin.
    c.drawRect(Rect.fromLTRB(0, 0, s.width / e, (s.height - y0) / e + 1), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 30), const [Color(0xFF24222D), Color(0xFF0D0C12)]));
    ebene(1, () {
      _spiegelungen(c);
      _katze(c);
      _fadenAmBoden(c);
      for (final (i, (x, schief)) in Strassenplan.laternen.indexed) {
        _laterne(c, x, schief, stand.licht[i], stand.zeit + i * 1.7);
      }
      c
        ..save()
        ..translate(stand.x, 0);
      figur.male(c, weg: stand.x, tempo: stand.tempo, licht: stand.lichtBei(stand.x + 4), zeit: stand.zeit);
      c.restore();
      _platsch(c);
    });
    _regen(c, s.width / e, y0 / e, (s.height - y0) / e, kamera);
    ebene(1.7, () => _vorne(c));
    c.restore();
  }

  // ------------------------------------------------------------------ Hinten

  static void _maleDaecher(Canvas c) {
    final z = math.Random(4), p = Paint()..color = _dach;
    for (var x = -30.0; x < 330;) {
      final b = 14 + z.nextDouble() * 16, h = 44 + z.nextDouble() * 18, g = 6 + z.nextDouble() * 8;
      c.drawPath(
        Path()
          ..moveTo(x, 2)
          ..lineTo(x, -h)
          ..lineTo(x + b / 2, -h - g)
          ..lineTo(x + b, -h)
          ..lineTo(x + b, 2)
          ..close(),
        p,
      );
      if (z.nextBool()) c.drawRect(Rect.fromLTWH(x + b * 0.66, -h - g, 2.6, 8), p);
      if (z.nextDouble() < 0.55) c.drawRect(Rect.fromLTWH(x + b * 0.3, -h + 4, 2.2, 3.2), Paint()..color = const Color(0xFF6E5B3A));
      x += b + 0.5;
    }
    // Der Dom über der Altstadt.
    for (final x in const [58.0, 74.0]) {
      c
        ..drawRect(Rect.fromLTWH(x, -74, 9, 76), p)
        ..drawPath(
          Path()
            ..moveTo(x - 1, -74)
            ..lineTo(x + 4.5, -96)
            ..lineTo(x + 10, -74)
            ..close(),
          p,
        );
    }
  }

  static const _reihe = <(double von, double bis, double hoch, int farbe)>[
    (-120, -28, 92, 0xFF1D1B26), (-27, 38, 80, 0xFF25202A), (39, 84, 96, 0xFF1C2028), //
    (104, 190, 90, 0xFF2A2224), (191, 236, 78, 0xFF20222E), (237, 262, 96, 0xFF1E1A22), (277, 332, 88, 0xFF232A2A), (333, 396, 82, 0xFF29232C), (397, 520, 104, 0xFF2C2422),
  ];

  static void _maleHaeuser(Canvas c) {
    final z = math.Random(11);
    for (final (von, bis, hoch, farbe) in _reihe) {
      final f = Color(farbe), r = Rect.fromLTRB(von, -hoch, bis, 0), kante = Color.lerp(f, Colors.black, 0.35)!, hell = Color.lerp(f, const Color(0xFF8A8296), 0.16)!;
      c
        ..drawRect(r, Paint()..color = f)
        // Sockel, Gesims zwischen Laden und Wohnungen, Regenrinne.
        ..drawRect(Rect.fromLTRB(von, -5, bis, 0), Paint()..color = kante)
        ..drawRect(Rect.fromLTRB(von - 0.6, -37, bis + 0.6, -35.4), Paint()..color = hell)
        ..drawRect(Rect.fromLTRB(von, -35.4, bis, -34.6), Paint()..color = kante)
        ..drawRect(Rect.fromLTRB(bis - 2.4, -hoch, bis - 1.2, 0), Paint()..color = kante);
      // Putz und Ziegel nur angedeutet.
      final strich = Paint()
        ..strokeWidth = 0.35
        ..color = kante.withValues(alpha: 0.6);
      for (var i = 0; i < (bis - von) / 5; i++) {
        final x = von + 2 + z.nextDouble() * (bis - von - 8), y = -8 - z.nextDouble() * (hoch - 12);
        c.drawLine(Offset(x, y), Offset(x + 1.5 + z.nextDouble() * 3, y), strich);
      }
    }
    // Haustüren, an denen man vorbeikommt.
    for (final (x, f) in const [(52.0, 0xFF2D4038), (206.0, 0xFF4A2A2A), (367.0, 0xFF2F3350)]) {
      c
        ..drawRect(Rect.fromLTRB(x - 1.4, -31, x + 13.4, 0), Paint()..color = const Color(0xFF3A3540))
        ..drawRect(Rect.fromLTRB(x, -29.5, x + 12, 0), Paint()..color = Color(f))
        ..drawRect(Rect.fromLTRB(x + 1.6, -27.5, x + 10.4, -20), Paint()..color = const Color(0xFF17151D))
        ..drawRect(Rect.fromLTRB(x + 1.6, -17, x + 10.4, -3), Paint()..color = Color.lerp(Color(f), Colors.black, 0.25)!)
        ..drawCircle(Offset(x + 10.6, -14.4), 0.6, Paint()..color = const Color(0xFFB58A3C));
    }
    _fahrrad(c, 217);
    _bank(c, 335);
    _saeule(c, 94);
    // Der Briefkasten vor der Detektei, ein guter Platz für Katzen.
    c
      ..drawRect(const Rect.fromLTRB(424, -13, 432, -1), Paint()..color = const Color(0xFFB08A2E))
      ..drawRect(const Rect.fromLTRB(425.2, -10.6, 430.8, -9.8), Paint()..color = const Color(0xFF2A2210))
      ..drawRect(const Rect.fromLTRB(427, -1, 429, 0), Paint()..color = const Color(0xFF3A3540));
  }

  static void _fahrrad(Canvas c, double x) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.55
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF5E6B7A);
    c
      ..drawCircle(Offset(x, -4.6), 4.2, p)
      ..drawCircle(Offset(x + 13, -4.6), 4.2, p)
      ..drawPath(
        Path()
          ..moveTo(x, -4.6)
          ..lineTo(x + 5, -4.6)
          ..lineTo(x + 10.8, -10.6)
          ..lineTo(x + 3.6, -10.8)
          ..lineTo(x + 5, -4.6)
          ..moveTo(x, -4.6)
          ..lineTo(x + 3.6, -10.8)
          ..lineTo(x + 3.2, -12.4)
          ..moveTo(x + 13, -4.6)
          ..lineTo(x + 10.4, -13)
          ..lineTo(x + 12.2, -13.8),
        p,
      )
      ..drawRRect(RRect.fromLTRBR(x + 1.4, -13.2, x + 5, -12.3, const Radius.circular(0.4)), Paint()..color = const Color(0xFF7A4B2C))
      ..drawRect(Rect.fromLTRB(x + 11.6, -12.8, x + 16.4, -9.6), Paint()..color = const Color(0xFF6B5136));
  }

  /// Eine Bank, auf der jemand seinen Schirm vergessen hat. Bei diesem Wetter.
  static void _bank(Canvas c, double x) {
    final holz = Paint()..color = const Color(0xFF5A4233), eisen = Paint()..color = const Color(0xFF15131A);
    c
      ..drawRect(Rect.fromLTRB(x + 1, -7, x + 2, 0), eisen)
      ..drawRect(Rect.fromLTRB(x + 14, -7, x + 15, 0), eisen)
      ..drawRect(Rect.fromLTRB(x, -7.6, x + 16, -6.4), holz)
      ..drawRect(Rect.fromLTRB(x, -11.4, x + 16, -10), holz)
      ..drawRect(Rect.fromLTRB(x, -13.8, x + 16, -12.4), holz)
      ..save()
      ..translate(x + 11.6, -7.4)
      ..rotate(0.42)
      ..drawPath(
        Path()
          ..moveTo(-0.9, 0)
          ..lineTo(0, -10)
          ..lineTo(0.9, 0)
          ..close(),
        Paint()..color = const Color(0xFF8A3B4A),
      )
      ..drawArc(
        const Rect.fromLTRB(-0.2, 0, 1.8, 2.2),
        0,
        math.pi * 1.1,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.45
          ..color = const Color(0xFFB58A3C),
      )
      ..restore();
  }

  /// Eine Litfaßsäule mit drei Plakaten, zum Teil abgerissen.
  static void _saeule(Canvas c, double x) {
    c
      ..drawRect(Rect.fromLTRB(x - 7, -31, x + 7, 0), Paint()..color = const Color(0xFF3D3844))
      ..drawRect(Rect.fromLTRB(x - 7.8, -3, x + 7.8, 0), Paint()..color = const Color(0xFF2A2630))
      ..drawPath(
        Path()
          ..moveTo(x - 8.4, -31)
          ..quadraticBezierTo(x, -39, x + 8.4, -31)
          ..close(),
        Paint()..color = const Color(0xFF2A2630),
      )
      ..drawRect(Rect.fromLTRB(x - 5.6, -28.4, x + 1.6, -17.4), Paint()..color = const Color(0xFFB9AC92))
      ..drawCircle(Offset(x - 2, -23.6), 2.5, Paint()..color = const Color(0xFF8F2A2A))
      ..drawRect(Rect.fromLTRB(x - 4.6, -19.8, x + 0.6, -18.9), Paint()..color = const Color(0xFF3A3238))
      ..drawRect(Rect.fromLTRB(x + 2.4, -25.6, x + 6.4, -14.6), Paint()..color = const Color(0xFF50708A))
      ..drawPath(
        Path()
          ..moveTo(x - 6.2, -15.6)
          ..lineTo(x + 1.4, -15.6)
          ..lineTo(x + 1.4, -8)
          ..lineTo(x - 1, -5.6)
          ..lineTo(x - 2.4, -7.4)
          ..lineTo(x - 4.2, -5)
          ..lineTo(x - 6.2, -6.6)
          ..close(),
        Paint()..color = const Color(0xFF9C8250),
      )
      ..drawRect(Rect.fromLTRB(x + 4.4, -31, x + 7, 0), Paint()..color = const Color(0x40000000));
  }

  /// Fenster im ersten Stock: die meisten dunkel, in einigen brennt Licht, in manchen steht jemand.
  void _fenster(Canvas c) {
    for (final (von, bis, _, _) in _reihe) {
      if (von < -40 || von > 390) continue;
      final n = ((bis - von) / 21).floor(), luecke = (bis - von - n * 11) / (n + 1);
      for (var i = 0; i < n; i++) {
        final x = von + luecke + i * (11 + luecke), nr = (von.toInt() * 7 + i * 5).abs() % 6, an = nr < 2;
        final flackert = nr == 0 && math.sin(stand.zeit * 0.31 + von) > 0.93;
        final r = Rect.fromLTWH(x, -58, 11, 16);
        c
          ..drawRect(r.inflate(1.1), Paint()..color = const Color(0xFF3A3540))
          ..drawRect(r, Paint()..color = an && !flackert ? const Color(0xFFC9984A) : const Color(0xFF12111A));
        if (an && !flackert) {
          final p = Paint()..color = const Color(0xFF3A2A1E), wer = (von.toInt() ~/ 10 + i) % 3;
          if (nr == 1 && wer == 1) {
            // Zwei tanzen, langsam, ohne dass man die Musik hört.
            final dreht = math.sin(stand.zeit * 0.9) * 0.9;
            for (final (dx, h, da) in [(-1.5 + dreht * 0.6, 0.0, 1.0), (1.6 + dreht * 0.6, 0.9, -1.0)]) {
              c
                ..drawCircle(Offset(x + 5.5 + dx, -51 + h), 1.6, p)
                ..drawRRect(RRect.fromLTRBR(x + 3.9 + dx, -49.4 + h, x + 7.1 + dx + dreht * 0.2 * da, -42, const Radius.circular(1.3)), p);
            }
          } else if (nr == 1 && wer == 2) {
            // Jemand liest im Sessel; ab und zu blättert die Hand um.
            final hand = math.max(0.0, math.sin(stand.zeit * 0.7) - 0.8) * 5;
            c
              ..drawRRect(RRect.fromLTRBR(x + 0.6, -49.6, x + 3.4, -42, const Radius.circular(1.2)), p)
              ..drawCircle(Offset(x + 4.3, -49.4), 1.7, p)
              ..drawRRect(RRect.fromLTRBR(x + 2.6, -47.8, x + 6.2, -42, const Radius.circular(1.4)), p)
              ..drawPath(
                Path()
                  ..moveTo(x + 6.4, -44.4)
                  ..lineTo(x + 8.2, -47.6 - hand)
                  ..lineTo(x + 9.4, -46.8)
                  ..lineTo(x + 7.4, -43.6)
                  ..close(),
                p,
              );
          } else if (nr == 1) {
            // Jemand gießt die Blumen.
            final kipp = math.sin(stand.zeit * 0.8) * 0.2;
            c
              ..drawCircle(Offset(x + 4.4, -50.4), 1.9, p)
              ..drawRRect(RRect.fromLTRBR(x + 2, -48.6, x + 6.6, -42, const Radius.circular(1.6)), p)
              ..save()
              ..translate(x + 6, -46.6)
              ..rotate(kipp)
              ..drawRect(const Rect.fromLTRB(0, -0.6, 2.4, 1.4), p)
              ..restore()
              ..drawCircle(Offset(x + 9.3, -43.6), 1.4, Paint()..color = const Color(0xFF4E6B3C));
          }
          c.drawRect(r.inflate(3), Paint()..shader = ui.Gradient.radial(r.center, 15, [_warm.withValues(alpha: 0.2), _warm.withValues(alpha: 0)]));
        }
        final kreuz = Paint()..color = const Color(0xFF3A3540);
        c
          ..drawRect(Rect.fromLTWH(x + 5.1, -58, 0.8, 16), kreuz)
          ..drawRect(Rect.fromLTWH(x, -51.4, 11, 0.8), kreuz)
          ..drawRect(Rect.fromLTWH(x - 1.8, -42, 14.6, 1.4), kreuz);
      }
    }
  }

  /// Ein Schaufenster; [an] blendet ein, was darin ist.
  static void _schaufenster(Canvas c, Rect r, double an, Color markise, void Function(Canvas c) inhalt) {
    c
      ..drawRect(r.inflate(1.6), Paint()..color = const Color(0xFF46404A))
      ..drawRect(r, Paint()..color = const Color(0xFF100F16));
    if (an > 0.01) {
      c
        ..save()
        ..clipRect(r);
      inhalt(c);
      if (an < 1) c.drawRect(r, Paint()..color = const Color(0xFF100F16).withValues(alpha: 1 - an));
      c.restore();
    }
    // Markise in Streifen, unten rund ausgeschnitten.
    const n = 10;
    final b = (r.width + 6) / n;
    for (var i = 0; i < n; i++) {
      final x = r.left - 3 + i * b;
      c.drawPath(
        Path()
          ..moveTo(x + (i < n / 2 ? 0.8 : 0.2), r.top - 7)
          ..lineTo(x + b - (i < n / 2 ? 0.2 : 0.8), r.top - 7)
          ..lineTo(x + b, r.top + 0.6)
          ..arcToPoint(Offset(x, r.top + 0.6), radius: Radius.circular(b / 1.9))
          ..close(),
        Paint()..color = Color.lerp(i.isEven ? markise : const Color(0xFFE9DFC9), const Color(0xFF14121A), 0.62 - 0.32 * an)!,
      );
    }
    if (an > 0.01) c.drawRect(r.inflate(26), Paint()..shader = ui.Gradient.radial(r.center, r.width * 0.86, [_warm.withValues(alpha: 0.26 * an), _warm.withValues(alpha: 0)]));
  }

  // ------------------------------------------------------------------ Die Schaufenster

  /// Parzelle dreizehn im August: Tomaten, eine Laube, und du mit der Lupe.
  void _garten(Canvas c, double an) {
    const r = Rect.fromLTRB(116, -29.5, 180, -6);
    _schaufenster(c, r, an, const Color(0xFF4C7A4A), (c) {
      final t = stand.zeit;
      c
        ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomLeft, const [Color(0xFFF6D98B), Color(0xFFF9ECC4)]))
        ..drawCircle(const Offset(170, -24), 3.6, Paint()..color = const Color(0xFFFFF6DC))
        ..drawPath(
          Path()
            ..moveTo(116, -13)
            ..quadraticBezierTo(140, -17, 180, -12)
            ..lineTo(180, -5)
            ..lineTo(116, -5)
            ..close(),
          Paint()..color = const Color(0xFF7DA35A),
        );
      // Die Laube.
      c
        ..drawRect(const Rect.fromLTRB(119, -20, 133, -8), Paint()..color = const Color(0xFFB5473A))
        ..drawPath(
          Path()
            ..moveTo(117, -19.6)
            ..lineTo(126, -25.6)
            ..lineTo(135, -19.6)
            ..close(),
          Paint()..color = const Color(0xFF5B3A33),
        )
        ..drawRect(const Rect.fromLTRB(127, -16.4, 131.4, -8), Paint()..color = const Color(0xFF6E2A24))
        ..drawRRect(RRect.fromLTRBR(120.6, -16.8, 125.4, -13.2, const Radius.circular(0.4)), Paint()..color = const Color(0xFFF4EAD0));
      _dreizehn.paint(c, const Offset(121.35, -16.75));
      // Tomaten an Stöcken.
      for (final (i, x) in const [139.0, 146.0, 166.0, 173.0].indexed) {
        final wiegt = math.sin(t * 1.3 + i) * 0.25;
        c.drawLine(Offset(x, -6), Offset(x, -19.5), Paint()
          ..strokeWidth = 0.5
          ..color = const Color(0xFF8A6A42));
        for (final (dx, y, gr) in const [(-1.6, -9.0, 2.6), (1.5, -11.5, 2.6), (-1.0, -14.5, 2.3), (0.9, -17.2, 1.9)]) {
          c.drawCircle(Offset(x + dx + wiegt, y), gr, Paint()..color = const Color(0xFF4F7F3C));
        }
        for (final (dx, y) in const [(-2.2, -9.6), (2.4, -12.2), (-0.4, -12.8), (1.4, -8.4), (-1.6, -15.6)]) {
          c
            ..drawCircle(Offset(x + dx + wiegt, y), 1.05, Paint()..color = const Color(0xFFD8352B))
            ..drawCircle(Offset(x + dx + wiegt - 0.3, y - 0.35), 0.28, Paint()..color = const Color(0xFFF7A08F));
        }
      }
      // Du im August: Strohhut, in der einen Hand eine Tomate, in der anderen die Lupe.
      final beugt = math.sin(t * 0.9) * 0.06;
      c
        ..save()
        ..translate(156, -6)
        ..rotate(0.16 + beugt);
      final kleid = Paint()..color = const Color(0xFF3F5E8C), haut = Paint()..color = const Color(0xFFE2B08A);
      c
        ..drawRect(const Rect.fromLTRB(-2.2, -5.4, -0.4, 0), Paint()..color = const Color(0xFF5A4632))
        ..drawRect(const Rect.fromLTRB(0.4, -5.4, 2.2, 0), Paint()..color = const Color(0xFF6A5440))
        ..drawRRect(RRect.fromLTRBR(-2.7, -12.4, 2.7, -4.8, const Radius.circular(1.6)), kleid)
        ..drawCircle(const Offset(0.4, -14.2), 2, haut)
        ..drawOval(const Rect.fromLTRB(-3.8, -16.6, 4.6, -14.8), Paint()..color = const Color(0xFFDDB65C))
        ..drawOval(const Rect.fromLTRB(-1.6, -18.2, 2.4, -14.9), Paint()..color = const Color(0xFFE9C876));
      final arm = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF4A6A9A);
      c
        ..drawLine(const Offset(1.8, -11), const Offset(6, -11.4), arm)
        ..drawLine(const Offset(-1.8, -11), const Offset(-4.6, -8.2), arm)
        ..drawCircle(const Offset(-5.2, -7.6), 1.25, Paint()..color = const Color(0xFFD8352B))
        ..drawLine(const Offset(6.2, -11.4), const Offset(7.2, -12.6), Paint()
          ..strokeWidth = 0.6
          ..color = const Color(0xFF3A2A1E))
        ..drawCircle(const Offset(8.1, -13.7), 1.5, Paint()..color = const Color(0x99FFFFFF))
        ..drawCircle(
          const Offset(8.1, -13.7),
          1.5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.45
            ..color = const Color(0xFF3A2A1E),
        )
        ..restore();
    });
  }

  static final TextPainter _dreizehn = TextPainter(
    text: const TextSpan(text: '13', style: TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: 3.6, height: 1, fontWeight: FontWeight.w800, color: Color(0xFF6E2A24))),
    textDirection: TextDirection.ltr,
  )..layout();

  /// Ein Schreibtisch, eine Lampe und ein himmelblauer Brief.
  void _briefFenster(Canvas c, double an) {
    const r = Rect.fromLTRB(282, -29.5, 324, -6);
    _schaufenster(c, r, an, const Color(0xFF3E6E9C), (c) {
      final schwebt = math.sin(stand.zeit * 1.6) * 0.5;
      c
        ..drawRect(r, Paint()..shader = ui.Gradient.radial(const Offset(290, -21), 34, const [Color(0xFFF1C77A), Color(0xFF7A4B2C), Color(0xFF3A2420)], const [0, 0.55, 1]))
        ..drawRect(const Rect.fromLTRB(282, -11, 324, -6), Paint()..color = const Color(0xFF4A2C20))
        ..drawRect(const Rect.fromLTRB(282, -11.6, 324, -10.8), Paint()..color = const Color(0xFF7A4B2C))
        // Lampe.
        ..drawRect(const Rect.fromLTRB(289.6, -18, 290.4, -11), Paint()..color = const Color(0xFFB58A3C))
        ..drawPath(
          Path()
            ..moveTo(286.4, -17.6)
            ..lineTo(293.6, -17.6)
            ..lineTo(291.8, -22)
            ..lineTo(288.2, -22)
            ..close(),
          Paint()..color = const Color(0xFF3F7A58),
        )
        ..drawRect(const Rect.fromLTRB(286.8, -17.6, 293.2, -17), Paint()..color = _glut)
        ..save()
        ..translate(305, -18.6 + schwebt)
        ..rotate(-0.07 + math.sin(stand.zeit) * 0.02)
        ..drawRect(const Rect.fromLTRB(-9.4, -5.6, 9.4, 6.4), Paint()..color = const Color(0x55000000))
        ..drawRect(const Rect.fromLTRB(-9.4, -6.2, 9.4, 6), Paint()..color = const Color(0xFFBFE0F4))
        ..drawPath(
          Path()
            ..moveTo(-9.4, -6.2)
            ..lineTo(0, 1.6)
            ..lineTo(9.4, -6.2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5
            ..color = const Color(0xFF7FB2D2),
        )
        ..drawCircle(const Offset(0, 1.2), 1.7, Paint()..color = faden)
        ..drawCircle(const Offset(0, 1.2), 0.9, Paint()..color = Color.lerp(faden, Colors.black, 0.2)!)
        ..restore();
    });
  }

  /// Das Haus der Detektei: Stufen, ein Portal, oben das erleuchtete Fenster, an dem jemand wartet.
  void _tuer(Canvas c, double an) {
    const stein = Color(0xFF4B4450), x = Strassenplan.tuer;
    for (final (i, d) in const [(0, 17.0), (1, 14.5), (2, 12.0)]) {
      c.drawRect(Rect.fromLTRB(x - d, -1.6 * (i + 1), x + d, -1.6 * i), Paint()..color = Color.lerp(stein, Colors.black, 0.1 * i)!);
    }
    c
      ..drawPath(
        Path()
          ..moveTo(x - 11, -4.8)
          ..lineTo(x - 11, -31)
          ..arcToPoint(const Offset(x + 11, -31), radius: const Radius.circular(11))
          ..lineTo(x + 11, -4.8)
          ..close(),
        Paint()..color = stein,
      )
      ..drawPath(
        Path()
          ..moveTo(x - 8, -4.8)
          ..lineTo(x - 8, -31)
          ..arcToPoint(const Offset(x + 8, -31), radius: const Radius.circular(8))
          ..lineTo(x + 8, -4.8)
          ..close(),
        Paint()..color = Color.lerp(const Color(0xFF15131A), const Color(0xFFF0C678), an)!,
      )
      ..drawRect(const Rect.fromLTRB(x - 8, -31, x + 8, -4.8), Paint()..color = const Color(0xFF38201C))
      ..drawRect(const Rect.fromLTRB(x - 0.25, -31, x + 0.25, -4.8), Paint()..color = const Color(0xFF1C100E));
    for (final d in const [-6.6, 1.4]) {
      c
        ..drawRect(Rect.fromLTRB(x + d, -28.6, x + d + 5.2, -18.6), Paint()..color = const Color(0xFF4C2C26))
        ..drawRect(Rect.fromLTRB(x + d, -16.6, x + d + 5.2, -6.6), Paint()..color = const Color(0xFF4C2C26));
    }
    // Messing daneben, noch zu klein zum Lesen.
    c
      ..drawRect(const Rect.fromLTRB(x + 13, -22, x + 19, -17.4), Paint()..color = const Color(0xFFC79A45))
      ..drawRect(const Rect.fromLTRB(x + 14, -20.8, x + 18, -20.3), Paint()..color = const Color(0xFF6A4A18))
      ..drawRect(const Rect.fromLTRB(x + 14, -19.4, x + 17, -18.9), Paint()..color = const Color(0xFF6A4A18));
    for (final (dx, da) in const [(-26.0, false), (0.0, true), (26.0, false)]) {
      final r = Rect.fromCenter(center: Offset(x + dx, -52), width: 15, height: 20);
      c
        ..drawRect(r.inflate(1.4), Paint()..color = stein)
        ..drawRect(r, Paint()..color = da ? const Color(0xFFE2AE58) : const Color(0xFF12111A));
      if (da) {
        // Marlies mit ihrem Dutt sieht hinunter.
        final p = Paint()..color = const Color(0xFF2A1C1A);
        c
          ..drawCircle(Offset(x + dx - 0.8, -53), 2.5, p)
          ..drawCircle(Offset(x + dx + 0.4, -56.4), 1.6, p)
          ..drawRRect(RRect.fromLTRBR(x + dx - 4.6, -50.6, x + dx + 3, -42, const Radius.circular(2.4)), p)
          ..drawRect(r.inflate(12), Paint()..shader = ui.Gradient.radial(r.center, 26, [_warm.withValues(alpha: 0.28), _warm.withValues(alpha: 0)]));
      }
      final kreuz = Paint()..color = stein;
      c
        ..drawRect(Rect.fromLTRB(x + dx - 0.5, -62, x + dx + 0.5, -42), kreuz)
        ..drawRect(Rect.fromLTRB(x + dx - 7.5, -54.6, x + dx + 7.5, -53.8), kreuz);
    }
    if (an > 0.01) c.drawRect(const Rect.fromLTRB(x - 40, -60, x + 40, 0), Paint()..shader = ui.Gradient.radial(const Offset(x, -26), 38, [_warm.withValues(alpha: 0.3 * an), _warm.withValues(alpha: 0)]));
  }

  // ------------------------------------------------------------------ Auf dem Bürgersteig

  void _laterne(Canvas c, double x, double schief, double an, double t) {
    // Beim Angehen flackert sie zweimal.
    final h = an > 0.96 ? 0.96 + 0.04 * math.sin(t * 7) : an * (math.sin(an * 24) > -0.55 ? 1 : 0.35);
    const eisen = Color(0xFF0E0D13);
    c
      ..save()
      ..translate(x, 0)
      ..rotate(schief);
    if (h > 0.01) {
      c
        ..drawPath(
          Path()
            ..moveTo(-2.2, -45)
            ..lineTo(2.2, -45)
            ..lineTo(19, 1)
            ..lineTo(-19, 1)
            ..close(),
          Paint()..shader = ui.Gradient.linear(const Offset(0, -45), const Offset(0, 1), [_glut.withValues(alpha: 0.34 * h), _glut.withValues(alpha: 0.05 * h)]),
        )
        ..drawCircle(const Offset(0, -46.5), 25, Paint()..shader = ui.Gradient.radial(const Offset(0, -46.5), 25, [_glut.withValues(alpha: 0.5 * h), _warm.withValues(alpha: 0.14 * h), _warm.withValues(alpha: 0)], const [0, 0.4, 1]));
    }
    c
      ..drawPath(
        Path()
          ..moveTo(-1.7, 0)
          ..lineTo(-1.3, -6)
          ..lineTo(-0.55, -7)
          ..lineTo(-0.45, -42)
          ..lineTo(0.45, -42)
          ..lineTo(0.55, -7)
          ..lineTo(1.3, -6)
          ..lineTo(1.7, 0)
          ..close(),
        Paint()..color = eisen,
      )
      ..drawRect(const Rect.fromLTRB(-3.4, -38.6, 3.4, -38), Paint()..color = eisen)
      ..drawPath(
        Path()
          ..moveTo(-1.7, -42)
          ..lineTo(1.7, -42)
          ..lineTo(3, -49)
          ..lineTo(-3, -49)
          ..close(),
        Paint()..color = Color.lerp(const Color(0xFF26242E), const Color(0xFFFFF1CC), h.clamp(0.0, 1.0))!,
      )
      ..drawPath(
        Path()
          ..moveTo(-3.7, -49)
          ..lineTo(3.7, -49)
          ..lineTo(1, -52)
          ..lineTo(0, -53.6)
          ..lineTo(-1, -52)
          ..close(),
        Paint()..color = eisen,
      )
      ..drawRect(const Rect.fromLTRB(-0.18, -49, 0.18, -42), Paint()..color = eisen)
      ..restore();
  }

  /// Der rote Faden liegt auf dem Pflaster und führt bis zur Tür. Um jede Laterne ist er einmal herumgelegt.
  void _fadenAmBoden(Canvas c) {
    final p = Path()..moveTo(-40, 4.6);
    for (var x = -40.0; x < Strassenplan.tuer - 6; x += 4) {
      final y = 4.4 + math.sin(x * 0.11) * 1.1 + math.sin(x * 0.043 + 1) * 1.3;
      p.lineTo(x, y);
    }
    p.quadraticBezierTo(Strassenplan.tuer - 2, 1, Strassenplan.tuer, -4.8);
    c
      ..drawPath(
        p.shift(const Offset(0.2, 0.5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..color = const Color(0x80000000),
      )
      ..drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.55
          ..strokeJoin = StrokeJoin.round
          ..color = faden,
      );
  }

  void _spiegelungen(Canvas c) {
    void schein(double x, double breit, Color f, double an, double tief) {
      if (an < 0.02) return;
      final wackelt = math.sin(stand.zeit * 2.1 + x) * 0.4;
      final r = Rect.fromLTRB(x - breit / 2 + wackelt, 0, x + breit / 2 + wackelt, tief);
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(Offset(0, r.top), Offset(0, r.bottom), [f.withValues(alpha: 0.34 * an), f.withValues(alpha: 0)]));
    }

    for (final (i, (x, _)) in Strassenplan.laternen.indexed) {
      final h = stand.licht[i];
      if (h > 0.02) c.drawOval(Rect.fromCenter(center: Offset(x, 1.6), width: 44, height: 7), Paint()..shader = ui.Gradient.radial(Offset(x, 1.6), 22, [_glut.withValues(alpha: 0.34 * h), _glut.withValues(alpha: 0)]));
      schein(x, 3, _glut, h, 22);
    }
    schein(148, 60, const Color(0xFFF6D98B), stand.gartenLicht * 0.8, 15);
    schein(303, 40, const Color(0xFFBFE0F4), stand.briefLicht * 0.7, 15);
    schein(Strassenplan.tuer, 16, _warm, stand.tuerLicht, 18);
    // Pfützen, in denen der Himmel steht, mit Ringen vom Regen.
    for (final (x, w) in Strassenplan.pfuetzen) {
      final r = Rect.fromLTWH(x, 1.2, w, 3.4);
      c.drawOval(r, Paint()..color = const Color(0xFF4A4658).withValues(alpha: 0.75));
      for (var i = 0; i < 3; i++) {
        final t = (stand.zeit * 0.9 + i / 3 + x) % 1, m = Offset(r.left + w * (0.22 + 0.28 * i), r.center.dy + (i.isEven ? 0.3 : -0.4));
        c.drawOval(
          Rect.fromCenter(center: m, width: 5 * t, height: 1.3 * t),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.2
            ..color = const Color(0xFFC9C4DA).withValues(alpha: 0.5 * (1 - t)),
        );
      }
    }
  }

  void _platsch(Canvas c) {
    final t = (stand.zeit - stand.platschZeit) / 0.5;
    if (t < 0 || t > 1) return;
    final p = Paint()..color = const Color(0xFFD5D0E6).withValues(alpha: 0.8 * (1 - t));
    for (var i = 0; i < 7; i++) {
      final w = -math.pi * (0.12 + 0.76 * i / 6), v = 6.5 + (i % 3) * 2.2;
      c.drawCircle(Offset(stand.platschX + 3 + math.cos(w) * v * t, 1.4 + math.sin(w) * v * t + 7 * t * t), 0.45 * (1 - t * 0.5), p);
    }
  }

  void _katze(Canvas c) {
    final x = stand.katze, laeuft = stand.katzeLaeuft, t = stand.zeit, sitztOben = !laeuft && x >= 430;
    final p = Paint()..color = const Color(0xFF09080D), auge = Paint()..color = const Color(0xFFE9D36A);
    c
      ..save()
      ..translate(sitztOben ? 428 : x, sitztOben ? -13 : 0);
    if (laeuft) {
      final g = t * 15, auf = math.sin(g).abs() * 1.1;
      c.translate(0, -auf);
      final bein = Paint()
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF09080D);
      for (final (bx, ph) in const [(-3.0, 0.0), (-2.2, 0.6), (2.6, 3.1), (3.3, 3.7)]) {
        c.drawLine(Offset(bx, -3), Offset(bx + math.sin(g + ph) * 2.6, auf), bein);
      }
      c
        ..drawOval(const Rect.fromLTRB(-4.6, -5.4, 4.6, -2.2), p)
        ..drawCircle(const Offset(5.4, -5.8), 1.7, p)
        ..drawPath(Path()..moveTo(4.4, -7)..lineTo(4.7, -8.8)..lineTo(5.6, -7.3)..lineTo(6.3, -8.7)..lineTo(6.8, -6.8)..close(), p)
        ..drawPath(
          Path()
            ..moveTo(-4.2, -4.6)
            ..quadraticBezierTo(-7.4, -5, -8.6, -8.4 + math.sin(g) * 0.7),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.9
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFF09080D),
        );
    } else {
      // Sie sitzt und sieht zu dir zurück.
      final zu = math.sin(t * 0.9) > 0.985;
      c
        ..drawPath(
          Path()
            ..moveTo(-2.6, 0)
            ..quadraticBezierTo(-3, -5.6, 0, -6.6)
            ..quadraticBezierTo(2.6, -5, 2.4, 0)
            ..close(),
          p,
        )
        ..drawCircle(const Offset(-0.2, -7.6), 1.9, p)
        ..drawPath(Path()..moveTo(-1.9, -8.3)..lineTo(-1.7, -10.6)..lineTo(-0.5, -9.3)..lineTo(0.5, -9.3)..lineTo(1.4, -10.6)..lineTo(1.5, -8.2)..close(), p)
        ..drawPath(
          Path()
            ..moveTo(2.2, -0.6)
            ..quadraticBezierTo(5.4, -0.4, 5.2 + math.sin(t * 2.4) * 0.8, -3.6),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.9
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFF09080D),
        );
      if (!zu) {
        c
          ..drawCircle(const Offset(-0.95, -7.7), 0.42, auge)
          ..drawCircle(const Offset(0.55, -7.7), 0.42, auge);
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Regen und Vordergrund

  void _regen(Canvas c, double breit, double hoch, double tief, double kamera) {
    final t = stand.zeit, z = math.Random(5);
    for (final (n, lang, tempo, dick, hell, mit) in const [(70, 5.0, 78.0, 0.16, 0.24, 0.6), (44, 8.5, 118.0, 0.24, 0.34, 1.0)]) {
      final punkte = <Offset>[];
      final ganz = hoch + tief + lang, weit = breit + 24;
      for (var i = 0; i < n; i++) {
        final x = (z.nextDouble() * weit - kamera * mit) % weit - 12, y = (z.nextDouble() * ganz + t * tempo * (0.9 + 0.2 * z.nextDouble())) % ganz - hoch - lang;
        punkte
          ..add(Offset(x - y * 0.16, y))
          ..add(Offset(x - (y + lang) * 0.16, y + lang));
      }
      c.drawPoints(
        ui.PointMode.lines,
        punkte,
        Paint()
          ..strokeWidth = dick
          ..color = const Color(0xFFCFCBE0).withValues(alpha: hell),
      );
    }
    // Auf dem Pflaster springen die Tropfen.
    final spritzer = <Offset>[];
    for (var i = 0; i < 26; i++) {
      final takt = t * 2.6 + z.nextDouble(), da = takt.floor(), x = (math.sin((i * 37.7 + da * 91.3)) * 43758.5).abs() % 1 * (breit + 40), y = 0.6 + (math.sin(i * 12.9 + da * 7.1) * 9631.7).abs() % 1 * 9;
      final auf = (takt % 1) * 1.6;
      spritzer.add(Offset((x - kamera) % (breit + 40) - 20, y - auf));
    }
    c.drawPoints(
      ui.PointMode.points,
      spritzer,
      Paint()
        ..strokeWidth = 0.5
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x8CCFCBE0),
    );
  }

  /// Ganz vorn zieht ein Geländer vorbei und am Ende ein Ast der Kastanie.
  static void _vorne(Canvas c) {
    final p = Paint()..color = _nacht;
    for (final (von, bis) in const [(70.0, 190.0), (420.0, 520.0)]) {
      c
        ..drawRect(Rect.fromLTRB(von, 13, bis, 14.6), p)
        ..drawRect(Rect.fromLTRB(von, 30, bis, 31.6), p);
      for (var x = von; x <= bis; x += 7.5) {
        c
          ..drawRect(Rect.fromLTRB(x, 10.6, x + 1.3, 60), p)
          ..drawCircle(Offset(x + 0.65, 10.2), 1.3, p);
      }
    }
    final ast = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = _nacht;
    c
      ..drawPath(
        Path()
          ..moveTo(900, -84)
          ..cubicTo(850, -78, 810, -74, 770, -58),
        ast..strokeWidth = 4,
      )
      ..drawPath(
        Path()
          ..moveTo(836, -76)
          ..quadraticBezierTo(812, -84, 792, -80),
        ast..strokeWidth = 2.4,
      );
    for (final (x, y, w) in const [(770.0, -57.0, 0.4), (784.0, -61.0, 1.5), (796.0, -66.0, 0.9), (792.0, -80.0, 2.2), (806.0, -82.0, 1.2), (820.0, -73.0, 0.6)]) {
      // Kastanienblätter: fünf Finger.
      for (var i = -2; i <= 2; i++) {
        c
          ..save()
          ..translate(x, y)
          ..rotate(w + i * 0.5)
          ..drawOval(const Rect.fromLTRB(-1.9, 0, 1.9, 11), p)
          ..restore();
      }
    }
  }

  @override
  bool shouldRepaint(Strassenmaler alt) => alt.boden != boden || alt.faden != faden || alt.stand != stand || alt.figur != figur;
}
