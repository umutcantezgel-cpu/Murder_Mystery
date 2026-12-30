import 'dart:math' as math;
import 'dart:ui';

import 'aufgabe.dart';
import 'pinsel.dart';

/// Was man anderen beim großen Empfang antun kann. Die Aufgabe bleibt dieselbe, man sieht sie nur schlechter.
enum Streich {
  kopf,
  pudding,
  puppe,
  dunkel,
  katze,
  konfetti,
  eile;

  /// So viel schneller brennt die Kerze.
  double get hast => this == eile ? 1.32 : 1;
}

const _mitte = Offset(200, 200);

/// Legt einen Streich über eine Bühne. [t] sind die Sekunden, seit das Befehlswort auftauchte.
extension Streichbild on Streich {
  /// Verdreht, verkleinert, geschaukelt: Drehung, Größe, Verschiebung.
  (double, double, Offset) _lage(double t) => switch (this) {
    Streich.kopf => (math.pi * weich(t * 2.6), 1, Offset.zero),
    Streich.pudding => (math.sin(t * 2.9) * 0.17, 1 + math.sin(t * 5.3) * 0.05, Offset(math.sin(t * 2.1) * 30, math.cos(t * 3.4) * 16)),
    Streich.puppe => (0, misch(1, 0.4, weich(t * 2.6)), Offset.zero),
    _ => (0, 1, Offset.zero),
  };

  bool get verrueckt => const {Streich.kopf, Streich.pudding, Streich.puppe}.contains(this);

  /// Stellt das Zimmer auf den Kopf oder in die Puppenstube und malt es dann.
  void ruecke(Canvas c, Rect ganz, double t, void Function() malt) {
    if (!verrueckt) return malt();
    final (dreh, gross, weg) = _lage(t);
    c.save();
    c.translate(_mitte.dx + weg.dx, _mitte.dy + weg.dy);
    c.rotate(dreh);
    c.scale(gross);
    c.translate(-_mitte.dx, -_mitte.dy);
    if (this == Streich.puppe) {
      final r = _stube(ganz);
      c.kasten(r.inflate(26), Bunt.goldDunkel, 22);
      c.kasten(r.inflate(18), Bunt.gold, 16);
      c.save();
      c.clipRect(r);
      malt();
      c.restore();
    } else {
      malt();
    }
    c.restore();
  }

  /// Die Puppenstube ist nie breiter als hoch, sonst wäre sie am Rechner ein Schlitz.
  static Rect _stube(Rect ganz) => Rect.fromLTRB(math.max(ganz.left, -60), math.max(ganz.top, -70), math.min(ganz.right, 460), math.min(ganz.bottom, 440));

  /// Wohin ein Finger in dem verrückten Zimmer zeigt.
  Offset heraus(Offset p, double t) {
    if (!verrueckt) return p;
    final (dreh, gross, weg) = _lage(t);
    final q = (p - _mitte - weg) / gross, co = math.cos(-dreh), si = math.sin(-dreh);
    return Offset(q.dx * co - q.dy * si, q.dx * si + q.dy * co) + _mitte;
  }

  /// Pfeile meinen immer, was man sieht: Steht alles auf dem Kopf, ist oben unten.
  Seite pfeil(Seite s) => this != Streich.kopf ? s : switch (s) { Seite.links => Seite.rechts, Seite.rechts => Seite.links, Seite.hoch => Seite.runter, Seite.runter => Seite.hoch };

  /// Was vor allem anderen steht: Dunkelheit mit einer Lampe, Papier, eine Katze.
  void maleDavor(Canvas c, Rect ganz, double t, Offset? zeiger) {
    switch (this) {
      case Streich.dunkel:
        _dunkel(c, ganz, t, zeiger);
      case Streich.konfetti:
        _konfetti(c, ganz, t);
      case Streich.katze:
        _katze(c, ganz, t);
      case _:
    }
  }
}

/// Wer nichts berührt, bekommt eine Lampe, die von allein durchs Zimmer wandert.
void _dunkel(Canvas c, Rect ganz, double t, Offset? zeiger) {
  final an = weich((t - 0.35) * 2.2);
  if (an <= 0) return;
  final wo = zeiger ?? Offset(200 + math.sin(t * 1.5) * 130, 210 + math.sin(t * 2.3) * 100), flacker = 1 + math.sin(t * 17) * 0.015, r = 128.0 * flacker;
  c
    ..saveLayer(ganz, Paint())
    ..drawRect(ganz, Paint()..color = Color.fromRGBO(14, 6, 26, 0.955 * an))
    ..drawCircle(
      wo,
      r,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = Gradient.radial(wo, r, const [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)], const [0, 0.62, 1]),
    )
    ..restore()
    ..schein(wo, r * 1.2, const Color(0x33FFC46A));
}

