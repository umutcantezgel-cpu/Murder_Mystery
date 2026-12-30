import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'platz_leute.dart';
import 'regeln.dart';

/// Von wo man auf den Platz sieht: [y] und [z] ist die Stelle der Kamera, [neig] wie weit sie nach unten schaut (Bogenmaß).
class Blick {
  const Blick({this.x = 0, required this.y, required this.z, required this.neig, this.nah = 1});

  /// Über die Schulter beim Zielen.
  static const werfen = Blick(y: 0.5, z: 2.35, neig: 0.27);

  /// Einen Schritt herangegangen: Man sieht von schräg oben, was wie nah am Schweinchen liegt.
  factory Blick.auf(double x, double y) => Blick(x: x * 0.8, y: y - 2.35, z: 2.75, neig: 0.86);

  final double x, y, z, neig, nah;

  static Blick zwischen(Blick a, Blick b, double t) {
    double m(double p, double q) => p + (q - p) * t;
    return Blick(x: m(a.x, b.x), y: m(a.y, b.y), z: m(a.z, b.z), neig: m(a.neig, b.neig), nah: m(a.nah, b.nah));
  }

  Auge fuer(Size s) => Auge(this, s);
}

/// Rechnet zwischen Platz und Bildschirm hin und her.
class Auge {
  Auge(this.b, this.s) : c = math.cos(b.neig), n = math.sin(b.neig), f = math.max(math.min(s.width * 0.95, s.height * 1.55), s.height * 0.78) * b.nah;
  final Blick b;
  final Size s;
  final double c, n, f;

  double get mitte => s.height * 0.46;

  /// Hochkant.
  bool get schmal => s.width < s.height * 0.9;
  double tief(double y, double z) => (y - b.y) * c - (z - b.z) * n;

  /// Wo ein Punkt zu sehen ist. Was hinter der Kamera liegt, rückt an ihren Rand.
  Offset p(double x, double y, [double z = 0]) {
    final t = math.max(tief(y, z), 0.25);
    return Offset(s.width / 2 + f * (x - b.x) / t, mitte - f * ((y - b.y) * n + (z - b.z) * c) / t);
  }

  double mass(double y, [double z = 0]) => f / math.max(tief(y, z), 0.25);

  /// Die Stelle auf dem Boden unter [o], oder nichts, wenn dort Himmel ist.
  (double, double)? boden(Offset o) {
    final k = (mitte - o.dy) / f, fall = n - k * c;
    if (fall < 0.02) return null;
    final t = b.z / fall;
    return (b.x + (o.dx - s.width / 2) / f * t, b.y + t * (c + k * n));
  }
}

/// Wie das Licht gerade steht.
class Platzlicht {
  const Platzlicht(this.zeit, this.wetter);
  final String zeit, wetter;

  bool get abend => zeit == 'abend';
  bool get daemmert => zeit == 'daemmerung';
  bool get nass => wetter == 'rain';
  bool get schnee => wetter == 'snow';

  Color faerbe(Color x) {
    var aus = x;
    if (nass) aus = Color.lerp(aus, const Color(0xFF39434C), 0.24)!;
    if (wetter == 'fog') aus = Color.lerp(aus, const Color(0xFFB4BEC2), 0.24)!;
    if (daemmert) aus = Color.lerp(aus, const Color(0xFF7A4A55), 0.26)!;
    if (abend) aus = Color.lerp(aus, const Color(0xFF141C33), 0.6)!;
    return aus;
  }

  Color get himmelOben => abend ? const Color(0xFF0D1428) : (daemmert ? const Color(0xFF5A5784) : (wetter == 'clear' ? const Color(0xFF7FB2D6) : const Color(0xFF97A6B0)));
  Color get himmelUnten => abend ? const Color(0xFF2B3358) : (daemmert ? const Color(0xFFF0A873) : (wetter == 'clear' ? const Color(0xFFDDEBEA) : const Color(0xFFC3CCCF)));
  Color get kies => faerbe(schnee ? const Color(0xFFE3E8EC) : const Color(0xFFCDB48A));
  Color get rasen => faerbe(schnee ? const Color(0xFFD5DEE4) : const Color(0xFF6E8E4B));
}

/// Eine Rolle Bilder, die nur einmal gemalt werden: Bäume, Häuser und Hecke hinter dem Platz.
class Platzkulisse {
  Platzkulisse(this.licht) : bild = _male(licht);
  final Platzlicht licht;
  final ui.Image bild;

  static const weit = 13.4, breit = 26.0, hoch = 9.0, dichte = 62.0;

  void dispose() {
    bild.dispose();
    _grund?.dispose();
    _grund = null;
  }

  ui.Image? _grund;
  (Blick, Size, double)? _grundFuer, _zuletzt;

