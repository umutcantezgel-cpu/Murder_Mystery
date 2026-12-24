import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bild/stift.dart' show rastere;
import 'bild/studio.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';
import 'zwinkern_spiel.dart';

/// Im Ohrensessel die Leiche spielen, mit offenen Augen ([ZwinkerSpiel]). Man sieht durch die eigenen Lider.
class Zwinkern extends StatefulWidget {
  const Zwinkern({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Zwinkern> createState() => _ZwinkernState();
}

class _ZwinkernState extends HandgriffZustand<Zwinkern> {
  late final _spiel = ZwinkerSpiel(widget.szene);

  /// Für Tests.
  ZwinkerSpiel get spiel => _spiel;
  late final _leute = [for (final id in widget.szene['leute'] as List? ?? const []) '$id'];
  Studioplan? _plan;
  ui.Image? _raum, _vorn;

  /// Je Person zwei Bilder: gespannt und lachend.
  final _koepfe = <(int, bool), ui.Image>{};
  Size? _groesse;
  double _dichte = 2;
  Offset _zeiger = Offset.zero;
  bool _ende = false;
  int _schnitte = 0, _spuert = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _raum?.dispose();
    _vorn?.dispose();
    for (final b in _koepfe.values) {
      b.dispose();
    }
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Studioplan(frei, flaeche), d = _dichte = math.min(dichte, 2.0);
    _zeiger = p.kamera;
    _raum?.dispose();
    _vorn?.dispose();
    for (final b in _koepfe.values) {
      b.dispose();
    }
    _koepfe.clear();
    _raum = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Studio.raum(c, flaeche, p);
    });
    _vorn = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Studio.vorn(c, flaeche, p);
    });
  }

  /// Wer zusieht, unten im Dunkeln verschwindend. Solange es ernst ist, sehen alle zu dir.
  ui.Image _bild(int i, bool lacht) => _koepfe[(i, lacht)] ??= () {
    final px = _plan!.kopf * einheit * _dichte, r = Offset.zero & Size.square(px);
    final m = lacht ? const Miene(hoch: 1, aussen: 0.3, weite: 0.7, unterlid: 0.7, winkel: 1.2, breite: 1.2, offen: 0.5, roete: 0.7) : Miene(hoch: i.isEven ? 0.5 : 0.1, weite: 1.12, winkel: 0.1, schmal: 0.2, blick: const Offset(0.4, 0.2));
    return rastere(r.size, (c) {
      PortraitPainter(look: widget.leute?.call(_leute[i])?.look ?? const LookDef(), background: false, fein: true, miene: m).paint(c, r.size);
      c
        ..drawRect(r, Paint()..blendMode = BlendMode.srcATop..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x24182030), Color(0x80101420)]).createShader(r))
        ..drawRect(r, Paint()..blendMode = BlendMode.dstIn..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)], stops: [0, 0.72, 1]).createShader(r));
    });
  }();

  void _blinzle() {
    _melde(_spiel.blinzle());
    lebe();
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _blinzle();
  }

  @override
  void bewege(Offset p) => _zeiger = p;

  @override
  void lasse(Offset p, {required bool kurz}) {}

  void _melde(List<Zwinkerereignis> alles) {
    final l = L.of(context), k = Klang.instanz;
    for (final was in alles) {
      switch (was) {
        case Zwinkerereignis.geblinzelt:
          Haptics.selection();
          setState(() {});
        case Zwinkerereignis.zaehlt:
          k.spiele('ticken', laut: 0.6, tonhoehe: 1 + 0.12 * _spiel.lampen);
        case Zwinkerereignis.rot:
          Haptics.light();
          k.spiele('schalter', laut: 0.8);
          if (_spiel.einstellung.stoert == 'fliege') k.einmal('szene_wespe', laut: 0.5);
          if (_spiel.einstellung.text.isNotEmpty) melde(_spiel.einstellung.text);
        case Zwinkerereignis.schnitt:
          Haptics.heavy();
          k.spiele('glocke', laut: 0.35, tonhoehe: 1.4);
          final s = widget.szene['schnitt'];
          melde(s is List && s.isNotEmpty ? '${s[_schnitte++ % s.length]}' : l.handgriff_zwinkern_schnitt);
        case Zwinkerereignis.gut:
          Haptics.medium();
          k.spiele('schalter', laut: 0.5, tonhoehe: 0.8);
          final e = _spiel.einstellungen[_spiel.nummer - 1];
          if (e.gut.isNotEmpty) melde(e.gut);
        case Zwinkerereignis.geschafft:
          ruheTasten();
          zeigeEffekt(_plan!.rotlicht, funkeln: true);
      }
    }
  }

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig;
    _melde(_spiel.schritt(dt));
    // Bevor es nicht mehr geht, merkt man es auch in den Fingern.
    final brennt = _spiel.trocken > 0.78 ? (_spiel.trocken * 40).floor() : 0;
    if (brennt > _spuert) Haptics.selection();
    _spuert = brennt;
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _tipp() {
    if (!_spiel.begonnen) _melde(_spiel.blinzle());
    _spiel.tipp();
    melde(L.of(context).handgriff_zwinkern_tipp);
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_spiel.begonnen ? null : l.handgriff_zwinkern_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('zwinkern-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('zwinkern-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ZwinkernState z;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, m = p.m, t = z.zeit.value, g = z.flaeche, glatt = Paint()..filterQuality = FilterQuality.medium;
    void bild(ui.Image b) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Offset.zero & g, glatt);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    bild(z._raum!);
    final lacht = spiel.gelacht < 2.2 || spiel.geschafft;
    for (final (i, _) in z._leute.indexed) {
      if (i >= p.leute.length) break;
      final b = z._bild(i, lacht), o = p.leute[i] + Offset(0, (lacht && !ruhig ? math.sin(t * 17 + i) * 0.3 : math.sin(t * 1.4 + i * 2) * 0.12) * m);
      c.save();
      // Beide sehen herüber, einer von links, einer von rechts.
      if (o.dx < g.width / 2) {
        c
          ..translate(o.dx * 2, 0)
          ..scale(-1, 1);
      }
      c
        ..drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: o, width: p.kopf, height: p.kopf), glatt)
        ..restore();
    }
    bild(z._vorn!);
    Studio.rotlicht(c, p, an: spiel.rot, lampen: spiel.lampen, anteil: spiel.anteil);
    Studio.streifen(c, p.streifen, spiel.einstellungen.length, spiel.nummer, m);
    if (spiel.rot) {
      switch (spiel.einstellung.stoert) {
        case 'staub':
          Studio.staub(c, g, t, m, math.min(1, spiel.seit));
        case 'fliege':
          Studio.fliege(c, g, spiel.seit, t, m);
      }
    }
    maleEffekte(c, z.effekte, t);
    Studio.lider(c, g, spiel.auge(ruhig ? 0 : math.sin(t * 31) + math.sin(t * 47)), spiel.trocken, m);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
