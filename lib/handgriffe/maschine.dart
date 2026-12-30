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

/// Eine Maschine von Hand in Gang setzen: Hahn, Klappe, Kurbel, Hebel, Klingel, Bremse ([MaschinenSpiel]). Als `handwerk`
/// auch: etwas zusammensetzen, putzen, anzünden, festhalten.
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
  Maschinenbild? _altes;
  late Maschinenbild _bild;
  ui.Image? _wand;
  Size? _groesse;
  bool _begonnen = false, _ende = false;
  Offset _maus = Offset.zero, _letzte = Offset.zero;
  double _um = 0, _winkel = 0, _zug = 0, _naechste = 0;
  String? _teil;
  String _klang = '';
  double _gewischt = 0;
  int _antworten = 0;
  final _reihe = <String, int>{};

  @override
  void initState() {
    super.initState();
    if (widget.szene.text('wer') case final w when w.isNotEmpty) _lage.wer = widget.leute?.call(w)?.look;
    _lage.gaeste = [for (final w in widget.szene['gaeste'] as List? ?? const []) ?widget.leute?.call('$w')?.look];
  }

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _wand?.dispose();
    _altes?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Object? dingBei(Offset p) => _bei(p);

  @override
  Offset get zeiger => _maus;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _altes?.dispose();
    _bild = _altes = Maschinenbild.von(widget.szene.text('bild'), frei, flaeche);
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

  /// Wo [teil] gerade ist, in Einheiten der Szene.
  Offset _ort(String teil) => _bild.ecke + _bild.wo(teil, _spiel, _lage) * _bild.m;

  /// Das Teil unter dem Finger. Was gerade dran ist, geht vor, wenn zwei übereinander sitzen.
  String? _bei(Offset p) {
    final jetzt = _spiel.jetzt?.teile ?? const <String>[];
    String? nah;
    var weit = double.infinity;
    for (final e in _bild.teile.entries) {
      final k = _bild.statt[e.key] ?? e.key;
      if (!_bild.da(e.key, _spiel) || _spiel.erledigt.contains(k)) continue;
      // Kleines liegt oft auf Großem: Wer näher an der Mitte ist, gewinnt.
      var d = (p - _ort(e.key)).distance / math.max(e.value.griff * _bild.m, rand);
      // Wischen darf man überall anfangen, wo etwas zu wischen ist.
      if (d > 1 && e.value.flecken.any((f) => (p - _bild.ecke - f * _bild.m).distance < _bild.lappen * _bild.m)) d = 1;
      final dran = jetzt.contains(k);
      if (d > 1 || nah != null && jetzt.contains(nah) && !dran) continue;
      if (d < weit || dran && !jetzt.contains(nah)) {
        weit = d;
        nah = k;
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
    // Was hier nichts zu suchen hat, sagt es selbst.
    if (_spiel.schritte.every((s) => !s.teile.contains(teil))) {
      _lage.wackelt[teil] = 1;
      Haptics.medium();
      if (_bild.rohrton(teil) case final t?) Klang.instanz.taste(t, art: 'rohr', laut: 0.7);
      return _sage(teil, L.of(context).handgriff_maschine_fremd);
    }
    final (:was, :schritt) = _spiel.fasse(teil);
    if (was != Maschinenereignis.nichts) {
      if (!wartet) _lage.wackelt[teil] = 1;
      _melde(was, schritt, teil);
      return;
    }
    if (schritt == null) return;
    _teil = teil;
    _um = zeit.value;
    _winkel = (p - _bild.ort(teil, 0)).direction;
    Haptics.light();
    switch (schritt.art) {
      case Bedienung.tragen:
        _lage
          ..hand = teil
          ..frei[teil] = _lage.frei[teil] ?? Offset.zero;
        Klang.instanz.spiele('karte', laut: 0.3);
      case Bedienung.wischen:
        _lage.hand = teil;
        _wische(p, schritt, teil);
      case Bedienung.druecken:
        _spiel.druecke();
      case Bedienung.klopfen:
        _lage.runde = 0;
        Klang.instanz.spiele(_bild.klang(teil), laut: 0.7);
        _melde(_spiel.klopfe(), schritt, teil);
        _teil = null;
      default:
        break;
    }
  }

  @override
  void bewege(Offset p) {
    final d = p - _letzte, dt = math.max(zeit.value - _um, 1 / 60);
    _maus = p;
    final teil = _teil, s = _spiel.jetzt;
    if (!gedrueckt || teil == null || s == null || !s.teile.contains(teil)) {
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
      case Bedienung.tragen:
        _lage.frei[teil] = (_lage.frei[teil] ?? Offset.zero) + d / _bild.m;
        final e = _spiel.trage(d.distance / _bild.m, dt);
        if (e == Maschinenereignis.nichts) break;
        _lasseFallen();
        _melde(e, s, teil);
      case Bedienung.wischen:
        _wische(p, s, teil);
      case Bedienung.warten || Bedienung.druecken || Bedienung.klopfen:
        break;
    }
    if (_spiel.jetzt != s || _spiel.erledigt.contains(teil)) _lasseFallen();
  }

  void _lasseFallen() => _teil = _lage.hand = null;

  /// Alles unter dem Lappen ist weg.
  void _wische(Offset p, Maschinenschritt s, String teil) {
    final o = (p - _bild.ecke) / _bild.m, f = _bild.teile[teil]!.flecken;
    streicht();
    _melde(_spiel.wische([for (final (i, x) in f.indexed) if ((x - o).distance < _bild.lappen) i], f.length), s, teil);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final teil = _teil, s = _spiel.jetzt;
    _teil = _lage.hand = null;
    _zug = 0;
    lebe();
    if (teil == null || s == null || !s.teile.contains(teil)) return;
    if (s.art == Bedienung.tragen) {
      // Wer nur antippt, schickt es von selbst an seinen Platz.
      final t = _bild.teile[teil]!, trifft = kurz || ((_lage.frei[teil] ?? Offset.zero) - t.weg).distance <= t.naehe;
      return _melde(_spiel.lege(trifft: trifft), s, teil);
    }
    if (!kurz || s.art == Bedienung.druecken) {
      final e = _spiel.lasse(kurz: kurz);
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
      default:
        break;
    }
  }

  @override
  void verwerfe() {
    _spiel.lasse(kurz: true);
    _lasseFallen();
  }

  int _takt = 0;

  /// Der nächste Takt aus dem Lied des Bildes, falls es eins hat.
  void _singe() {
    final lied = _bild.lied;
    if (lied.isEmpty) return;
    for (final (i, ton) in lied[_takt++ % lied.length].indexed) {
      Klang.instanz.taste(ton, art: 'klavier', laut: i == 0 ? 0.6 : 0.4, nach: Duration(milliseconds: 120 + 300 * i));
    }
  }

  void _melde(Maschinenereignis e, Maschinenschritt? s, String teil) {
    final l = L.of(context);
    if (e == Maschinenereignis.stueck || e == Maschinenereignis.getan && s?.art != Bedienung.warten) _singe();
    switch (e) {
      case Maschinenereignis.nichts:
        break;
      case Maschinenereignis.raste:
        Haptics.light();
        if (s?.art != Bedienung.wischen) {
          Klang.instanz.spiele(_spiel.faehrt ? 'ticken' : 'rasten', laut: 0.35);
        } else if (zeit.value - _gewischt > 0.19) {
          // Ein Strich nach dem anderen, nicht jeder Krümel für sich.
          _gewischt = zeit.value;
          Klang.instanz.spiele(_bild.wischklang(teil), laut: 0.6, streuung: 0.06);
        }
      case Maschinenereignis.runde:
        _lage.runde = 0;
        Haptics.medium();
        _spieleRunde();
      case Maschinenereignis.schlag:
        s?.art == Bedienung.klopfen ? Haptics.medium() : _laeute();
      case Maschinenereignis.stueck:
        Haptics.medium();
        if (s?.art != Bedienung.klopfen) Klang.instanz.spiele(_bild.klang(teil), laut: 0.7);
        zeigeEffekt(_bild.ort(teil, _spiel.wert(teil)), funkeln: true);
      case Maschinenereignis.daneben:
        Haptics.light();
        Klang.instanz.spiele('karte', laut: 0.4);
      case Maschinenereignis.los:
        Haptics.medium();
        _sage('los', l.handgriff_maschine_los);
      case Maschinenereignis.zufrueh:
        Haptics.medium();
        Klang.instanz.spiele(_bild.antwort(teil), laut: 0.5);
        s == null || s.frueh.isEmpty ? _sage('spaeter', l.handgriff_maschine_spaeter) : melde(s.frueh);
      case Maschinenereignis.hastig:
        Haptics.heavy();
        _lage.wackelt[teil] = 1;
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
          case Bedienung.warten || Bedienung.klopfen:
            break;
          default:
            Klang.instanz.spiele(_bild.klang(teil), laut: 0.7);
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
    // Was niemand hält, rutscht an seinen Platz.
    for (final k in l.frei.keys.toList()) {
      if (k == l.hand) continue;
      final ziel = _bild.teile[k]!.weg * _spiel.wert(k), d = ziel - l.frei[k]!;
      d.distance < 0.05 ? l.frei.remove(k) : l.frei[k] = l.frei[k]! + d * math.min(1, dt * 11);
    }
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
        : _hilfe(l));
    lebe();
  }

  String _hilfe(L l) => widget.szene.text('handgriff') == 'handwerk' ? l.handgriff_handwerk_hilfe : l.handgriff_maschine_hilfe;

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
      meldung: meldung ?? (_begonnen ? null : _hilfe(l)),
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
    if (spiel.jetzt case final s? when spiel.gezeigt && s.art != Bedienung.warten) {
      final teil = s.teile.firstWhere((x) => !spiel.erledigt.contains(x)), traegt = z._lage.hand == teil;
      maleTippRing(c, traegt ? b.ort(teil, 1) : z._ort(teil), t, r: 8 * b.m);
    }
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._maus, an: z.dingBei(z._maus) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