  /// Wiese, Kies und Bank bestehen aus Tausenden Halmen und Kieseln. Ruht der Blick, liegen sie als ein Bild da, sonst
  /// malte jeder Atemzug der Leute alles neu. Solange er wandert, malt [malen] sie in jedem Bild.
  void grund(Canvas c, Blick blick, Size s, void Function(Canvas c, bool wandert) malen) {
    final dichte = ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 1.0, jetzt = (blick, s, dichte), davor = _zuletzt;
    _zuletzt = jetzt;
    if (davor != jetzt || s.isEmpty) return malen(c, davor != null);
    if (_grundFuer != jetzt || _grund == null) {
      final rec = ui.PictureRecorder();
      malen(Canvas(rec)..scale(dichte), false);
      final p = rec.endRecording();
      _grund?.dispose();
      _grund = null;
      try {
        _grund = p.toImageSync((s.width * dichte).ceil(), (s.height * dichte).ceil());
      } catch (_) {
        // Ohne Bild wird er eben gemalt.
      } finally {
        p.dispose();
      }
      _grundFuer = jetzt;
    }
    final b = _grund;
    if (b == null) return malen(c, false);
    c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromLTWH(0, 0, b.width / dichte, b.height / dichte), _genau);
  }

  static final _genau = Paint()
    ..filterQuality = FilterQuality.low
    ..isAntiAlias = false;

  static ui.Image _male(Platzlicht l) {
    final rec = ui.PictureRecorder(), c = Canvas(rec), r = math.Random(11);
    const w = breit * dichte, h = hoch * dichte;
    double x(double m) => (m + breit / 2) * dichte;
    double y(double m) => h - m * dichte;
    c.drawRect(const Rect.fromLTWH(0, 0, w, h), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, h), [l.himmelOben, l.himmelUnten]));
    if (l.abend) {
      for (var i = 0; i < 70; i++) {
        c.drawCircle(Offset(r.nextDouble() * w, r.nextDouble() * h * 0.6), 0.6 + r.nextDouble(), Paint()..color = Colors.white.withValues(alpha: 0.25 + r.nextDouble() * 0.5));
      }
    } else {
      for (var i = 0; i < 7; i++) {
        final m = Offset(r.nextDouble() * w, h * (0.08 + r.nextDouble() * 0.3)), b = 90.0 + r.nextDouble() * 150;
        for (var j = 0; j < 4; j++) {
          c.drawOval(Rect.fromCenter(center: m.translate((j - 1.5) * b * 0.3, r.nextDouble() * 10), width: b * 0.6, height: b * 0.16), Paint()..color = Colors.white.withValues(alpha: l.wetter == 'clear' ? 0.26 : 0.13));
        }
      }
    }
    // Die Häuser der Domgasse hinter den Bäumen.
    var hx = -13.0;
    while (hx < 13) {
      final b = 1.5 + r.nextDouble() * 1.1, wand = 3.0 + r.nextDouble() * 1.5, dach = 1.0 + r.nextDouble() * 0.8;
      final ton = l.faerbe(Color.lerp(const [Color(0xFFD9BE94), Color(0xFFC99A7B), Color(0xFFB9C0A8), Color(0xFFCFC6B8)][r.nextInt(4)], l.himmelUnten, 0.42)!);
      c
        ..drawRect(Rect.fromLTRB(x(hx), y(wand), x(hx + b), y(0)), Paint()..color = ton)
        ..drawPath(
          Path()
            ..moveTo(x(hx - 0.1), y(wand))
            ..lineTo(x(hx + b / 2), y(wand + dach))
            ..lineTo(x(hx + b + 0.1), y(wand))
            ..close(),
          Paint()..color = l.faerbe(l.schnee ? const Color(0xFFDDE4E8) : Color.lerp(const Color(0xFF8A5546), l.himmelUnten, 0.36)!),
        );
      for (var e = 0; e < 3; e++) {
        for (var i = 0; i < (b / 0.55).floor(); i++) {
          final hell = r.nextDouble() < (l.abend ? 0.6 : (l.daemmert ? 0.4 : 0.05));
          c.drawRect(
            Rect.fromLTWH(x(hx + 0.2 + i * 0.52), y(wand - 0.35 - e * 0.95), 15, 25),
            Paint()..color = hell ? const Color(0xFFFFD58A).withValues(alpha: 0.9) : l.faerbe(const Color(0xFF5E6B75)).withValues(alpha: 0.7),
          );
        }
      }
      hx += b;
    }
    // Zwei Reihen Bäume, die hintere heller.
    for (final (reihe, dunst) in const [(0, 0.34), (1, 0.06)]) {
      for (var i = 0; i < 9; i++) {
        final m = -12.5 + i * 3.1 + r.nextDouble() * 1.4 + reihe * 1.2, stamm = 1.5 + r.nextDouble() * 0.7, k = 1.35 + r.nextDouble() * 0.6;
        if (reihe == 1 && m.abs() < 2.2) continue;
        final laub = l.faerbe(Color.lerp(l.schnee ? const Color(0xFF7D8C8E) : const [Color(0xFF55793A), Color(0xFF6B8A3E), Color(0xFF466B3B)][i % 3], l.himmelUnten, dunst)!);
        c.drawLine(Offset(x(m), y(0)), Offset(x(m), y(stamm + 0.6)), Paint()..color = l.faerbe(Color.lerp(const Color(0xFF5A4232), l.himmelUnten, dunst)!)..strokeWidth = 13 + k * 5);
        // Erst die Masse, dann immer kleinere Büschel darauf, oben im Licht.
        for (var j = 0; j < 150; j++) {
          final a = r.nextDouble() * 2 * math.pi, d = math.sqrt(r.nextDouble()) * k * (j < 26 ? 0.9 : 1.08), o = Offset(x(m + math.cos(a) * d), y(stamm + k + math.sin(a) * d * 0.8));
          final hell = (math.sin(a) * d / k * 0.55 + 0.42 + (j < 26 ? -0.12 : r.nextDouble() * 0.24 - 0.06)).clamp(0.0, 1.0);
          c.drawCircle(o, j < 26 ? 17 + r.nextDouble() * 17 : 4 + r.nextDouble() * 6, Paint()..color = Color.lerp(Color.lerp(laub, const Color(0xFF14201A), 0.4)!, l.schnee ? l.faerbe(const Color(0xFFF1F5F7)) : Color.lerp(laub, const Color(0xFFF2E9A0), l.abend ? 0.05 : 0.24)!, hell)!);
        }
      }
    }
    // Die Hecke am Ende des Platzes.
    for (var i = 0; i < 1300; i++) {
      final m = -13 + r.nextDouble() * 26, z = r.nextDouble() * 1.05 * math.min(1, 0.4 + i / 700), t = z / 1.05;
      c.drawCircle(
        Offset(x(m), y(z)),
        i < 260 ? 9 + r.nextDouble() * 9 : 3 + r.nextDouble() * 4,
        Paint()..color = Color.lerp(l.faerbe(const Color(0xFF23391F)), l.faerbe(l.schnee ? const Color(0xFFE8EEF1) : const Color(0xFF5D8040)), t * t)!,
      );
    }
    final p = rec.endRecording(), aus = p.toImageSync(w.round(), h.round());
    p.dispose();
    return aus;
  }
}

/// Womit man wirft. Mehr als Messing gibt es erst, wenn man jemanden geschlagen oder alle Karten geschafft hat.
enum Kugelart {
  messing(Color(0xFFFFF3CF), Color(0xFFD9A441), Color(0xFF6B4312)),
  murmel(Color(0xFFF2FFFB), Color(0xFF66C7B4), Color(0xFF14544E)),
  eiche(Color(0xFFF6DDB4), Color(0xFFB57A42), Color(0xFF4E2C12)),
  moos(Color(0xFFDDF3DC), Color(0xFF6FA98C), Color(0xFF6A3A1C)),
  buehne(Color(0xFFFFC9BE), Color(0xFFC42B33), Color(0xFF4F0A14)),
  post(Color(0xFFFFFAD0), Color(0xFFF2C81E), Color(0xFF7A5200)),
  sterne(Color(0xFFC9B8FF), Color(0xFF4A2F94), Color(0xFF160B3C));

  const Kugelart(this.hell, this.mitte, this.dunkel);
  final Color hell, mitte, dunkel;

  static Kugelart von(String id) => values.asNameMap()[id] ?? messing;

