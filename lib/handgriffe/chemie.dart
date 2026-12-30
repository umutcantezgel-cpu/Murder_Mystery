import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/labor.dart';
import 'bild/stift.dart' show rastere;
import 'chemie_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Eine Probe im Reagenzglas, Handgriff für Handgriff ([ChemieSpiel]).
class Chemie extends StatefulWidget {
  const Chemie({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Chemie> createState() => _ChemieState();
}

class _ChemieState extends HandgriffZustand<Chemie> {
  late final _spiel = ChemieSpiel(widget.szene);

  /// Für Tests.
  ChemieSpiel get spiel => _spiel;
  Laborplan get plan => _plan;
  final _lage = Laborlage();
  late Laborplan _plan;
  ui.Image? _wand;
  Size? _groesse;
  bool _begonnen = false, _ende = false, _zaehlt = false;
  Offset _maus = Offset.zero, _griff = Offset.zero;

  /// Angetippt statt gezogen: Die Hand findet den Weg allein.
  bool _allein = false;
  String _klang = '';
  final _reihe = <String, int>{};

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _wand?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  bool get springt => _spiel.jetzt?.was != Probe.zaehlen;

  @override
  Object? dingBei(Offset p) => _bei(p);

  @override
  Offset get zeiger => _maus;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _plan = Laborplan(frei, flaeche);
    _maus = frei.center;
    for (final d in Labording.values) {
      _lage.ort[d] = _plan.ruhe(d);
    }
    final d = math.min(dichte, 2.0);
    _wand?.dispose();
    _wand = rastere(pixel * d, (c) {
      c
        ..scale(einheit * d)
        ..translate(_plan.ecke.dx, _plan.ecke.dy)
        ..scale(_plan.m);
      Labor.hinten(c, _plan);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  // ------------------------------------------------------------------ Hände

  void _beginne() {
    if (_begonnen) return;
    setState(() => _begonnen = true);
    final t = widget.szene.text('anfang');
    if (t.isNotEmpty) melde(t);
  }

  void _sage(String was, String sonst) {
    final l = [for (final r in widget.szene.liste('rufe')) if (r.text('id') == was) r.text('text')];
    if (l.isEmpty) return melde(sonst);
    final n = _reihe[was] ?? 0;
    _reihe[was] = n + 1;
    melde(l[n % l.length]);
  }

  /// Das Ding unter dem Finger. Was gerade dran ist, geht vor.
  Labording? _bei(Offset p) {
    final jetzt = _spiel.jetzt?.was.ding, luft = math.max(1.0, rand / _plan.m * 0.6);
    Labording? nah;
    var weit = double.infinity;
    for (final d in Labording.values) {
      final o = _lage.ort[d]!, r = switch (d) {
        Labording.tee => Rect.fromCenter(center: o, width: 9, height: 11),
        Labording.glas => Rect.fromCenter(center: o, width: 6, height: 18),
        Labording.flasche => Rect.fromCenter(center: o, width: 6, height: 11),
        Labording.papier => Rect.fromCenter(center: o + const Offset(0, 1.4), width: 18, height: 6),
      };
      if (!r.inflate(luft).contains(p)) continue;
      if (d == jetzt) return d;
      final w = (p - r.center).distance;
      if (w < weit) {
        weit = w;
        nah = d;
      }
    }
    return nah;
  }

  @override
  void druecke(Offset p) {
    _maus = p;
    lebe();
    if (_spiel.geschafft || _allein) return;
    final q = _plan.hin(p), ding = _bei(q), zaehlt = _spiel.jetzt!.was == Probe.zaehlen;
    // Beim Zählen reicht es, irgendwo auf den Tisch zu tippen.
    if (zaehlt && (ding == null || ding == Labording.glas)) {
      _beginne();
      _zaehlt = true;
      _melde(_spiel.zaehle());
      return;
    }
    if (ding == null) return;
    _beginne();
    final (:was, :schritt) = _spiel.fasse(ding);
    if (was == Laborereignis.zufrueh) {
      _lage.wackelt[ding] = 1;
      Haptics.medium();
      Klang.instanz.spiele('ruettel', laut: 0.35);
      final t = L.of(context).handgriff_chemie_spaeter;
      schritt!.frueh.isEmpty ? _sage('spaeter', t) : melde(schritt.frueh);
      return;
    }
    if (schritt == null) return;
    _lage.hand = ding;
    _griff = _lage.ort[ding]! - q;
    Haptics.light();
    Klang.instanz.spiele('rasten', laut: 0.3);
  }

  @override
  void bewege(Offset p) => _maus = p;

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zaehlt = false;
    lebe();
    if (_lage.hand == null || _allein) return;
    if (kurz) {
      _allein = true;
    } else {
      _stelleAb();
    }
  }

  @override
  void verwerfe() {
    _zaehlt = false;
    if (!_allein) _lage.hand = null;
  }

  void _stelleAb() {
    _lage.hand = null;
    _allein = false;
    _melde(_spiel.zurueck());
  }

  void _melde(Laborereignis e) {
    final l = L.of(context), m = _plan;
    switch (e) {
      case Laborereignis.nichts || Laborereignis.zufrueh:
        break;
      case Laborereignis.soweit:
        Haptics.medium();
        zeigeEffekt(m.weg(m.rand), funkeln: true);
        switch (_spiel.jetzt!.was) {
          case Probe.flamme:
            _sage('warm', l.handgriff_chemie_warm);
          case Probe.tropfen:
            _lage.tropfenUm = 0;
            Klang.instanz.einmal('szene_tropfen');
            _sage('einer', l.handgriff_chemie_einer);
          default:
            _sage('nass', l.handgriff_chemie_nass);
        }
      case Laborereignis.brodelt:
        Haptics.heavy();
        _lage.brodelt = 0;
        Klang.instanz.spiele('ruettel', laut: 0.5);
        _sage('brodelt', l.handgriff_chemie_brodelt);
      case Laborereignis.zuviel:
        Haptics.heavy();
        _lage
          ..tropfenUm = 0
          ..hand = null;
        _allein = false;
        Klang.instanz.einmal('szene_glas');
        _sage('zuviel', l.handgriff_chemie_zuviel);
      case Laborereignis.hastig:
        Haptics.heavy();
        _sage('eile', l.handgriff_chemie_eile);
      case Laborereignis.gezaehlt:
        _schlag();
      case Laborereignis.getan:
        final s = _spiel.schritte[_spiel.stand - 1];
        Haptics.medium();
        if (s.was == Probe.zaehlen) _schlag();
        if (s.was == Probe.tee) {
          _lage.hand = null;
          _allein = false;
        }
        Klang.instanz.spiele('stufe', laut: 0.5);
        if (s.was != Probe.papier) zeigeEffekt(m.weg(m.rand), funkeln: true);
        if (_spiel.geschafft) {
          _lage.hand = null;
          _allein = false;
          ruheTasten();
        }
        final t = s.gut.isEmpty ? s.text : s.gut;
        if (t.isNotEmpty) melde(t);
        setState(() {});
    }
  }

  void _schlag() {
    _lage.schlag = 0;
    Haptics.light();
    Klang.instanz.spiele('ticken', laut: 0.5, tonhoehe: 0.8);
  }

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig, l = _lage, p = _plan, jetzt = _spiel.jetzt?.was, hand = l.hand;
    _spiel.schritt(dt);
    l
      ..t = zeit.value
      ..schlag += dt
      ..tropfenUm += dt
      ..brodelt += dt;
    if (_spiel.geschafft) l.ende += dt;
    for (final k in l.wackelt.keys.toList()) {
      l.wackelt[k] = math.max(0, l.wackelt[k]! - dt * 2.2);
    }
    for (final d in Labording.values) {
      var ziel = p.ruhe(d);
      if (d == hand && jetzt != null) {
        ziel = _allein ? p.ziel(jetzt) : p.hin(_maus) + _griff;
        // Im Glas ist nur in der Mitte Platz.
        if (d == Labording.papier && p.ueber(Probe.papier, ziel)) ziel = Offset(p.rand.dx, ziel.dy);
      }
      final o = l.ort[d]!, tempo = d == hand && !_allein ? 22.0 : 6.0;
      l.ort[d] = (ziel - o).distance < 0.05 ? ziel : Offset.lerp(o, ziel, math.min(1, dt * tempo))!;
      final kippt = d == hand && jetzt != null && (d == Labording.tee || d == Labording.flasche) && p.ueber(jetzt, l.ort[d]!) ? 1.0 : 0.0, n = l.neigung[d] ?? 0;
      l.neigung[d] = n + (kippt - n).clamp(-dt * 3.2, dt * 3.2);
    }
    if (_zaehlt) _melde(_spiel.halte(dt));
    if (hand != null && jetzt != null && hand == jetzt.ding) {
      final o = l.ort[hand]!;
      switch (jetzt) {
        case Probe.tee:
          if (l.neigung[hand]! > 0.85) _melde(_spiel.giesse(dt));
        case Probe.flamme:
          _melde(_spiel.erhitze(p.nah(o), dt));
          if (_allein && _spiel.waerme > ChemieSpiel.warm + 0.08) _stelleAb();
        case Probe.tropfen:
          if (_spiel.gefallen == 1 && (_allein || l.neigung[hand]! < 0.5)) {
            _allein ? _stelleAb() : _melde(_spiel.zurueck());
            l.hand = null;
          } else if (l.neigung[hand]! > 0.95) {
            _melde(_spiel.tropfe(dt));
          }
        case Probe.papier:
          if (_spiel.nass >= 1) {
            if (_allein) {
              _stelleAb();
            } else if (!p.ueber(Probe.papier, o)) {
              _melde(_spiel.zurueck());
            }
          } else if (p.ueber(Probe.papier, o)) {
            _melde(_spiel.tauche(dt));
          }
        case Probe.zaehlen:
          break;
      }
    }
    if (_begonnen) _klinge();
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _klinge() {
    final s = _spiel, l = _lage, waerme = s.jetzt?.was == Probe.flamme ? (s.waerme * 4).round() / 4 : 0.0;
    final d = {
      if (s.jetzt?.was == Probe.tee && (l.neigung[Labording.tee] ?? 0) > 0.85) 'quelle_brunnen': (laut: 0.35, tonhoehe: 1.3),
      if (s.jetzt?.was == Probe.zaehlen) 'quelle_puls': (laut: 0.35, tonhoehe: 0.9),
      if (waerme >= 0.5) 'quelle_gulasch': (laut: 0.15 + 0.3 * waerme, tonhoehe: 1.2),
    };
    final k = '$d';
    if (k == _klang) return;
    _klang = k;
    Klang.instanz.dauertoene(d);
  }

  void _tipp() {
    _beginne();
    _spiel.tipp();
    final t = widget.szene.liste('tipps'), i = _reihe['tipp'] ?? 0, s = _spiel.jetzt;
    _reihe['tipp'] = i + 1;
    if (s == null) return;
    final l = L.of(context);
    melde(i < t.length
        ? t[i].text('text')
        : s.text.isNotEmpty
        ? s.text
        : l.handgriff_chemie_hilfe);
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
      stand: '${_spiel.stand}/${_spiel.schritte.length}',
      meldung: meldung ?? (_begonnen ? null : l.handgriff_chemie_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('chemie-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(
        flaechenKey: const Key('chemie-flaeche'),
        cursor: _lage.hand == null ? SystemMouseCursors.grab : SystemMouseCursors.grabbing,
        maler: () {
          _lage.ruhig = MediaQuery.disableAnimationsOf(context);
          return _Maler(this);
        },
      ),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ChemieState z;

  @override
  void paint(Canvas c, Size size) {
    final p = z._plan, w = z._wand!, spiel = z._spiel, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(w, Rect.fromLTWH(0, 0, w.width.toDouble(), w.height.toDouble()), Offset.zero & z.flaeche, Paint()..filterQuality = FilterQuality.medium);
    Labor.licht(c, p, z._lage);
    c
      ..save()
      ..translate(p.ecke.dx, p.ecke.dy)
      ..scale(p.m);
    Labor.vorn(c, p, spiel, z._lage);
    c.restore();
    if (spiel.jetzt case final s? when spiel.gezeigt && z._lage.hand == null) maleTippRing(c, p.weg(z._lage.ort[s.was.ding]!), t, r: 8 * p.m);
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._maus, an: z.dingBei(z._maus) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
