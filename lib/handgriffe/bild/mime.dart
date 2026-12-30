import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../ui/widgets/portrait.dart';
import '../pantomime_spiel.dart' show Geste;
import 'stift.dart';

/// Eine Hand im weißen Handschuh. Alle Maße in Hundertsteln der Büste ([PortraitPainter.masse]).
class Hand {
  const Hand({this.w = 0, this.f = const [0.8, 1, 1, 1, 1], this.spreiz = 0.4, this.kneif = 0, this.d = 1});

  static const offen = Hand(), flach = Hand(f: [0.5, 1, 1, 1, 1], spreiz: 0), faust = Hand(f: [0, 0, 0, 0, 0], spreiz: 0), zeigt = Hand(f: [0.1, 1, 0, 0, 0], spreiz: 0);
  static const spitz = Hand(f: [1, 0.8, 0.1, 0.05, 0], spreiz: 0.1, kneif: 1), tasse = Hand(f: [0.6, 0.5, 0.05, 0.1, 0.9], spreiz: 0.5, kneif: 0.9);

  /// Wohin die Finger zeigen: null nach oben, positiv im Uhrzeigersinn.
  final double w;

  /// Wie weit Daumen, Zeige-, Mittel-, Ringfinger und der kleine Finger gestreckt sind.
  final List<double> f;
  final double spreiz;

  /// Eins: Daumen und Zeigefinger berühren sich.
  final double kneif;

  /// Auf welcher Seite der Daumen sitzt (1 rechts, wenn die Finger nach oben zeigen).
  final double d;

  Hand mit({double? w, List<double>? f, double? spreiz, double? kneif, double? d}) => Hand(w: w ?? this.w, f: f ?? this.f, spreiz: spreiz ?? this.spreiz, kneif: kneif ?? this.kneif, d: d ?? this.d);

  static double _m(double a, double b, double t) => a + (b - a) * t;

  static Hand mische(Hand a, Hand b, double t) =>
      Hand(w: _m(a.w, b.w, t), f: [for (var i = 0; i < 5; i++) _m(a.f[i], b.f[i], t)], spreiz: _m(a.spreiz, b.spreiz, t), kneif: _m(a.kneif, b.kneif, t), d: _m(a.d, b.d, t));
}

/// Wie jemand gerade dasteht. `a` ist die Hand links im Bild, `b` die rechts.
class Haltung {
  Haltung({required this.a, required this.b});

  Offset a, b;
  Hand ha = Hand.flach.mit(w: 1.25), hb = Hand.flach.mit(w: -1.25, d: -1);

  /// Wohin die Ellbogen wollen (Länge höchstens eins, `x` nach außen).
  Offset ea = const Offset(0.5, 0.86), eb = const Offset(0.5, 0.86);
  double kopf = 0, nick = 0, mund = 0, lid = 0, wischA = 0, wischB = 0, hauch = 0;
  Offset weg = Offset.zero, kopfweg = Offset.zero;
  String miene = 'ruhig';

  /// Dasselbe mit der anderen Hand.
  Haltung get gespiegelt {
    Offset o(Offset p) => Offset(100 - p.dx, p.dy);
    Hand h(Hand x) => x.mit(w: -x.w, d: -x.d);
    return Haltung(a: o(b), b: o(a))
      ..ha = h(hb)
      ..hb = h(ha)
      ..ea = eb
      ..eb = ea
      ..kopf = -kopf
      ..nick = nick
      ..mund = mund
      ..lid = lid
      ..wischA = wischB
      ..wischB = wischA
      ..hauch = hauch
      ..weg = Offset(-weg.dx, weg.dy)
      ..kopfweg = Offset(-kopfweg.dx, kopfweg.dy)
      ..miene = miene;
  }

  static Haltung mische(Haltung x, Haltung y, double t) {
    double m(double a, double b) => a + (b - a) * t;
    return Haltung(a: Offset.lerp(x.a, y.a, t)!, b: Offset.lerp(x.b, y.b, t)!)
      ..ha = Hand.mische(x.ha, y.ha, t)
      ..hb = Hand.mische(x.hb, y.hb, t)
      ..ea = Offset.lerp(x.ea, y.ea, t)!
      ..eb = Offset.lerp(x.eb, y.eb, t)!
      ..kopf = m(x.kopf, y.kopf)
      ..nick = m(x.nick, y.nick)
      ..mund = m(x.mund, y.mund)
      ..lid = m(x.lid, y.lid)
      ..wischA = m(x.wischA, y.wischA)
      ..wischB = m(x.wischB, y.wischB)
      ..hauch = m(x.hauch, y.hauch)
      ..weg = Offset.lerp(x.weg, y.weg, t)!
      ..kopfweg = Offset.lerp(x.kopfweg, y.kopfweg, t)!
      ..miene = t < 0.5 ? x.miene : y.miene;
  }
}

/// Wer etwas vormacht: Rumpf und Kopf als Bilder, dazu Arme, die überallhin reichen.
class Mime {
  Mime(LookDef look, double breite, double dichte, {this.haut}) : _maler = PortraitPainter(look: look, background: false, fein: true), _px = math.min(620, breite * dichte) {
    final g = Size(_px, _px * hoehe);
    masse = _maler.masse(_px);
    _rumpf = rastere(g, (c) {
      c
        ..save()
        ..clipPath(_leib());
      _maler.maleTeil(c, g, kopf: false);
      c.restore();
    });
    _aermel = _maler.aermel;
  }

  /// So hoch ist das Bild im Verhältnis zur Breite.
  static const hoehe = 1.3;

  final PortraitPainter _maler;
  final double _px;

  /// Wer keine Handschuhe trägt, dessen Hände haben diese Farbe.
  final Color? haut;
  late final ({double hoch, double mass, double dreh, double kopf, double schulter, double schulterY, double auge, double mund, double kinn, double oben}) masse;
  late final ui.Image _rumpf;
  late final Color _aermel;
  final _koepfe = <(String, int, bool), ui.Image>{};

  void dispose() {
    _rumpf.dispose();
    for (final b in _koepfe.values) {
      b.dispose();
    }
  }

  /// Der Rumpf ohne die Arme, die das Bildnis sonst hängen lässt.
  Path _leib() {
    final k = _px / 100 * masse.mass, y = masse.schulterY, s = masse.schulter;
    Offset p(double x, double v) => Offset(_px / 2 + x * k, (masse.hoch + (v - 50) * masse.mass) * _px / 100);
    final w = Path()..moveTo(0, 0);
    w.lineTo(_px, 0);
    for (final (x, v) in [(s + 4, y + 3), (s - 1, y + 12), (s - 6, y + 22), (s - 7, y + 60)]) {
      w.lineTo(p(x, v).dx, p(x, v).dy);
    }
    for (final (x, v) in [(s - 7, y + 60), (s - 6, y + 22), (s - 1, y + 12), (s + 4, y + 3)]) {
      w.lineTo(p(-x, v).dx, p(-x, v).dy);
    }
    return w..close();
  }

  static const _mienen = {
    'ruhig': Miene(hoch: 0.3, winkel: 0.2),
    'froh': Miene(hoch: 0.7, aussen: 0.3, weite: 0.9, unterlid: 0.6, winkel: 1.2, breite: 1.15, roete: 0.5),
    'staunt': Miene(innen: -0.4, hoch: 1.8, weite: 1.4, unterlid: -0.2, breite: 0.8, pupille: 0.8),
    'boese': Miene(innen: 1.5, aussen: -0.6, hoch: -0.4, weite: 0.84, winkel: -0.7, schmal: 0.4),
    'traurig': Miene(innen: -1.7, aussen: 0.9, hoch: 0.3, weite: 0.84, winkel: -0.9, breite: 0.9),
    'schief': Miene(innen: 0.4, schief: 1.2, weite: 0.8, unterlid: 0.4, winkel: -0.3, schmal: 0.3),
    'runter': Miene(hoch: 0.2, weite: 0.92, winkel: 0.4, blick: Offset(0, 1.5)),
    'hoch': Miene(hoch: 0.9, weite: 1.1, blick: Offset(0.2, -0.9)),
    // Die Hand spielt auf der Seite, auf der das Ohr zu sehen ist, und dorthin schaut er zurück.
    'hin': Miene(hoch: 0.5, blick: Offset(-1.7, 0.1), winkel: 0.3),
    'weg': Miene(hoch: 0.5, blick: Offset(0.8, 0.1), winkel: 0.3),
    'karpfen': Miene(hoch: 1.7, weite: 1.45, breite: 0.8, pupille: 0.8),
    'pustet': Miene(hoch: 0.8, weite: 0.94, breite: 0.45, offen: 0.32, roete: 0.8),
  };

