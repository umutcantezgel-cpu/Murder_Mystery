import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/nachstellen.dart';
import 'handgriff.dart';
import 'nachstellen_spiel.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Geständnisse nachspielen und zusehen, was dabei wirklich geschieht ([NachstellSpiel]).
class Nachstellen extends StatefulWidget {
  const Nachstellen({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Nachstellen> createState() => _NachstellenState();
}

class _NachstellenState extends HandgriffZustand<Nachstellen> {
  late final _spiel = NachstellSpiel(widget.szene);

  /// Für Tests.
  NachstellSpiel get spiel => _spiel;
  Nachstellplan get plan => _plan!;

  Nachstellplan? _plan;
  Nachstellmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _ende = false, _geuebt = false;
  double _takt = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      lebe();
      if (_spiel.leute.isNotEmpty) _sagt(_spiel.dran.sagt);
    });
  }

  @override
  void dispose() {
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  LookDef _look(Gestaendnis g, {bool mit = false}) {
    final j = mit ? g.mitAussehen : g.aussehen;
    if (j != null) return LookDef.fromJson(j);
    return widget.leute?.call(mit ? g.mit : g.wer)?.look ?? const LookDef(coat: '#5f6f8a', skin: '#e2b99a', hair: '#4a3a30');
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Nachstellplan(frei, flaeche, _spiel.leute.length);
    _maler?.dispose();
    _maler = Nachstellmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide), look: _look);
    if (erst) _zeiger = p.griff;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    final s = _spiel;
    if (s.lage == Nachstellage.klar) return s.eile();
    if (s.lage != Nachstellage.bereit || _plan!.zettel.any((r) => r.contains(p))) return;
    _geuebt = true;
    s.halte(_hoere);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel;
    if (s.vonSelbst != null) return;
    if (s.lage == Nachstellage.haelt) return s.lasse(_hoere);
    final i = _plan!.zettel.indexWhere((r) => r.inflate(0.3).contains(p));
    if (i >= 0 && s.waehle(i, _hoere)) Haptics.selection();
  }

  @override
  void verwerfe() => _spiel.verwirf();

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _plan!.griff;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  /// Sagt etwas und gibt zurück, wie viele Sekunden es stehen bleiben soll.
  double _sagt(String text) {
    if (text.isEmpty) return 0;
    final wer = _spiel.dran.wer.isEmpty ? null : _spiel.dran.wer;
    melde(text, wer: wer);
    return (Vorleser.dauer(context, text, wer: wer)?.inMilliseconds ?? text.length * 52) / 1000 + 0.5;
  }

  void _hoere(Nachstellsagt was) {
    final l = L.of(context), s = _spiel, p = _plan!, g = s.dran, q = s.stark;
    switch (was) {
      case Nachstellsagt.dran:
        ruheTasten();
        _klinge('zettel', 0.4);
        _sagt(g.sagt);
      case Nachstellsagt.los:
        _takt = 0;
        Haptics.light();
        if (!g.art.dauert) _klinge('regung_stoff', 0.3, 0.9);
      case Nachstellsagt.schlag:
        ruheTasten();
        Haptics.medium();
        final laut = 0.12 + 0.6 * q;
        switch (g.art) {
          case Methode.gong:
            Klang.instanz.einmal('szene_gong', laut: laut);
          case Methode.schnarchen:
            Klang.instanz.einmal('szene_schnarchen', laut: laut);
          case Methode.schreien:
            Klang.instanz.einmal('szene_schrei', laut: laut);
          case Methode.niesen:
            Klang.instanz.einmal('szene_niesen', laut: laut);
          case Methode.pusten:
            Klang.instanz.einmal('szene_staubpusten', laut: laut);
          case Methode.ball:
            _klinge('regung_stoff', 0.4, 1.3);
            _klinge('ding_poch', laut, 0.8, 640);
          case Methode.angel:
            Klang.instanz.einmal('szene_leinewurf', laut: 0.4);
          case Methode.teppich:
            _klinge('hand_tuch', 0.6, 0.8);
            _klinge('ding_poch', laut * 0.7, 0.7, 260);
          case Methode.uhr || Methode.kisten:
            break;
        }
      case Nachstellsagt.wach:
        for (var i = 0; i < 3; i++) {
          _klinge('schalter', 0.35, 1 + 0.08 * i, 240 * i);
        }
        Klang.instanz.einmal('szene_ohchor', laut: 0.3);
      case Nachstellsagt.faellt:
        _klinge('ding_koffer', 0.6, 0.8, 400);
        _klinge('regung_stoff', 0.4, 0.8, 430);
      case Nachstellsagt.kiste:
        Haptics.light();
        _klinge('hand_kiste', 0.55, 0.85 + 0.05 * (g.weit * g.zahl).floor());
      case Nachstellsagt.sacht || Nachstellsagt.kraeftig:
        s.bleibt = 1.2 + _sagt(was == Nachstellsagt.sacht ? g.leise : g.laut);
      case Nachstellsagt.zurueck:
        if (g.art == Methode.kisten) {
          _klinge('scheppern', 0.35, 0.8);
          melde(l.handgriff_nachstellen_zurueck);
        }
      case Nachstellsagt.klar || Nachstellsagt.wahr:
        ruheTasten();
        if (was == Nachstellsagt.wahr) {
          zeigeEffekt(p.zettel[s.nr].center, funkeln: true);
          for (final (i, t) in const [0, 4, 7, 12].indexed) {
            Klang.instanz.taste(62 + t, art: 'spieluhr', laut: 0.22, nach: Duration(milliseconds: 160 + 90 * i));
          }
        } else {
          if (g.art == Methode.uhr) _klinge('regung_stoff', 0.6, 0.8);
          _klinge('stift', 0.6, 1, 300);
          _klinge('stift', 0.6, 1.1, 620);
        }
        s.bleibt = math.max(2.6, _sagt(g.ende) + 0.4);
      case Nachstellsagt.geschafft:
        melde(null);
        Haptics.medium();
        _klinge('erfolg', 0.5);
    }
  }

  void _tipp() {
    _geuebt = true;
    final s = _spiel, erst = !s.gezeigt && s.lage == Nachstellage.bereit;
    s.tipp(_hoere);
    if (erst) melde(s.dran.art.dauert ? L.of(context).handgriff_nachstellen_tippdauer : L.of(context).handgriff_nachstellen_tipp);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (_plan == null || s.leute.isEmpty) return true;
    (Nachstellage, int, int, bool) merke() => (s.lage, s.nr, s.erledigt, s.seitEnde > 0.6);
    final vorher = merke();
    if (s.lage == Nachstellage.haelt && s.dran.art == Methode.uhr) {
      _takt += dt;
      if (_takt > 0.28) {
        _takt = 0;
        _klinge('ticken', 0.4);
        _klinge('regung_fuss', 0.25, 0.9);
      }
    }
    s.schritt(dt, _hoere);
    if (vorher != merke()) setState(() {});
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_nachstellen_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.fertig ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.erledigt}/${s.leute.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Nachstellplan.teil,
      meldung: meldung ?? (_geuebt ? null : l.handgriff_nachstellen_anfang),
      fertig: s.fertig && s.seitEnde > 0.6 ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('nachstellen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('nachstellen-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _NachstellenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 4);
    if (s.leute.isEmpty) return;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Nachstellmaler.bild(c, m.grund, Offset.zero & p.g);
    final ende = math.max(NachstellSpiel.wirkung, s.bleibt), erfolg = s.lage == Nachstellage.wirkt && s.dran.art.geht && s.wirft && !s.weckt;
    m
      ..wagen(c, t, zurueck: s.lage == Nachstellage.wirkt && !erfolg ? 1 - Nachstellmaler.auf(s.seit, ende - 0.45, ende) : 1)
      ..buehne(c, t, puls: s.gezeigt ? puls : 0)
      ..weit(c, t);
    for (var i = 0; i < s.leute.length; i++) {
      m.zettel(c, i, t, puls: puls);
    }
    if (s.lage == Nachstellage.klar) m.warum(c, s.dran.grund, Nachstellmaler.auf(s.seit, 0.5, 0.75), wahr: s.dran.wahr);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
