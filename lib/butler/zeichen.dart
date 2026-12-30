import 'dart:math' as math;
import 'dart:ui';

import 'aufgabe.dart';
import 'pinsel.dart';

// Was zwischen und über den Aufgaben steht: Klingelbrett, Befehl, Kerze und das kleine Zeichen für die Hand.

/// Ein kleiner Handschuh, der vormacht, was zu tun ist. [m] ist die Mitte, eins ist rund 70 breit.
void griffbild(Canvas c, Griff g, Offset m, double t, [double gross = 1]) => c.um(m, 0, gross: gross, () {
  final takt = (t * 1.1) % 1, tief = math.sin(math.min(1, takt * 2.4) * math.pi).abs();
  void hand(Offset o, {Haltung h = Haltung.zeig, double g = 0.62, double dreh = -0.3}) => handschuh(c, o, h, gross: g, dreh: dreh, arm: 0);
  void ring(Offset o, double r, double a) => c.drawCircle(o, r, stift(Bunt.goldHell.withValues(alpha: a.clamp(0, 1)), 4));
  switch (g) {
    case Griff.tippen:
      if (takt > 0.2 && takt < 0.7) ring(const Offset(-8, -30), 8 + (takt - 0.2) * 40, 1.4 - takt * 2);
      hand(Offset(4, 24 + tief * -9));
    case Griff.halten:
      c.drawArc(Rect.fromCircle(center: const Offset(-8, -28), radius: 17), -math.pi / 2, takt * 2 * math.pi, false, stift(Bunt.goldHell, 5));
      hand(const Offset(4, 17));
    case Griff.schieben:
      final x = math.sin(t * 3) * 16;
      for (final q in const [-1.0, 1.0]) {
        c.flaeche(Path()..addPolygon([Offset(q * 42, -26), Offset(q * 30, -36), Offset(q * 30, -16)], true), Bunt.goldHell);
      }
      hand(Offset(4 + x, 20), dreh: x * -0.01);
    case Griff.waehlen:
      for (var i = 0; i < 3; i++) {
        c.kreis(Offset(-26.0 + i * 26, -34), i == (t * 1.4).floor() % 3 ? 10 : 7, i == (t * 1.4).floor() % 3 ? Bunt.goldHell : const Color(0x88FFFFFF));
      }
      hand(Offset(-18.0 + ((t * 1.4).floor() % 3) * 26, 22), dreh: -0.15);
    case Griff.reiben:
      final x = math.sin(t * 7) * 20;
      c.zug(
        Path()
          ..moveTo(-30, -14)
          ..lineTo(-10, -34)
          ..lineTo(2, -14)
          ..lineTo(22, -34)
          ..lineTo(32, -14),
        4,
        const Color(0x77FFE9A8),
      );
      hand(Offset(x, 14), h: Haltung.offen, g: 0.5, dreh: x * 0.012);
    case Griff.wischen:
      final u = weich(math.min(1, takt * 1.8)), x = -26 + u * 50;
      c.strich(const Offset(-32, -28), Offset(x, -28), 5, Bunt.goldHell.withValues(alpha: 1 - takt * 0.6));
      hand(Offset(x + 10, 24), dreh: -0.2 + u * 0.3);
    case Griff.nichts:
      hand(const Offset(0, 14), h: Haltung.offen, g: 0.56, dreh: 0);
      c.strich(const Offset(-26, -34), const Offset(26, 30), 7, Bunt.rot);
      c.strich(const Offset(26, -34), const Offset(-26, 30), 7, Bunt.rot);
  }
});

/// Eine Kerze, die von rechts herunterbrennt. [rest] geht von eins nach null.
void kerze(Canvas c, Rect r, double rest, double t) {
  final eng = rest < 0.32, x = misch(r.left + 14, r.right - 10, rest);
  c.kasten(r.inflate(5), const Color(0x99140A24), r.height);
  c.block(Rect.fromLTRB(r.left, r.top, x, r.bottom), eng && (t * 7).floor().isOdd ? const Color(0xFFFF9A7A) : const Color(0xFFFFF2D6), rund: r.height / 2, schatten: const Color(0xFFE3C48E), licht: const Offset(0, -3));
  if (rest <= 0) return;
  final f = 1 + schwing(t, 6) * 0.14 + (eng ? 0.4 : 0), y = r.center.dy;
  c.strich(Offset(x, y), Offset(x + 7, y), 3, Bunt.tinte);
  c.schein(Offset(x + 14, y), 34 * f, const Color(0x99FFB84A));
  c.um(Offset(x + 12, y), math.pi / 2 + schwing(t, 2.6) * 0.12, gross: f, () {
    c.flaeche(
      Path()
        ..moveTo(0, -19)
        ..quadraticBezierTo(11, -2, 0, 8)
        ..quadraticBezierTo(-11, -2, 0, -19)
        ..close(),
      const Color(0xFFFF9B2F),
    );
    c.kreis(const Offset(0, 1), 5, const Color(0xFFFFE98A));
  });
}