  /// Was darauf zu sehen ist, um die Mitte gemalt und schon auf die Kugel beschnitten. [d] wandert beim Rollen.
  void zier(Canvas c, double r, double d) {
    Paint strich(Color f, double b) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, r * b)
      ..color = f;
    void reif(double y, Paint p, [double h = 0.5]) => c.drawOval(Rect.fromCenter(center: Offset(0, d + r * y), width: r * 2, height: r * h), p);
    switch (this) {
      case messing:
        final p = strich(dunkel.withValues(alpha: 0.75), 0.09);
        reif(-0.2, p);
        reif(0.2, p);
      case murmel:
        for (final (i, f) in const [Color(0xFFF6C445), Color(0xFFE8637A), Color(0xFFFFFFFF)].indexed) {
          final y = d + r * (i - 1) * 0.34;
          c.drawPath(
            Path()
              ..moveTo(-r, y + r * 0.3)
              ..cubicTo(-r * 0.4, y - r * 0.7, r * 0.3, y + r * 0.8, r, y - r * 0.25),
            strich(f.withValues(alpha: 0.85), 0.17),
          );
        }
      case eiche:
        final p = strich(dunkel.withValues(alpha: 0.6), 0.055);
        for (final g in const [0.3, 0.75, 1.2, 1.65]) {
          c.drawOval(Rect.fromCenter(center: Offset(r * 0.2, d + r * 0.1), width: r * g * 1.15, height: r * g * 0.8), p);
        }
      case moos:
        for (final (x, y, g) in const [(-0.5, -0.2, 0.3), (0.3, -0.5, 0.22), (0.45, 0.3, 0.34), (-0.2, 0.5, 0.26), (0.0, 0.0, 0.16)]) {
          c.drawCircle(Offset(x * r, y * r + d * 0.7), g * r, Paint()..color = const Color(0xFFB0713C).withValues(alpha: 0.8));
        }
        reif(0, strich(dunkel.withValues(alpha: 0.7), 0.08));
      case buehne:
        reif(0, strich(const Color(0xFF7E1018), 0.42), 0.6);
        reif(0, strich(const Color(0xFFF5CC62), 0.24), 0.6);
      case post:
        // Der Stempel: ein Kreis und drei Wellen.
        final p = strich(const Color(0xFF3A2C10).withValues(alpha: 0.85), 0.08);
        c.drawCircle(Offset(-r * 0.25, d), r * 0.4, p);
        for (final y in const [-0.24, 0.0, 0.24]) {
          c.drawPath(
            Path()
              ..moveTo(r * 0.12, d + y * r)
              ..quadraticBezierTo(r * 0.35, d + (y - 0.16) * r, r * 0.55, d + y * r)
              ..quadraticBezierTo(r * 0.78, d + (y + 0.16) * r, r, d + y * r),
            p,
          );
        }
      case sterne:
        for (final (x, y, g) in const [(-0.45, -0.1, 0.24), (0.35, -0.45, 0.17), (0.3, 0.32, 0.27), (-0.2, 0.62, 0.15), (-0.1, -0.66, 0.13)]) {
          c.drawPath(stern(Offset(x * r, y * r + d * 0.7), g * r), Paint()..color = const Color(0xFFFFE08A));
        }
        c.drawCircle(Offset.zero, r * 0.96, strich(const Color(0xFFE9B94E), 0.1));
    }
  }

  static Path stern(Offset o, double r) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final w = -math.pi / 2 + i * math.pi / 5, g = i.isEven ? r : r * 0.45, q = o + Offset(math.cos(w) * g, math.sin(w) * g);
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    return p..close();
  }
}

/// Wohin gerade gezielt wird.
typedef Zielbild = ({Wurfziel ziel, double ring, bool holtAus});

/// Was der Maler wissen muss. Ein Objekt für die ganze Partie, damit nicht bei jedem Bild neu gebaut wird.
class Platzbild extends ChangeNotifier {
  Boulewelt? welt;
  Blick blick = Blick.werfen;
  Zielbild? ziel;

  /// Kratzer im Kies: wo Kugeln gerollt sind.
  final List<List<(double, double)>> spuren = [];

  /// Staub, wo gerade etwas aufkam: Ort und Alter in Sekunden.
  final List<({double x, double y, double kraft, double seit})> staub = [];

  /// Welche Kugeln gerade gezählt werden, und das Maßband zur nächsten.
  Set<int> zaehlt = const {};
  ({Kugel kugel, String text})? band;

  /// Womit die eigene Figur wirft.
  Kugelart art = Kugelart.messing;

  /// Bei Emils Karten: der Kreidekreis, in dem die Kugel liegen soll, und der Stern, der sagt, wohin er selbst gezielt hat.
  ({double x, double y, double r})? kreis;
  ({double x, double y})? stern;

  /// Farben der Ärmel und Hände: eigene Figur und Gegenüber.
  ({Color aermel, Color haut}) ich = (aermel: const Color(0xFF7A2530), haut: const Color(0xFFE0B89A)), er = (aermel: const Color(0xFF3A5068), haut: const Color(0xFFE0B89A));

  /// Wer die Kugel in der Hand hält, und wie weit der Arm ausgeholt hat (−1 hinten, 0 ruhig, 1 vorn).
  Seite? hand;
  bool handSau = false;
  double arm = 0;

  /// Wer daneben steht oder auf der Bank sitzt, und die Uhr, nach der sie atmen.
  final List<Platzgast> gaeste = [];
  double zeit = 0;

  void neu() => notifyListeners();
}

class Platzmaler extends CustomPainter {
  Platzmaler(this.b, this.kulisse, {required this.schrift, required this.akzent}) : super(repaint: b);
  final Platzbild b;
  final Platzkulisse kulisse;
  final TextStyle schrift;
  final Color akzent;

  static final Float64List _steine = () {
    final r = math.Random(5), aus = Float64List(1100 * 3);
    for (var i = 0; i < 1100; i++) {
      aus[i * 3] = (r.nextDouble() - 0.5) * Platz.breite;
      aus[i * 3 + 1] = -1 + r.nextDouble() * (Platz.laenge + 1);
      aus[i * 3 + 2] = r.nextDouble();
    }
    return aus;
  }();

  /// Die Kugeln der anderen.
  static const stahl = (hell: Color(0xFFE9F2FA), mitte: Color(0xFF6D8296), dunkel: Color(0xFF1E2A36));

