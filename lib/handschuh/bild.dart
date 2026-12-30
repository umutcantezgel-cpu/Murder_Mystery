import 'dart:math' as math;
import 'dart:ui';

import '../butler/pinsel.dart';
import 'waffe.dart';

/// Links ficht Rot, rechts Blau. Das sind auch die Farben der Finger.
const fechtfarben = [Color(0xFFD2344C), Color(0xFF2D7FB8)];

/// Was ein Finger zeigt: weiß, eine Farbe oder beide bei Gleichstand.
typedef Fingerfarbe = ({Color? links, Color? rechts});
const Fingerfarbe weisserFinger = (links: null, rechts: null);

/// Daumen zuerst: Ansatz, Länge, Dicke, Neigung. Der Ursprung ist das Handgelenk, gemalt ist die rechte Hand von hinten.
const _finger = <(double, double, double, double, double)>[
  (-25, -6, 47, 21, -0.98),
  (-22, -42, 48, 19, -0.26),
  (-7, -50, 57, 20, -0.07),
  (10, -50, 53, 19.5, 0.1),
  (24, -41, 42, 17, 0.3),
];

/// Wo die Kuppe eines Fingers sitzt.
Offset fingerkuppe(int i, [double wie = 0.62]) {
  final (x, y, lang, _, dreh) = _finger[i];
  return Offset(x + math.sin(dreh) * lang * wie, y - math.cos(dreh) * lang * wie);
}

/// Der Fehdehandschuh: fünf Finger, eine weite Stulpe mit Spitze. [arbeit] legt auf jeden Finger ein kleines Bild.
void maleFehdehandschuh(Canvas c, Offset ort, {double gross = 1, double dreh = 0, bool links = false, List<Fingerfarbe> finger = const [], List<Waffe?> waffen = const [], double wedel = 0, int? jetzt, double puls = 0}) =>
    c.um(ort, dreh, gross: gross, spiegel: links, () {
      const w = Bunt.handschuh, s = Bunt.naht;
      // Die Spitze unter der Stulpe.
      for (var i = 0; i < 7; i++) {
        c.ball(Offset(-39 + i * 13.0, 66 + (i.isEven ? 1.0 : 3.0)), 8.4, Bunt.weiss, schatten: s);
      }
      final stulpe = Path()
        ..moveTo(-25, 8)
        ..cubicTo(-30, 28, -42, 44, -47, 64)
        ..quadraticBezierTo(0, 78, 47, 64)
        ..cubicTo(42, 44, 30, 28, 25, 8)
        ..close();
      c.form(stulpe, w, schatten: s, licht: const Offset(-8, -4));
      c.zug(
        Path()
          ..moveTo(-40, 50)
          ..quadraticBezierTo(0, 63, 40, 50),
        4.5,
        fechtfarben[0],
      );
      c.zug(
        Path()
          ..moveTo(-35, 40)
          ..quadraticBezierTo(0, 52, 35, 40),
        1.6,
        s,
      );
      for (final (i, (x, y, lang, dick, neigung)) in _finger.indexed) {
        final f = i < finger.length ? finger[i] : weisserFinger, form = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(-dick / 2, -lang, dick / 2, 12), Radius.circular(dick / 2)));
        c.um(Offset(x, y), neigung + wedel * (i - 2) * 0.06, () {
          if (jetzt == i) c.schein(Offset(0, -lang * 0.6), 26 + 8 * puls, Color.fromRGBO(255, 227, 163, 0.75));
          final farbe = f.links ?? f.rechts;
          c.form(form, farbe ?? w, schatten: farbe == null ? s : dunkler(farbe), licht: const Offset(-4, -2));
          if ((f.links, f.rechts) case (_?, final r?)) {
            c.save();
            c.clipPath(form);
            for (var y = -lang - 10; y < 20; y += 14) {
              c.strich(Offset(-dick, y + 10), Offset(dick, y - 6), 6.5, r);
            }
            c.restore();
          }
          // Die Naht an der Kuppe.
          c.drawArc(Rect.fromCenter(center: Offset(0, -lang + dick * 0.62), width: dick * 0.6, height: dick * 0.6), math.pi * 1.15, math.pi * 0.7, false, stift((farbe == null ? s : heller(farbe)).withValues(alpha: 0.8), 1.4));
        });
      }
      c.block(const Rect.fromLTRB(-31, -56, 32, 18), w, rund: 23, schatten: s);
      for (final x in const [-11.0, 1.0, 13.0]) {
        c.strich(Offset(x, -42), Offset(x * 0.86, -14), 2.4, s);
      }
      c.ball(const Offset(0, 27), 4.6, Bunt.gold, schatten: Bunt.goldDunkel);
      for (final (i, waffe) in waffen.take(5).indexed) {
        if (waffe == null) continue;
        final m = fingerkuppe(i, 0.66);
        c.kreis(m, 9.6, const Color(0x55102030));
        c.kreis(m, 8.8, Bunt.weiss);
        c.um(m, 0, gross: 0.155, spiegel: links, () => maleWaffe(c, waffe));
      }
    });

