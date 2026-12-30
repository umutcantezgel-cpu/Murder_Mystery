import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/sprechstunde.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'sprechstunde_spiel.dart';
import 'zustand.dart';

/// Karteikarten ohne Namen: mit Hörrohr und Lupe herausfinden, wem was fehlt ([SprechSpiel]).
class Sprechstunde extends StatefulWidget {
  const Sprechstunde({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Sprechstunde> createState() => _SprechstundeState();
}

/// Was der Finger gerade mitnimmt.
enum _Zug { nichts, rohr, lupe, karte }

class _SprechstundeState extends HandgriffZustand<Sprechstunde> {
  late final _spiel = SprechSpiel(widget.szene);

  /// Für Tests.
  SprechSpiel get spiel => _spiel;
  Sprechplan get plan => _plan!;
  Offset stelle(Sprechort o) => _maler!.stelle(_spiel.sitzt, o);

  Sprechplan? _plan;
  Sprechmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _druck = Offset.zero, _rohr = Offset.zero, _lupe = Offset.zero;
  _Zug _zug = _Zug.nichts;
  bool _ende = false, _geuebt = false;
  double _seitNein = 9, _weg = 0;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.3, const Duration(milliseconds: 700));
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz
      ..einmalStopp()
      ..musikWeichen(1, const Duration(milliseconds: 1200));
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  static const _irgendwer = LookDef(coat: '#5b5148', skin: '#e6bd9c', hair: '#6b5442');

  LookDef _look(Sprechgast g) {
    if (g.aussehen case final Map<dynamic, dynamic> j) return LookDef.fromJson(j.cast<String, dynamic>());
    return (g.wer.isEmpty ? null : widget.leute?.call(g.wer)?.look) ?? _irgendwer;
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel || _spiel.gaeste.isEmpty) return;
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Sprechplan(frei, flaeche, _spiel.gaeste.length);
    _maler?.dispose();
    _maler = Sprechmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide), looks: [for (final g in _spiel.gaeste) _look(g)]);
    _rohr = p.rohr.center;
    _lupe = p.lupe.center;
    if (erst) _zeiger = p.bild.center;
  }

  // ------------------------------------------------------------------- Finger

  /// Die nächste Stelle, an der es etwas zu finden gibt. [horcht] sucht nur die für das Hörrohr oder nur die für die Lupe.
  Sprechort? _ortBei(Offset p, double weit, {bool? horcht}) {
    final s = _spiel;
    if (!s.sitztFest || s.gast.karte != null) return null;
    Sprechort? o;
    var nah = weit;
    for (final b in s.gast.befunde) {
      if (horcht != null && b.ort.horcht != horcht) continue;
      final d = (_maler!.stelle(s.sitzt, b.ort) - p).distance;
      if (d < nah) (nah, o) = (d, b.ort);
    }
    return o;
  }

  @override
  void druecke(Offset p) {
    _zeiger = _druck = p;
    _weg = 0;
    lebe();
    _spiel.laut();
  }

  @override
  void bewege(Offset p) {
    final von = _zeiger;
    _zeiger = p;
    lebe();
    if (!gedrueckt || _spiel.fertig) return;
    _weg += (p - von).distance;
    final q = _plan!;
    if (_zug == _Zug.nichts && _weg > 0.8) {
      final a = _druck;
      if (q.rohr.inflate(1).contains(a)) {
        _zug = _Zug.rohr;
      } else if (q.lupe.inflate(1).contains(a)) {
        _zug = _Zug.lupe;
      } else if (q.karte.contains(a)) {
        _zug = _Zug.karte;
      } else if (q.bild.contains(a)) {
        // Mitten auf dem Patienten kommt mit, was dort zuletzt lag.
        _zug = (_spiel.ort ?? _ortBei(a, 99))?.horcht ?? true ? _Zug.rohr : _Zug.lupe;
      }
      if (_zug != _Zug.nichts) _klinge(_zug == _Zug.karte ? 'karte' : 'regung_finger', 0.35);
    }
    if (_zug == _Zug.rohr || _zug == _Zug.lupe) {
      final o = _ortBei(_spitze, q.linse * 0.75, horcht: _zug == _Zug.rohr);
      if (o != null || (_spiel.ort != null && _ortBei(_spitze, q.linse * 1.05) != _spiel.ort)) _spiel.untersuche(o, _hoere);
    }
  }

  /// Unter dem Finger sieht man nichts, darum liegt das Werkzeug ein Stück darüber.
  Offset get _spitze => zeigerSichtbar ? _zeiger : _zeiger - Offset(0, _plan!.hoch ? 3.4 : 1.6);

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel, q = _plan!, zug = _zug;
    _zug = _Zug.nichts;
    if (s.fertig) return;
    if (zug == _Zug.karte) {
      if (q.bild.inflate(1).contains(p)) {
        s.hefte(_hoere);
      } else {
        _klinge('karte', 0.25);
      }
      return;
    }
    if (zug != _Zug.nichts) return;
    if (q.vor.inflate(1.2).contains(p)) return s.blaettere(1, _hoere);
    if (q.zurueck.inflate(1.2).contains(p)) return s.blaettere(-1, _hoere);
    if (q.heften.inflate(1).contains(p)) {
      if (s.gast.karte != null) melde(L.of(context).handgriff_sprechstunde_vergeben);
      return s.hefte(_hoere);
    }
    final i = q.leute.indexWhere((r) => r.inflate(0.5).contains(p));
    if (i >= 0) return s.setze(i, _hoere);
    for (final (r, horcht) in [(q.rohr, true), (q.lupe, false)]) {
      if (!r.contains(p)) continue;
      final da = s.gast.befunde.where((b) => b.ort.horcht == horcht), neu = da.where((b) => !s.gast.gesehen.contains(b.ort) && b.ort != s.ort);
      if (da.isEmpty) return melde(L.of(context).handgriff_sprechstunde_nichts);
      return s.untersuche((neu.firstOrNull ?? da.first).ort, _hoere);
    }
    if (q.bild.contains(p)) {
      if (_ortBei(p, q.linse * 1.1) case final o?) s.untersuche(o, _hoere);
    }
  }

  @override
  void verwerfe() => _zug = _Zug.nichts;

  void _folge() {
    if (!zeigerSichtbar) return;
    final s = _spiel, p = _plan!;
    if (s.fertig) return;
    final offen = s.gast.befunde.where((b) => !s.gast.gesehen.contains(b.ort));
    // Einmal hinhören, dann ist die Karte dran.
    _zeiger = s.gast.gesehen.isEmpty && offen.isNotEmpty ? _maler!.stelle(s.sitzt, offen.first.ort) : p.heften.center;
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

  void _hoere(Sprechsagt was) {
    final l = L.of(context), s = _spiel, g = s.gast;
    switch (was) {
      case Sprechsagt.setzt:
        Haptics.selection();
        Klang.instanz.einmalStopp();
        if (s.davor >= 0) _klinge('regung_stuhl', 0.4, 1, 260);
        if (!g.gegruesst && g.sagt.isNotEmpty) {
          g.gegruesst = true;
          melde(g.sagt, wer: g.wer.isEmpty ? null : g.wer);
        } else if (s.davor >= 0) {
          melde(null);
        }
        ruheTasten();
        _folge();
      case Sprechsagt.horcht:
        Haptics.light();
        Klang.instanz.einmalStopp();
        if (!s.ort!.horcht) _klinge('regung_glas', 0.25, 1.2);
      case Sprechsagt.befund:
        Haptics.selection();
        _geuebt = true;
        melde(s.befund!.text);
        _folge();
      case Sprechsagt.blaettert:
        Haptics.selection();
        _klinge('blatt', 0.35, 1.1);
      case Sprechsagt.passt:
        Haptics.medium();
        Klang.instanz.einmalStopp();
        _klinge('stempel', 0.45);
        zeigeEffekt(_plan!.leute[s.sitzt].center, funkeln: true);
        melde(null);
        ruheTasten();
      case Sprechsagt.nein:
        Haptics.light();
        _seitNein = 0;
        _klinge('pech', 0.3);
        melde(l.handgriff_sprechstunde_falsch);
        if (zeigerSichtbar) s.weiterNachFehler();
      case Sprechsagt.geschafft:
        melde(null);
        Haptics.medium();
        _klinge('erfolg', 0.4);
        ruheTasten();
    }
  }

  /// Was gerade am Hörrohr zu hören ist, von [von] bis [bis] Sekunden.
  void _lausche(Sprechbefund b, double von, double bis) {
    // Wahr, wenn in diesem Augenblick [ab] erreicht ist, alle [dauer] Sekunden wieder.
    bool jetzt(double ab, double dauer) => bis >= ab && ((bis - ab) / dauer).floor() != ((von - ab) / dauer).floor();
    switch (b.ort) {
      case Sprechort.herz:
        final (schlaege, dauer) = herztakte[b.art] ?? herztakte['ok']!;
        for (final (i, (ab, a)) in schlaege.indexed) {
          if (jetzt(ab, dauer) || (von == 0 && ab == 0)) _klinge('hand_herzton', 0.8 * a, i.isEven ? 1 : 1.12);
        }
      case Sprechort.lunge:
        if (jetzt(0, 2.15) || von == 0) _klinge(b.art == 'ok' || b.art == 'frosch' ? 'hand_atem' : 'hand_giemt', b.art == 'frosch' ? 0.4 : 0.8);
        if (b.art == 'frosch' && jetzt(0.6, 1.2)) _klinge('hand_ratsche', 0.5, 0.5);
        if (b.art == 'regen' && jetzt(1.35, 4.3)) _klinge('probe_husten', 0.35);
      case Sprechort.bauch:
        switch (b.art) {
          case 'rennen':
            if (von == 0) Klang.instanz.einmal('szene_hufe', laut: 0.5);
          case 'wecker':
            if (jetzt(0, 0.5) || von == 0) _klinge('ticken', 0.5);
          case 'falter':
            if (jetzt(0.1, 0.42)) _klinge('regung_seide', 0.3, 1.2);
          case 'knurrt':
            if (jetzt(0, 1.7) || von == 0) _klinge('hand_magen', 0.9, 0.85);
          default:
            if (jetzt(0.4, 3.4)) _klinge('hand_magen', 0.25, 1.2);
        }
      case Sprechort.stirn:
        if (b.art == 'gewitter' && von == 0) _klinge('donner', 0.16);
      case Sprechort.hand:
        if (b.art == 'butter' && von == 0) _klinge('hand_zisch', 0.16);
      case Sprechort.augen || Sprechort.ohr:
        break;
    }
  }

  void _tipp() {
    final erst = _spiel.glimmt == null;
    _spiel.tipp(_hoere);
    if (erst && !_spiel.fertig) melde(L.of(context).handgriff_sprechstunde_tipp);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (_plan == null || s.gaeste.isEmpty) return true;
    s.beginne(_hoere);
    _maler!.vorbereiten();
    (int, int, bool) merke() => (s.sitzt, s.erledigt, s.seitEnde > 1.1);
    final vorher = merke(), von = s.ort == null ? 0.0 : s.seitOrt, ort = s.ort;
    s.schritt(dt, _hoere);
    if (s.ort != null && s.ort == ort && s.seitOrt < 6.5) _lausche(s.befund!, von, s.seitOrt);
    // Wer genug gehört hat, legt das Hörrohr von selbst weg.
    if (_zug == _Zug.nichts && s.ort != null && s.seitOrt > 7) s.untersuche(null, _hoere);
    _seitNein += dt;
    final p = _plan!, zu = math.min(1.0, dt * 13);
    Offset ziel(bool horcht, Offset heim) {
      if (_zug == (horcht ? _Zug.rohr : _Zug.lupe)) return _spitze;
      return s.ort != null && s.ort!.horcht == horcht ? _maler!.stelle(s.sitzt, s.ort!) : heim;
    }

    _rohr = Offset.lerp(_rohr, ziel(true, p.rohr.center), zu)!;
    _lupe = Offset.lerp(_lupe, ziel(false, p.lupe.center), zu)!;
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
      auftrag: widget.szene.text('auftrag', l.handgriff_sprechstunde_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.fertig ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.erledigt}/${s.gaeste.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Sprechplan.teil,
      meldung: meldung ?? (_geuebt || s.fertig ? null : l.handgriff_sprechstunde_anfang),
      fertig: s.fertig && s.seitEnde > 1.1 ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('sprechstunde-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('sprechstunde-flaeche'), maler: () => _Maler(this, l.handgriff_sprechstunde_heften)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, this.heften) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _SprechstundeState z;
  final String heften;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, t = z.zeit.value;
    if (s.gaeste.isEmpty || z._maler == null) return;
    final m = z._maler!, nein = (1 - z._seitNein / 0.9).clamp(0.0, 1.0), rohr = z._zug == _Zug.rohr || (s.ort?.horcht ?? false), lupe = z._zug == _Zug.lupe || (s.ort != null && !s.ort!.horcht);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    m
      ..patient(c, t, nein: nein)
      ..reihe(c, t)
      ..ablagen(c)
      ..ringe(c, t);
    if (!lupe) m.lupe(c, z._lupe, t, benutzt: false);
    m.hoerrohr(c, z._rohr, t, benutzt: rohr);
    if (rohr) m.hoerbild(c, z._rohr, t);
    if (lupe) m.lupe(c, z._lupe, t, benutzt: true);
    m.karte(c, t, z._zug == _Zug.karte ? z._zeiger - z._plan!.karte.center : Offset.zero, heften: heften, gezogen: z._zug == _Zug.karte, nein: nein);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
