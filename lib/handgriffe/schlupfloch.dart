import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/schlupfloch.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'schlupfloch_spiel.dart';
import 'zustand.dart';

/// Ein strenger Wachdienst und ein Buch voller Vorschriften, durch die sich etwas hindurchwerfen lässt ([SchlupfSpiel]).
class Schlupfloch extends StatefulWidget {
  const Schlupfloch({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Schlupfloch> createState() => _SchlupflochState();
}

/// Was der Finger gerade tut.
enum _Zug { nichts, sache, seite }

class _SchlupflochState extends HandgriffZustand<Schlupfloch> {
  late final _spiel = SchlupfSpiel(widget.szene);

  /// Für Tests.
  SchlupfSpiel get spiel => _spiel;
  Schlupfplan get plan => _plan!;
  Offset satz(int n) => _maler!.saetze[_spiel.seite][n].center;

  Schlupfplan? _plan;
  Schlupfmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _druck = Offset.zero, _von = Offset.zero;
  _Zug _zug = _Zug.nichts;
  bool _ende = false, _geuebt = false;
  double _weg = 0, _seitNimmt = 99, _seitNein = 99, _seitJa = 99, _aufReiter = 0;
  int _reiter = -1, _spruch = 0;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.4, const Duration(milliseconds: 700));
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1200));
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  String get _wer => widget.szene.text('wer');

  LookDef get _look {
    if (widget.szene['aussehen'] case final Map<dynamic, dynamic> j) return LookDef.fromJson(j.cast<String, dynamic>());
    return (_wer.isEmpty ? null : widget.leute?.call(_wer)?.look) ?? const LookDef(coat: '#39506b', skin: '#e0b89a', hair: '#6b5442', hat: 'cap', build: 'broad');
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel || _spiel.sachen.isEmpty) return;
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Schlupfplan(frei, flaeche, _spiel.sachen.length, _spiel.seiten.length);
    _maler?.dispose();
    _maler = Schlupfmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide), look: _look, band: widget.szene.text('band'));
    if (erst) _zeiger = p.blatt.center;
  }

  // ------------------------------------------------------------------- Finger

  /// Unter dem Finger sieht man nichts, darum schwebt das Stück ein wenig darüber.
  Offset get _schwebt => zeigerSichtbar ? _zeiger : _zeiger - Offset(0, _plan!.hoch ? 4.5 : 2.5);

  int _satzBei(Offset p) => _maler!.saetze[_spiel.seite].indexWhere((r) => r.contains(p));
  int _reiterBei(Offset p) => _plan!.reiter.indexWhere((r) => r.inflate(0.6).contains(p));

  @override
  void druecke(Offset p) {
    _zeiger = _druck = p;
    _weg = 0;
    lebe();
  }

  @override
  void bewege(Offset p) {
    final von = _zeiger;
    _zeiger = p;
    lebe();
    final s = _spiel;
    if (!gedrueckt || s.fertig) return;
    _weg += (p - von).distance;
    if (_zug == _Zug.nichts && _weg > 0.8) {
      final i = _plan!.zellen.indexWhere((r) => r.contains(_druck));
      if (i >= 0 && !s.sachen[i].durch) {
        s.fange();
        if (i != s.hand || s.sache.durch) s.nimm(i, _hoere);
        _zug = _Zug.sache;
        _klinge('regung_stoff', 0.35);
      } else if (_plan!.blatt.contains(_druck)) {
        _zug = _Zug.seite;
      }
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final s = _spiel, q = _plan!, zug = _zug, von = _schwebt;
    _zeiger = p;
    _zug = _Zug.nichts;
    _reiter = -1;
    lebe();
    if (s.fertig) return;
    if (zug == _Zug.sache) {
      // Es zählt, wo das Stück ist, und wenn dort nichts steht, wo der Finger ist.
      final n = _satzBei(von) >= 0 ? _satzBei(von) : _satzBei(p);
      if (n >= 0) return _wirf(n, von);
      return _klinge('regung_stoff', 0.2);
    }
    if (zug == _Zug.seite && (p.dx - _druck.dx).abs() > 7) {
      final zu = s.seite + (p.dx < _druck.dx ? 1 : -1);
      if (zu >= 0 && zu < s.seiten.length) s.blaettere(zu, _hoere);
      return;
    }
    if (zug == _Zug.seite && _weg > 3) return;
    final r = _reiterBei(p);
    if (r >= 0) return s.blaettere(r, _hoere);
    final i = q.zellen.indexWhere((r) => r.contains(p));
    if (i >= 0) return s.nimm(i, _hoere);
    final n = _satzBei(p);
    if (n >= 0) _wirf(n, q.platz(s.hand));
  }

  void _wirf(int n, Offset von) {
    final s = _spiel;
    if (s.sache.durch && !s.fliegt) return s.weiter(_hoere);
    _von = von;
    s.wirf(n, _hoere);
  }

  @override
  void verwerfe() => _zug = _Zug.nichts;

  /// Nur mit Tasten: der nächste Satz, den man mit diesem Stück noch nicht versucht hat, sonst der nächste Reiter.
  void _folge() {
    if (!zeigerSichtbar) return;
    final s = _spiel;
    if (s.fertig) return;
    bool neu(int i, int n) => !s.sache.versucht.contains((i, n)) && !s.seiten[i].saetze[n].offen;
    final da = s.seiten[s.seite].saetze;
    for (var n = 0; n < da.length; n++) {
      if (neu(s.seite, n)) {
        _zeiger = satz(n);
        return;
      }
    }
    for (var d = 1; d < s.seiten.length; d++) {
      final i = (s.seite + d) % s.seiten.length;
      if ([for (var n = 0; n < s.seiten[i].saetze.length; n++) n].any((n) => neu(i, n))) {
        _zeiger = _plan!.reiter[i].center;
        return;
      }
    }
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _folge();
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Schlupfsagt was) {
    final l = L.of(context), s = _spiel, wer = _wer.isEmpty ? null : _wer;
    switch (was) {
      case Schlupfsagt.nimmt:
        Haptics.selection();
        _seitNimmt = 0;
        _klinge('regung_stoff', 0.3);
        if (s.seitSeite == 0) _klinge('blatt', 0.35, 1, 120);
        melde(s.sache.sagt, wer: wer);
        ruheTasten();
        _folge();
      case Schlupfsagt.blaettert:
        Haptics.selection();
        _klinge('blatt', 0.4, 1.05);
        _folge();
      case Schlupfsagt.durch:
        Haptics.medium();
        _geuebt = true;
        _seitJa = 0;
        _seitNimmt = _seitNein = 99;
        _klinge('hand_streichen', 0.3, 1.4);
        _klinge('knopf', 0.5, 0.8, 230);
        _klinge('zettel', 0.6, 1, 250);
        _klinge('regung_stoff', 0.5, 0.9, 1150);
        _klinge('stempel', 0.4, 1, 1520);
        melde(s.sache.gut);
      case Schlupfsagt.prallt:
        Haptics.light();
        _geuebt = true;
        _seitNein = 0;
        _seitNimmt = 99;
        _klinge('hand_band', 0.5, 1.2, 200);
        final z = s.seiten[s.seite].saetze[s.traf], alle = [for (final x in widget.szene.liste('nein')) x.text('text')];
        if (z.gegen == s.sache.id) {
          melde(widget.szene.text('verboten', l.handgriff_schlupfloch_verboten), wer: widget.szene.text('verboten').isEmpty ? null : wer);
        } else {
          melde(alle.isEmpty ? l.handgriff_schlupfloch_dicht : alle[_spruch++ % alle.length], wer: alle.isEmpty ? null : wer);
        }
        _folge();
      case Schlupfsagt.tipp:
        _klinge('blatt', 0.35);
        melde(s.glimmt == 1 ? l.handgriff_schlupfloch_tipp1 : l.handgriff_schlupfloch_tipp2);
        _folge();
      case Schlupfsagt.geschafft:
        Haptics.medium();
        _klinge('hand_buecher', 0.5);
        _klinge('erfolg', 0.4, 1, 350);
        ruheTasten();
    }
  }

  void _tipp() {
    _von = _plan!.platz(_spiel.hand);
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  static const _zuEnde = SchlupfSpiel.fall + 1.3;

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (_plan == null || s.sachen.isEmpty) return true;
    s.beginne(_hoere);
    (int, int, bool) merke() => (s.hand, s.erledigt, s.seitEnde > _zuEnde);
    final vorher = merke();
    s.schritt(dt, _hoere);
    _seitNimmt += dt;
    _seitNein += dt;
    _seitJa += dt;
    // Wer mit einem Stück in der Hand auf einem Reiter wartet, blättert um.
    if (_zug == _Zug.sache) {
      final r = _reiterBei(_zeiger) >= 0 ? _reiterBei(_zeiger) : _reiterBei(_schwebt);
      if (r != _reiter) {
        _reiter = r;
        _aufReiter = 0;
      } else if (r >= 0) {
        _aufReiter += dt;
        if (_aufReiter > 0.28 && r != s.seite) s.blaettere(r, _hoere);
      }
    }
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
      auftrag: widget.szene.text('auftrag', l.handgriff_schlupfloch_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.fertig ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.erledigt}/${s.sachen.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Schlupfplan.teil,
      meldung: meldung ?? (_geuebt || s.fertig ? null : l.handgriff_schlupfloch_anfang),
      fertig: s.fertig && s.seitEnde > _zuEnde ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('schlupfloch-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('schlupfloch-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _SchlupflochState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, t = z.zeit.value;
    if (s.sachen.isEmpty || z._maler == null) return;
    final m = z._maler!, zieht = z._zug == _Zug.sache;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & z._plan!.g, Paint()..filterQuality = FilterQuality.medium);
    m
      ..wache(c, t, nimmt: z._seitNimmt, nein: z._seitNein, ja: z._seitJa)
      ..koffer(c, t)
      ..reiter(c, t, ueber: z._reiter)
      ..buch(c, t, ueber: zieht ? z._schwebt : null)
      ..zellen(c, t, gezogen: zieht)
      ..zu(c, t)
      ..unterwegs(c, t, von: z._von, zieht: zieht ? z._schwebt : null);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