/// Was das Klingelbrett gerade zeigt.
class Brettstand {
  Brettstand({required this.namen, required this.haupt});

  /// Die Schildchen unter den acht Glocken, in der Reihenfolge von [Zimmer], und das Wort für den Hauptgang.
  final List<String> namen;
  final String haupt;

  /// Welche Glocke klingelt. Minus eins: die große in der Mitte. Null: noch keine.
  int? klingelt;

  /// Seit wann, in Sekunden.
  double t = 0;
  int flecken = 0, handschuhe = 4;

  /// Der letzte Handschuh ist gerade erst schmutzig geworden, oder einer kommt frisch aus der Wäsche.
  bool frisch = false, gewaschen = false;

  /// Oben: „3 von 10“. Darunter ein Satz des Butlers oder wer dran ist.
  String zahl = '', satz = '';
  bool schneller = false;
  String schnell = '';

  /// Steht auf einem kleinen Schild, solange die Glocke auf einen Druck wartet.
  String weiter = '';

  /// Steht statt [zahl] groß auf einem Schild: wer dran ist.
  String ruf = '';

  /// Zum ersten Mal dran: Dann steht dabei, wie es geht.
  String wie = '';
  Griff? griff;
}

/// Die Rückwand des Klingelbretts, sie steht still.
void maleBrettHinten(Canvas c, Rect ganz) {
  final hoch = _hoch(ganz);
  c.save();
  c.translate(0, hoch);
  _hinten(c, ganz.translate(0, -hoch));
  c.restore();
}

/// In niedrigen Fenstern rückt alles nach oben, damit der Zettel darunter Platz hat.
double _hoch(Rect ganz) => (ganz.bottom - 468).clamp(-62, 0);

void _hinten(Canvas c, Rect ganz) {
  c.kasten(ganz, const Color(0xFF2B4A46));
  for (var x = (ganz.left / 40).floor() * 40.0; x < ganz.right; x += 40) {
    c.kasten(Rect.fromLTRB(x + 1, ganz.top, x + 39, ganz.bottom), const Color(0xFF31544F));
    c.kasten(Rect.fromLTRB(x + 1, ganz.top, x + 5, ganz.bottom), const Color(0xFF3B625C));
  }
  c.block(const Rect.fromLTRB(-4, 44, 404, 262), Bunt.holzDunkel, rund: 14);
  c.kasten(const Rect.fromLTRB(8, 56, 392, 250), Bunt.holz, 9);
  c.kasten(const Rect.fromLTRB(8, 150, 392, 156), Bunt.holzDunkel);
  // Die Leine für die Handschuhe.
  c.zug(
    Path()
      ..moveTo(ganz.left, 278)
      ..quadraticBezierTo(200, 316, ganz.right, 278),
    3,
    const Color(0xFFE8DCC0),
  );
}

Offset _glocke(int i) => Offset(56 + (i % 4) * 96, 78 + (i ~/ 4) * 96);

