import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/buecherwand.dart';
import 'bild/stift.dart' show rastere;
import 'buecherwand_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Auf einer Leiter mit Laterne an einer Bücherwand entlangfahren, bis man das richtige Buch hat ([WandSpiel]).
class Buecherwand extends StatefulWidget {
  const Buecherwand({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Buecherwand> createState() => _BuecherwandState();
}

class _BuecherwandState extends HandgriffZustand<Buecherwand> {
  late final _spiel = WandSpiel(widget.szene);

  /// Für Tests.
  WandSpiel get spiel => _spiel;
  Buecherplan get plan => _plan!;
  Offset get kamera => _kam;

  Buecherplan? _plan;
  Size? _groesse;
  ui.Image? _wand, _leiter;
  double _fein = 1;

  Offset _zeiger = Offset.zero, _kam = Offset.zero, _griff = Offset.zero, _stand = Offset.zero;
  bool _begonnen = false, _bewegt = false, _ende = false;

  /// Das Buch, das klemmt, wenn man es gerade in der Hand hat.
  Band? _amBuch;
  double _raus = 0, _auf = 0;

  /// Einheiten der Wand, für die das Bild gemalt ist.
  Rect get _bildfeld => Rect.fromLTRB(-8, -10, _spiel.breite + 8, _spiel.hoehe + 9);

  @override
  void dispose() {
    _wand?.dispose();
    _leiter?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _wand?.dispose();
    _leiter?.dispose();
    final s = _spiel, p = _plan = Buecherplan(frei, flaeche, s), r = _bildfeld;
    // Nicht mehr Punkte, als eine Grafikkarte in einem Stück nimmt.
    _fein = math.min(einheit * p.k * math.min(dichte, 2.4), math.min(4000 / math.max(r.width, r.height), math.sqrt(9e6 / (r.width * r.height))));
    _wand = rastere(r.size * _fein, (c) {
      c
        ..scale(_fein)
        ..translate(-r.left, -r.top);
      Wandmaler.wand(c, s);
      for (var f = 0; f < s.felder.length; f++) {
        Wandmaler.schild(c, s, f);
      }
    });
    _leiter = rastere(Size(12, s.hoehe + 6) * _fein, (c) {
      c
        ..scale(_fein)
        ..translate(6, 2.5);
      Wandmaler.leiter(c, s.hoehe);
    });
    _kam = p.kamera(s.x, s.y);
    if (!_begonnen) _zeiger = p.flaeche(Offset(s.x, s.y), _kam);
  }

  Offset _anDerWand(Offset p) => _plan!.wand(p, _kam);

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    _griff = p;
    _stand = Offset(_spiel.x, _spiel.y);
    _bewegt = false;
    final b = _spiel.bei(_anDerWand(p));
    _amBuch = b != null && b == _spiel.ziel && _spiel.zuege > 0 && _spiel.nah(_spiel.ort(b)) ? b : null;
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt || !gezogen || _amBuch != null || _spiel.geschafft) return;
    lebe();
    if (!_bewegt) {
      _bewegt = true;
      _stand = Offset(_spiel.x, _spiel.y);
      _griff = p;
    }
    // Man schiebt die Leiter dorthin, wohin der Finger geht.
    _spiel.gehe(_stand + (p - _griff) / _plan!.k * 1.5);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final b = _amBuch;
    _amBuch = null;
    if (b != null) {
      if (kurz || (p - _griff).distance > 3 * _plan!.e) _hoere(_spiel.zieh(b));
      return;
    }
    if (_bewegt || _spiel.geschafft) return;
    final q = _anDerWand(p), band = _spiel.bei(q);
    if (band != null) {
      _hoere(_spiel.zieh(band));
    } else {
      _spiel.gehe(q);
    }
    setState(() {});
  }

  @override
  void verwerfe() => _amBuch = null;