  ui.Image _kopf(Haltung h) {
    final mund = (h.mund.clamp(0.0, 1.0) * 4).round(), zu = h.lid > 0.5;
    return _koepfe[(h.miene, mund, zu)] ??= () {
      final m = _mienen[h.miene] ?? const Miene();
      return rastere(Size(_px, _px * 0.86), (c) => PortraitPainter(look: _maler.look, background: false, fein: true, miene: m, lid: zu ? 1 : 0, mund: mund / 4).maleTeil(c, Size(_px, _px), kopf: true));
    }();
  }

  /// Wo der Punkt [p] der Büste im Bild liegt, wenn es [b] breit ist und seine Ecke bei [o] hat.
  Offset imBild(Offset p, Offset o, double b) => o + (Offset(50, masse.hoch) + (p - const Offset(50, 50)) * masse.mass) * (b / 100);

  /// Malt die Figur so, dass ihr Bild die Breite [b] hat und seine Ecke bei [o] liegt. [davor] kommt zwischen Leib und Hände,
  /// [binde] verbindet ihr mit einem Geschirrtuch dieser Farbe die Augen. Steht etwas zwischen allen und ihren Händen, malt man
  /// erst die einen ohne [arme] und dann die anderen ohne [leib].
  void male(Canvas c, Offset o, double b, Haltung h, {Color? binde, VoidCallback? davor, bool leib = true, bool arme = true}) {
    final fein = Paint()..filterQuality = FilterQuality.medium, m = masse;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(b / 100);
    void bild(ui.Image i) => c.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), Rect.fromLTWH(0, 0, 100, 100.0 * i.height / i.width), fein);
    // Von hier an in Hundertsteln der Büste, nur die Bilder liegen noch in denen des Bildes.
    void zurBueste() => c
      ..translate(50, m.hoch)
      ..scale(m.mass)
      ..translate(-50, -50);
    void vonDerBueste() => c
      ..translate(50, 50)
      ..scale(1 / m.mass)
      ..translate(-50, -m.hoch);
    zurBueste();
    c.translate(h.weg.dx, h.weg.dy);
    if (leib) _leibUndKopf(c, h, bild, vonDerBueste, binde);
    davor?.call();
    if (arme) {
      _arm(c, h, false);
      _arm(c, h, true);
    }
    c.restore();
  }

  void _leibUndKopf(Canvas c, Haltung h, void Function(ui.Image) bild, VoidCallback vonDerBueste, Color? binde) {
    final m = masse;
    c.save();
    vonDerBueste();
    bild(_rumpf);
    c.restore();
    c
      ..save()
      ..translate(h.kopfweg.dx, h.kopfweg.dy + h.nick * 2.4)
      ..translate(50, m.kinn + 4)
      ..rotate(h.kopf)
      ..scale(1, 1 - h.nick.abs() * 0.05)
      ..translate(-50, -m.kinn - 4);
    c.save();
    vonDerBueste();
    bild(_kopf(h));
    c.restore();
    if (binde != null) _augenbinde(c, binde);
    c.restore();
    if (h.hauch > 0) _pusten(c, h);
  }

  /// Ein gefaltetes Geschirrtuch um den Kopf, auf der Seite geknotet, auf der das Ohr zu sehen ist.
  void _augenbinde(Canvas c, Color f) {
    final m = masse, k = m.kopf + 0.9, y = m.auge, d = m.dreh * 1.4, seite = m.dreh > 0 ? -1.0 : 1.0;
    Path streif(double oben, double unten) => Path()
      ..moveTo(50 - k, y + oben - 1.2)
      ..quadraticBezierTo(50 + d, y + oben + 2.2, 50 + k, y + oben - 1.2)
      ..lineTo(50 + k, y + unten - 1.2)
      ..quadraticBezierTo(50 + d, y + unten + 2.6, 50 - k, y + unten - 1.2)
      ..close();
    final knoten = Offset(50 + seite * (k - 0.4), y - 0.6);
    // Die beiden Zipfel hängen hinter dem Knoten herunter.
    for (final (w, l) in const [(0.5, 13.0), (1.0, 10.0)]) {
      final e = knoten + Offset(math.sin(w) * seite, math.cos(w)) * l, q = Offset(math.cos(w), -math.sin(w) * seite) * 2.2;
      final z = Path()
        ..moveTo(knoten.dx, knoten.dy)
        ..quadraticBezierTo((knoten.dx + e.dx) / 2 + 2.4 * seite, (knoten.dy + e.dy) / 2 - 1, e.dx + q.dx, e.dy + q.dy)
        ..lineTo(e.dx - q.dx, e.dy - q.dy)
        ..close();
      c
        ..drawPath(z, _strich(ton(f, -0.5), 0.9))
        ..drawPath(z, Paint()..color = ton(f, -0.12))
        ..drawLine(e + q * 0.7 - const Offset(0, 1.8), e - q * 0.7 - const Offset(0, 1.8), _strich(ton(f, -0.5).withValues(alpha: 0.6), 0.6));
    }
    final tuch = streif(-5.2, 4.6);
    c
      ..drawPath(tuch.shift(const Offset(0, 0.8)), Paint()..color = const Color(0x40000000))
      ..drawPath(tuch, _strich(ton(f, -0.5), 0.9))
      ..drawPath(tuch, Paint()..shader = ui.Gradient.linear(Offset(50 - k, y), Offset(50 + k, y), [ton(f, -0.22), ton(f, 0.12), ton(f, 0.05), ton(f, -0.26)], const [0, 0.35, 0.6, 1]))
      ..save()
      ..clipPath(tuch);
    // Karos, wie auf jedem Geschirrtuch, und zwei Falten.
    final karo = _strich(ton(f, -0.45).withValues(alpha: 0.5), 0.8);
    for (final v in const [-3.2, 2.4]) {
      c.drawPath(
        Path()
          ..moveTo(50 - k, y + v - 1.2)
          ..quadraticBezierTo(50 + d, y + v + 2.4, 50 + k, y + v - 1.2),
        karo,
      );
    }
    for (var x = -k + 2.5; x < k; x += 5) {
      c.drawLine(Offset(50 + x, y - 7), Offset(50 + x + 0.6, y + 8), karo);
    }
    c.drawPath(
      Path()
        ..moveTo(50 - k, y - 0.4)
        ..quadraticBezierTo(50 + d - 3, y + 2.4, 50 + k, y - 1.8),
      _strich(ton(f, -0.55).withValues(alpha: 0.55), 0.5),
    );
    c.restore();
    final kn = Path()..addOval(Rect.fromCenter(center: knoten, width: 4.6, height: 6));
    c
      ..drawPath(kn, _strich(ton(f, -0.5), 0.9))
      ..drawPath(kn, Paint()..color = ton(f, 0.04))
      ..drawLine(knoten + const Offset(-0.8, -1.8), knoten + const Offset(0.6, 1.9), _strich(ton(f, -0.5).withValues(alpha: 0.6), 0.5));
  }

  void _pusten(Canvas c, Haltung h) {
    final seite = h.kopf < 0 ? -1.0 : 1.0, p = Offset(50 + 3 * seite, masse.mund + 1) + h.kopfweg;
    for (final (i, w) in const [0.2, 0.5, 0.8].indexed) {
      final r = Offset(math.sin(w + h.kopf.abs()) * seite, math.cos(w + h.kopf.abs()) * 0.72), l = 5 + 9 * h.hauch;
      c.drawLine(p + r * (4.0 + i % 2), p + r * (4 + l), _strich(Color.fromRGBO(255, 255, 255, 0.75 * h.hauch), 0.9));
    }
  }

  static Paint _strich(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static const _oberarm = 25.0, _unterarm = 24.0;
  static const _weiss = Color(0xFFF7F4EC), _rand = Color(0xFF6E675C), _naht = Color(0xFFBDB6A8);

  void _arm(Canvas c, Haltung h, bool rechts) {
    final x = rechts ? 1.0 : -1.0, hand = rechts ? h.hb : h.ha, ort = rechts ? h.b : h.a, e = rechts ? h.eb : h.ea;
    final s = Offset(50 + x * (masse.schulter - 3.4), masse.schulterY + 6);
    final gelenk = ort + Offset(-math.sin(hand.w), math.cos(hand.w)) * 7.4;
    // Zu weit weg wird der Arm eben länger. Niemand hat je nachgemessen.
    final d = gelenk - s, l = math.max(d.distance, 0.01), zug = math.max(1.0, l / (_oberarm + _unterarm - 0.6)), oben = _oberarm * zug, unten = _unterarm * zug;
    final entlang = ((oben * oben - unten * unten + l * l) / (2 * l)).clamp(0.0, oben), quer = math.sqrt(math.max(0, oben * oben - entlang * entlang)), r = d / l;
    final n = Offset(-r.dy, r.dx), will = Offset(e.dx * x, e.dy), seite = n.dx * will.dx + n.dy * will.dy;
    final knick = s + r * entlang + n * quer * seite;
    final arm = Path.from(_glied(s, knick, 6.2, 5))..addPath(_glied(knick, gelenk, 5, 3.9), Offset.zero);
    final f = _aermel, licht = ton(f, 0.14), dunkel = ton(f, -0.3);
    c
      ..drawPath(arm.shift(const Offset(1.4, 1.8)), Paint()..color = const Color(0x33000000))
      ..drawPath(arm, _strich(ton(f, -0.55), 1.1));
    for (final (von, bis, b1, b2) in [(s, knick, 6.2, 5.0), (knick, gelenk, 5.0, 3.9)]) {
      final q = bis - von, ql = math.max(q.distance, 0.01), senk = Offset(q.dy, -q.dx) / ql, hell = senk.dx + senk.dy < 0 ? senk : -senk;
      c.drawPath(_glied(von, bis, b1, b2), Paint()..shader = ui.Gradient.linear(von + hell * b1, von - hell * b1, [licht, f, dunkel], const [0, 0.45, 1]));
    }
    // Eine Falte in der Armbeuge.
    c.drawLine(knick + n * -1.5 * seite.sign, knick + n * 2.6 * seite.sign, _strich(ton(f, -0.4).withValues(alpha: 0.6), 0.7));
    Mime.hand(c, ort, hand, haut: haut);
    final wisch = rechts ? h.wischB : h.wischA;
    if (wisch > 0.02) {
      final p = _strich(Color.fromRGBO(255, 255, 255, 0.7 * wisch), 0.9);
      for (final sx in const [-1.0, 1.0]) {
        for (final (i, rr) in const [12.5, 15.5].indexed) {
          c.drawArc(Rect.fromCircle(center: ort, radius: rr), sx > 0 ? -0.5 + 0.12 * i : math.pi - 0.5 + 0.12 * i, 1 - 0.24 * i, false, p);
        }
      }
    }
  }

  /// Ein Stück Arm, an beiden Enden rund.
  static Path _glied(Offset a, Offset b, double ra, double rb) {
    final d = b - a, w = math.atan2(d.dy, d.dx);
    return Path()
      ..addArc(Rect.fromCircle(center: a, radius: ra), w + math.pi / 2, math.pi)
      ..lineTo(b.dx + rb * math.cos(w - math.pi / 2), b.dy + rb * math.sin(w - math.pi / 2))
      ..arcTo(Rect.fromCircle(center: b, radius: rb), w - math.pi / 2, math.pi, false)
      ..close();
  }

  /// [haut]: ohne Handschuh, in dieser Farbe.
  static void hand(Canvas c, Offset o, Hand h, {Color? haut}) {
    final weiss = haut ?? _weiss, rand = haut == null ? _rand : ton(haut, -0.52), naht = haut == null ? _naht : ton(haut, -0.2);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(h.w)
      ..scale(1.18 * (h.d.abs() < 0.02 ? 0.02 : h.d), 1.18);
    // Der Daumen sitzt hier immer rechts.
    const wurzel = [Offset(4.2, 1), Offset(3.5, -3.6), Offset(1.2, -4.6), Offset(-1.2, -4.4), Offset(-3.5, -3.2)], lang = [6.6, 8.4, 9.6, 8.8, 6.8];
    const treff = Offset(6.2, -8.6);
    final finger = <Path>[];
    for (var i = 0; i < 5; i++) {
      final e = h.f[i].clamp(0.0, 1.0), l = 1.4 + (lang[i] - 1.4) * e;
      final w = i == 0 ? 0.35 + 0.75 * e : (2 - i + 0.5) * 0.2 * h.spreiz;
      var spitze = wurzel[i] + Offset(math.sin(w), -math.cos(w)) * l, mitte = Offset.lerp(wurzel[i], spitze, 0.5)!;
      if (i == 0 && e < 0.4) {
        // Der eingeschlagene Daumen liegt vor den Fingern.
        spitze = Offset.lerp(const Offset(-0.6, -2.4), spitze, e / 0.4)!;
        mitte = Offset.lerp(const Offset(3.4, -2.6), mitte, e / 0.4)!;
      }
      if (i < 2 && h.kneif > 0) {
        spitze = Offset.lerp(spitze, treff, h.kneif)!;
        mitte = Offset.lerp(mitte, i == 0 ? const Offset(7.8, -3.6) : const Offset(3.4, -9.6), h.kneif)!;
      }
      finger.add(
        Path()
          ..moveTo(wurzel[i].dx, wurzel[i].dy)
          ..quadraticBezierTo(mitte.dx, mitte.dy, spitze.dx, spitze.dy),
      );
    }
    const breit = 3.1;
    final ballen = Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-5.1, -5.4, 5.1, 6), topLeft: const Radius.circular(3), topRight: const Radius.circular(3), bottomLeft: const Radius.circular(3.4), bottomRight: const Radius.circular(3.4)));
    final bund = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-4.8, 5, 4.8, 8.6), const Radius.circular(1.4)));
    c.drawPath(bund, _strich(rand, 1.2));
    void glied(int i) {
      c
        ..drawPath(finger[i], _strich(rand, breit + 1.2))
        ..drawPath(finger[i], _strich(weiss, breit));
    }

    for (final i in const [4, 3, 2, 1]) {
      glied(i);
    }
    c
      ..drawPath(ballen, _strich(rand, 1.2))
      ..drawPath(ballen, Paint()..color = weiss);
    // Wo Finger gestreckt sind, geht der Handteller ohne Strich in sie über, eingeschlagene liegen als Wülste davor.
    for (final i in const [4, 3, 2, 1]) {
      if (h.f[i] > 0.35 || i == 1 && h.kneif > 0.5) {
        c.drawPath(finger[i], _strich(weiss, breit));
      } else {
        final p = wurzel[i] + const Offset(0, 0.6);
        c.drawLine(p, p + const Offset(0, 4.2), _strich(rand, breit + 0.5));
        c.drawLine(p, p + const Offset(0, 4.2), _strich(weiss, breit - 0.3));
      }
    }
    final auf = (h.f[2] + h.f[3]) / 2;
    if (auf > 0.5) {
      for (final x in const [-1.9, 0.0, 1.9]) {
        c.drawLine(Offset(x, -1.4), Offset(x * 0.8, 2.4), _strich(naht.withValues(alpha: (auf - 0.5) * 2), 0.6));
      }
    }
    glied(0);
    c
      ..drawPath(Path()..addOval(const Rect.fromLTRB(1.4, -2.6, 5, 3.6)), Paint()..color = weiss)
      ..drawPath(bund, Paint()..color = weiss)
      ..drawLine(const Offset(-4.4, 5.6), const Offset(4.4, 5.6), _strich(naht, 0.5))
      ..restore();
  }
}