/// Eine Waffe um den Ursprung herum, etwa hundert breit und hoch.
void maleWaffe(Canvas c, Waffe w) {
  switch (w) {
    case Waffe.monokel:
      c.zug(
        Path()
          ..moveTo(26, 12)
          ..cubicTo(48, 20, 20, 40, 40, 50),
        3.4,
        Bunt.goldDunkel,
      );
      c.kreis(const Offset(-6, -8), 34, const Color(0xCCD8EEF7));
      c.flaeche(
        Path()
          ..moveTo(-30, -14)
          ..lineTo(-8, -38)
          ..lineTo(4, -38)
          ..lineTo(-30, -2)
          ..close(),
        const Color(0xAAFFFFFF),
      );
      c.drawCircle(const Offset(-6, -8), 34, stift(Bunt.goldDunkel, 9));
      c.drawCircle(const Offset(-7, -9), 34, stift(Bunt.gold, 6));
      c.ball(const Offset(27, 12), 6, Bunt.gold, schatten: Bunt.goldDunkel);
    case Waffe.torte:
      c.um(Offset.zero, 0.72, () {
        c.block(const Rect.fromLTRB(-7, 6, 7, 54), Bunt.holz, rund: 6, schatten: Bunt.holzDunkel);
        c.block(const Rect.fromLTRB(-5, -8, 5, 12), Bunt.silber, rund: 3, schatten: Bunt.silberDunkel);
        c.form(
          Path()
            ..moveTo(-24, -4)
            ..quadraticBezierTo(0, 6, 24, -4)
            ..lineTo(3, -54)
            ..quadraticBezierTo(0, -58, -3, -54)
            ..close(),
          Bunt.silber,
          schatten: Bunt.silberDunkel,
        );
        for (final y in const [-34.0, -22.0, -10.0]) {
          c.kreis(Offset(0, y), 3, Bunt.silberDunkel);
        }
      });
    case Waffe.uhr:
      c.drawCircle(const Offset(0, -46), 8, stift(Bunt.goldDunkel, 5));
      c.block(const Rect.fromLTRB(-6, -40, 6, -26), Bunt.gold, rund: 3, schatten: Bunt.goldDunkel);
      c.ball(const Offset(0, 8), 38, Bunt.gold, schatten: Bunt.goldDunkel);
      c.kreis(const Offset(0, 8), 30, Bunt.weiss);
      for (var i = 0; i < 12; i++) {
        final r = i * math.pi / 6;
        c.strich(Offset(math.sin(r) * 22, 8 - math.cos(r) * 22), Offset(math.sin(r) * 26, 8 - math.cos(r) * 26), i % 3 == 0 ? 3.4 : 1.8, Bunt.tinte);
      }
      c.strich(const Offset(0, 8), const Offset(-9, -7), 4.4, Bunt.tinte);
      c.strich(const Offset(0, 8), const Offset(0, -14), 3, Bunt.rot);
      c.kreis(const Offset(0, 8), 3.6, Bunt.tinte);
    case Waffe.glas:
      c.block(const Rect.fromLTRB(-30, -26, 30, 48), const Color(0xFFCFE6EE), rund: 12, schatten: const Color(0xFF9CC0CF));
      const farben = [Bunt.rot, Bunt.gold, Bunt.blau, Bunt.gruen, Bunt.rosa];
      for (var i = 0; i < 17; i++) {
        final x = -21.0 + i % 5 * 10.5 + (i ~/ 5).isOdd.zahl * 5, y = 40.0 - i ~/ 5 * 11;
        c.ball(Offset(x, y), 6, farben[(i * 3 + 1) % 5]);
      }
      c.kasten(const Rect.fromLTRB(-24, -18, -18, 34), const Color(0x99FFFFFF), 3);
      c.form(
        Path()
          ..moveTo(-34, -24)
          ..quadraticBezierTo(-30, -48, 0, -48)
          ..quadraticBezierTo(30, -48, 34, -24)
          ..quadraticBezierTo(20, -30, 8, -23)
          ..quadraticBezierTo(-6, -30, -18, -23)
          ..quadraticBezierTo(-28, -29, -34, -24)
          ..close(),
        Bunt.rot,
      );
      c.strich(const Offset(-29, -30), const Offset(29, -30), 3.4, Bunt.goldHell);
    case Waffe.klatsche:
      c.um(Offset.zero, 0.6, () {
        c.strich(const Offset(0, -8), const Offset(0, 56), 6, Bunt.goldDunkel);
        c.strich(const Offset(-1, -8), const Offset(-1, 54), 3, Bunt.gold);
        c.block(const Rect.fromLTRB(-23, -54, 23, -4), Bunt.gruen, rund: 9);
        for (var x = -14.0; x <= 14; x += 9.4) {
          for (var y = -45.0; y <= -13; y += 9.4) {
            c.kasten(Rect.fromCenter(center: Offset(x, y), width: 5, height: 5), dunkler(Bunt.gruen, 0.5), 1.4);
          }
        }
      });
    case Waffe.etui:
      c.block(const Rect.fromLTRB(-48, -40, 48, -2), const Color(0xFF7E2338), rund: 9);
      c.kasten(const Rect.fromLTRB(-40, -33, 40, -8), const Color(0xFFB03A50), 6);
      c.block(const Rect.fromLTRB(-48, -2, 48, 40), const Color(0xFF7E2338), rund: 9);
      c.kasten(const Rect.fromLTRB(-40, 5, 40, 33), const Color(0xFFB03A50), 6);
      c.kasten(const Rect.fromLTRB(-28, 12, 28, 26), const Color(0xFF6A1A2C), 7);
      c.strich(const Offset(-34, -2), const Offset(34, -2), 3, Bunt.gold);
      for (final x in const [-20.0, 0.0, 20.0]) {
        c.strich(Offset(x - 4, 19), Offset(x + 4, 19), 2.4, Bunt.goldHell);
      }
    case Waffe.lampe:
      c.um(Offset.zero, -0.82, () {
        c.flaeche(
          Path()
            ..moveTo(8, -15)
            ..lineTo(66, -34)
            ..lineTo(66, 34)
            ..lineTo(8, 15)
            ..close(),
          const Color(0xAAFFE9A8),
        );
        c.block(const Rect.fromLTRB(-52, -10, -8, 10), Bunt.blau, rund: 5);
        c.form(
          Path()
            ..moveTo(-12, -10)
            ..lineTo(8, -18)
            ..lineTo(8, 18)
            ..lineTo(-12, 10)
            ..close(),
          Bunt.silber,
          schatten: Bunt.silberDunkel,
        );
        c.oval(const Rect.fromLTRB(3, -18, 13, 18), Bunt.goldHell);
        c.kasten(const Rect.fromLTRB(-34, -13, -22, -7), Bunt.rot, 3);
      });
    case Waffe.glocke:
      c.block(const Rect.fromLTRB(-44, 26, 44, 40), Bunt.holz, rund: 6, schatten: Bunt.holzDunkel);
      c.form(
        Path()
          ..moveTo(-38, 26)
          ..cubicTo(-38, -20, -18, -28, 0, -28)
          ..cubicTo(18, -28, 38, -20, 38, 26)
          ..close(),
        Bunt.gold,
        schatten: Bunt.goldDunkel,
        licht: const Offset(-10, -6),
      );
      c.block(const Rect.fromLTRB(-8, -40, 8, -26), Bunt.silber, rund: 6, schatten: Bunt.silberDunkel);
      for (final q in const [-1.0, 1.0]) {
        c.drawArc(Rect.fromCircle(center: const Offset(0, -10), radius: 48), q < 0 ? math.pi + 0.35 : -0.75, 0.4, false, stift(Bunt.goldHell, 5));
      }
    case Waffe.sanduhr:
      for (final q in const [-1.0, 1.0]) {
        c.form(
          Path()
            ..moveTo(-24, q * 42)
            ..cubicTo(-26, q * 16, -4, q * 12, -4, 0)
            ..lineTo(4, 0)
            ..cubicTo(4, q * 12, 26, q * 16, 24, q * 42)
            ..close(),
          const Color(0xFFD8EEF7),
          schatten: const Color(0xFFA9CBD8),
        );
      }
      c.flaeche(
        Path()
          ..moveTo(-16, -20)
          ..quadraticBezierTo(0, -14, 16, -20)
          ..quadraticBezierTo(6, -8, 0, -2)
          ..quadraticBezierTo(-6, -8, -16, -20)
          ..close(),
        Bunt.gold,
      );
      c.strich(Offset.zero, const Offset(0, 34), 2.6, Bunt.gold);
      c.flaeche(
        Path()
          ..moveTo(-20, 40)
          ..quadraticBezierTo(0, 12, 20, 40)
          ..close(),
        Bunt.gold,
      );
      for (final y in const [-50.0, 40.0]) {
        c.block(Rect.fromLTRB(-34, y, 34, y + 10), Bunt.holz, rund: 5, schatten: Bunt.holzDunkel);
      }
      for (final x in const [-29.0, 29.0]) {
        c.strich(Offset(x, -40), Offset(x, 40), 4, Bunt.holzHell);
      }
    case Waffe.buch:
      c.um(Offset.zero, -0.12, () {
        c.block(const Rect.fromLTRB(-34, -44, 40, 48), Bunt.weiss, rund: 6, schatten: Bunt.porzellanDunkel);
        c.block(const Rect.fromLTRB(-40, -48, 34, 44), const Color(0xFF3E6B5A), rund: 7);
        c.kasten(const Rect.fromLTRB(-40, -48, -28, 44), const Color(0xFF274A3E), 5);
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-20, -38, 26, 34), const Radius.circular(5)), stift(Bunt.gold, 2.4));
        // Ein Schlüsselloch statt eines Titels.
        c.kreis(const Offset(3, -8), 10, Bunt.gold);
        c.flaeche(
          Path()
            ..moveTo(-3, -4)
            ..lineTo(9, -4)
            ..lineTo(14, 20)
            ..lineTo(-8, 20)
            ..close(),
          Bunt.gold,
        );
      });
  }
}

