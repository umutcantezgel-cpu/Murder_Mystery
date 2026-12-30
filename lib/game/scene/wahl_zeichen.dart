import 'dart:math' as math;
import 'dart:ui';

import '../../stil/schonung.dart';
import '../../ui/pfade.dart';
import '../iso_math.dart';
import '../szenen_erweiterung.dart' show Handlungsbild;
import 'flachbild.dart';
import 'lighting.dart' show LightingRenderer;
import 'palette.dart';

export '../szenen_erweiterung.dart' show Handlungsbild;

/// Zeichen der laufenden Wahl in der Szene: Anstecker über Personen und Orten,
/// die Punktspur zum angetippten Ziel, die Beweistafel an durchsuchten Stellen
/// und der kleine Auftritt eines Fundes (oder des Gespensts bei Pech).
///
/// Alles hängt nur von Ort und Zeit ab; über Täter und richtige Wahl verrät
/// kein Zeichen etwas.
abstract final class WahlZeichen {
  static const _gold = Color(0xFFF2C25B);
  static const _goldHell = Color(0xFFFFEDB8);
  static const _goldTief = Color(0xFFB57A24);
  static const _tinteOben = Color(0xFF322838);
  static const _tinteUnten = Color(0xFF151019);
  static const _papier = Color(0xFFF6EFDD);
  static const _weiss = Color(0xFFFFFFFF);
  static const _kuehl = Color(0xFFCFE6F2);

  /// Dauer des Auftritts nach einem Fund und nach Pech (Sekunden).
  static const fundDauer = 2.1, spukDauer = 2.6;

  /// Höhe des Ansteckers von der Spitze bis zum oberen Rand.
  static const ansteckerHoehe = 27.0;

  static double _federn(double x) {
    if (x >= 1) return 1;
    const c1 = 1.70158, c3 = c1 + 1;
    return 1 + c3 * math.pow(x - 1, 3) + c1 * math.pow(x - 1, 2);
  }

  static double _weich(double x) {
    final k = x.clamp(0.0, 1.0);
    return k * k * (3 - 2 * k);
  }