  @override
  void paint(Canvas c, Size s) {
    final a = b.blick.fuer(s), l = kulisse.licht;
    c
      ..save()
      ..clipRect(Offset.zero & s);
    kulisse.grund(c, b.blick, s, (c, wandert) {
      _boden(c, a, l);
      _kulisse(c, a);
      _wiese(c, a, l, wandert);
      _platz(c, a, l, wandert);
      _bank(c, a, l);
    });
    final leute = [...b.gaeste]..sort((p, q) => q.y.compareTo(p.y)), drauf = [for (final g in leute) if (g.x.abs() < Platz.breite / 2) g];
    for (final g in leute) {
      if (!drauf.contains(g)) g.male(c, a, l, b.zeit);
    }
    _spuren(c, a, l);
    final w = b.welt;
    if (w != null) {
      _kreide(c, a);
      if (b.band case final band?) _band(c, a, w, band.kugel);
      final reihe = [...w.kugeln]..sort((p, q) => q.y.compareTo(p.y));
      for (final k in reihe) {
        _schatten(c, a, k, l);
      }
      if (b.ziel case final z?) _ziel(c, a, w, z);
      for (final k in reihe) {
        while (drauf.isNotEmpty && drauf.first.y > k.y) {
          drauf.removeAt(0).male(c, a, l, b.zeit);
        }
        _kugel(c, a, k, l);
      }
    }
    for (final g in drauf) {
      g.male(c, a, l, b.zeit);
    }
    if (b.band case final band? when w != null) _bandmass(c, a, w, band.kugel, band.text);
    _staub(c, a, l);
    if (b.hand case final h?) _arm(c, s, h, l);
    c.restore();
  }

  void _boden(Canvas c, Auge a, Platzlicht l) {
    final hinten = a.p(0, Platzkulisse.weit).dy;
    c.drawRect(
      Rect.fromLTRB(0, math.min(hinten, a.s.height), a.s.width, a.s.height),
      Paint()..shader = ui.Gradient.linear(Offset(0, hinten), Offset(0, a.s.height), [Color.lerp(l.rasen, l.himmelUnten, 0.12)!, Color.lerp(l.rasen, const Color(0xFF1A2414), 0.3)!]),
    );
  }

  void _kulisse(Canvas c, Auge a) {
    final fuss = a.p(-Platzkulisse.breit / 2, Platzkulisse.weit), m = a.mass(Platzkulisse.weit), bild = kulisse.bild;
    final r = Rect.fromLTWH(fuss.dx, fuss.dy - Platzkulisse.hoch * m, Platzkulisse.breit * m, Platzkulisse.hoch * m);
    if (r.bottom < 0) return;
    c.drawRect(Rect.fromLTRB(0, 0, a.s.width, r.bottom), Paint()..color = kulisse.licht.himmelOben);
    c.drawImageRect(bild, Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);
    // Der Schatten der Hecke auf dem Rasen.
    c.drawRect(Rect.fromLTWH(0, r.bottom - 1, a.s.width, 0.5 * m * 0.3), Paint()..color = const Color(0x33101A0C));
  }

  /// Büschel und Blumen: x, y, Größe, Art.
  static final List<(double, double, double, int)> _gras = () {
    final r = math.Random(21), aus = <(double, double, double, int)>[];
    while (aus.length < 760) {
      final x = (r.nextDouble() - 0.5) * 17, y = -0.4 + math.pow(r.nextDouble(), 0.8) * 13.6;
      // Auf dem Kies und im Teich wächst nichts.
      if (x.abs() < Platz.breite / 2 + 0.2 && y < Platz.laenge + 0.25 || _imTeich(x, y, 1.08)) continue;
      aus.add((x, y, 0.5 + r.nextDouble() * 0.7, r.nextInt(100)));
    }
    return aus;
  }();

  static const _teich = (x: -6.6, y: 11.0, b: 2.5, t: 1.25);
  static bool _imTeich(double x, double y, [double mal = 1]) => math.pow((x - _teich.x) / _teich.b, 2) + math.pow((y - _teich.y) / _teich.t, 2) < mal * mal;