extension on bool {
  int get zahl => this ? 1 : 0;
}

/// Ein Florett, das nach rechts zeigt: Griff am Ursprung, Klinge [lang] weit. Vorn sitzt ein Knopf, damit niemand blutet.
void maleFlorett(Canvas c, double lang, Color farbe) {
  c.strich(const Offset(-46, 0), const Offset(-8, 0), 9, Bunt.holzDunkel);
  c.strich(const Offset(-45, -1.4), const Offset(-10, -1.4), 5, Bunt.holzHell);
  c.ball(const Offset(-49, 0), 6.5, Bunt.gold, schatten: Bunt.goldDunkel);
  c.drawRect(
    Rect.fromLTRB(4, -2.6, lang, 2.6),
    fuell(const Color(0xFFFFFFFF))..shader = Gradient.linear(const Offset(0, -2.6), const Offset(0, 2.6), const [Bunt.silberHell, Bunt.silberDunkel]),
  );
  c.form(
    Path()
      ..moveTo(-8, -21)
      ..quadraticBezierTo(13, 0, -8, 21)
      ..quadraticBezierTo(2, 0, -8, -21)
      ..close(),
    farbe,
    licht: const Offset(-3, -3),
  );
  c.ball(Offset(lang, 0), 5.5, farbe);
}

