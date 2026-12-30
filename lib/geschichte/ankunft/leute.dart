import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';

/// Wer in der großen Geschichte dabei ist, von der Seite. Farben wie auf den Karten der Kapitel
/// (`content/ermittlung/orte/*/figuren.json`).
class Mensch {
  Mensch(String mantel, String haut, String haar, {String kopf = 'none', String? tuch, bool kleid = false, this.breit = 1, this.hoch = 1, bool schal = false})
    : _f = Fussgaenger(LookDef(coat: mantel, skin: haut, hair: haar, hat: kopf, headColor: tuch, outfit: kleid ? 'dress' : 'suit'), karton: false, schal: schal);

  final Fussgaenger _f;
  final double breit, hoch;

  /// Steht mit den Füßen in [o] und schaut nach rechts, mit [links] nach links. Alles Weitere wie [Fussgaenger.male].
  void male(
    Canvas c,
    Offset o, {
    required double zeit,
    bool links = false,
    double weg = 0,
    double tempo = 0,
    double licht = 1,
    double nickt = 0,
    double beugt = 0,
    bool augenZu = false,
    bool schatten = true,
    Offset? hand,
    Offset? andere,
    void Function(Canvas c)? inDerHand,
    void Function(Canvas c)? inDerAnderen,
    void Function(Canvas c)? amKopf,
    void Function(Canvas c)? hutDafuer,
  }) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -breit : breit, hoch);
    _f.male(
      c,
      weg: weg / breit,
      tempo: tempo,
      licht: licht,
      zeit: zeit + breit * 7 + hoch * 13,
      nickt: nickt,
      beugt: beugt,
      augenZu: augenZu,
      schatten: schatten,
      hand: hand,
      andere: andere,
      inDerHand: inDerHand,
      inDerAnderen: inDerAnderen,
      amKopf: amKopf,
      hutDafuer: hutDafuer,
    );
    c.restore();
  }

  /// Sitzt, der Boden liegt in [o]. Alles Weitere wie [Fussgaenger.sitze].
  void sitze(
    Canvas c,
    Offset o, {
    required double zeit,
    bool links = false,
    double licht = 1,
    double sitz = 6.4,
    double wippt = 0,
    double nickt = 0,
    double beugt = 0,
    bool augenZu = false,
    Offset hand = const Offset(5.2, -13.4),
    Offset andere = const Offset(4.4, -13.2),
    void Function(Canvas c)? inDerHand,
    void Function(Canvas c)? inDerAnderen,
    void Function(Canvas c)? amKopf,
  }) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -breit : breit, hoch);
    _f.sitze(c, licht: licht, zeit: zeit + breit * 7 + hoch * 13, sitz: sitz / hoch, wippt: wippt, nickt: nickt, beugt: beugt, augenZu: augenZu, hand: hand, andere: andere, inDerHand: inDerHand, inDerAnderen: inDerAnderen, amKopf: amKopf);
    c.restore();
  }
}

abstract final class Leute {
  static final marlies = Mensch('#8EC3DC', '#f2d2bd', '#e9e4dc', kopf: 'bun', kleid: true, breit: 0.9, hoch: 0.88);
  static final fatma = Mensch('#6B1D2F', '#e6be9e', '#2b1d14', kopf: 'kopftuch', tuch: '#9A8C98', kleid: true, breit: 0.96, hoch: 0.98);
  static final can = Mensch('#F5C400', '#d9a983', '#191412', breit: 0.96, hoch: 1.02);
  static final merle = Mensch('#1F5A3A', '#efd0b4', '#8a6a45', hoch: 0.98);
  static final walter = Mensch('#3E7352', '#eac3a6', '#9d9a94', kopf: 'beret');
  static final enzo = Mensch('#2F6DA3', '#cf9a6c', '#ece8e1', breit: 0.95, hoch: 0.96);
  static final kubin = Mensch('#5A6470', '#e6bf9d', '#8d8a86', kopf: 'cap', breit: 1.14, hoch: 0.98);
  static final milo = Mensch('#C8782E', '#efc9a6', '#5e3c23', breit: 0.8, hoch: 0.74);
  static final hedda = Mensch('#D09A2C', '#ecd0ba', '#f1ede6', kopf: 'bun', kleid: true, breit: 0.92, hoch: 0.92);
  static final marcy = Mensch('#A8483A', '#f1c9a5', '#cfc6ba');
  static final nachtweih = Mensch('#3F6C8F', '#e9c6a8', '#8f8a86', kopf: 'cap', breit: 1.14);
  static final tamme = Mensch('#C9A227', '#e8c4a0', '#c9a15a', kopf: 'cap', hoch: 1.09);
}

/// Die Schirmmütze der Bahn und die von Milo: Mitte des Kopfs im Nullpunkt.
void schirmmuetze(Canvas c, Color f, {double winkel = 0, Offset schub = Offset.zero, bool bahn = false}) {
  c
    ..save()
    ..translate(schub.dx, schub.dy - 1.2)
    ..rotate(winkel)
    ..drawPath(Path()..moveTo(-3.2, 0)..quadraticBezierTo(-3.6, -3.4, 0, -3.3)..quadraticBezierTo(3.4, -3.2, 3, 0)..close(), Paint()..color = f)
    ..drawPath(Path()..moveTo(1.6, -0.5)..lineTo(5, 0.1)..lineTo(4.8, 0.7)..lineTo(1.2, 0.4)..close(), Paint()..color = mische(f, Colors.black, bahn ? 0.6 : 0.3))
    ..drawRect(const Rect.fromLTRB(-3.2, -0.8, 3, 0.2), Paint()..color = bahn ? const Color(0xFFB2333C) : mische(f, Colors.black, 0.2));
  if (bahn) c.drawCircle(const Offset(1.6, -1.9), 0.5, Paint()..color = const Color(0xFFD7AE5C));
  c.restore();
}