  /// Was um den Platz herum wächst: Schatten der Bäume, der Teich, Gras und Gänseblümchen.
  void _wiese(Canvas c, Auge a, Platzlicht l, bool wandert) {
    final s = a.s, dunkel = Color.lerp(l.rasen, const Color(0xFF16220F), 0.5)!, hell = Color.lerp(l.rasen, l.schnee ? Colors.white : const Color(0xFFD9E08A), l.abend ? 0.1 : 0.34)!;
    Path fleck(double x, double y, double b, double t, int nr) {
      final p = Path();
      for (var i = 0; i <= 26; i++) {
        final w = i * math.pi / 13, g = 1 + math.sin(w * 3 + nr) * 0.06 + math.sin(w * 5 + nr * 2) * 0.04, o = a.p(x + math.cos(w) * b * g, y + math.sin(w) * t * g);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      return p;
    }

    final schatten = Paint()..color = const Color(0x22101A0C);
    for (final (i, (x, y, b, t)) in const [(-4.6, 7.6, 1.7, 1.1), (4.4, 10.4, 2.0, 1.0), (5.4, 6.4, 1.6, 1.2), (-3.6, 3.6, 1.0, 0.9), (3.4, 3.0, 1.1, 0.8)].indexed) {
      if (a.tief(y - t, 0) > 0.6) c.drawPath(fleck(x, y, b, t, i), schatten);
    }
    final um = a.p(_teich.x + _teich.b, _teich.y);
    if (um.dx > 0 && a.p(0, _teich.y - _teich.t).dy > 0) {
      final o = a.p(_teich.x, _teich.y + _teich.t), u = a.p(_teich.x, _teich.y - _teich.t);
      c
        ..drawPath(fleck(_teich.x, _teich.y, _teich.b * 1.05, _teich.t * 1.12, 3), Paint()..color = Color.lerp(dunkel, l.faerbe(const Color(0xFF5B4A33)), 0.6)!)
        ..drawPath(fleck(_teich.x, _teich.y, _teich.b, _teich.t, 3), Paint()..shader = ui.Gradient.linear(o, u, [Color.lerp(l.himmelUnten, l.faerbe(const Color(0xFF4F7F88)), 0.35)!, l.faerbe(const Color(0xFF3F6B75))]));
      final glanz = Paint()
        ..color = Colors.white.withValues(alpha: l.abend ? 0.12 : 0.34)
        ..strokeWidth = math.max(1, a.mass(_teich.y) * 0.02)
        ..strokeCap = StrokeCap.round;
      for (final (x, y, w) in const [(-5.6, 10.7, 0.5), (-6.4, 11.3, 0.7), (-5.2, 11.2, 0.3), (-7.2, 10.8, 0.6), (-6.0, 10.3, 0.4)]) {
        c.drawLine(a.p(x, y), a.p(x + w, y), glanz);
      }
    }
    // Gras in drei Tönen und drei Stärken, je ein Zeichenbefehl. Blumen kommen danach als Punkte.
    final halme = List.generate(9, (_) => <Offset>[]), blumen = List.generate(6, (_) => <Offset>[]);
    for (final (x, y, g, art) in _gras) {
      if (a.tief(y, 0) < 0.7) continue;
      final m = a.mass(y), o = a.p(x, y);
      if (o.dx < -20 || o.dx > s.width + 20 || o.dy > s.height + 30 || o.dy < 0) continue;
      final h = g * m * 0.11, stark = m < 110 ? 0 : (m < 210 ? 1 : 2);
      if (art >= 84 && !l.schnee) {
        blumen[stark * 2 + (art >= 95 ? 1 : 0)].add(o.translate(0, -h * 0.9));
        if (stark > 0) halme[stark * 3 + 1]..add(o)..add(o.translate(0, -h * 0.9));
        continue;
      }
      halme[stark * 3 + art % 3]
        ..add(o)
        ..add(o.translate(-h * 0.42, -h * 0.8))
        ..add(o)
        ..add(o.translate(h * 0.08, -h))
        ..add(o)
        ..add(o.translate(h * 0.5, -h * 0.7));
    }
    for (final (i, t) in halme.indexed) {
      if (t.isEmpty) continue;
      _striche(c, t, const [1.3, 2.2, 3.6][i ~/ 3], [dunkel, Color.lerp(dunkel, l.rasen, 0.5)!, hell][i % 3], wandert);
    }
    for (final (i, t) in blumen.indexed) {
      if (t.isEmpty) continue;
      final b = const [4.2, 7.5, 13.0][i ~/ 2];
      _tupfen(c, t, b, l.faerbe(i.isEven ? const Color(0xFFFBF8EE) : const Color(0xFFF2C53A)), wandert);
      _tupfen(c, t, b * 0.42, l.faerbe(i.isEven ? const Color(0xFFEDB62E) : const Color(0xFFC98A1C)), wandert);
    }
  }

  /// Striche von je einem Punkt zum nächsten. Runde Enden kosten den Browser je Strich eine eigene Form: Solange der Blick
  /// [wandert], sind es Dreiecke, alle in einem Zug.
  static void _striche(Canvas c, List<Offset> t, double breite, Color farbe, bool wandert) {
    if (!wandert) {
      c.drawPoints(ui.PointMode.lines, t, Paint()..strokeCap = StrokeCap.round..strokeWidth = breite..color = farbe);
      return;
    }
    final e = Float32List(t.length * 6);
    for (var i = 0, n = 0; i < t.length; i += 2) {
      final a = t[i], z = t[i + 1], d = z - a, q = Offset(-d.dy, d.dx) * (breite / 2 / math.max(d.distance, 0.01));
      for (final o in [a - q, a + q, z - q, a + q, z + q, z - q]) {
        e[n++] = o.dx;
        e[n++] = o.dy;
      }
    }
    _dreiecke(c, e, farbe);
  }

  /// Runde Tupfen, ebenso.
  static void _tupfen(Canvas c, List<Offset> t, double breite, Color farbe, bool wandert) {
    if (!wandert) {
      c.drawPoints(ui.PointMode.points, t, Paint()..strokeCap = StrokeCap.round..strokeWidth = breite..color = farbe);
      return;
    }
    final ecken = breite < 3 ? _viereck : _achteck, r = breite / 2, e = Float32List(t.length * (ecken.length - 2) * 6);
    var n = 0;
    for (final o in t) {
      for (var k = 1; k < ecken.length - 1; k++) {
        for (final p in [ecken[0], ecken[k], ecken[k + 1]]) {
          e[n++] = o.dx + p.dx * r;
          e[n++] = o.dy + p.dy * r;
        }
      }
    }
    _dreiecke(c, e, farbe);
  }

  static List<Offset> _eck(int n) => [for (var i = 0; i < n; i++) Offset.fromDirection((i + 0.5) * 2 * math.pi / n, n == 4 ? 1.2 : 1.04)];
  static final _viereck = _eck(4), _achteck = _eck(8);

  static void _dreiecke(Canvas c, Float32List ecken, Color farbe) {
    final v = ui.Vertices.raw(ui.VertexMode.triangles, ecken);
    c.drawVertices(v, BlendMode.dst, Paint()..color = farbe);
    v.dispose();
  }

  /// Die Bank am Denkmal, von der aus man zusieht.
  void _bank(Canvas c, Auge a, Platzlicht l) {
    final (dx, dy) = a.schmal ? Platzgast.bankSchmal : (0.0, 0.0);
    final x0 = 2.5 + dx, x1 = 4.75 + dx, y0 = 10.0 + dy, y1 = 10.45 + dy;
    if (a.p(x0, y0).dx > a.s.width || a.p(x0, y0).dy < 0) return;
    final holz = l.faerbe(l.schnee ? const Color(0xFFC9CDCB) : const Color(0xFF9A6A3C)), tief = Color.lerp(holz, const Color(0xFF1C120A), 0.45)!, eisen = l.faerbe(const Color(0xFF2B3134)), m = a.mass(y0);
    Path flaeche(List<(double, double, double)> e) => Path()..addPolygon([for (final (x, y, z) in e) a.p(x, y, z)], true);
    c.drawPath(flaeche([(x0 - 0.05, y0 - 0.15, 0), (x1 + 0.2, y0 - 0.15, 0), (x1 + 0.3, y1 + 0.2, 0), (x0, y1 + 0.2, 0)]), Paint()..color = const Color(0x44101608));
    final bein = Paint()
      ..color = eisen
      ..strokeWidth = m * 0.055
      ..strokeCap = StrokeCap.round;
    for (final x in [x0 + 0.2, x1 - 0.2]) {
      c
        ..drawLine(a.p(x, y1), a.p(x, y1 + 0.08, 0.92), bein)
        ..drawLine(a.p(x, y0 + 0.05), a.p(x, y0 + 0.05, 0.44), bein);
    }
    for (final z in const [0.56, 0.75]) {
      c.drawPath(flaeche([(x0, y1 + 0.04, z), (x1, y1 + 0.04, z), (x1, y1 + 0.06, z + 0.14), (x0, y1 + 0.06, z + 0.14)]), Paint()..color = Color.lerp(holz, Colors.white, 0.08)!);
    }
    for (final y in [y0 + 0.32, y0 + 0.16, y0]) {
      c.drawPath(flaeche([(x0, y, 0.46), (x1, y, 0.46), (x1, y + 0.13, 0.46), (x0, y + 0.13, 0.46)]), Paint()..color = holz);
    }
    c.drawPath(flaeche([(x0, y0, 0.4), (x1, y0, 0.4), (x1, y0, 0.46), (x0, y0, 0.46)]), Paint()..color = tief);
  }

  void _platz(Canvas c, Auge a, Platzlicht l, bool wandert) {
    const w = Platz.breite / 2;
    Path feld(double x0, double x1, double y0, double y1, [double z = 0]) => Path()..addPolygon([a.p(x0, y0, z), a.p(x1, y0, z), a.p(x1, y1, z), a.p(x0, y1, z)], true);
    final vorn = math.max(-1.0, (a.boden(Offset(a.s.width / 2, a.s.height + 6))?.$2 ?? -1.0)), oben = a.p(0, Platz.laenge).dy, unten = a.p(0, vorn).dy;
    c.drawPath(
      feld(-w, w, vorn, Platz.laenge),
      Paint()..shader = ui.Gradient.linear(Offset(0, oben), Offset(0, math.max(unten, oben + 1)), [Color.lerp(l.kies, l.himmelUnten, 0.12)!, l.kies, Color.lerp(l.kies, const Color(0xFF4A3520), 0.14)!], const [0, 0.4, 1]),
    );
    // Kiesel, nach Größe gebündelt, damit es wenige Zeichenbefehle bleiben.
    final toepfe = List.generate(8, (_) => <Offset>[]);
    for (var i = 0; i < _steine.length; i += 3) {
      final y = _steine[i + 1];
      if (y < vorn) continue;
      final g = (0.004 + _steine[i + 2] * _steine[i + 2] * 0.014) * a.mass(y) * 2;
      if (g < 0.8) continue;
      final o = a.p(_steine[i], y);
      if (o.dy > a.s.height + 8) continue;
      toepfe[(g < 1.6 ? 0 : (g < 3 ? 1 : (g < 5.5 ? 2 : 3))) * 2 + i % 2].add(o);
    }
    for (final (i, t) in toepfe.indexed) {
      if (t.isEmpty) continue;
      _tupfen(c, t, const [1.4, 2.4, 4.2, 7.0][i ~/ 2], i.isEven ? Color.lerp(l.kies, const Color(0xFF3B2C1C), 0.32)! : Color.lerp(l.kies, Colors.white, l.abend ? 0.1 : 0.4)!, wandert);
    }
    // Laub, das der Wind an die Balken geweht hat.
    if (!l.schnee) {
      for (var i = 0; i < 42; i++) {
        final u = _steine[i * 3 + 2], x = (i.isEven ? 1 : -1) * (w - 0.06 - u * u * 0.9), y = _steine[i * 3 + 1];
        if (y < vorn) continue;
        final o = a.p(x, y), g = a.mass(y) * (0.03 + 0.02 * _steine[i * 3 + 5]);
        if (g < 1.2) continue;
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(i * 1.7)
          ..drawOval(Rect.fromCenter(center: Offset.zero, width: g * 2, height: g), Paint()..color = l.faerbe(const [Color(0xFFC98A32), Color(0xFFA85B2A), Color(0xFF8D8A3A)][i % 3]))
          ..restore();
      }
    }
    // Der Wurfkreis.
    if (vorn < 0.4) {
      final p = Path();
      for (var i = 0; i <= 28; i++) {
        final o = a.p(math.cos(i * math.pi / 14) * 0.3, math.sin(i * math.pi / 14) * 0.3 + 0.05);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = Color.lerp(l.kies, const Color(0xFF3B2C1C), 0.5)!);
    }
    // Balken am Rand. Der hintere zuerst, dann die Seiten.
    final holz = l.faerbe(l.schnee ? const Color(0xFFBFC4C4) : const Color(0xFF8C6239)), kante = Color.lerp(holz, Colors.white, 0.2)!, tief = Color.lerp(holz, const Color(0xFF1C120A), 0.45)!;
    const h = 0.13, d = 0.12;
    c
      ..drawPath(Path()..addPolygon([a.p(-w, Platz.laenge), a.p(w, Platz.laenge), a.p(w, Platz.laenge, h), a.p(-w, Platz.laenge, h)], true), Paint()..color = tief)
      ..drawPath(feld(-w - d, w + d, Platz.laenge, Platz.laenge + d, h), Paint()..color = kante);
    for (final r in const [-1.0, 1.0]) {
      c
        ..drawPath(Path()..addPolygon([a.p(r * w, vorn), a.p(r * w, Platz.laenge), a.p(r * w, Platz.laenge, h), a.p(r * w, vorn, h)], true), Paint()..color = tief)
        ..drawPath(feld(r * w, r * (w + d), vorn, Platz.laenge + d, h), Paint()..color = Color.lerp(kante, holz, 0.4)!);
      for (var y = 1.0; y < Platz.laenge; y += 2.5) {
        if (y > vorn) c.drawLine(a.p(r * w, y, h), a.p(r * (w + d), y, h), Paint()..color = tief..strokeWidth = 1.2);
      }
    }
    if (l.abend || l.daemmert) {
      // Laternen links und rechts, ihr Licht liegt auf dem Kies.
      for (final (x, y) in const [(-2.5, 8.2), (2.5, 5.2)]) {
        final o = Offset(a.p(x, y).dx, a.p(x, y, 2.6).dy), m = a.mass(y, 2.6);
        c
          ..drawCircle(a.p(x * 0.5, y), m * 1.9, Paint()..shader = ui.Gradient.radial(a.p(x * 0.5, y), m * 1.9, [Color(l.abend ? 0x66FFC875 : 0x33FFC875), const Color(0x00FFC875)]))
          ..drawLine(a.p(x, y), o, Paint()..color = const Color(0xFF23262B)..strokeWidth = m * 0.06)
          ..drawCircle(o, m * 0.7, Paint()..shader = ui.Gradient.radial(o, m * 0.7, const [Color(0x88FFD790), Color(0x00FFD790)]))
          ..drawCircle(o, m * 0.13, Paint()..color = const Color(0xFFFFEFC4));
      }
    }
  }

  void _spuren(Canvas c, Auge a, Platzlicht l) {
    for (final s in b.spuren) {
      if (s.length < 2) continue;
      final p = Path();
      var los = false;
      for (final (x, y) in s) {
        if (y < a.b.y + 1) continue;
        final o = a.p(x, y);
        los ? p.lineTo(o.dx, o.dy) : p.moveTo(o.dx, o.dy);
        los = true;
      }
      c.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..strokeWidth = math.max(1.2, a.mass(s.last.$2) * (l.schnee ? 0.075 : 0.034))
          ..color = (l.schnee ? const Color(0xFF9DB0BF) : const Color(0xFF7A5C36)).withValues(alpha: l.schnee ? 0.6 : 0.3),
      );
    }
  }