  void _hoere(Wandding? was) {
    if (was == null) return;
    final k = Klang.instanz, szene = widget.szene, l = L.of(context), s = _spiel;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    switch (was) {
      case Wandding.rollt:
        klinge('hand_rad', 0.3, 0.8);
        return;
      case Wandding.sprosse:
        klinge('schritt_holz', 0.35, 1.1);
        return;
      case Wandding.raus:
        Haptics.selection();
        klinge('hand_buecher', 0.5, 1.05);
        final b = s.raus!;
        _raus = 0;
        melde(
          b.titel.isEmpty
              ? switch ((b.links * 10).round() % 3) {
                  0 => l.handgriff_buecherwand_leer_a,
                  1 => l.handgriff_buecherwand_leer_b,
                  _ => l.handgriff_buecherwand_leer_c,
                }
              : (b.text.isEmpty ? l.handgriff_buecherwand_titel(b.titel) : '${l.handgriff_buecherwand_titel(b.titel)} ${b.text}'),
        );
      case Wandding.rein:
        klinge('hand_buecher', 0.3, 0.9);
        melde(null);
      case Wandding.klemmt:
        Haptics.medium();
        klinge('diele', 0.35, 1.2);
        melde(szene.text('klemmt', l.handgriff_buecherwand_klemmt));
      case Wandding.gefunden:
        Haptics.medium();
        klinge('hand_buecher', 0.6);
        k.taste(67 + 2 * (s.dran < 0 ? 0 : s.dran), art: 'klavier', laut: 0.4, nach: const Duration(milliseconds: 160));
        _raus = 0;
        zeigeEffekt(_plan!.flaeche(s.ort(s.raus!), _kam), funkeln: true);
        melde(szene.text('gefunden', l.handgriff_buecherwand_titel(s.raus!.titel)));
      case Wandding.alle:
        Haptics.medium();
        klinge('hand_buecher', 0.7, 0.9);
        k.spiele('hand_blatt', laut: 0.6, nach: const Duration(milliseconds: 700), spuerbar: false);
        k.spiele('erfolg', laut: 0.35, nach: const Duration(milliseconds: 1500), spuerbar: false);
        _raus = 0;
        melde(szene.text('ganz', l.handgriff_buecherwand_ganz));
        ruheTasten();
      case Wandding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final was = _spiel.tipp();
    if (was == null) {
      melde(_spiel.hilfe == 1 ? L.of(context).handgriff_buecherwand_tipp : L.of(context).handgriff_buecherwand_staub);
    } else {
      _hoere(was);
    }
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    final p = _plan, s = _spiel;
    if (p == null) return true;
    final zu = s.fertig;
    s.schritt(dt, _hoere);
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    // Die Kamera kommt der Leiter nach.
    final ziel = p.kamera(s.x, s.y);
    _kam = Offset(hin(_kam.dx, ziel.dx, 7), hin(_kam.dy, ziel.dy, 7));
    _raus = hin(_raus, s.raus == null ? 0 : 1, 12);
    if (s.geschafft && s.seit > 0.35) _auf = hin(_auf, 1, 5);
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, fragen = widget.szene.worte('fragen');
    final zeile = s.geschafft ? '' : (_begonnen ? (s.tipps == 0 && meldung == null && s.raus == null ? l.handgriff_buecherwand_los : '') : widget.szene.text('anfang', l.handgriff_buecherwand_los));
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: fragen.isEmpty ? widget.szene.text('auftrag', l.handgriff_buecherwand_auftrag) : fragen[(s.dran < 0 ? s.ziele.length - 1 : s.dran).clamp(0, fragen.length - 1)],
      stand: s.geschafft || s.ziele.length == 1 ? null : '${s.dran} / ${s.ziele.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Buecherplan.teil(g),
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('buecherwand-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('buecherwand-flaeche'), maler: () => _Maler(this), onRad: (d) => _spiel.gehe(Offset(_spiel.zielX, _spiel.zielY + d * 0.08))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _BuecherwandState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, bild = z._wand!, feld = z._bildfeld, glatt = Paint()..filterQuality = FilterQuality.medium;
    Rect aus(Rect r) => Rect.fromLTWH((r.left - feld.left) * z._fein, (r.top - feld.top) * z._fein, r.width * z._fein, r.height * z._fein);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFF140D09))
      ..scale(z.einheit)
      ..save()
      ..translate(p.mitte.dx, p.mitte.dy)
      ..scale(p.k)
      ..translate(-z._kam.dx, -z._kam.dy);
    // Nur der Ausschnitt, den man sieht.
    final sicht = Rect.fromPoints(p.wand(Offset.zero, z._kam), p.wand(Offset(p.g.width, p.g.height), z._kam)), da = sicht.intersect(feld);
    c.drawImageRect(bild, aus(da), da, glatt);
    if (s.hilfe >= 1 && s.ziel != null) Wandmaler.schild(c, s, s.ziel!.feld, hell: 0.6 + 0.4 * math.sin(t * 4));

    final klemmt = s.zuege > 0 ? s.ziel : null, heraus = klemmt ?? s.raus;
    if (heraus case final b?) {
      final r = Rect.fromLTWH(b.links, WandSpiel.brett(b.reihe) + 0.35 - b.hoehe, b.breite, b.hoehe);
      // Wo es stand, ist jetzt eine Lücke. Das klemmende kommt mit jedem Ruck ein Stück.
      final v = klemmt != null ? 0.3 * s.zuege + (s.seitRaus < 0.4 ? 0.1 * math.sin(s.seitRaus * 50) : 0) : z._raus, m = 1 + 0.2 * v;
      if (klemmt == null) c.drawRect(r.deflate(0.05), Paint()..color = const Color(0xF00B0705));
      if (!s.geschafft || z._auf < 0.05) {
        final n = Rect.fromCenter(center: r.center + Offset(0, 1.6 * v), width: r.width * m, height: r.height * m);
        c
          ..drawRect(
            n.shift(const Offset(0.8, 1.2)),
            Paint()
              ..color = Color.fromRGBO(4, 2, 1, 0.7 * v.clamp(0, 1))
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9),
          )
          ..drawImageRect(bild, aus(r), n, glatt);
      }
    }
    final lang = s.hoehe + 6;
    c.drawImageRect(z._leiter!, Rect.fromLTWH(0, 0, z._leiter!.width.toDouble(), z._leiter!.height.toDouble()), Rect.fromLTWH(s.x - 6, -2.5, 12, lang), glatt);
    Wandmaler.laterne(c, Offset(s.x, s.y), t);
    final licht = Offset(s.x + 3, s.y + 1.5);
    Wandmaler.dunkelheit(c, sicht.inflate(2), licht, 38, t);
    // Die Schilder schimmern auch im Dunkeln noch ein wenig.
    for (var f = 0; f < s.felder.length; f++) {
      final r = Rect.fromCenter(center: Offset((f + 0.5) * WandSpiel.feldBreite, -2.9), width: 17.6, height: 3.6);
      if (s.felder[f].isNotEmpty && r.overlaps(sicht)) c.drawImageRect(bild, aus(r), r, Paint()..filterQuality = FilterQuality.medium..color = const Color(0x73FFFFFF));
    }
    // Staub tanzt im Licht.
    for (var i = 0; i < 16; i++) {
      final w = i * 2.4, o = licht + Offset(math.sin(t * 0.21 + w * 1.7) * (6 + i % 5 * 3), math.cos(t * 0.17 + w) * (5 + i % 4 * 3.4) - (t * 0.6 + i) % 3);
      c.drawCircle(o, 0.12 + 0.05 * (i % 3), Paint()..color = Color.fromRGBO(255, 226, 170, 0.32 + 0.2 * math.sin(t + w)));
    }
    if (!s.geschafft) {
      if (s.hilfe >= 2 && s.ziel != null && s.steht || s.zuege > 0) maleTippRing(c, s.ort(s.ziel!), t, r: 6);
      if (!z._begonnen) maleTippRing(c, Offset(s.x, s.y), t, r: 7);
    }
    c.restore();
    if (z._auf > 0.05) {
      // Das Buch schlägt auf, und etwas segelt heraus.
      final e = p.e, o = Offset(p.g.width / 2, p.sicht.center.dy - 5 * e), a = z._auf;
      c
        ..drawRect(Offset.zero & p.g, Paint()..color = Color.fromRGBO(8, 4, 3, 0.45 * a))
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(e * (0.5 + (p.hoch ? 1.05 : 0.75) * a));
      Wandmaler.aufgeschlagen(c, a, s.raus?.farbe ?? 0, bild: s.raus?.bild ?? '', lesezeichen: z.widget.szene.ja('streifen'));
      c.restore();
      final f = ((s.seit - 0.9) / 2.1).clamp(0.0, 1.0);
      if (f > 0 && z.widget.szene.ja('streifen')) {
        c
          ..save()
          ..scale(e);
        final x = o.dx / e + math.sin(f * 11) * 9 * (1 - 0.6 * f), y = o.dy / e + 6 + (p.g.height * (p.hoch ? 0.765 : 0.8) / e - o.dy / e - 7) * Curves.easeIn.transform(f) * 0.96;
        c
          ..translate(x, y)
          ..scale(1.35);
        Wandmaler.streifen(c, Offset.zero, math.sin(f * 11 + 1) * 0.5 * (1 - f) + 0.08, f == 1 ? 1 : math.cos(f * 14));
        c.restore();
      }
    }
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