void _malGlocke(Canvas c, Offset o, double g, double w, bool an) => c.um(o, 0, gross: g, () {
  if (an) c.schein(const Offset(0, 24), 54, const Color(0xAAFFE28A));
  c.zug(
    Path()
      ..moveTo(-16, 4)
      ..cubicTo(-18, -14, 14, -16, 10, -2)
      ..cubicTo(8, 6, -2, 4, 0, -3),
    4,
    Bunt.silberDunkel,
  );
  c.um(const Offset(0, -2), w, () {
    c.ball(Offset(w * -14, 41), 5, Bunt.goldDunkel);
    c.form(
      Path()
        ..moveTo(-7, 6)
        ..cubicTo(-15, 12, -14, 30, -23, 38)
        ..lineTo(23, 38)
        ..cubicTo(14, 30, 15, 12, 7, 6)
        ..close(),
      an ? Bunt.goldHell : Bunt.gold,
      schatten: Bunt.goldDunkel,
      licht: const Offset(-5, -3),
    );
  });
  if (an) {
    for (final q in const [-1.0, 1.0]) {
      for (var i = 0; i < 2; i++) {
        c.drawArc(Rect.fromCircle(center: const Offset(0, 24), radius: 32.0 + i * 9), q < 0 ? math.pi - 0.45 : -0.45, 0.9, false, stift(const Color(0xCCFFF2C4), 3.4));
      }
    }
  }
});

void maleBrett(Canvas c, Rect ganz, Brettstand b) {
  final hoch = _hoch(ganz);
  c.save();
  c.translate(0, hoch);
  _vorn(c, ganz.translate(0, -hoch), b);
  c.restore();
}

void _vorn(Canvas c, Rect ganz, Brettstand b) {
  final t = b.t, wackel = b.schneller ? schwing(t, 9) * 3 * math.max(0.0, 1.2 - t) : 0.0;
  c.save();
  c.translate(wackel, 0);
  final gross = b.klingelt == -1;
  for (final (i, n) in b.namen.indexed) {
    final o = _glocke(i), an = b.klingelt == i, w = an ? schwing(t, 3.6) * 0.42 * math.max(0.25, 1 - t * 0.5) : schwing(t + i, 0.3) * 0.02;
    _malGlocke(c, o, 1, w, an);
    final r = Rect.fromCenter(center: o + const Offset(0, 60), width: 90, height: 20);
    c.kasten(r, an ? Bunt.goldHell : const Color(0xFFE9D9B4), 4);
    schrift(c, n, r.center, 14.5, Bunt.tinte, breit: 88);
  }
  if (gross) {
    // Der Hauptgang hat seine eigene Glocke, und die ist nicht zu überhören.
    c.kasten(const Rect.fromLTRB(8, 56, 392, 250), const Color(0xB3241230), 9);
    final u = hoppla(t * 1.8);
    _malGlocke(c, const Offset(200, 74), 2.6 * u, schwing(t, 2.6) * 0.36, true);
    c.kasten(Rect.fromCenter(center: const Offset(200, 222), width: 236 * u, height: 40), Bunt.goldHell, 8);
    schrift(c, b.haupt, const Offset(200, 222), 28, Bunt.tinte, breit: 226, plakat: true);
  }
  c.restore();
  if (b.ruf.isEmpty) {
    schrift(c, b.zahl, const Offset(200, 20), 27, Bunt.weiss, breit: 390, plakat: true);
  } else {
    final u = hoppla(t * 2.2);
    c.um(Offset(200, math.max(6, ganz.top + 37)), 0, gross: 0.6 + u * 0.4, () {
      c.block(Rect.fromCenter(center: Offset.zero, width: 388, height: 66), Bunt.goldHell, rund: 12);
      schrift(c, b.ruf, Offset.zero, 34, Bunt.tinte, breit: 372, plakat: true);
    });
  }
  // Die Handschuhe auf der Leine.
  final weit = math.min(62.0, 368 / b.handschuhe), klein = math.min(1.0, weit / 58);
  for (var i = 0; i < b.handschuhe; i++) {
    final x = 200 + (i - (b.handschuhe - 1) / 2) * weit, y = 303 - (x - 200) * (x - 200) * 0.0005, fleckig = i >= b.handschuhe - b.flecken, neu = fleckig && b.frisch && i == b.handschuhe - b.flecken, sauber = !fleckig && b.gewaschen && i == b.handschuhe - b.flecken - 1;
    final u = neu ? hoppla(t * 1.6) : 1.0;
    c.um(Offset(x, y), schwing(t + i * 0.3, 0.5) * 0.05 + (neu ? schwing(t, 2) * 0.3 * math.max(0, 1 - t) : 0), gross: klein, () {
      // Die Klammer, dann der Handschuh, Finger nach unten.
      c.um(const Offset(0, 14), math.pi, () => handschuh(c, Offset.zero, fleckig ? Haltung.faust : Haltung.offen, gross: 0.62, arm: 0, links: i.isOdd));
      c.block(const Rect.fromLTRB(-4, -7, 4, 13), Bunt.holzHell, rund: 2);
      if (fleckig) {
        final f = Path()
          ..addOval(Rect.fromCircle(center: const Offset(2, 32), radius: 11 * u))
          ..addOval(Rect.fromCircle(center: const Offset(-8, 25), radius: 5 * u))
          ..addOval(Rect.fromCircle(center: const Offset(11, 23), radius: 4 * u));
        c.flaeche(f, const Color(0xFF3B2A6B));
      }
      if (sauber) c.funkel(const Offset(12, 18), 20 * hoppla(t * 1.6));
    });
  }
  if (b.schneller) {
    final u = hoppla(t * 2);
    c.um(const Offset(200, 152), -0.06, gross: u, () {
      c.kasten(Rect.fromCenter(center: Offset.zero, width: 330, height: 84), Bunt.rot, 14);
      schrift(c, b.schnell, Offset.zero, 50, Bunt.weiss, breit: 310, plakat: true);
    });
  }
  if (b.wie.isNotEmpty) {
    // Etwas Neues: ein Zettel mit der Anleitung.
    final u = weich(math.min(1, t * 3)), y = misch(ganz.bottom + 80, math.min(ganz.bottom - 58, 414), u);
    c.block(Rect.fromCenter(center: Offset(200, y), width: 392, height: 88), Bunt.weiss, rund: 8, schatten: Bunt.porzellanDunkel);
    c.kasten(Rect.fromLTRB(4, y - 44, 84, y + 44), const Color(0xFF3B2550), 8);
    if (b.griff case final g?) griffbild(c, g, Offset(46, y + 4), t, 0.92);
    schrift(c, b.wie, Offset(240, y), 18.5, Bunt.tinte, breit: 294);
    _weiter(c, Offset(342, y - 46), b);
  } else {
    final y = math.min(ganz.bottom - 40, 392.0);
    schrift(c, b.satz, Offset(200, y), 22, const Color(0xFFFFF2D6), breit: 380);
    _weiter(c, Offset(200, math.min(ganz.bottom - 14, y + 42)), b);
  }
}