  void _staub(Canvas c, Auge a, Platzlicht l) {
    for (final s in b.staub) {
      final t = s.seit / 0.7, m = a.mass(s.y), o = a.p(s.x, s.y, 0.05 + t * 0.14);
      for (final (dx, g) in const [(-0.6, 0.7), (0.0, 1.0), (0.7, 0.8)]) {
        c.drawCircle(o.translate(dx * m * 0.14 * (1 + t), 0), m * 0.1 * g * (0.6 + t * 1.6) * (0.5 + s.kraft), Paint()..color = Color.lerp(l.kies, Colors.white, 0.35)!.withValues(alpha: (0.42 * (1 - t)).clamp(0, 1)));
      }
    }
  }

  void _schatten(Canvas c, Auge a, Kugel k, Platzlicht l) {
    if (k.y < a.b.y + 0.6) return;
    final o = a.p(k.x + 0.03 + k.z * 0.16, k.y + 0.02), m = a.mass(k.y), hoch = k.z - k.r;
    final platt = (a.b.z / math.sqrt(math.pow(k.y - a.b.y, 2) + a.b.z * a.b.z)).clamp(0.2, 1.0);
    c.drawOval(
      Rect.fromCenter(center: o, width: k.r * m * 2.5 * (1 + hoch * 0.4), height: k.r * m * 2.3 * platt * (1 + hoch * 0.4)),
      Paint()..color = const Color(0xFF1B130A).withValues(alpha: 0.5 / (1 + hoch * 2.2)),
    );
  }