/// Das Wappen des Clubs: ein Schild mit blauem Fleck und zwei gekreuzten Tortenhebern.
void maleWappen(Canvas c, Offset m, double gross) => c.um(m, 0, gross: gross, () {
  for (final q in const [-1.0, 1.0]) {
    c.um(Offset(q * 34, 10), q * 0.75, gross: 1.5, () => c.um(Offset.zero, -0.72, () => maleWaffe(c, Waffe.torte)));
  }
  final schild = Path()
    ..moveTo(-44, -52)
    ..quadraticBezierTo(0, -40, 44, -52)
    ..cubicTo(48, 10, 32, 44, 0, 62)
    ..cubicTo(-32, 44, -48, 10, -44, -52)
    ..close();
  c.form(schild, Bunt.weiss, schatten: Bunt.porzellanDunkel);
  c.zug(schild, 6, Bunt.goldDunkel);
  c.zug(schild, 3.4, Bunt.gold);
  for (final (r, f) in const [(27.0, Color(0xFF8FA3D8)), (20.0, Color(0xFF5B63B8)), (12.0, Color(0xFF3B2F86))]) {
    final p = Path();
    for (var i = 0; i <= 24; i++) {
      final w = i * math.pi / 12, d = r * (1 + 0.1 * math.sin(w * 3 + r) + 0.06 * math.cos(w * 5));
      i == 0 ? p.moveTo(math.cos(w) * d, math.sin(w) * d) : p.lineTo(math.cos(w) * d, math.sin(w) * d);
    }
    c.flaeche(p..close(), f);
  }
});