void _konfetti(Canvas c, Rect ganz, double t) {
  const farben = [Bunt.rot, Bunt.gold, Bunt.blau, Bunt.gruen, Bunt.rosa, Bunt.weiss, Color(0xFF7B4FA0)];
  final hoch = ganz.height + 120;
  for (var i = 0; i < 70; i++) {
    final z = math.Random(i * 971), spalte = ganz.left + z.nextDouble() * ganz.width, flink = 120 + z.nextDouble() * 170;
    // Es fängt oben an zu regnen und hört nicht auf.
    final y = ganz.top - 60 - z.nextDouble() * hoch * 0.9 + t * flink * 1.5, runde = y < ganz.bottom + 60 ? y : ganz.top - 60 + (y - ganz.top + 60) % hoch;
    final kipp = math.cos(t * (3 + z.nextDouble() * 4) + i), breit = 20 + z.nextDouble() * 16;
    c.um(Offset(spalte + math.sin(t * 2 + i) * 18, runde), z.nextDouble() * 6 + t * (z.nextDouble() - 0.5) * 5, () {
      final f = farben[i % farben.length];
      c.kasten(Rect.fromCenter(center: Offset.zero, width: breit, height: math.max(3, breit * 0.62 * kipp.abs())), kipp < 0 ? dunkler(f) : f, 2);
    });
  }
}

/// Sie kommt von links, setzt sich genau davor, schaut und geht wieder.
void _katze(Canvas c, Rect ganz, double t) {
  final kommt = weich((t - 0.5) / 1.1), geht = weich((t - 3.5) / 1.0), sitzt = kommt >= 1 && geht <= 0;
  if (t < 0.5) return;
  final x = misch(ganz.left - 150, 208, kommt) + geht * (ganz.right - 208 + 170), lauf = sitzt ? 0.0 : math.sin(t * 15), y = 372.0 - (sitzt ? 0 : lauf.abs() * 7);
  const fell = Color(0xFF3B3442), hell = Color(0xFF574E60);
  // Der Schwanz schlägt hin und her, auch im Sitzen.
  final s = math.sin(t * 4.2) * 24;
  c.zug(
    Path()
      ..moveTo(x - 78, y - 30)
      ..cubicTo(x - 138, y - 40, x - 132 + s, y - 130, x - 96 + s, y - 168),
    22,
    fell,
  );
  if (sitzt || geht <= 0 && kommt > 0.96) {
    c.form(
      Path()
        ..moveTo(x - 88, y + 34)
        ..cubicTo(x - 104, y - 60, x - 58, y - 132, x, y - 134)
        ..cubicTo(x + 58, y - 132, x + 96, y - 60, x + 82, y + 34)
        ..close(),
      hell,
      schatten: fell,
    );
    for (final q in const [-1.0, 1.0]) {
      c.block(Rect.fromCenter(center: Offset(x + q * 26, y + 22), width: 40, height: 30), hell, rund: 15, schatten: fell);
    }
  } else {
    c.block(Rect.fromLTRB(x - 96, y - 96, x + 74, y - 8), hell, rund: 42, schatten: fell);
    for (final (i, q) in const [-74.0, -40.0, 26.0, 56.0].indexed) {
      c.block(Rect.fromCenter(center: Offset(x + q + (i.isEven ? lauf : -lauf) * 15, y + 14), width: 25, height: 54), i.isEven ? hell : fell, rund: 12, schatten: fell);
    }
  }
  final k = Offset(x + (sitzt ? 0 : 74), y - (sitzt ? 176 : 124));
  c.um(k, sitzt ? math.sin(t * 2.2) * 0.06 : 0, () {
    for (final q in const [-1.0, 1.0]) {
      c.form(Path()..addPolygon([Offset(q * 54, -20), Offset(q * 46, -84), Offset(q * 8, -44)], true), hell, schatten: fell);
    }
    c.form(Path()..addOval(Rect.fromCenter(center: Offset.zero, width: 132, height: 108)), hell, schatten: fell);
    final zu = (t % 2.1) > 1.96;
    for (final q in const [-1.0, 1.0]) {
      c.oval(Rect.fromCenter(center: Offset(q * 27, -6), width: 30, height: zu ? 5 : 32), const Color(0xFFF3E37A));
      if (!zu) c.oval(Rect.fromCenter(center: Offset(q * 27, -5), width: 9, height: 27), Bunt.tinte);
      for (var i = -1; i <= 1; i++) {
        c.strich(Offset(q * 36, 22 + i * 4), Offset(q * 78, 17 + i * 12), 2.4, Bunt.weiss);
      }
    }
    c.form(Path()..addPolygon(const [Offset(-9, 14), Offset(9, 14), Offset(0, 24)], true), Bunt.rosa);
  });
}