  /// Was Emil mit Kreide auf den Kies gemalt hat.
  void _kreide(Canvas c, Auge a) {
    if (b.kreis case final k?) {
      final p = Path();
      for (var i = 0; i <= 36; i++) {
        final o = a.p(k.x + math.cos(i * math.pi / 18) * k.r, k.y + math.sin(i * math.pi / 18) * k.r, 0.01);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      c
        ..drawPath(p, Paint()..color = const Color(0x40FFFFFF))
        ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = const Color(0xEEFFFFFF));
    }
    if (b.stern case final s?) {
      final o = a.p(s.x, s.y, 0.01), g = math.max(9.0, a.mass(s.y) * 0.13);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(1, 0.55)
        ..drawPath(Kugelart.stern(Offset.zero, g), Paint()..style = PaintingStyle.stroke..strokeWidth = 5..strokeJoin = StrokeJoin.round..color = const Color(0x99000000))
        ..drawPath(Kugelart.stern(Offset.zero, g), Paint()..color = const Color(0xFFFFE27A))
        ..restore();
    }
  }

  void _kugel(Canvas c, Auge a, Kugel k, Platzlicht l) {
    if (k.y < a.b.y + 0.6) return;
    final o = a.p(k.x, k.y, k.z), r = k.r * a.mass(k.y, k.z);
    if (b.zaehlt.contains(k.nr)) {
      c.drawCircle(o, r + 5, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = akzent);
    }
    kugel(c, o, r, k.seite, l, dreh: k.dreh, art: b.art);
  }