/// Der Fechtsaal bei Nacht: hohe Fenster, das Wappen, ein Ständer mit allem, womit man hier ficht, und die blaue Planche.
void maleSaal(Canvas c, Rect r) {
  final b = r.width, h = r.height, boden = r.top + h * 0.66;
  c.save();
  c.clipRect(r);
  c.verlauf(Rect.fromLTRB(r.left, r.top, r.right, boden), const [Color(0xFF2C3950), Color(0xFF4A5B78)]);
  // Drei Bogenfenster, dahinter Mond und Dächer.
  for (final (i, x) in const [0.16, 0.5, 0.84].indexed) {
    if (i == 1) continue;
    final m = r.left + b * x, w = b * 0.085, oben = r.top + h * 0.1, unten = r.top + h * 0.52;
    final fenster = Path()
      ..moveTo(m - w, unten)
      ..lineTo(m - w, oben + w)
      ..arcToPoint(Offset(m + w, oben + w), radius: Radius.circular(w))
      ..lineTo(m + w, unten)
      ..close();
    c.zug(fenster, b * 0.014, const Color(0xFFE9E2D2));
    c.save();
    c.clipPath(fenster);
    c.verlauf(Rect.fromLTRB(m - w, oben, m + w, unten), const [Color(0xFF16244A), Color(0xFF45609A)]);
    if (i == 0) {
      c.schein(Offset(m + w * 0.25, oben + w * 0.95), w * 1.3, const Color(0x66FFF3C8));
      c.kreis(Offset(m + w * 0.25, oben + w * 0.95), w * 0.36, const Color(0xFFFFF3D0));
    }
    for (var s = 0; s < 7; s++) {
      c.kreis(Offset(m - w + (s * 37 % 100) / 100 * 2 * w, oben + w * 0.4 + (s * 53 % 100) / 100 * h * 0.2), b * 0.0012 + (s % 3) * 0.4, const Color(0xCCFFFFFF));
    }
    final dach = Path()..moveTo(m - w, unten);
    for (final (dx, dy) in const [(-1.0, 0.09), (-0.6, 0.15), (-0.2, 0.08), (0.1, 0.12), (0.45, 0.18), (0.75, 0.1), (1.0, 0.13)]) {
      dach.lineTo(m + w * dx, unten - h * dy);
    }
    c.flaeche(dach..lineTo(m + w, unten), const Color(0xFF101A33));
    c.restore();
    c.strich(Offset(m, oben), Offset(m, unten), b * 0.005, const Color(0xFFE9E2D2));
    for (final t in const [0.36, 0.68]) {
      final y = oben + (unten - oben) * t;
      c.strich(Offset(m - w, y), Offset(m + w, y), b * 0.005, const Color(0xFFE9E2D2));
    }
    c.block(Rect.fromLTRB(m - w * 1.18, unten, m + w * 1.18, unten + h * 0.022), const Color(0xFFE9E2D2), rund: 3);
    // Mondlicht auf den Dielen.
    c.flaeche(
      Path()
        ..moveTo(m - w * 0.9, boden + h * 0.02)
        ..lineTo(m + w * 0.9, boden + h * 0.02)
        ..lineTo(m + w * (i == 0 ? 2.6 : 0.6), r.bottom)
        ..lineTo(m - w * (i == 0 ? 0.2 : 2.4), r.bottom)
        ..close(),
      const Color(0x22CFE0FF),
    );
  }
  // Täfelung.
  final tafel = r.top + h * 0.56;
  c.verlauf(Rect.fromLTRB(r.left, tafel, r.right, boden), const [Color(0xFF7A4A33), Color(0xFF59321F)]);
  c.strich(Offset(r.left, tafel), Offset(r.right, tafel), h * 0.012, const Color(0xFF9A6446));
  for (var x = r.left + b * 0.02; x < r.right; x += b * 0.08) {
    c.kasten(Rect.fromLTRB(x, tafel + h * 0.022, x + b * 0.062, boden - h * 0.016), const Color(0x33140605), 3);
  }
  // Dielen, die nach hinten zusammenlaufen.
  c.verlauf(Rect.fromLTRB(r.left, boden, r.right, r.bottom), const [Color(0xFF6E4630), Color(0xFFA06B46)]);
  final flucht = Offset(r.center.dx, r.top + h * 0.3);
  for (var i = -14; i <= 14; i++) {
    final unten = Offset(r.center.dx + i * b * 0.085, r.bottom), t = (boden - flucht.dy) / (unten.dy - flucht.dy);
    c.strich(Offset.lerp(flucht, unten, t)!, unten, b * 0.0016, const Color(0x55301408));
  }
  // Die Planche, auf der gefochten wird.
  Offset bodenpunkt(double x, double y) {
    final unten = Offset(r.center.dx + x * b, r.bottom), t = ((boden + (r.bottom - boden) * y) - flucht.dy) / (unten.dy - flucht.dy);
    return Offset.lerp(flucht, unten, t)!;
  }

  Path streifen(double a, double b, double oben, double unten) => Path()..addPolygon([bodenpunkt(a, oben), bodenpunkt(b, oben), bodenpunkt(b, unten), bodenpunkt(a, unten)], true);
  c.flaeche(streifen(-0.62, 0.62, 0.2, 0.72), const Color(0xFF27598A));
  c.flaeche(streifen(-0.62, 0.62, 0.2, 0.235), const Color(0xFFF3EAD6));
  c.flaeche(streifen(-0.62, 0.62, 0.685, 0.72), const Color(0xFFF3EAD6));
  for (final x in const [-0.3, 0.0, 0.3]) {
    c.flaeche(streifen(x - 0.008, x + 0.008, 0.235, 0.685), const Color(0xFFF3EAD6));
  }
  // In der Mitte das Wappen, darunter der Spruch auf einem Band.
  c.schein(Offset(r.center.dx, r.top + h * 0.28), b * 0.17, const Color(0x44FFE3A3));
  maleWappen(c, Offset(r.center.dx, r.top + h * 0.27), h / 420);
  // Der Ständer: Florett, Fliegenklatsche, Tortenheber, Regenschirm.
  final sx = r.left + b * 0.3, sy = boden + h * 0.02;
  for (final (i, w) in const [Waffe.klatsche, Waffe.torte].indexed) {
    c.um(Offset(sx + (i * 2 - 1) * b * 0.03, sy - h * 0.12), i == 0 ? -0.75 : -0.6, gross: h / 640, () => maleWaffe(c, w));
  }
  for (final x in const [-0.012, 0.012]) {
    c.um(Offset(sx + b * x, sy - h * 0.06), -math.pi / 2 + x * 4, gross: h / 560, () => maleFlorett(c, 120, fechtfarben[x < 0 ? 0 : 1]));
  }
  c.block(Rect.fromLTRB(sx - b * 0.05, sy - h * 0.07, sx + b * 0.05, sy + h * 0.02), const Color(0xFF6E3B20), rund: 5, schatten: const Color(0xFF45220F));
  // Rechts ein Schrank mit einer Tür, die nicht ganz schließt: Ein weißer Finger schaut heraus.
  final k = Rect.fromLTRB(r.left + b * 0.655, r.top + h * 0.33, r.left + b * 0.735, boden + h * 0.02);
  c.block(k, const Color(0xFF6E3B20), rund: 4, schatten: const Color(0xFF45220F));
  c.strich(k.topCenter + Offset(0, h * 0.012), k.bottomCenter - Offset(0, h * 0.012), b * 0.002, const Color(0xFF2E140A));
  for (final q in const [-1.0, 1.0]) {
    c.kreis(k.center + Offset(q * b * 0.007, 0), b * 0.0036, Bunt.gold);
  }
  c.um(Offset(k.center.dx, k.top + k.height * 0.72), 0.5, () => c.block(Rect.fromLTRB(-b * 0.004, -h * 0.045, b * 0.004, 0), Bunt.handschuh, rund: b * 0.004, schatten: Bunt.naht, licht: const Offset(-1, -1)));
  c.restore();
}

