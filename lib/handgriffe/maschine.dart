import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/maschinen.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'maschine_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Eine Maschine von Hand in Gang setzen: Hahn, Klappe, Kurbel, Hebel, Klingel, Bremse ([MaschinenSpiel]).
class Maschine extends StatefulWidget {
  const Maschine({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Maschine> createState() => _MaschineState();
}

class _MaschineState extends HandgriffZustand<Maschine> {
  late final _spiel = MaschinenSpiel(widget.szene);

  /// Für Tests.
  MaschinenSpiel get spiel => _spiel;
  Maschinenbild get bild => _bild;
  final _lage = Maschinenlage();
  late Maschinenbild _bild;
  ui.Image? _wand;
  Size? _groesse;
  bool _begonnen = false, _ende = false;
  Offset _maus = Offset.zero, _letzte = Offset.zero;
  double _um = 0, _winkel = 0, _zug = 0, _naechste = 0;
  String? _teil;
  String _klang = '';
  int _antworten = 0;
  final _reihe = <String, int>{};

  @override
  void initState() {
    super.initState();
    if (widget.szene.text('wer') case final w when w.isNotEmpty) _lage.wer = widget.leute?.call(w)?.look;
  }

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _wand?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _maus;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _bild = Maschinenbild.von(widget.szene.text('bild'), frei, flaeche);
    _maus = _lage.lampe = frei.center;
    final d = math.min(dichte, 2.0);
    _wand?.dispose();
    _wand = rastere(pixel * d, (c) {
      c
        ..scale(einheit * d)
        ..translate(_bild.ecke.dx, _bild.ecke.dy)
        ..scale(_bild.m);
      _bild.hinten(c, _bild.alles);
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

  /// Das Teil unter dem Finger. Was gerade dran ist, geht vor, wenn zwei übereinander sitzen.
  String? _bei(Offset p) {
    final jetzt = _spiel.jetzt?.teil;
    String? nah;
    var weit = double.infinity;
    for (final e in _bild.teile.entries) {
      // Was erst noch hingehört, gibt es noch nicht: die Welle hat ohne Kurbel keinen Griff.
      if (e.key == 'welle' && _spiel.wert('kurbel') < 1) continue;
      if (e.key == 'kurbel' && _bild.teile.containsKey('welle') && _spiel.wert('kurbel') >= 1) continue;
      final d = (p - _bild.ort(e.key, _spiel.wert(e.key))).distance - math.max(e.value.griff * _bild.m, rand);
      if (d > 0) continue;
      if (e.key == jetzt) return jetzt;
      if (d < weit) {
        weit = d;
        nah = e.key;
      }
    }
    return nah;
  }

  @override
  void druecke(Offset p) {
    _maus = _letzte = p;
    _zug = 0;
    lebe();
    if (_spiel.geschafft) return;
    final wartet = _spiel.jetzt?.art == Bedienung.warten, teil = _bei(p);
    if (teil == null) return;
    _beginne();
    final (:was, :schritt) = _spiel.fasse(teil);
    if (was != Maschinenereignis.nichts) {
      if (!wartet) _lage.wackelt[teil] = 1;
      _melde(was, schritt, teil);
      return;
    }
    if (schritt == null) return;
    _teil = teil;
    _winkel = (p - _bild.ort(teil, 0)).direction;
    Haptics.light();
  }

  @override
  void bewege(Offset p) {
    final d = p - _letzte, dt = math.max(zeit.value - _um, 1 / 60);
    _maus = p;
    final teil = _teil, s = _spiel.jetzt;
    if (!gedrueckt || teil == null || s == null || s.teil != teil) {
      _letzte = p;
      return;
    }
    _letzte = p;
    _um = zeit.value;
    switch (s.art) {
      case Bedienung.ziehen || Bedienung.halten:
        final w = _bild.teile[teil]!.weg * _bild.m;
        _melde(_spiel.ziehe((d.dx * w.dx + d.dy * w.dy) / w.distanceSquared, dt), s, teil);
      case Bedienung.drehen || Bedienung.kurbeln:
        final o = _bild.ort(teil, 0);
        if ((p - o).distance < 1.2 * _bild.m) return;
        final w = (p - o).direction;
        var dw = w - _winkel;
        if (dw > math.pi) dw -= 2 * math.pi;
        if (dw < -math.pi) dw += 2 * math.pi;
        _winkel = w;
        _lage.winkel[teil] = (_lage.winkel[teil] ?? 0) + dw;
        _melde(_spiel.drehe(dw / (2 * math.pi), dt), s, teil);
      case Bedienung.laeuten:
        final w = _bild.teile[teil]!.weg * _bild.m, vorher = _zug;
        _zug = (_zug + d.dy / w.dy).clamp(0.0, 1.0);
        _lage.seil = _zug;
        if (vorher < 0.7 && _zug >= 0.7) _melde(_spiel.laeute(), s, teil);
      case Bedienung.warten:
        break;
    }
    if (_spiel.jetzt != s) _teil = null;
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final teil = _teil, s = _spiel.jetzt;
    _teil = null;
    _zug = 0;
    lebe();
    if (teil == null || s == null || s.teil != teil) return;
    if (!kurz) {
      final e = _spiel.lasse();
      if (e != Maschinenereignis.nichts) _melde(e, s, teil);
      return;
    }
    // Wer nur tippt, kommt auch voran, ein Stück nach dem anderen.
    switch (s.art) {
      case Bedienung.ziehen || Bedienung.halten:
        final d = s.nach - _spiel.wert(teil), teile = s.art == Bedienung.halten ? 1 : 2;
        _melde(_spiel.ziehe(d.abs() < 0.51 ? d : d / teile, 2), s, teil);
      case Bedienung.drehen || Bedienung.kurbeln:
        _lage.winkel[teil] = (_lage.winkel[teil] ?? 0) + math.pi * 2;
        _melde(_spiel.drehe(1, 0.1), s, teil);
      case Bedienung.laeuten:
        _lage.seil = 1;
        _melde(_spiel.laeute(), s, teil);
      case Bedienung.warten:
        break;
    }
  }

  @override
  void verwerfe() => _teil = null;

  void _melde(Maschinenereignis e, Maschinenschritt? s, String teil) {
    final l = L.of(context);
    switch (e) {
      case Maschinenereignis.nichts:
        break;
      case Maschinenereignis.raste:
        Haptics.light();
        Klang.instanz.spiele(_spiel.faehrt ? 'ticken' : 'rasten', laut: 0.35);
      case Maschinenereignis.runde:
        _lage.runde = 0;
        Haptics.medium();
        _spieleRunde();
      case Maschinenereignis.schlag:
        _laeute();
      case Maschinenereignis.zufrueh:
        Haptics.medium();
        Klang.instanz.spiele('ruettel', laut: 0.5);
        s == null || s.frueh.isEmpty ? _sage('spaeter', l.handgriff_maschine_spaeter) : melde(s.frueh);
      case Maschinenereignis.hastig:
        Haptics.heavy();
        Klang.instanz.spiele('ruettel', laut: 0.7);
        _sage(s?.art == Bedienung.laeuten ? 'laeuten' : 'eile', s?.art == Bedienung.laeuten ? l.handgriff_maschine_laeuten : l.handgriff_maschine_eile);
      case Maschinenereignis.lahm:
        _lage.runde = 0;
        Haptics.medium();
        Klang.instanz.spiele('scheppern', laut: 0.3, tonhoehe: 0.7);
        _sage('lahm', l.handgriff_maschine_lahm);
      case Maschinenereignis.ungeduld:
        Haptics.medium();
        _sage('ungeduld', l.handgriff_maschine_ungeduld);
      case Maschinenereignis.zukurz:
        Haptics.heavy();
        _lage.stoss = 0;
        Klang.instanz.spiele('ruettel', laut: 0.7);
        _sage('zukurz', l.handgriff_maschine_zukurz);
      case Maschinenereignis.zuweit:
        Haptics.heavy();
        _lage.stoss = 0;
        Klang.instanz.spiele('stock', laut: 0.8, tonhoehe: 0.6);
        _sage('zuweit', l.handgriff_maschine_zuweit);
      case Maschinenereignis.getan:
        Haptics.medium();
        switch (s!.art) {
          case Bedienung.laeuten:
            _laeute();
          case Bedienung.kurbeln:
            _lage.runde = 0;
            _spieleRunde();
          case Bedienung.warten:
            break;
          default:
            Klang.instanz.spiele('stufe', laut: 0.7);
        }
        if (s.art != Bedienung.warten) zeigeEffekt(_bild.ort(teil, _spiel.wert(teil)), funkeln: true);
        if (_spiel.geschafft) ruheTasten();
        final t = s.gut.isEmpty ? s.text : s.gut;
        if (t.isNotEmpty) melde(t);
        setState(() {});
    }
  }

  void _spieleRunde() => _bild.rundenklang.startsWith('szene_') ? Klang.instanz.einmal(_bild.rundenklang) : Klang.instanz.spiele(_bild.rundenklang, laut: 0.6);

  void _laeute() {
    _lage.schlag = 0;
    Haptics.light();
    Klang.instanz.spiele('glocke', laut: 0.7);
  }

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig, s = _spiel.jetzt, l = _lage;
    _melde(_spiel.schritt(dt), s, s?.teil ?? '');
    l
      ..t = zeit.value
      ..schlag += dt
      ..antwort += dt
      ..runde += dt
      ..stoss += dt
      ..lampe += (_maus - l.lampe) * math.min(1, dt * 12);
    for (final k in l.wackelt.keys.toList()) {
      l.wackelt[k] = math.max(0, l.wackelt[k]! - dt * 2.2);
    }
    if (_teil != 'glocke') l.seil += (0 - l.seil) * math.min(1, dt * 9);
    // Wer läutet, bekommt Antwort: dreimal, ganz ruhig, eins nach dem anderen.
    if (s?.art == Bedienung.warten && s!.id == 'antwort') {
      _naechste = s.sek * (0.5 + 0.16 * _antworten);
      if (_antworten < 3 && _spiel.wartet > _naechste) {
        _antworten++;
        l.antwort = 0;
        Klang.instanz.spiele('glocke', laut: 0.3, tonhoehe: 0.8);
      }
    }
    if (_begonnen) _klinge();
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _klinge() {
    final d = _bild.dauer(_spiel), k = '$d';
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
        : l.handgriff_maschine_hilfe);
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
      meldung: meldung ?? (_begonnen ? null : l.handgriff_maschine_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('maschine-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(
        flaechenKey: const Key('maschine-flaeche'),
        cursor: _teil == null ? SystemMouseCursors.grab : SystemMouseCursors.grabbing,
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

  final _MaschineState z;

  @override
  void paint(Canvas c, Size size) {
    final b = z._bild, w = z._wand!, spiel = z._spiel, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(w, Rect.fromLTWH(0, 0, w.width.toDouble(), w.height.toDouble()), Offset.zero & z.flaeche, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..translate(b.ecke.dx, b.ecke.dy)
      ..scale(b.m);
    b.vorn(c, spiel, z._lage);
    c.restore();
    b.licht(c, spiel, z._lage);
    if (spiel.jetzt case final s? when spiel.gezeigt && s.art != Bedienung.warten) maleTippRing(c, b.ort(s.teil, spiel.wert(s.teil)), t, r: 8 * b.m);
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._maus);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