/// Wer gerade liest, soll sehen, dass nichts drängt und wie es weitergeht.
void _weiter(Canvas c, Offset o, Brettstand b) {
  if (b.weiter.isEmpty || b.t < 1.2) return;
  c.um(o, 0, gross: hoppla((b.t - 1.2) * 2.4) * (1 + 0.03 * schwing(b.t, 0.8)), () {
    c.kasten(Rect.fromCenter(center: Offset.zero, width: 104, height: 30), Bunt.goldHell, 15);
    schrift(c, b.weiter, const Offset(-8, 0), 16, Bunt.tinte, breit: 74);
    c.zug(Path()..moveTo(34, -5)..lineTo(39, 0)..lineTo(34, 5), 2.4, Bunt.tinte);
  });
}

/// Auf hohen Bildschirmen rücken Befehl und Kerze ein Stück von der Aufgabe weg.
double hoeher(Rect ganz) => math.max(0, (-ganz.top - 80) * 0.36);

/// Der Befehl: erst groß in der Mitte, dann klein nach oben. [seit] zählt ab dem ersten Augenblick.
void maleBefehl(Canvas c, Rect ganz, String wort, Griff g, double seit, double t) {
  final auf = hoppla(seit * 3.4), weg = weich((seit - 0.62) * 3.2);
  final m = Offset(200, misch(168, -50 - hoeher(ganz), weg)), gross = misch(1, 0.52, weg) * auf;
  if (weg < 1) c.kasten(ganz, Color.fromRGBO(20, 8, 32, 0.42 * (1 - weg)));
  c.um(m, misch(-0.04, 0, weg), gross: gross, () {
    c.kasten(Rect.fromCenter(center: Offset.zero, width: 384, height: 88), misch(0.92, 0.72, weg) > 0.8 ? const Color(0xEE2A1036) : const Color(0xB82A1036), 18);
    schrift(c, wort, const Offset(44, 0), 50, Bunt.weiss, breit: 272, plakat: true);
    griffbild(c, g, const Offset(-146, 6), t, g == Griff.wischen || g == Griff.waehlen || g == Griff.reiben ? 0.8 : 0.95);
  });
}