/// Ein Kärtchen für die Auswahl: was der Streich anstellt, auf hundert mal hundert um [m].
void maleStreichkarte(Canvas c, Streich s, Offset m, double t, [double gross = 1]) => c.um(m, 0, gross: gross, () {
  const r = Rect.fromLTRB(-46, -46, 46, 46);
  void stube([Color wand = const Color(0xFF2F7F78)]) {
    c.kasten(r, wand, 10);
    c.kasten(const Rect.fromLTRB(-46, 18, 46, 46), const Color(0xFFB06A3C), 8);
    c.kasten(const Rect.fromLTRB(-30, 6, 30, 14), Bunt.weiss, 3);
    haube(c, const Offset(0, 6), 40);
  }

  c.save();
  c.clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)));
  switch (s) {
    case Streich.kopf:
      c.um(Offset.zero, math.pi, stube);
    case Streich.pudding:
      c.kasten(r, const Color(0xFF241230));
      c.um(Offset(math.sin(t * 3) * 4, 0), 0.2 + math.sin(t * 3) * 0.12, stube, gross: 0.86);
    case Streich.puppe:
      c.kasten(r, const Color(0xFF241230));
      c.kasten(const Rect.fromLTRB(-23, -23, 23, 23), Bunt.gold, 5);
      c.um(Offset.zero, 0, stube, gross: 0.4);
    case Streich.dunkel:
      stube();
      c.saveLayer(r, Paint());
      c.kasten(r, const Color(0xF20E061A));
      c.drawCircle(Offset(math.sin(t * 1.6) * 16, -4), 19, Paint()..blendMode = BlendMode.clear);
      c.restore();
    case Streich.katze:
      stube();
      c.um(const Offset(4, 4), 0, gross: 0.42, () => _katzenkopf(c));
    case Streich.konfetti:
      stube();
      c.um(const Offset(-46, -46), 0, gross: 0.23, () => _konfetti(c, const Rect.fromLTRB(0, 0, 400, 400), 2 + t * 0.4));
    case Streich.eile:
      stube(const Color(0xFF8C2F3F));
      for (final (x, h) in const [(-22.0, 22.0), (0.0, 34.0), (22.0, 14.0)]) {
        c.block(Rect.fromLTRB(x - 6, 20 - h, x + 6, 24), Bunt.weiss, rund: 3, schatten: Bunt.porzellanDunkel, licht: const Offset(-2, 0));
        c.schein(Offset(x, 12 - h), 17, const Color(0xAAFFB84A));
        c.oval(Rect.fromCenter(center: Offset(x + math.sin(t * 9 + x) * 1.4, 11 - h), width: 9, height: 16), const Color(0xFFFF9B2F));
      }
  }
  c.restore();
});

void _katzenkopf(Canvas c) {
  const fell = Color(0xFF3B3442), hell = Color(0xFF574E60);
  for (final q in const [-1.0, 1.0]) {
    c.form(Path()..addPolygon([Offset(q * 54, -20), Offset(q * 46, -84), Offset(q * 8, -44)], true), hell, schatten: fell);
  }
  c.form(Path()..addOval(Rect.fromCenter(center: Offset.zero, width: 132, height: 108)), hell, schatten: fell);
  for (final q in const [-1.0, 1.0]) {
    c.oval(Rect.fromCenter(center: Offset(q * 27, -6), width: 30, height: 32), const Color(0xFFF3E37A));
    c.oval(Rect.fromCenter(center: Offset(q * 27, -5), width: 9, height: 27), Bunt.tinte);
    for (var i = -1; i <= 1; i++) {
      c.strich(Offset(q * 36, 22 + i * 4), Offset(q * 78, 17 + i * 12), 3, Bunt.weiss);
    }
  }
  c.form(Path()..addPolygon(const [Offset(-9, 14), Offset(9, 14), Offset(0, 24)], true), Bunt.rosa);
}