/// Der Helm der Rüstung aus der Ecke, in einem Feld von hundert mal hundert. Hinter dem Visier blinzelt jemand.
void maleHelm(Canvas c, {double blinzelt = 0}) {
  const f = Color(0xFF9AA4B4), d = Color(0xFF5E6879);
  c.block(const Rect.fromLTRB(14, 78, 86, 120), f, rund: 16, schatten: d);
  c.strich(const Offset(30, 90), const Offset(70, 90), 2.6, d);
  c.flaeche(
    Path()
      ..moveTo(50, 14)
      ..cubicTo(62, -6, 88, 0, 84, 26)
      ..cubicTo(80, 14, 66, 12, 56, 20)
      ..close(),
    fechtfarben[0],
  );
  c.form(
    Path()
      ..moveTo(24, 78)
      ..cubicTo(16, 30, 30, 12, 50, 12)
      ..cubicTo(70, 12, 84, 30, 76, 78)
      ..quadraticBezierTo(50, 90, 24, 78)
      ..close(),
    f,
    schatten: d,
  );
  c.kasten(const Rect.fromLTRB(27, 38, 73, 53), const Color(0xFF171B26), 6);
  for (final x in const [41.0, 59.0]) {
    c.oval(Rect.fromCenter(center: Offset(x, 45.5), width: 9, height: 9 * (1 - blinzelt * 0.9)), Bunt.weiss);
    c.oval(Rect.fromCenter(center: Offset(x + 1, 46), width: 4.4, height: 4.4 * (1 - blinzelt)), const Color(0xFF3B5A2A));
  }
  c.strich(const Offset(50, 14), const Offset(50, 37), 2.4, d);
  for (var i = 0; i < 3; i++) {
    for (final q in const [-1.0, 1.0]) {
      c.kasten(Rect.fromCenter(center: Offset(50 + q * 11, 62.0 + i * 6), width: 11, height: 2.8), const Color(0xFF2B3140), 1.4);
    }
  }
  for (final x in const [24.5, 75.5]) {
    c.ball(Offset(x, 46), 4.6, Bunt.gold, schatten: Bunt.goldDunkel);
  }
}

/// Sterne und Striche, wo etwas eingeschlagen ist. [t] von null bis eins.
void maleKlatsch(Canvas c, Offset m, double r, double t) {
  if (t <= 0 || t >= 1) return;
  final auf = Curves2.aus(t), blass = 1 - t * t;
  for (var i = 0; i < 12; i++) {
    final w = i * math.pi / 6 + 0.2, a = r * (0.55 + 0.4 * auf), b = a + r * (i.isEven ? 0.34 : 0.2) * (1 - t);
    c.strich(m + Offset(math.cos(w) * a, math.sin(w) * a * 0.8), m + Offset(math.cos(w) * b, math.sin(w) * b * 0.8), r * 0.05, Bunt.goldHell.withValues(alpha: blass));
  }
  for (var i = 0; i < 5; i++) {
    final w = i * math.pi * 0.4 - 1.2;
    c.funkel(m + Offset(math.cos(w), math.sin(w) * 0.8) * r * (0.7 + 0.5 * auf), r * 0.12 * blass, Bunt.goldHell);
  }
}

abstract final class Curves2 {
  static double aus(double t) => 1 - math.pow(1 - t, 3).toDouble();
}