  static Path _stern(double r) {
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final rr = i.isEven ? r : r * 0.24;
      i == 0 ? p.moveTo(math.cos(a) * rr, math.sin(a) * rr) : p.lineTo(math.cos(a) * rr, math.sin(a) * rr);
    }
    return p..close();
  }

  /// Im Browser ([Schonung]) entsteht jedes Zeichen einmal und wird dann gestempelt. Dort
  /// rechnet der Prozessor sonst jede geschwungene Form in jedem Bild neu aus.
  static final Map<Object, Image> _stempel = {};
  static const _stempelRes = 5.0;

  static void _stempeln(Canvas c, Object schluessel, Rect feld, double deckung, void Function(Canvas c) malen) {
    final bild = Schonung.an ? _stempel[schluessel] ?? LightingRenderer.rastern(feld, _stempelRes, malen) : null;
    if (bild == null) {
      if (deckung < 0.99) c.saveLayer(feld, Paint()..color = Color.fromRGBO(0, 0, 0, deckung));
      malen(c);
      if (deckung < 0.99) c.restore();
      return;
    }
    _stempel[schluessel] = bild;
    c.drawImageRect(
      bild,
      Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()),
      feld,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(0, 0, 0, deckung),
    );
  }

  static const _ansteckerFeld = Rect.fromLTRB(-14, -30, 14, 4);

  static void _anstecker(Canvas c, Handlungsbild bild, double deckung) => _stempeln(c, ('anstecker', bild), _ansteckerFeld, deckung, (c) {
    const mitte = Offset(0, -16);
    _scheibe(c, mitte, 10, spitz: true);
    handlungsbild(c, mitte, bild, _goldHell);
  });

  // --- Anstecker ---------------------------------------------------------------

  /// Anstecker mit der Spitze bei [spitze]. [massstab] hält ihn auch weit
  /// herausgezoomt lesbar, [auftritt] (0..1) lässt ihn aufspringen.
  static void anstecker(Canvas c, Offset spitze, Handlungsbild bild, double t, int same, {double massstab = 1, double auftritt = 1, double deckung = 1, bool ruhig = false}) {
    if (auftritt <= 0 || deckung <= 0.02) return;
    final heben = ruhig ? 0.0 : math.sin(t * 2.1 + same) * 1.6;
    final puls = ruhig ? 0.5 : 0.5 + 0.5 * math.sin(t * 2.6 + same * 0.8);
    c.save();
    c.translate(spitze.dx, spitze.dy + heben);
    c.scale(massstab * _federn(auftritt));
    const mitte = Offset(0, -16);
    // Im Dunst eines fernen Raums steht das Zeichen blass und ohne Schein.
    if (deckung < 0.99) {
      _anstecker(c, bild, deckung);
      c.restore();
      return;
    }
    final schein = 19.0 + 3 * puls;
    c.drawCircle(
      mitte,
      schein,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = Gradient.radial(mitte, schein, [withAlpha(_gold, 0.34 + 0.16 * puls), withAlpha(_gold, 0)], const [0.35, 1]),
    );
    _anstecker(c, bild, 1);
    // Alle paar Sekunden läuft ein Glitzern über den Rand.
    final g = ruhig ? 1.0 : (t * 0.36 + same * 0.17) % 1.0;
    if (g < 0.2) {
      final k = math.sin(g / 0.2 * math.pi);
      c.save();
      c.translate(7.2, -23.0);
      c.rotate(g * 6);
      c.drawPath(_stern(5.2 * k), Paint()..color = withAlpha(_weiss, 0.95 * k));
      c.restore();
    }
    c.restore();
  }

  /// Kleines Zeichen an einer Stelle, die man freiwillig besuchen kann:
  /// halb so laut wie ein Anstecker und ohne Schein.
  static void merkzeichen(Canvas c, Offset spitze, Handlungsbild bild, double t, int same, {double massstab = 1, double auftritt = 1, double deckung = 1, bool ruhig = false}) {
    if (auftritt <= 0 || deckung <= 0.02) return;
    final heben = ruhig ? 0.0 : math.sin(t * 1.7 + same) * 1.1;
    c.save();
    c.translate(spitze.dx, spitze.dy + heben);
    c.scale(massstab * _federn(auftritt));
    c.translate(0, -16);
    void malen(Canvas c, double deckung) {
      final hell = withAlpha(_kuehl, 0.95 * deckung);
      c.drawCircle(Offset.zero, 7.6, Paint()..color = withAlpha(_tinteUnten, 0.78 * deckung));
      c.drawCircle(Offset.zero, 7.6, Paint()..color = withAlpha(_kuehl, 0.7 * deckung)..style = PaintingStyle.stroke..strokeWidth = 1.1);
      handlungsbild(c, Offset.zero, bild, hell, groesse: 0.78);
    }

    if (Schonung.an) {
      _stempeln(c, ('merkzeichen', bild), Rect.fromCircle(center: Offset.zero, radius: 9), deckung, (c) => malen(c, 1));
    } else {
      malen(c, deckung);
    }
    c.restore();
  }

  /// Wegweiser am Bildrand (Bildschirmpixel): Das Ziel liegt außerhalb des
  /// Bildes in Richtung [winkel].
  static void wegweiser(Canvas c, Offset m, double winkel, Handlungsbild bild, double t, {double massstab = 1, bool ruhig = false}) {
    final stoss = ruhig ? 0.0 : (0.5 + 0.5 * math.sin(t * 3.4)) * 2.4;
    c.save();
    c.translate(m.dx, m.dy);
    c.scale(massstab);
    c.save();
    c.rotate(winkel);
    final pfeil = Path()
      ..moveTo(15 + stoss, -6)
      ..lineTo(22.5 + stoss, 0)
      ..lineTo(15 + stoss, 6)
      ..quadraticBezierTo(17 + stoss, 0, 15 + stoss, -6)
      ..close();
    c.drawPath(pfeil, Paint()..color = const Color(0xB30E0A12)..style = PaintingStyle.stroke..strokeWidth = 3..strokeJoin = StrokeJoin.round);
    c.drawPath(pfeil, Paint()..color = _gold);
    c.restore();
    _stempeln(c, ('wegweiser', bild), Rect.fromCircle(center: Offset.zero, radius: 15), 1, (c) {
      _scheibe(c, Offset.zero, 12);
      handlungsbild(c, Offset.zero, bild, _goldHell, groesse: 1.1);
    });
    c.restore();
  }

  /// Dunkle Scheibe mit goldenem Rand, auf Wunsch mit Spitze nach unten.
  static void _scheibe(Canvas c, Offset m, double r, {bool spitz = false}) {
    var form = Path()..addOval(Rect.fromCircle(center: m, radius: r));
    if (spitz) {
      final zipfel = Path()
        ..moveTo(m.dx - 5, m.dy + r * 0.8)
        ..quadraticBezierTo(m.dx - 1.2, m.dy + r + 1.6, m.dx, m.dy + 16)
        ..quadraticBezierTo(m.dx + 1.2, m.dy + r + 1.6, m.dx + 5, m.dy + r * 0.8)
        ..close();
      form = verschneide(PathOperation.union, form, zipfel);
    }
    c.drawPath(form.shift(const Offset(0, 1.2)), Paint()..color = const Color(0x66000000)..style = PaintingStyle.stroke..strokeWidth = 3);
    c.drawPath(form, Paint()..shader = Gradient.linear(m.translate(0, -r), m.translate(0, r), const [_tinteOben, _tinteUnten]));
    c.drawPath(
      form,
      Paint()
        ..shader = Gradient.linear(m.translate(-r, -r), m.translate(r, r), const [_goldHell, _gold, _goldTief], const [0, 0.45, 1])
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
    c.drawArc(Rect.fromCircle(center: m, radius: r - 2.4), 3.5, 1.1, false, Paint()..color = const Color(0x40FFFFFF)..style = PaintingStyle.stroke..strokeWidth = 1.1..strokeCap = StrokeCap.round);
  }

  /// Großer Knopf im Stil der Anstecker; ohne [akzent] ruht er (graues Glas).
  static void knopf(Canvas c, Offset m, double r, {Color? akzent}) {
    final kreis = Rect.fromCircle(center: m, radius: r);
    c.drawCircle(m.translate(0, 2.5), r, Paint()..color = const Color(0x70000000));
    if (akzent == null) {
      c.drawCircle(m, r, Paint()..color = const Color(0xB3161219));
      c.drawCircle(m, r - 1, Paint()..color = const Color(0x40FFFFFF)..style = PaintingStyle.stroke..strokeWidth = 1.5);
      return;
    }
    c.drawCircle(
      m,
      r,
      Paint()..shader = Gradient.radial(m.translate(-r * 0.25, -r * 0.4), r * 1.35, [mix(_tinteOben, akzent, 0.3), _tinteUnten]),
    );
    c.drawCircle(
      m,
      r - 1.5,
      Paint()
        ..shader = Gradient.linear(kreis.topLeft, kreis.bottomRight, const [_goldHell, _gold, _goldTief], const [0, 0.45, 1])
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    c.drawCircle(m, r - 5.5, Paint()..color = withAlpha(_gold, 0.28)..style = PaintingStyle.stroke..strokeWidth = 1);
    c.drawArc(Rect.fromCircle(center: m, radius: r - 8.5), 3.55, 1.0, false, Paint()..color = const Color(0x4DFFFFFF)..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round);
  }

  /// Sprechblase oder Lupe um [m], rund 11 Pixel groß.
  static void handlungsbild(Canvas c, Offset m, Handlungsbild bild, Color farbe, {double groesse = 1}) {
    c.save();
    c.translate(m.dx, m.dy);
    c.scale(groesse);
    switch (bild) {
      case Handlungsbild.sprechen:
        final blase = Path()
          ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-5.6, -4.9, 5.6, 2.7), const Radius.circular(3)));
        final zipfel = Path()
          ..moveTo(-3.4, 2)
          ..lineTo(-3.8, 5.6)
          ..lineTo(0.6, 2)
          ..close();
        c.drawPath(verschneide(PathOperation.union, blase, zipfel), Paint()..color = farbe);
        final punkt = Paint()..color = _tinteUnten;
        for (final x in const [-2.9, 0.0, 2.9]) {
          c.drawCircle(Offset(x, -1.1), 1.05, punkt);
        }
      case Handlungsbild.suchen:
        final rand = Paint()
          ..color = farbe
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        c.drawLine(const Offset(1.4, 1.4), const Offset(4.9, 4.9), rand..strokeWidth = 2.6);
        c.drawCircle(const Offset(-1.2, -1.2), 3.7, Paint()..color = withAlpha(const Color(0xFF8FD6E6), 0.35));
        c.drawCircle(const Offset(-1.2, -1.2), 3.7, rand..strokeWidth = 1.7);
        c.drawArc(Rect.fromCircle(center: const Offset(-1.2, -1.2), radius: 1.9), 3.5, 1.2, false, rand..strokeWidth = 0.9);
      case Handlungsbild.umsehen:
        final auge = Path()
          ..moveTo(-6, 0)
          ..quadraticBezierTo(0, -7.6, 6, 0)
          ..quadraticBezierTo(0, 7.6, -6, 0)
          ..close();
        c.drawPath(auge, Paint()..color = farbe);
        c.drawCircle(Offset.zero, 2.5, Paint()..color = _tinteUnten);
        c.drawCircle(const Offset(-0.8, -0.8), 0.8, Paint()..color = farbe);
      case Handlungsbild.treppe:
        final stufen = Path()
          ..moveTo(-5.4, 4.6)
          ..lineTo(-5.4, 2)
          ..lineTo(-1.9, 2)
          ..lineTo(-1.9, -1)
          ..lineTo(1.6, -1)
          ..lineTo(1.6, -4)
          ..lineTo(5.4, -4)
          ..lineTo(5.4, 4.6)
          ..close();
        c.drawPath(stufen, Paint()..color = farbe..strokeJoin = StrokeJoin.round);
      case Handlungsbild.folgen:
        // Zwei Schuhabdrücke, einer vor dem anderen.
        final sohle = Paint()..color = farbe;
        for (final (x, y) in const [(-2.7, 1.5), (2.7, -1.5)]) {
          c
            ..drawOval(Rect.fromCenter(center: Offset(x, y - 1.6), width: 3.9, height: 5.4), sohle)
            ..drawOval(Rect.fromCenter(center: Offset(x, y + 3), width: 3, height: 2.8), sohle);
        }
      case Handlungsbild.haende:
        // Zwei Leute nebeneinander: Hier geht es nur gemeinsam.
        final leute = Paint()..color = farbe;
        for (final x in const [-3.0, 3.0]) {
          c
            ..drawCircle(Offset(x, -2.9), 2.1, leute)
            ..drawPath(
              Path()
                ..moveTo(x - 2.7, 4.6)
                ..lineTo(x - 2.7, 2.6)
                ..arcToPoint(Offset(x + 2.7, 2.6), radius: const Radius.circular(2.7))
                ..lineTo(x + 2.7, 4.6)
                ..close(),
              leute,
            );
        }
    }
    c.restore();
  }

  /// Fortschritt einer Handlung in Bildschirmpixeln: der Anstecker als Uhr.
  static void fortschritt(Canvas c, Offset m, double anteil, Color farbe, Handlungsbild? bild) {
    _scheibe(c, m, 11.5);
    if (bild != null) handlungsbild(c, m, bild, _papier, groesse: 0.92);
    final bogen = Rect.fromCircle(center: m, radius: 11.5);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c.drawCircle(m, 11.5, p..color = const Color(0xFF0E0A12)..strokeWidth = 4.2);
    c.drawCircle(m, 11.5, p..color = const Color(0x55FFFFFF)..strokeWidth = 2.2);
    final winkel = math.pi * 2 * anteil.clamp(0.0, 1.0);
    c.drawArc(bogen, -math.pi / 2, winkel, false, p..color = farbe..strokeWidth = 3.2);
    final kopf = m + Offset(math.sin(winkel), -math.cos(winkel)) * 11.5;
    c.drawCircle(kopf, 2.2, Paint()..color = _goldHell);
  }

  /// Weicher goldener Kreis unter einer Person, die zur Wahl steht (Boden).
  static void standkreis(Canvas c, double x, double y, double t, int same, {bool ruhig = false}) {
    final puls = ruhig ? 0.5 : 0.5 + 0.5 * math.sin(t * 2.6 + same * 0.8);
    final o = Iso.toScreen(x, y);
    c.save();
    c.translate(o.dx, o.dy);
    Iso.applyGround(c);
    _hof.lege(c);
    c.scale(1 + 0.08 * puls);
    _ring.lege(c, deckung: 0.55 + 0.3 * puls);
    c.restore();
  }

  static final _hof = Flachbild(Rect.fromCircle(center: Offset.zero, radius: 0.64), dichte: const Offset(80, 80), (c) {
    c.drawCircle(Offset.zero, 0.62, Paint()..shader = Gradient.radial(Offset.zero, 0.62, [withAlpha(_gold, 0.34), withAlpha(_gold, 0)]));
  });
  static final _ring = Flachbild(Rect.fromCircle(center: Offset.zero, radius: 0.42), (c) {
    c.drawCircle(Offset.zero, 0.38, Paint()..color = _gold..style = PaintingStyle.stroke..strokeWidth = 0.04);
  });

  // --- Weg und Ziel ------------------------------------------------------------

  /// Abstand der Punkte einer Wegspur in Kacheln.
  static const _schritt = 0.36;

  /// Punkte der Spur vom Standort zum Ziel [weg].last, vom Ziel aus gezählt:
  /// Beim Laufen bleiben sie liegen und verschwinden unter den Füßen.
  static List<Offset> spurPunkte(Offset von, List<Offset> weg) {
    final aus = <Offset>[];
    var rest = _schritt * 1.4;
    var b = weg.isEmpty ? von : weg.last;
    for (var i = weg.length - 2; i >= -1 && aus.length < 400; i--) {
      final a = i < 0 ? von : weg[i];
      final lang = (a - b).distance;
      while (rest < lang && aus.length < 400) {
        aus.add(Offset.lerp(b, a, rest / lang)!);
        rest += _schritt;
      }
      rest -= lang;
      b = a;
    }
    return aus;
  }

  /// Erster sichtbarer Punkt der Spur: Auf langen Wegen zeigt sie nur das
  /// Stück vor dem Detektiv.
  static int spurAb(List<Offset> punkte) => math.max(0, punkte.length - 40);

  /// Punktspur auf dem Boden; eine helle Welle läuft zum Ziel.
  static void spur(Canvas c, Offset von, List<Offset> punkte, Color farbe, double t, {bool ruhig = false}) {
    final hell = mix(farbe, _weiss, 0.8);
    c.save();
    Iso.applyGround(c);
    final ab = spurAb(punkte);
    for (var i = ab; i < punkte.length; i++) {
      final p = punkte[i];
      // Unter den Füßen verschwindet die Spur, weit voraus läuft sie aus.
      final fern = ab == 0 ? 1.0 : ((i - ab + 1) / 10).clamp(0.0, 1.0);
      final nah = (((p - von).distance - 0.3) / 0.5).clamp(0.0, 1.0) * fern;
      if (nah <= 0) continue;
      final welle = ruhig ? 0.5 : math.pow(0.5 + 0.5 * math.sin(t * 7 + i * 0.75), 3).toDouble();
      final r = 0.062 + 0.026 * welle;
      c.drawCircle(p.translate(0.012, 0.012), r + 0.03, Paint()..color = Color.fromRGBO(0, 0, 0, 0.5 * nah));
      c.drawCircle(p, r, Paint()..color = withAlpha(mix(mix(farbe, _weiss, 0.3), hell, welle), nah));
    }
    c.restore();
  }

  /// Zielmarke auf dem Boden: springt beim Tippen auf und bleibt bis zur
  /// Ankunft; [deckung] blendet sie danach aus.
  static void zielmarke(Canvas c, Offset ziel, Color farbe, double t, {double deckung = 1, bool ruhig = false}) {
    if (deckung <= 0) return;
    final o = Iso.toScreen(ziel.dx, ziel.dy);
    final auf = ruhig ? 1.0 : _federn((t / 0.28).clamp(0.0, 1.0));
    final puls = ruhig ? 0.5 : 0.5 + 0.5 * math.sin(t * 5);
    final strich = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c.save();
    c.translate(o.dx, o.dy);
    Iso.applyGround(c);
    final r = (0.27 + 0.03 * puls) * auf;
    c.drawCircle(Offset.zero, r + 0.12, Paint()..shader = Gradient.radial(Offset.zero, r + 0.12, [withAlpha(farbe, 0.32 * deckung), withAlpha(farbe, 0)]));
    c.drawCircle(Offset.zero, r, strich..color = Color.fromRGBO(0, 0, 0, 0.45 * deckung)..strokeWidth = 0.095);
    c.drawCircle(Offset.zero, r, strich..color = withAlpha(farbe, deckung)..strokeWidth = 0.05);
    c.drawCircle(Offset.zero, 0.07 * auf, Paint()..color = withAlpha(mix(farbe, _weiss, 0.5), deckung));
    // Der Tipp selbst: ein Ring, der sich einmal ausbreitet.
    final k = t / 0.45;
    if (!ruhig && k < 1) {
      c.drawCircle(Offset.zero, r + 0.5 * _weich(k), strich..color = withAlpha(mix(farbe, _weiss, 0.4), (1 - k) * 0.9 * deckung)..strokeWidth = 0.05);
    }
    c.restore();
  }

  // --- Beweistafel ---------------------------------------------------------------

  /// Kleine gelbe Beweistafel am Boden: Hier hat die Detektei schon gesucht.
  static void tafel(Canvas c, Offset boden, {double auftritt = 1}) {
    if (auftritt <= 0) return;
    c.save();
    c.translate(boden.dx, boden.dy);
    c.drawOval(Rect.fromCenter(center: const Offset(1.5, 0.4), width: 15, height: 5), Paint()..color = const Color(0x59000000));
    c.scale(1, _federn(auftritt));
    // Rückseite, dann die schräge Vorderseite.
    final hinten = Path()
      ..moveTo(-3.6, -10)
      ..lineTo(4.6, -12)
      ..lineTo(8, -4.4)
      ..lineTo(0, -1.6)
      ..close();
    c.drawPath(hinten, Paint()..color = const Color(0xFF9A7418));
    final vorn = Path()
      ..moveTo(-3.6, -10)
      ..lineTo(4.6, -12)
      ..lineTo(5.6, -0.6)
      ..lineTo(-5.2, 2)
      ..close();
    c.drawPath(vorn, Paint()..shader = Gradient.linear(const Offset(0, -12), const Offset(0, 2), const [Color(0xFFFFDC55), Color(0xFFE0A61E)]));
    c.drawPath(vorn, Paint()..color = const Color(0xFF241B10)..style = PaintingStyle.stroke..strokeWidth = 0.9..strokeJoin = StrokeJoin.round);
    c.drawLine(const Offset(-3.3, -9.2), const Offset(4.5, -11.1), Paint()..color = const Color(0x99FFFFFF)..strokeWidth = 0.7);
    // Eine Lupe statt einer Nummer.
    c.save();
    c.translate(0.4, -5.2);
    c.skew(0, -0.24);
    handlungsbild(c, Offset.zero, Handlungsbild.suchen, const Color(0xFF241B10), groesse: 0.66);
    c.restore();
    c.restore();
  }

  // --- Ausgang -------------------------------------------------------------------

  /// Ein Fund: Lichtring, Funken und die neue Karte, die über [o] aufsteigt
  /// und davonfliegt. [person]: ein Notizblatt statt eines Fotos. Mit [fotos] sieht
  /// man, was es ist, und die Karten fliegen nach [nach], wo das Notizbuch liegt.
  static void fund(Canvas c, Offset o, double t, {required bool person, List<void Function(Canvas c, Rect feld)> fotos = const [], Offset? nach, double massstab = 1, bool ruhig = false}) {
    if (t < 0 || t >= fundDauer) return;
    if (!ruhig) {
      final k = _weich(t / 0.6);
      if (t < 0.6) {
        c.drawCircle(
          o,
          8 + 44 * k,
          Paint()
            ..blendMode = BlendMode.plus
            ..color = withAlpha(_gold, 0.65 * (1 - k))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5 * (1 - k) + 0.6,
        );
      }
      for (var i = 0; i < 14; i++) {
        final leben = 0.75 + (i * 37 % 10) * 0.06;
        final q = t / leben;
        if (q >= 1) continue;
        final w = i / 14 * math.pi * 2 + (i * 53 % 7) * 0.09;
        final weit = (26 + (i * 29 % 17)) * (1 - math.pow(1 - q, 2.4));
        final p = o + Offset(math.cos(w) * weit, math.sin(w) * weit * 0.72 + 26 * q * q);
        c.save();
        c.translate(p.dx, p.dy);
        c.rotate(w + t * 5);
        c.drawPath(_stern((i.isEven ? 5.0 : 3.4) * (1 - q * q)), Paint()..color = withAlpha(i % 3 == 0 ? _weiss : _goldHell, 1 - q * q));
        c.restore();
      }
    }
    final auf = ruhig ? 1.0 : _federn((t / 0.42).clamp(0.0, 1.0));
    final fort = _weich((t - 1.45) / (fundDauer - 1.45));
    final deckung = 1 - fort;
    if (deckung <= 0.01) return;
    if (fotos.isNotEmpty) return _faecher(c, o, t, fotos, nach, massstab, ruhig);
    c.save();
    c.translate(o.dx, o.dy - 24 * auf - (ruhig ? 0 : 34 * fort) - (ruhig ? 0 : math.sin(t * 3) * 1.2));
    c.rotate(ruhig ? -0.06 : -0.5 * (1 - auf) - 0.07 + math.sin(t * 2.4) * 0.05 + fort * 0.35);
    c.scale((0.25 + 0.75 * auf) * (1 - 0.45 * fort));
    final glut = Rect.fromCenter(center: Offset.zero, width: 62, height: 62);
    c.drawOval(glut, Paint()..blendMode = BlendMode.plus..shader = Gradient.radial(Offset.zero, 31, [withAlpha(_gold, 0.5 * deckung), withAlpha(_gold, 0)], const [0.25, 1]));
    _karte(c, person, deckung);
    c.restore();
  }

  /// Bis zu drei Fotos steigen nacheinander auf, stehen kurz als Fächer da und fliegen davon.
  static void _faecher(Canvas c, Offset o, double t, List<void Function(Canvas c, Rect feld)> fotos, Offset? nach, double massstab, bool ruhig) {
    final n = math.min(fotos.length, 3);
    for (var i = 0; i < n; i++) {
      final tt = t - i * 0.12;
      if (tt <= 0) continue;
      final auf = ruhig ? 1.0 : _federn((tt / 0.42).clamp(0.0, 1.0));
      final fort = ruhig ? 0.0 : _weich((tt - 1.3) / (fundDauer - 1.3 - 0.24));
      if (fort >= 1) continue;
      final seite = i - (n - 1) / 2;
      final hier = o + Offset(seite * 38 * auf, -66 * auf + seite.abs() * 5 - (ruhig ? 0 : math.sin(tt * 3) * 1.2)) * massstab;
      final ziel = nach ?? hier.translate(0, -40);
      // Im Bogen hinüber, wie ins Notizbuch gesteckt.
      final p = Offset.lerp(hier, ziel, fort)!.translate(0, -26 * massstab * math.sin(fort * math.pi));
      c
        ..save()
        ..translate(p.dx, p.dy)
        ..rotate(seite * 0.16 - (ruhig ? 0 : 0.5 * (1 - auf)) + fort * 0.5)
        ..scale(massstab * (0.25 + 0.75 * auf) * (1 - 0.72 * fort));
      final karte = Rect.fromCenter(center: Offset.zero, width: 46, height: 44), foto = Rect.fromLTRB(karte.left + 3, karte.top + 3, karte.right - 3, karte.bottom - 9);
      c
        ..drawRect(karte.shift(const Offset(1.8, 2.6)), Paint()..color = const Color(0x73000000))
        ..drawRect(karte, Paint()..color = _papier)
        ..drawRect(foto, Paint()..color = const Color(0xFF201812));
      fotos[i](c, foto);
      c.restore();
    }
  }

  /// Die neue Karte der Fallakte: Foto mit Lupe oder Notizblatt mit Zeilen.
  static void _karte(Canvas c, bool person, double a) {
    final r = Rect.fromCenter(center: Offset.zero, width: 21, height: 25);
    c.drawRect(r.shift(const Offset(1.2, 1.8)), Paint()..color = Color.fromRGBO(0, 0, 0, 0.45 * a));
    c.drawRect(r, Paint()..color = withAlpha(_papier, a));
    if (person) {
      final zeile = Paint()
        ..color = withAlpha(const Color(0xFF3A3A5E), 0.75 * a)
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 5; i++) {
        final y = -4.6 + i * 3.4;
        c.drawLine(Offset(-7.4, y), Offset(i == 4 ? 1.5 : (i.isEven ? 7.2 : 5.4), y), zeile);
      }
      handlungsbild(c, const Offset(-4.4, -8.7), Handlungsbild.sprechen, withAlpha(_goldTief, a), groesse: 0.5);
    } else {
      final foto = Rect.fromLTRB(r.left + 2, r.top + 2, r.right - 2, r.bottom - 6);
      c.drawRect(foto, Paint()..shader = Gradient.linear(foto.topLeft, foto.bottomRight, [withAlpha(const Color(0xFF4C5C74), a), withAlpha(const Color(0xFF232838), a)]));
      handlungsbild(c, foto.center, Handlungsbild.suchen, withAlpha(_goldHell, a), groesse: 1.05);
    }
    // Büroklammer.
    final draht = Paint()
      ..color = withAlpha(const Color(0xFFBFC6D2), a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(r.right - 7, r.top - 3, 3.4, 8.4), const Radius.circular(1.7)), draht);
  }

  /// Pech: Das Gespenst vom Würfel steigt auf, wiegt sich und verblasst.
  static void spuk(Canvas c, Offset o, double t, {bool ruhig = false}) {
    if (t < 0 || t >= spukDauer) return;
    final k = t / spukDauer;
    final a = _weich(t / 0.3) * (1 - _weich((k - 0.55) / 0.45));
    if (a <= 0.01) return;
    if (!ruhig && t < 0.9) {
      final q = t / 0.9;
      for (var i = 0; i < 7; i++) {
        final w = i / 7 * math.pi * 2;
        c.drawCircle(o + Offset(math.cos(w) * 18 * q, math.sin(w) * 8 * q - 6 * q), 3 + 5 * q, Paint()..color = withAlpha(const Color(0xFFB9B4C6), 0.4 * (1 - q)));
      }
    }
    c.save();
    c.translate(o.dx + (ruhig ? 0 : math.sin(t * 3.2) * 5), o.dy - (ruhig ? 26 : 8 + 40 * _weich(k * 1.2)));
    c.rotate(ruhig ? 0 : math.sin(t * 3.2 + 0.7) * 0.12);
    final glut = Paint()
      ..blendMode = BlendMode.plus
      ..shader = Gradient.radial(Offset.zero, 24, [withAlpha(const Color(0xFFA9C4FF), 0.35 * a), withAlpha(const Color(0xFFA9C4FF), 0)]);
    c.drawCircle(Offset.zero, 24, glut);
    final saum = ruhig ? 0.0 : t * 7;
    final leib = Path()
      ..moveTo(-8.5, 9)
      ..lineTo(-8.5, -3)
      ..cubicTo(-8.5, -14.5, 8.5, -14.5, 8.5, -3)
      ..lineTo(8.5, 9);
    for (var i = 0; i < 4; i++) {
      final x0 = 8.5 - i * 4.25;
      leib.quadraticBezierTo(x0 - 2.1, (i.isEven ? 13 : 5.5) + math.sin(saum + i) * 1.1, x0 - 4.25, 9);
    }
    leib.close();
    c.drawPath(
      leib,
      Paint()..shader = Gradient.linear(const Offset(0, -12), const Offset(0, 12), [withAlpha(const Color(0xFFFFFFFF), 0.95 * a), withAlpha(const Color(0xFFBFD0F4), 0.6 * a)]),
    );
    // Ärmchen, Augen und ein verschmitzter Mund.
    final arm = Paint()
      ..color = withAlpha(const Color(0xFFF2F6FF), 0.9 * a)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;
    final wink = ruhig ? 0.0 : math.sin(t * 9) * 2.4;
    c.drawLine(const Offset(8, 0), Offset(12.2, -4.5 + wink), arm);
    c.drawLine(const Offset(-8, 1), const Offset(-11.4, 3.4), arm);
    final tinte = Paint()..color = withAlpha(const Color(0xFF2A2438), a);
    c.drawOval(Rect.fromCenter(center: const Offset(-3, -4), width: 2.6, height: 3.8), tinte);
    c.drawOval(Rect.fromCenter(center: const Offset(3, -4), width: 2.6, height: 3.8), tinte);
    c.drawArc(
      Rect.fromCenter(center: const Offset(0, -0.4), width: 5, height: 4),
      0.2,
      math.pi - 0.4,
      false,
      tinte
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.2,
    );
    c.restore();
  }
}
