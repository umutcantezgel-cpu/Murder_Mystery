import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart' show rastere;
import 'bild/zaehlraum.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'takt_spiel.dart';
import 'zustand.dart';

/// Kurz vor Mitternacht zählen alle rückwärts, nur nicht zusammen ([TaktSpiel]).
/// Man klopft im Takt der Uhr auf den Tisch, und einer nach dem anderen hört darauf.
class TaktGeben extends StatefulWidget {
  const TaktGeben({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<TaktGeben> createState() => _TaktGebenState();
}

class _TaktGebenState extends HandgriffZustand<TaktGeben> {
  late final _spiel = TaktSpiel(widget.szene);
  Zaehlplan? _plan;
  ui.Image? _raum;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  @override
  void initState() {
    super.initState();
    // Die Musik tritt zurück, sonst hört man die Uhr nicht.
    Klang.instanz.musikWeichen(0.15, const Duration(milliseconds: 700));
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1500));
    _raum?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Zaehlplan(flaeche, frei), d = math.min(dichte, 2.0);
    _zeiger = p.glocke;
    _raum?.dispose();
    _raum = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Zaehlraum.raum(c, flaeche, p);
    });
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    if (_spiel.geschafft) return;
    final l = L.of(context), frueh = _spiel.naht > 0.5, war = _spiel.klopfe();
    Klang.instanz.spiele('stock', laut: war == true ? 0.8 : 0.5, tonhoehe: war == false ? 0.8 : 1, spuerbar: false);
    if (war == true) {
      Haptics.medium();
      zeigeEffekt(_plan!.glocke, funkeln: _spiel.warGenau);
    } else if (war == false) {
      Haptics.selection();
      melde(frueh ? l.handgriff_takt_frueh : l.handgriff_takt_spaet);
    }
    lebe();
  }

  @override
  void bewege(Offset p) => _zeiger = p;

  @override
  void lasse(Offset p, {required bool kurz}) {}

  @override
  bool taste(KeyEvent e) => false;

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig;
    for (final (was, i) in _spiel.schritt(dt)) {
      switch (was) {
        case Taktereignis.tick:
          Klang.instanz.spiele('ticken', laut: 0.9, tonhoehe: 1, streuung: 0, spuerbar: false);
        case Taktereignis.ruf:
          final z = _spiel.zaehler[i!];
          // Bis es Stimmen dafür gibt, hört man, woher es kommt.
          Klang.instanz.taste(z.dabei ? 76 : 70 + i, art: 'spieluhr', laut: z.dabei ? 0.32 : 0.14, lage: ((_plan!.platz(z.bild).center.dx / flaeche.width) * 2 - 1) * 0.8);
        case Taktereignis.genau:
          Klang.instanz.spiele('stock', laut: 0.8);
          zeigeEffekt(_plan!.glocke, funkeln: true);
        case Taktereignis.dabei:
          final z = _spiel.zaehler[i!];
          if (z.text.isNotEmpty) melde(z.text);
          setState(() {});
        case Taktereignis.raus:
          final z = _spiel.zaehler[i!];
          if (z.raus.isNotEmpty) melde(z.raus);
          setState(() {});
        case Taktereignis.geschafft:
          Haptics.heavy();
          setState(() {});
        case Taktereignis.daneben:
      }
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    _spiel.tipp();
    melde(L.of(context).handgriff_takt_tipp);
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: l.handgriff_takt_stand(_spiel.dabei, _spiel.zaehler.length),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_takt_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('takt-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('takt-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _TaktGebenState z;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, m = p.m, t = z.zeit.value;
    c
      ..drawImageRect(z._raum!, Rect.fromLTWH(0, 0, z._raum!.width.toDouble(), z._raum!.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    // Der Zeiger will weiter und fällt zurück, solange nicht alle dasselbe rufen.
    final sek = 60.0 - spiel.zahl, ruck = spiel.naht < 0.3 ? math.sin(spiel.naht / 0.3 * math.pi) * (spiel.zeit < 0 ? 0 : 0.055) : 0.0;
    Zaehlraum.uhrzeiger(c, p, sek, ruck);
    for (final g in spiel.zaehler) {
      final r = p.platz(g.bild), ruf = math.exp(-g.seit * 4.5);
      switch (g.bild) {
        case 'tuer':
          Zaehlraum.leute(c, r, m, ruf, g.dabei);
        case 'fenster':
          Zaehlraum.stadt(c, r, m, t, ruf, g.dabei);
        default:
          Zaehlraum.stoff(c, r, m, t, ruf, g.dabei);
      }
    }
    final sprung = spiel.seitKlopfen < 0.32 ? math.sin(spiel.seitKlopfen / 0.32 * math.pi) : 0.0;
    Zaehlraum.gedeck(c, p, sprung);
    if (!spiel.geschafft) _ring(c, p, m);
    for (final g in spiel.zaehler) {
      final r = p.platz(g.bild);
      Zaehlraum.zahl(c, Offset(r.center.dx, r.top + (g.bild == 'lautsprecher' ? -2.5 : 5) * m), m, g.zahl, g.seit, dabei: g.dabei, saat: g.nr);
    }
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  /// Ein Ring läuft auf die Glocke zu und ist genau auf dem Schlag bei ihr.
  void _ring(Canvas c, Zaehlplan p, double m) {
    final spiel = z._spiel, n = spiel.naht, o = p.glocke;
    if (spiel.zeit < -1) return;
    Paint q(double b, Color f) => Paint()..style = PaintingStyle.stroke..strokeWidth = b * m..color = f;
    final r = Rect.fromCenter(center: o, width: 15 * m, height: 10 * m), puls = spiel.puls;
    c.drawOval(r.inflate(puls * 0.8 * m), q(0.4 + 0.7 * puls, Color.fromRGBO(255, 226, 160, 0.45 + 0.55 * puls)));
    if (n > 0.4) {
      final k = (n - 0.4) / 0.6;
      c.drawOval(r.inflate(9 * m * (1 - k)), q(0.5, Color.fromRGBO(255, 244, 214, 0.85 * k)));
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