/// Steht da und wartet, die Hände auf dem Tisch.
Haltung ruhe(Mime m, double t) {
  final y = m.masse.schulterY + 25;
  return Haltung(a: Offset(31, y), b: Offset(69, y))
    ..weg = Offset(0, math.sin(t * 1.7) * 0.3)
    ..lid = t % 3.7 > 3.58 ? 1 : 0;
}

double _s(double t, double hz, [double p = 0]) => math.sin((t * hz + p) * 2 * math.pi);

/// Weich von null auf eins zwischen [a] und [b].
double _auf(double t, double a, double b) {
  final x = ((t - a) / (b - a)).clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

/// Hin und zurück: ab [a] für [d] Sekunden, in der Mitte eins.
double _stoss(double t, double a, double d) => t < a || t > a + d ? 0 : math.sin((t - a) / d * math.pi);

Offset _von(Offset a, Offset b, double t) => Offset.lerp(a, b, t)!;

/// So lange dauert [g] einmal.
double gestendauer(Geste g) => switch (g) {
  Geste.schlafen || Geste.angeln || Geste.graben || Geste.verliebt || Geste.pusten || Geste.trinken || Geste.piksen || Geste.heiss || Geste.singen => 3.2,
  _ => 2.6,
};

/// Die Haltung nach [t] Sekunden von [g]. Gespielt wird mit der Hand neben dem sichtbaren Ohr.
Haltung geste(Geste g, double t, Mime mime) => mime.masse.dreh > 0 ? _geste(g, t, mime).gespiegelt : _geste(g, t, mime);

Haltung _geste(Geste g, double t, Mime mime) {
  final k = mime.masse, h = ruhe(mime, t)..lid = 0;
  final ohr = Offset(50 + k.kopf, k.auge + 6), mund = Offset(51, k.mund), auge = k.auge, brust = k.schulterY + 4, tisch = k.schulterY + 22;
  const raus = Offset(1, 0.1);
  switch (g) {
    case Geste.ohr:
      final legt = _auf(t, 1.05, 1.3), tippt = _stoss(t, 0.25, 0.28) + _stoss(t, 0.62, 0.28);
      h
        ..b = _von(ohr + Offset(14 - 5 * tippt, 3), ohr + const Offset(8, 2), legt)
        ..hb = Hand.mische(Hand.zeigt.mit(w: -1.45, d: 1), Hand.flach.mit(w: -0.35, d: -1, f: const [0.6, 0.9, 0.9, 0.9, 0.9]), legt)
        ..eb = raus
        ..kopf = 0.1 * legt
        ..kopfweg = Offset(2.0 * legt, 0)
        ..miene = legt > 0.5 ? 'hin' : 'ruhig';
    case Geste.schuetteln:
      final x = _s(t, 4.6);
      h
        ..b = Offset(83 + 4 * x, 52 - x.abs())
        ..hb = Hand.spitz.mit(w: 0.34 * x, f: const [1, 0.8, 0.25, 0.2, 0.2], d: -1)
        ..eb = const Offset(0.9, 0.4)
        ..wischB = 1
        ..kopf = 0.03 * x
        ..miene = 'froh';
    case Geste.karpfen:
      final m = 0.5 - 0.5 * _s(t, 1.9, 0.25);
      h
        ..mund = m
        ..kopfweg = Offset(0, 1.2 * m)
        ..miene = 'karpfen';
    case Geste.trinken:
      final hoch = _auf(t, 0.3, 0.8) * (1 - _auf(t, 2.1, 2.5)), schluck = _auf(t, 0.8, 1.1) * (1 - _auf(t, 1.9, 2.1));
      h
        ..a = Offset(41, brust + 12)
        ..ha = Hand.flach.mit(w: 1.5, d: -1)
        ..b = _von(Offset(58, brust + 4), mund + const Offset(11, 5), hoch)
        ..hb = Hand.tasse.mit(w: -0.2 - 0.5 * schluck, d: -1)
        ..eb = const Offset(0.8, 0.5)
        ..kopf = -0.04 * schluck
        ..nick = -0.7 * schluck
        ..lid = schluck > 0.4 ? 1 : 0
        ..mund = 0.2 * schluck
        ..miene = hoch < 0.4 && t > 2 ? 'froh' : 'runter';
    case Geste.ruehren:
      h
        ..a = Offset(44, brust + 14)
        ..ha = Hand.offen.mit(w: 0.9, f: const [0.7, 0.55, 0.5, 0.45, 0.4], spreiz: 0.2, d: 1)
        ..b = Offset(56 + 3.6 * _s(t, 1.7), brust - 2 + 1.6 * _s(t, 1.7, 0.25))
        ..hb = Hand.spitz.mit(w: -2.6 + 0.14 * _s(t, 1.7), d: 1, f: const [1, 0.8, 0.2, 0.3, 0.7])
        ..eb = const Offset(0.9, -0.2)
        ..kopf = -0.05
        ..miene = 'runter';
    case Geste.heiss:
      final hin = _auf(t, 0.1, 0.55), weg = _auf(t, 0.62, 0.78), blaest = _auf(t, 1.7, 2.0), zuckt = weg * (1 - blaest);
      h
        ..b = _von(_von(Offset(72, brust), Offset(62, brust + 12), hin), _von(Offset(80 + 4 * _s(t, 6), 56), Offset(66, k.mund + 9), blaest), weg)
        ..hb = Hand.mische(Hand.zeigt.mit(w: -2.7, d: -1), Hand.mische(Hand.offen.mit(w: 0.3 * _s(t, 6), d: -1), Hand.zeigt.mit(w: -0.5, d: -1), blaest), weg)
        ..eb = const Offset(0.9, 0.4)
        ..wischB = zuckt
        ..hauch = blaest * (0.6 + 0.4 * _s(t, 1.6))
        ..kopf = 0.1 * blaest - 0.06 * zuckt
        ..mund = zuckt * 0.8
        ..miene = weg < 0.5 ? 'runter' : (blaest > 0.5 ? 'pustet' : 'staunt');
    case Geste.gross:
      final w = _auf(t, 0.3, 1.1), z = _s(t, 2.4) * 1.4 * _auf(t, 1.1, 1.3);
      h
        ..a = _von(Offset(44, brust - 2), Offset(3 - z, 58), w)
        ..b = _von(Offset(56, brust - 2), Offset(97 + z, 58), w)
        ..ha = Hand.offen.mit(w: -0.25 * w)
        ..hb = Hand.offen.mit(w: 0.25 * w, d: -1)
        ..ea = raus
        ..eb = raus
        ..mund = 0.7 * w
        ..kopfweg = Offset(0, -1.5 * w)
        ..miene = 'staunt';
    case Geste.laut:
      final d = _auf(t, 0.25, 0.42) * (1 - _auf(t, 1.9, 2.3)), z = _s(t, 9) * 0.7 * d;
      h
        ..a = _von(Offset(31, tisch), Offset(50 - k.kopf - 2 + z, k.auge + 5), d)
        ..b = _von(Offset(69, tisch), Offset(50 + k.kopf + 2 + z, k.auge + 5), d)
        ..ha = Hand.flach.mit(w: 0.18, f: const [0.7, 1, 1, 1, 1])
        ..hb = Hand.flach.mit(w: -0.18, d: -1, f: const [0.7, 1, 1, 1, 1])
        ..ea = raus
        ..eb = raus
        ..weg = Offset(z, 7 * d)
        ..lid = d > 0.5 && t < 1.7 ? 1 : 0
        ..mund = t < 0.3 ? 0.5 : 0.25 * d
        ..wischA = d * 0.9
        ..wischB = d * 0.9
        ..miene = 'staunt';
    case Geste.reiten:
      final x = _s(t, 2.3).abs();
      h
        ..weg = Offset(0, 3 - 6.5 * x)
        ..a = Offset(41, brust + 2 - 2 * x)
        ..b = Offset(59, brust + 2 - 2 * x)
        ..ha = Hand.faust.mit(w: 0.25)
        ..hb = Hand.faust.mit(w: -0.25, d: -1)
        ..kopfweg = Offset(0, 1.4 * x)
        ..kopf = 0.05 * _s(t, 1.15)
        ..miene = 'froh';
    case Geste.kurbeln:
      final w = t * 1.25 * 2 * math.pi;
      h
        ..a = Offset(37, brust + 6)
        ..ha = Hand.flach.mit(w: 0.2)
        ..b = Offset(78 + 9 * math.cos(w), brust - 14 + 9 * math.sin(w))
        ..hb = Hand.faust.mit(w: -0.9 + 0.2 * math.cos(w), d: -1)
        ..eb = const Offset(0.9, 0.4)
        ..kopf = 0.03 * math.sin(w)
        ..miene = 'hin';
    case Geste.schneiden:
      final x = _auf(t, 0.2, 2.4);
      h
        ..a = Offset(34, brust - 8)
        ..ha = Hand.spitz.mit(w: 0.3, d: 1)
        ..b = Offset(82 - 24 * x, brust - 10)
        ..hb = Hand(w: -1.5, f: const [0, 1, 1, 0, 0], spreiz: 1.5 + 1.5 * _s(t, 2.4), d: -1)
        ..eb = const Offset(0.9, 0.4)
        ..kopf = -0.04
        ..miene = 'runter';
    case Geste.schreiben:
      final x = (t % 1.3) / 1.3;
      h
        ..a = Offset(37, brust + 14)
        ..ha = Hand.flach.mit(w: 1.45, d: -1)
        ..b = Offset(50 + 16 * x + _s(t, 5), brust + 2 + 1.2 * _s(t, 5, 0.25))
        ..hb = Hand.spitz.mit(w: -2.3, d: 1, f: const [1, 0.8, 0.2, 0.15, 0.1])
        ..eb = const Offset(0.95, 0.2)
        ..kopf = 0.04 * x
        ..miene = 'runter';
    case Geste.schlafen:
      final d = _auf(t, 0.1, 0.7);
      h
        ..b = _von(Offset(64, tisch), Offset(50 + k.kopf + 1, k.mund + 3), d)
        ..a = _von(Offset(36, tisch), Offset(50 + k.kopf - 3, k.mund + 7), d)
        ..ha = Hand.flach.mit(w: 0.75)
        ..hb = Hand.flach.mit(w: 0.6, d: -1)
        ..kopf = 0.15 * d
        ..kopfweg = Offset(1.2 * d, 1.5 * d + 0.7 * _s(t, 0.6))
        ..lid = d > 0.5 ? 1 : 0
        ..mund = d * (0.16 + 0.14 * _s(t, 0.6))
        ..miene = 'ruhig';
    case Geste.klopfen:
      final x = _stoss(t, 0.3, 0.24) + _stoss(t, 0.62, 0.24) + _stoss(t, 0.94, 0.24), horcht = _auf(t, 1.4, 1.7);
      h
        ..b = Offset(80 - 2 * x, 62 + 5 * x)
        ..hb = Hand.faust.mit(w: -0.3 + 0.5 * x, d: -1)
        ..eb = const Offset(0.9, 0.5)
        ..wischB = x * 0.9
        ..kopf = 0.12 * horcht
        ..kopfweg = Offset(3 * horcht, 0)
        ..miene = 'hin';
    case Geste.drehen:
      final x = _auf(t, 0.35, 0.75) - _auf(t, 0.95, 1.2) + _auf(t, 1.4, 1.8);
      h
        ..b = Offset(76, 66)
        ..hb = Hand.spitz.mit(w: -1.7 + 1.5 * x, d: -1, f: const [1, 0.8, 0.1, 0.05, 0.05])
        ..eb = const Offset(0.9, 0.5)
        ..kopf = 0.05 * x
        ..kopfweg = const Offset(1.5, 0)
        ..miene = 'hin';
    case Geste.schnuppern:
      final hin = _auf(t, 0.2, 0.7), zieht = _auf(t, 0.7, 1.3) * (1 - _auf(t, 1.8, 2.2));
      h
        ..b = _von(Offset(66, brust), Offset(56, k.mund + 13), hin)
        ..hb = Hand.spitz.mit(w: -0.4, d: -1, f: const [1, 0.8, 0.2, 0.3, 0.6])
        ..eb = const Offset(0.7, 0.7)
        ..nick = 0.7 * hin - 1.1 * zieht
        ..lid = zieht > 0.3 ? 1 : 0
        ..weg = Offset(0, -2.2 * zieht)
        ..miene = 'froh';
    case Geste.piksen:
      final hin = _auf(t, 0.2, 0.7), au = _auf(t, 0.74, 0.84), saugt = _auf(t, 1.5, 1.8);
      h
        ..a = Offset(39, brust + 4)
        ..ha = Hand.spitz.mit(w: 0.35, d: 1)
        ..b = _von(_von(Offset(74, brust - 10), Offset(52, brust - 6), hin), _von(Offset(80, 60), mund + const Offset(7, 10.5), saugt), au)
        ..hb = Hand.zeigt.mit(w: au < 0.5 ? -1.2 : (-0.1 - 0.42 * saugt), d: -1)
        ..eb = const Offset(0.8, 0.5)
        ..weg = Offset(0, -4 * _stoss(t, 0.74, 0.35))
        ..mund = saugt > 0.5 ? 0.2 : au
        ..wischB = au * (1 - saugt)
        ..miene = au < 0.5 ? 'runter' : (saugt > 0.5 ? 'traurig' : 'staunt');
    case Geste.pusten:
      final holt = _auf(t, 0.5, 1.1) * (1 - _auf(t, 1.15, 1.3)), blaest = _auf(t, 1.25, 1.4) * (1 - _auf(t, 1.9, 2.1)), aus = _auf(t, 1.6, 1.8);
      h
        ..b = Offset(68, brust + 1)
        ..hb = Hand.zeigt.mit(w: 0, d: -1, f: [0.1, 1 - aus, 0, 0, 0])
        ..eb = const Offset(0.9, 0.5)
        ..weg = Offset(0, -2 * holt)
        ..nick = -0.5 * holt + 0.8 * blaest
        ..kopf = 0.12 * _auf(t, 0.2, 0.5)
        ..hauch = blaest
        ..miene = t > 2.2 ? 'froh' : (t < 0.4 ? 'runter' : 'pustet');
    case Geste.frieren:
      final z = _s(t, 9.5) * 0.9;
      h
        ..weg = Offset(z, -1.4)
        ..a = Offset(66, brust - 1 + 3 * _s(t, 1.4))
        ..b = Offset(34, brust + 3 + 3 * _s(t, 1.4, 0.5))
        ..ha = Hand.flach.mit(w: 0.9, d: 1)
        ..hb = Hand.flach.mit(w: -0.9, d: -1)
        ..kopfweg = const Offset(0, 2.4)
        ..mund = 0.25 + 0.2 * _s(t, 7)
        ..wischA = 0
        ..miene = 'traurig';
    case Geste.blick:
      h
        ..a = Offset(50 - k.kopf - 2.6, auge + 9)
        ..b = Offset(50 + k.kopf + 2.6, auge + 9)
        ..ha = const Hand(w: -0.12, f: [1, 0.8, 0.8, 0.8, 0.7], spreiz: 0.5, kneif: 1, d: 1)
        ..hb = const Hand(w: 0.12, f: [1, 0.8, 0.8, 0.8, 0.7], spreiz: 0.5, kneif: 1, d: -1)
        ..ea = raus
        ..eb = raus
        ..weg = Offset(4 * _s(t, 0.4), 0)
        ..kopf = 0.05 * _s(t, 0.4)
        ..miene = 'staunt';
    case Geste.kaemmen:
      final x = _auf(t % 0.9, 0.1, 0.7), hebt = _stoss(t % 0.9, 0.7, 0.2);
      h
        ..b = _von(Offset(57, k.oben - 3), Offset(50 + k.kopf + 7, auge + 2), x) + Offset(4 * hebt, -3 * hebt)
        ..hb = Hand.spitz.mit(w: -0.9 + 0.7 * x, d: -1, f: const [1, 0.8, 0.1, 0.05, 0.05])
        ..eb = raus
        ..kopf = -0.09
        ..miene = 'weg';
    case Geste.lesen:
      final um = _stoss(t, 1.35, 0.5);
      h
        ..a = Offset(39, brust + 4)
        ..b = Offset(61 - 22 * um, brust + 4 - 8 * um)
        ..ha = Hand.flach.mit(w: 0.32, d: -1)
        ..hb = Hand.flach.mit(w: -0.32 - 0.5 * um, d: 1)
        ..kopfweg = Offset(1.6 * _s(t, 0.9), 1.5)
        ..kopf = 0.03 * _s(t, 0.9)
        ..miene = 'runter';
    case Geste.telefon:
      h
        ..b = Offset(50 + k.kopf + 5, k.mund - 4)
        ..hb = const Hand(w: -0.35, f: [1, 0, 0, 0, 1], spreiz: 1.6, d: -1)
        ..eb = raus
        ..kopf = 0.1 + 0.03 * _s(t, 1.1)
        ..mund = math.max(0, 0.45 * _s(t, 3.1)) * (t % 1.4 < 0.9 ? 1 : 0)
        ..nick = 0.5 * _stoss(t % 1.4, 1, 0.3)
        ..a = Offset(24 + 3 * _s(t, 1.2), 66)
        ..ha = Hand.offen.mit(w: -0.3 + 0.2 * _s(t, 1.2))
        ..miene = 'froh';
    case Geste.giessen:
      final x = _auf(t, 0.3, 0.7), y = _s(t, 0.7);
      h
        ..b = Offset(72 + 7 * y, 60)
        ..hb = Hand.faust.mit(w: -0.4 - 0.7 * x, d: -1)
        ..eb = const Offset(0.95, 0.3)
        ..a = Offset(40, tisch - 14 * _auf(t, 1.0, 2.2))
        ..ha = Hand.spitz.mit(w: 0.1, f: const [0.2, 0.9, 0.4, 0.4, 0.3], kneif: 0)
        ..kopf = 0.05
        ..miene = 'runter';
    case Geste.schminken:
      h
        ..b = mund + Offset(11 + 3.4 * _s(t, 1.1), 6)
        ..hb = Hand.spitz.mit(w: -0.75, d: -1, f: const [1, 0.8, 0.2, 0.3, 0.6])
        ..eb = const Offset(0.9, 0.5)
        ..a = const Offset(17, 48)
        ..ha = Hand.flach.mit(w: 0.1, f: const [0.6, 1, 1, 1, 1])
        ..ea = const Offset(0.9, 0.5)
        ..mund = 0.25
        ..kopf = -0.06
        ..miene = 'weg';
    case Geste.wickeln:
      final w = t * 1.7 * 2 * math.pi;
      h
        ..a = Offset(43 + 4 * math.cos(w), brust - 4 + 6.5 * math.sin(w))
        ..b = Offset(57 - 4 * math.cos(w), brust - 4 - 6.5 * math.sin(w))
        ..ha = Hand.zeigt.mit(w: 1.45, d: 1)
        ..hb = Hand.zeigt.mit(w: -1.45, d: -1)
        ..ea = const Offset(0.9, 0.4)
        ..eb = const Offset(0.9, 0.4)
        ..miene = 'runter';
    case Geste.angeln:
      final holt = _auf(t, 0.1, 0.5) * (1 - _auf(t, 0.55, 0.75)), ruck = _auf(t, 2.1, 2.25), haende = _von(_von(Offset(60, brust + 4), const Offset(74, 52), holt), const Offset(66, 60), ruck);
      h
        ..a = haende + Offset(-5, 9 - 3 * holt)
        ..b = haende
        ..ha = Hand.faust.mit(w: 0.5)
        ..hb = Hand.faust.mit(w: 0.35 + 0.9 * holt - 0.7 * ruck, d: -1)
        ..weg = Offset(0, -3 * ruck)
        ..mund = 0.8 * ruck
        ..wischB = ruck
        ..miene = ruck > 0.5 ? 'staunt' : (t > 1 ? 'runter' : 'ruhig');
    case Geste.graben:
      final x = t % 1.6, sticht = _auf(x, 0.05, 0.4), wirft = _auf(x, 0.6, 0.95) * (1 - _auf(x, 1.3, 1.6));
      final p = _von(_von(Offset(56, brust - 8), Offset(52, brust + 10), sticht * (1 - _auf(x, 1.3, 1.6))), const Offset(80, 60), wirft);
      h
        ..a = p + Offset(-11 - 3 * wirft, 9 + 4 * wirft)
        ..b = p + const Offset(5, -4)
        ..ha = Hand.faust.mit(w: 0.9)
        ..hb = Hand.faust.mit(w: 0.3, d: -1)
        ..weg = Offset(0, 3 * sticht * (1 - wirft))
        ..kopf = 0.08 * wirft
        ..miene = 'runter';
    case Geste.schwitzen:
      final x = _auf(t, 0.35, 1.25);
      h
        ..b = _von(Offset(38, k.oben + 10), Offset(50 + k.kopf + 10, k.oben + 13), x)
        ..hb = Hand.flach.mit(w: -1.25 + 0.9 * x, d: 1)
        ..eb = raus
        ..hauch = _stoss(t, 1.4, 0.8)
        ..weg = Offset(0, 1.5 * _s(t, 0.8).abs())
        ..kopf = 0.05
        ..miene = t > 1.4 ? 'pustet' : 'traurig';
    case Geste.essen:
      final x = t % 1.3, beisst = _stoss(x, 0.1, 0.35), kaut = x > 0.4 ? 1.0 : 0.0;
      h
        ..a = _von(Offset(40, k.mund + 16), Offset(43, k.mund + 9), beisst)
        ..b = _von(Offset(62, k.mund + 16), Offset(59, k.mund + 9), beisst)
        ..ha = Hand.spitz.mit(w: 0.75, d: 1, f: const [1, 0.8, 0.7, 0.6, 0.5])
        ..hb = Hand.spitz.mit(w: -0.75, d: -1, f: const [1, 0.8, 0.7, 0.6, 0.5])
        ..mund = math.max(beisst, kaut * (0.12 + 0.14 * _s(t, 3.4)))
        ..nick = 0.5 * beisst
        ..miene = 'froh';
    case Geste.loeffeln:
      final x = 0.5 - 0.5 * math.cos((t % 1.3) / 1.3 * 2 * math.pi);
      h
        ..a = Offset(43, brust + 8)
        ..ha = Hand.offen.mit(w: 0.7, f: const [0.7, 0.55, 0.5, 0.45, 0.4], spreiz: 0.2)
        ..b = _von(Offset(58, brust + 2), mund + const Offset(10, 6), x)
        ..hb = Hand.spitz.mit(w: -1.5 + 0.7 * x, d: -1, f: const [1, 0.8, 0.2, 0.15, 0.1])
        ..eb = const Offset(0.9, 0.4)
        ..mund = _auf(x, 0.7, 1) * 0.8
        ..lid = x < 0.35 && t > 0.6 ? 1 : 0
        ..miene = 'froh';
    case Geste.zaehlen:
      h
        ..b = Offset(77 + 1.4 * _s(t, 3.4), 60)
        ..hb = Hand(w: -0.35, f: [1, 0.7 + 0.12 * _s(t, 3.4), 0.55 + 0.15 * _s(t, 3.4, 0.5), 0.15, 0.1], spreiz: 0, kneif: 0.85 + 0.15 * _s(t, 3.4), d: -1)
        ..eb = const Offset(0.9, 0.5)
        ..kopf = 0.05
        ..kopfweg = const Offset(1.5, 0)
        ..miene = 'schief';
    case Geste.uhr:
      final x = _stoss(t, 0.3, 0.26) + _stoss(t, 0.65, 0.26) + _stoss(t, 1.0, 0.26);
      h
        ..a = Offset(59, brust - 4)
        ..ha = Hand.faust.mit(w: 1.35, d: -1)
        ..ea = const Offset(0.4, 0.92)
        ..b = Offset(56, brust - 20 + 5 * x)
        ..hb = Hand.zeigt.mit(w: -2.5, d: 1)
        ..eb = const Offset(0.95, 0.1)
        ..kopf = 0.05 * _s(t, 1.4) * _auf(t, 1.3, 1.5)
        ..miene = 'boese';
    case Geste.singen:
      final laut = 0.55 + 0.45 * _s(t, 0.9);
      h
        ..b = mund + const Offset(6, 14)
        ..hb = Hand.faust.mit(w: -0.25, d: -1)
        ..a = Offset(14 - 5 * laut, 62 - 10 * laut)
        ..ha = Hand.offen.mit(w: -0.5)
        ..ea = raus
        ..mund = laut
        ..lid = laut > 0.6 ? 1 : 0
        ..kopf = 0.09 * _s(t, 0.45)
        ..nick = -0.6 * laut
        ..weg = Offset(2.4 * _s(t, 0.45), 0)
        ..miene = 'froh';
    case Geste.dunkel:
      h
        ..a = Offset(28 + 5 * _s(t, 0.7), 62 + 4 * _s(t, 0.7, 0.3))
        ..b = Offset(72 + 5 * _s(t, 0.7, 0.4), 60 + 4 * _s(t, 0.7, 0.8))
        ..ha = Hand.offen.mit(w: -0.1 + 0.15 * _s(t, 0.7), spreiz: 0.8)
        ..hb = Hand.offen.mit(w: 0.1 + 0.15 * _s(t, 0.7, 0.4), spreiz: 0.8, d: -1)
        ..ea = const Offset(0.8, 0.6)
        ..eb = const Offset(0.8, 0.6)
        ..lid = 1
        ..mund = 0.15
        ..kopfweg = Offset(1.5 * _s(t, 0.35), -1)
        ..miene = 'staunt';
    case Geste.verliebt:
      final x = _s(t, 1.2).abs();
      h
        ..a = Offset(43 - 2.6 * x, brust + 1 - 1.5 * x)
        ..b = Offset(57 + 2.6 * x, brust + 1 - 1.5 * x)
        ..ha = const Hand(w: 0.5, f: [1, 0.75, 0.72, 0.7, 0.66], spreiz: 0)
        ..hb = const Hand(w: -0.5, f: [1, 0.75, 0.72, 0.7, 0.66], spreiz: 0, d: -1)
        ..weg = Offset(0, -1.6 * x)
        ..kopf = 0.14
        ..lid = t % 1.6 < 0.7 ? 1 : 0
        ..miene = 'froh';
    case Geste.anstecken:
      final x = _auf(t, 0.4, 1.3), zeigt = _auf(t, 1.6, 1.9);
      h
        ..a = _von(Offset(40, brust + 1), const Offset(26, 58), zeigt)
        ..ha = Hand.offen.mit(w: 0.35 - 0.4 * zeigt, spreiz: 0.8)
        ..b = _von(_von(Offset(56, brust - 24), Offset(46, brust - 9), x), Offset(66, tisch), zeigt)
        ..hb = Hand.spitz.mit(w: -2.4, d: 1, f: const [1, 0.8, 0.2, 0.3, 0.5])
        ..eb = const Offset(0.95, 0.1)
        ..kopf = -0.06 * zeigt
        ..miene = zeigt > 0.5 ? 'weg' : 'runter';
    case Geste.naehen:
      final x = 0.5 - 0.5 * math.cos((t % 1.3) / 1.3 * 2 * math.pi);
      h
        ..a = Offset(40, brust + 6)
        ..ha = Hand.spitz.mit(w: 0.5, d: 1)
        ..b = _von(Offset(53, brust + 4), const Offset(88, 50), x)
        ..hb = Hand.spitz.mit(w: -1.1 + 1.0 * x, d: -1, f: const [1, 0.8, 0.2, 0.3, 0.6])
        ..eb = const Offset(0.95, 0.4)
        ..kopf = 0.05 * x
        ..miene = x > 0.6 ? 'hin' : 'runter';
    case Geste.denken:
      h
        ..b = Offset(55, k.kinn + 9)
        ..hb = Hand.zeigt.mit(w: -0.55, f: [0.9, 0.75 + 0.2 * _s(t, 1.6), 0, 0, 0], d: -1)
        ..eb = const Offset(0.8, 0.6)
        ..a = Offset(52, brust + 13)
        ..ha = Hand.flach.mit(w: 1.4)
        ..kopf = -0.1
        ..nick = 0.3 * _s(t, 0.7)
        ..miene = 'hoch';
    case Geste.ziehen:
      final x = _auf(t, 0.4, 1.4), setzt = _auf(t, 1.45, 1.6);
      h
        ..b = Offset(78 - 26 * x, brust + 8 - 16 * math.sin(x * math.pi) - (setzt > 0 ? 7 * _auf(t, 1.7, 2.0) : 0))
        ..hb = Hand.mische(Hand.spitz.mit(w: -2.7, d: 1, f: const [1, 0.8, 0.2, 0.3, 0.5]), Hand.offen.mit(w: -2.3, d: 1), _auf(t, 1.65, 1.8))
        ..eb = const Offset(0.95, 0.1)
        ..kopf = -0.07 * _auf(t, 1.8, 2.1)
        ..miene = t > 1.9 ? 'schief' : 'runter';
    case Geste.malen:
      h
        ..a = Offset(25, brust + 4)
        ..ha = Hand.flach.mit(w: 0.9, d: -1)
        ..b = Offset(84 + 2 * _s(t, 0.5), 58 - 14 * _s(t, 0.95))
        ..hb = Hand.spitz.mit(w: 0.1 - 0.35 * _s(t, 0.95, 0.2), d: -1, f: const [1, 0.8, 0.2, 0.2, 0.3])
        ..eb = const Offset(0.95, 0.4)
        ..kopf = 0.1 * _auf(t, 1.6, 1.9)
        ..kopfweg = Offset(-2.0 * _auf(t, 1.6, 1.9), 0)
        ..miene = 'hin';
    case Geste.saegen:
      final x = _s(t, 1.8);
      h
        ..a = Offset(34, brust + 10)
        ..ha = Hand.flach.mit(w: 1.1)
        ..b = Offset(68 + 9 * x, brust + 1 - 5 * x)
        ..hb = Hand.faust.mit(w: -1.1, d: -1)
        ..eb = const Offset(0.8, -0.3)
        ..weg = Offset(0.9 * x, 0)
        ..miene = 'runter';
    case Geste.knipsen:
      final klick = _stoss(t, 1.2, 0.22);
      h
        ..a = Offset(50 - k.kopf - 5, auge + 4)
        ..b = Offset(50 + k.kopf + 5, auge + 4 + 0.8 * klick)
        ..ha = const Hand(w: 0.15, f: [1, 0.85, 0.05, 0.05, 0.05], spreiz: 0, d: 1)
        ..hb = Hand(w: -0.15, f: [1, 0.85 - 0.5 * klick, 0.05, 0.05, 0.05], spreiz: 0, d: -1)
        ..ea = raus
        ..eb = raus
        ..lid = klick > 0.3 ? 1 : 0
        ..wischB = klick
        ..miene = t > 1.4 ? 'froh' : 'ruhig';
    case Geste.tippen:
      h
        ..a = Offset(39, brust + 11 + 1.6 * _s(t, 4.3))
        ..b = Offset(61, brust + 11 + 1.6 * _s(t, 4.3, 0.5))
        ..ha = Hand(w: 2.75, f: [0.6, 0.7 + 0.3 * _s(t, 4.3), 0.7 + 0.3 * _s(t, 4.3, 0.3), 0.7 + 0.3 * _s(t, 4.3, 0.6), 0.6], spreiz: 0.4, d: -1)
        ..hb = Hand(w: -2.75, f: [0.6, 0.7 + 0.3 * _s(t, 3.7), 0.7 + 0.3 * _s(t, 3.7, 0.3), 0.7 + 0.3 * _s(t, 3.7, 0.6), 0.6], spreiz: 0.4)
        ..ea = const Offset(1, 0)
        ..eb = const Offset(1, 0)
        ..kopfweg = Offset(1.2 * _s(t, 0.8), 1)
        ..miene = 'runter';
    case Geste.anreissen:
      final x = _auf(t % 1.0, 0.15, 0.4), brennt = t > 2.0;
      h
        ..a = Offset(40, brust + 4)
        ..ha = Hand.offen.mit(w: 0.9, f: const [0.7, 0.45, 0.4, 0.35, 0.3], spreiz: 0.1)
        ..b = brennt ? Offset(66, k.kinn + 6) : _von(Offset(46, brust - 6), Offset(72, brust - 16), x)
        ..hb = Hand.spitz.mit(w: brennt ? -0.1 : -1.0 + 0.4 * x, d: -1, f: const [1, 0.8, 0.1, 0.05, 0.05])
        ..eb = const Offset(0.9, 0.5)
        ..wischB = brennt ? 0 : _stoss(t % 1.0, 0.2, 0.3)
        ..miene = brennt ? 'staunt' : 'runter';
    case Geste.klavier:
      // Beide Hände wandern über eine Tastatur, die nicht da ist. Beim lauten Ton geht der Kopf nach hinten.
      final x = _s(t, 0.38), laut = _stoss(t % 2.6, 1.9, 0.6);
      h
        ..a = Offset(34 + 8 * x, brust + 14 + 2.4 * _s(t, 3.8).abs())
        ..b = Offset(66 + 8 * x, brust + 14 + 2.4 * _s(t, 3.8, 0.25).abs())
        ..ha = Hand(w: 2.95, f: [0.8, 0.7 + 0.3 * _s(t, 3.8), 0.7 + 0.3 * _s(t, 3.8, 0.35), 0.7 + 0.3 * _s(t, 3.8, 0.7), 0.8], spreiz: 0.9, d: -1)
        ..hb = Hand(w: -2.95, f: [0.8, 0.7 + 0.3 * _s(t, 3.3), 0.7 + 0.3 * _s(t, 3.3, 0.35), 0.7 + 0.3 * _s(t, 3.3, 0.7), 0.8], spreiz: 0.9)
        ..ea = const Offset(1, 0.1)
        ..eb = const Offset(1, 0.1)
        ..kopf = 0.05 * x
        ..kopfweg = Offset(3 * x, -2.4 * laut)
        ..lid = laut > 0.3 ? 1 : 0
        ..miene = 'froh';
    case Geste.daumen:
      // Zwei Daumen auf etwas ganz Kleinem, die Nase dicht davor.
      h
        ..a = Offset(45, brust + 7 + 0.5 * _s(t, 5.1))
        ..b = Offset(55, brust + 7 + 0.5 * _s(t, 5.1, 0.5))
        ..ha = Hand(w: 0.35, f: [0.55 + 0.45 * _s(t, 5.1), 0.1, 0.05, 0.05, 0.1], spreiz: 0)
        ..hb = Hand(w: -0.35, f: [0.55 + 0.45 * _s(t, 5.1, 0.5), 0.1, 0.05, 0.05, 0.1], spreiz: 0, d: -1)
        ..ea = const Offset(0.8, 0.6)
        ..eb = const Offset(0.8, 0.6)
        ..kopfweg = Offset(0.6 * _s(t, 0.4), 2.6)
        ..miene = t > 1.9 ? 'froh' : 'runter';
    case Geste.mischen:
      // Karten fliegen von einer Hand in die andere, dann wird eine angeboten.
      final bietet = _auf(t, 1.7, 2.0), x = _s(t, 2.6) * (1 - bietet);
      h
        ..a = Offset(41 + 3 * x, brust + 10 - 2 * x)
        ..b = _von(Offset(59 - 3 * x, brust + 6 + 2 * x), Offset(74, brust - 6), bietet)
        ..ha = Hand.offen.mit(w: 1.1, f: const [0.9, 0.5, 0.45, 0.4, 0.4], spreiz: 0.1)
        ..hb = Hand.mische(Hand.offen.mit(w: -1.1, f: const [0.9, 0.5, 0.45, 0.4, 0.4], spreiz: 0.1, d: -1), Hand.spitz.mit(w: 0.1, d: -1, f: const [1, 0.9, 0.1, 0.05, 0.05]), bietet)
        ..ea = const Offset(1, 0.4)
        ..eb = const Offset(1, 0.4)
        ..wischB = 0.7 * x.abs()
        ..miene = bietet > 0.5 ? 'froh' : 'runter';
    case Geste.heben:
      // Etwas mit beiden Händen nach oben schieben und ihm nachsehen.
      final x = _auf(t, 0.2, 1.0) - _auf(t, 2.0, 2.5);
      h
        ..a = _von(Offset(36, brust + 12), const Offset(30, 18), x)
        ..b = _von(Offset(64, brust + 12), const Offset(70, 18), x)
        ..ha = Hand.flach.mit(w: 0.9 - 0.7 * x)
        ..hb = Hand.flach.mit(w: -0.9 + 0.7 * x, d: -1)
        ..ea = const Offset(1, 0.3)
        ..eb = const Offset(1, 0.3)
        ..weg = Offset(0, 1.6 * _stoss(t, 0, 0.3) - 1.2 * x)
        ..miene = x > 0.5 ? 'hoch' : 'ruhig';
  }
  return h;
}

/// Schaut sich die Karte an, die vor ihm liegt.
Haltung schaut(Mime m, double t) => ruhe(m, t)
  ..lid = 0
  ..kopfweg = Offset(0, 2.6 * _auf(t, 0, 0.3))
  ..nick = 0.7 * _auf(t, 0, 0.3)
  ..miene = 'runter';

/// Nein: Kopfschütteln und ein Finger, der mitschüttelt.
Haltung nein(Mime m, double t) {
  final x = _s(t, 2.4);
  return ruhe(m, t)
    ..lid = 0
    ..kopfweg = Offset(3.4 * x, 0)
    ..kopf = 0.05 * x
    ..b = Offset(80 - 3.5 * x, 58)
    ..hb = Hand.zeigt.mit(w: -0.3 * x, d: -1)
    ..eb = const Offset(0.9, 0.5)
    ..miene = 'schief';
}

/// Fast: Eine flache Hand wackelt.
Haltung beinahe(Mime m, double t) {
  final x = _s(t, 1.7);
  return ruhe(m, t)
    ..lid = 0
    ..kopf = 0.09 * x
    ..b = const Offset(78, 62)
    ..hb = Hand.offen.mit(w: -1.35 + 0.34 * x, d: -1, spreiz: 0.6)
    ..eb = const Offset(0.9, 0.5)
    ..miene = 'schief';
}

/// Ja! Beide Hände in der Luft, und der Kopf nickt, dass alles wackelt.
Haltung jubel(Mime m, double t) {
  final x = _s(t, 2.5), da = _auf(t, 0, 0.2);
  return ruhe(m, t)
    ..lid = x > 0.3 ? 1 : 0
    ..a = Offset(18, 50 - 3 * x.abs())
    ..b = Offset(82, 50 - 3 * x.abs())
    ..ha = Hand.offen.mit(w: -0.25 + 0.15 * x, spreiz: 0.8)
    ..hb = Hand.offen.mit(w: 0.25 - 0.15 * x, spreiz: 0.8, d: -1)
    ..ea = const Offset(0.95, 0.3)
    ..eb = const Offset(0.95, 0.3)
    ..weg = Offset(0, -2.6 * x.abs())
    ..nick = 1.6 * x * da
    ..mund = 0.7
    ..wischA = 0.8
    ..wischB = 0.8
    ..miene = 'froh';
}