  /// Eine Kugel oder das Schweinchen, auch für Hand und Anzeige.
  static void kugel(Canvas c, Offset o, double r, Seite? seite, Platzlicht l, {double dreh = 0, Kugelart art = Kugelart.messing}) {
    if (seite == null) {
      final rosa = l.faerbe(const Color(0xFFF28DA0));
      c.drawCircle(o, r, Paint()..shader = ui.Gradient.radial(o.translate(-r * 0.35, -r * 0.4), r * 1.5, [Color.lerp(rosa, Colors.white, 0.55)!, rosa, Color.lerp(rosa, const Color(0xFF5A1C2C), 0.55)!], const [0, 0.5, 1]));
      if (r > 5) {
        // Rüssel und Augen, damit jeder sieht, warum es so heißt.
        final nase = o.translate(0, r * 0.16), dunkel = Paint()..color = const Color(0xFF6B2437);
        c
          ..drawOval(Rect.fromCenter(center: nase, width: r * 0.86, height: r * 0.6), Paint()..color = Color.lerp(rosa, const Color(0xFFC9506B), 0.55)!)
          ..drawCircle(nase.translate(-r * 0.18, 0), r * 0.1, dunkel)
          ..drawCircle(nase.translate(r * 0.18, 0), r * 0.1, dunkel)
          ..drawCircle(o.translate(-r * 0.36, -r * 0.3), r * 0.1, dunkel)
          ..drawCircle(o.translate(r * 0.36, -r * 0.3), r * 0.1, dunkel);
      }
      return;
    }
    final m = seite == Seite.ich ? (hell: art.hell, mitte: art.mitte, dunkel: art.dunkel) : stahl, mitte = l.faerbe(m.mitte);
    c.drawCircle(
      o,
      r,
      Paint()..shader = ui.Gradient.radial(o.translate(-r * 0.38, -r * 0.44), r * 1.62, [l.abend ? Color.lerp(m.hell, mitte, 0.4)! : m.hell, mitte, m.dunkel, Color.lerp(m.dunkel, l.kies, 0.3)!], const [0, 0.38, 0.86, 1]),
    );
    // Die anderen tragen ein Kreuz, die eigenen nie. So erkennt man sie auch ohne Farbe.
    c
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r)))
      ..translate(o.dx, o.dy)
      ..rotate(seite == Seite.ich ? -0.5 : 0.4);
    final d = math.sin(dreh) * r * 0.5;
    if (seite == Seite.ich) {
      art.zier(c, r, d);
    } else {
      final rille = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.8, r * 0.09)
        ..color = m.dunkel.withValues(alpha: 0.75);
      c
        ..drawOval(Rect.fromCenter(center: Offset(0, d), width: r * 2, height: r * 0.6), rille)
        ..drawOval(Rect.fromCenter(center: Offset(d, 0), width: r * 0.6, height: r * 2), rille);
    }
    c
      ..restore()
      ..drawCircle(o.translate(-r * 0.4, -r * 0.46), r * 0.16, Paint()..color = Colors.white.withValues(alpha: l.abend ? 0.5 : 0.85));
  }

  void _ziel(Canvas c, Auge a, Boulewelt w, Zielbild z) {
    final weit = math.sqrt(z.ziel.x * z.ziel.x + z.ziel.y * z.ziel.y), r = w.sau == null ? Kugel.sauRadius : Kugel.radius;
    final auf = z.ziel.art == Wurfart.schiessen ? weit : Boulewelt.aufkommen(w.platz, z.ziel.art, weit, r), dx = z.ziel.x / weit, dy = z.ziel.y / weit;
    final hell = Paint()..color = Colors.white.withValues(alpha: 0.85), winkel = z.ziel.art.grad * math.pi / 180, t = math.tan(winkel);
    // Der Bogen durch die Luft: z = h + x·tan − k·x², bei [auf] ist er unten.
    final k = (Boulewelt.hand + auf * t) / (auf * auf);
    final punkte = <Offset>[
      for (var i = 2; i < 26; i++)
        if (auf * i / 26 case final d when d * dy > a.b.y + 1) a.p(dx * d, dy * d, Boulewelt.hand + d * t - k * d * d),
    ];
    if (punkte.isNotEmpty) c.drawPoints(ui.PointMode.points, punkte, hell..strokeWidth = 4..strokeCap = StrokeCap.round);
    // Danach rollt sie.
    if (z.ziel.art != Wurfart.schiessen) {
      final p = [for (var i = 0; i <= 10; i++) a.p(dx * (auf + (weit - auf) * i / 10), dy * (auf + (weit - auf) * i / 10), 0.01)];
      c.drawPoints(ui.PointMode.points, p, Paint()..color = akzent..strokeWidth = 3..strokeCap = StrokeCap.round);
      final o = p.first, m = a.mass(dy * auf) * 0.07;
      c
        ..drawLine(o.translate(-m, -m * 0.5), o.translate(m, m * 0.5), hell..strokeWidth = 2.5)
        ..drawLine(o.translate(-m, m * 0.5), o.translate(m, -m * 0.5), hell);
    }
    // Der Ring: je kleiner, desto genauer.
    Path ring(double g) {
      final p = Path();
      for (var i = 0; i <= 36; i++) {
        final o = a.p(z.ziel.x + math.cos(i * math.pi / 18) * g * 0.62, z.ziel.y + math.sin(i * math.pi / 18) * g, 0.01);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      return p;
    }

    final gut = z.holtAus && z.ring < 0.12;
    if (z.holtAus) {
      c
        ..drawPath(ring(z.ring + 0.05), Paint()..color = (gut ? const Color(0xFF8FE08A) : akzent).withValues(alpha: 0.22))
        ..drawPath(ring(z.ring + 0.05), Paint()..style = PaintingStyle.stroke..strokeWidth = gut ? 4 : 3..color = gut ? const Color(0xFF8FE08A) : akzent);
    }
    c
      ..drawPath(ring(0.1), Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0x99000000))
      ..drawPath(ring(0.1), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = Colors.white);
  }

  void _band(Canvas c, Auge a, Boulewelt w, Kugel k) {
    final sau = w.sau!, von = a.p(sau.x, sau.y, 0.02), bis = a.p(k.x, k.y, 0.02);
    c
      ..drawLine(von, bis, Paint()..color = const Color(0xAA3A2A10)..strokeWidth = 7)
      ..drawLine(von, bis, Paint()..color = const Color(0xFFFFE27A)..strokeWidth = 4.5);
    final n = (bis - von).distance / 9;
    for (var i = 1; i < n; i++) {
      final o = Offset.lerp(von, bis, i / n)!;
      c.drawCircle(o, 1, Paint()..color = const Color(0xFF6A4A10));
    }
  }

  /// Wie weit es ist, steht über beiden Kugeln. Dazwischen wäre bei zwei Zentimetern kein Platz.
  void _bandmass(Canvas c, Auge a, Boulewelt w, Kugel k, String text) {
    final sau = w.sau!, von = a.p(sau.x, sau.y, sau.r * 2), bis = a.p(k.x, k.y, k.r * 2);
    final t = TextPainter(text: TextSpan(text: text, style: schrift), textDirection: TextDirection.ltr)..layout();
    final o = Offset((von.dx + bis.dx - t.width) / 2, math.min(von.dy, bis.dy) - t.height - 14);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx - 9, o.dy - 4, t.width + 18, t.height + 8), const Radius.circular(8)), Paint()..color = const Color(0xE6141A20));
    t.paint(c, o);
  }

  /// Der Arm im Bild: unten rechts die eigene Hand, unten links die des anderen.
  void _arm(Canvas c, Size s, Seite wer, Platzlicht l) {
    final f = wer == Seite.ich ? b.ich : b.er, k = math.min(s.width / 1280, s.height / 720).clamp(0.55, 1.6), r = wer == Seite.ich ? 1.0 : -1.0;
    // Zurück geht der Arm nach unten aus dem Bild, nach vorn hebt er sich zur Mitte.
    final zurueck = math.max(0.0, -b.arm), vor = math.max(0.0, b.arm);
    final hand = Offset(s.width / 2 + r * (235 - vor * 120 + zurueck * 60) * k, s.height - (118 + vor * 130 - zurueck * 120) * k), schulter = Offset(s.width / 2 + r * 430 * k, s.height + 210 * k);
    final weg = (hand - schulter) / (hand - schulter).distance, quer = Offset(-weg.dy, weg.dx);
    final aermel = l.faerbe(f.aermel), haut = l.faerbe(f.haut), g = 52 * k;
    final vorn = hand - weg * 58 * k;
    c.drawPath(
      Path()
        ..moveTo((schulter + quer * g * 1.5).dx, (schulter + quer * g * 1.5).dy)
        ..lineTo((vorn + quer * g * 0.86).dx, (vorn + quer * g * 0.86).dy)
        ..lineTo((vorn - quer * g * 0.86).dx, (vorn - quer * g * 0.86).dy)
        ..lineTo((schulter - quer * g * 1.5).dx, (schulter - quer * g * 1.5).dy)
        ..close(),
      Paint()..shader = ui.Gradient.linear(vorn + quer * g, vorn - quer * g, [Color.lerp(aermel, Colors.white, 0.16)!, aermel, Color.lerp(aermel, Colors.black, 0.45)!], const [0, 0.45, 1]),
    );
    // Der Umschlag am Ärmel.
    c.drawLine(vorn + quer * g * 0.92, vorn - quer * g * 0.92, Paint()..color = Color.lerp(aermel, Colors.black, 0.35)!..strokeWidth = 13 * k..strokeCap = StrokeCap.round);
    final fleisch = Paint()..shader = ui.Gradient.linear(hand + quer * g, hand - quer * g, [Color.lerp(haut, Colors.white, 0.2)!, haut, Color.lerp(haut, const Color(0xFF5A2A1A), 0.4)!], const [0, 0.5, 1]);
    c.drawLine(vorn, hand, Paint()..shader = fleisch.shader..strokeWidth = 62 * k..strokeCap = StrokeCap.round);
    final rk = (b.handSau ? 24 : 45) * k, mitte = hand + weg * 34 * k;
    // Finger unter der Kugel, die Kugel, dann der Daumen darüber.
    for (var i = -1; i <= 2; i++) {
      final an = hand + quer * (i - 0.5) * 22.0 * k * r;
      c.drawLine(an, an + weg * (54 - (i - 0.5).abs() * 7) * k, Paint()..shader = fleisch.shader..strokeWidth = 23 * k..strokeCap = StrokeCap.round);
    }
    if (b.arm < 0.55) kugel(c, mitte, rk, b.handSau ? null : wer, l, art: b.art);
    final daumen = hand + quer * -r * 38 * k;
    c.drawLine(daumen, daumen + weg * 34 * k + quer * r * 14 * k, Paint()..color = Color.lerp(haut, const Color(0xFF5A2A1A), 0.1)!..strokeWidth = 22 * k..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(Platzmaler alt) => alt.b != b || alt.kulisse != kulisse || alt.akzent != akzent;
}
