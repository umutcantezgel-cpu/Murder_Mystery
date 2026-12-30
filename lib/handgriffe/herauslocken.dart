import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/herauslocken.dart';
import 'handgriff.dart';
import 'herauslocken_spiel.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Eine Straße voll geschlossener Türen: horchen, das Richtige aussuchen und es vor der Tür wirklich tun ([HerauslockSpiel]).
class Herauslocken extends StatefulWidget {
  const Herauslocken({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Herauslocken> createState() => _HerauslockenState();
}

class _HerauslockenState extends HandgriffZustand<Herauslocken> {
  late final _spiel = HerauslockSpiel(widget.szene);

  /// Für Tests.
  HerauslockSpiel get spiel => _spiel;
  Lockplan get plan => _plan!;

  Lockplan? _plan;
  Lockmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _ende = false, _geuebt = false;
  int _nein = -1, _horcht = -1;
  double _seitNein = 9, _seitOhr = 9, _naechsterTon = 0;
  int _ton = 0;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.35, const Duration(milliseconds: 700));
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

  static const _irgendwer = LookDef(coat: '#5b5148', skin: '#e6bd9c', hair: '#6b5442');

  List<LookDef> _looks(Locktuer t) {
    LookDef? von(Object? j) => j is Map<dynamic, dynamic> ? LookDef.fromJson(j.cast<String, dynamic>()) : null;
    final eigene = t.aussehen is List ? [for (final j in t.aussehen! as List) ?von(j)] : [?von(t.aussehen)];
    if (eigene.isNotEmpty) return eigene;
    return [(t.wer.isEmpty ? null : widget.leute?.call(t.wer)?.look) ?? _irgendwer];
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Lockplan(frei, flaeche, _spiel.tueren.length, _spiel.mittel.length);
    _maler?.dispose();
    _maler = Lockmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide), leute: [for (final t in _spiel.tueren) _looks(t)], schnee: widget.szene.text('wetter') == 'schnee');
    if (erst) _zeiger = p.haeuser.first.tuer.center;
  }

  // ------------------------------------------------------------------- Finger

  int _hausBei(Offset p) => _plan!.haeuser.indexWhere((h) => h.r.contains(p));
  int _karteBei(Offset p) => _plan!.karten.indexWhere((r) => r.inflate(0.4).contains(p));
  bool get _nah => _spiel.lage == Locklage.davor || _spiel.lage == Locklage.wartet;

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    final s = _spiel..eile();
    if (s.vonSelbst) return;
    if (s.lage == Locklage.davor && _plan!.unten.contains(p) && !_plan!.weg.contains(p)) {
      s.halte(_hoere);
      s.tippe(_hoere);
      // Mit Tasten gibt es kein Hin und Her, da wedelt jeder Druck ein Stück.
      if (zeigerSichtbar) {
        for (var i = 0; i < 2; i++) {
          s.wedle(9, _hoere);
        }
      }
      return;
    }
    if (s.lage == Locklage.strasse) {
      final i = _karteBei(p);
      if (i >= 0) s.nimm(i, _hoere);
    }
  }

  @override
  void bewege(Offset p) {
    final von = _zeiger;
    _zeiger = p;
    lebe();
    if (gedrueckt && _spiel.lage == Locklage.davor && !_spiel.vonSelbst) _spiel.wedle((p - von).distance, _hoere);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel;
    if (s.vonSelbst) return;
    if (s.haelt) return s.lasse(_hoere);
    if (_nah && kurz && _plan!.weg.inflate(1).contains(p)) {
      s.nimm(s.hand!, _hoere);
      return;
    }
    // Eine Karte darf man auch bis vor die Tür ziehen.
    final j = _hausBei(p);
    if (j >= 0) s.geh(j, _hoere);
  }

  @override
  void verwerfe() => _spiel.haelt ? _spiel.lasse(_hoere) : null;

  void _folge() {
    if (!zeigerSichtbar) return;
    final s = _spiel, p = _plan!;
    if (s.lage == Locklage.davor) _zeiger = p.mitte;
    if (s.lage != Locklage.strasse) return;
    final zu = [for (var i = 0; i < s.tueren.length; i++) if (!s.tueren[i].offen) i], da = [for (var i = 0; i < s.mittel.length; i++) if (!s.mittel[i].fertig) i];
    if (zu.isEmpty || da.isEmpty) return;
    // Erst horchen, dann etwas nehmen, dann zur Tür.
    if (s.hand != null) {
      _zeiger = p.haeuser[zu.firstWhere((j) => !s.tueren[j].versucht.contains(s.nimmt!.id), orElse: () => zu.first)].tuer.center;
    } else {
      final still = zu.where((j) => !s.tueren[j].gelauscht);
      _zeiger = still.isNotEmpty ? p.haeuser[still.first].tuer.center : p.karten[da.first].center;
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

  double _sagt(String text, String wer) {
    melde(text.isEmpty ? null : text, wer: wer.isEmpty ? null : wer);
    return (Vorleser.dauer(context, text, wer: wer.isEmpty ? null : wer)?.inMilliseconds ?? text.length * 52) / 1000 + 0.6;
  }

  /// Was man durch die Tür hört.
  void _horche(String tut) {
    switch (tut) {
      case 'backt':
        _klinge('hand_teig', 0.5);
        _klinge('hand_teig', 0.4, 0.9, 700);
      case 'misst':
        for (var i = 0; i < 3; i++) {
          _klinge('rasten', 0.4, 0.8 + 0.1 * i, 240 * i);
        }
        _klinge('stift', 0.4, 1, 900);
      case 'schraubt':
        _klinge('hand_ratsche', 0.45);
        _klinge('hand_schraube', 0.5, 0.9, 600);
      case 'blaettert':
        _klinge('blatt', 0.45);
        _klinge('eigen_seufzt', 0.4, 1, 800);
      case 'schlaeft':
        _klinge('eigen_seufzt', 0.35, 0.7);
        _klinge('eigen_seufzt', 0.3, 0.65, 1500);
      case 'schach':
        _klinge('regung_finger', 0.4);
        _klinge('knopf', 0.3, 0.7, 1100);
      case 'strickt':
        for (var i = 0; i < 5; i++) {
          _klinge('nadel', 0.35, 1.1, 230 * i);
        }
      case 'giesst':
        _klinge('hand_giesst', 0.55);
        _klinge('hand_giesst', 0.45, 1.08, 1300);
      case 'telefoniert':
        _klinge('telefon', 0.25, 0.9);
      case 'tanzt':
        for (var i = 0; i < 6; i++) {
          _klinge('regung_fuss', i % 3 == 0 ? 0.5 : 0.25, 1, 330 * i);
        }
      case 'geigt':
        for (final (i, n) in const [67, 69, 71, 70].indexed) {
          Klang.instanz.taste(n, art: 'faden', laut: 0.35, nach: Duration(milliseconds: 420 * i));
        }
      default:
        _klinge('regung_geschirr', 0.4);
        _klinge('regung_geschirr', 0.3, 1.1, 900);
    }
  }

  void _hoere(Locksagt was) {
    final l = L.of(context), s = _spiel, p = _plan!, t = s.tuer == null ? null : s.tueren[s.tuer!], m = s.nimmt;
    switch (was) {
      case Locksagt.lauscht:
        Haptics.selection();
        _horcht = s.tuer!;
        _seitOhr = 0;
        _horche(t!.tut);
        _sagt(t.lausch, '');
        _folge();
      case Locksagt.nimmt:
        Haptics.selection();
        _klinge('karte', 0.5);
        _horcht = -1;
        if (!_geuebt) melde(l.handgriff_herauslocken_tuer);
        _folge();
      case Locksagt.zurueck:
        ruheTasten();
        _folge();
      case Locksagt.davor:
        ruheTasten();
        _klinge('schritt_stein', 0.4);
        _horcht = -1;
        melde(switch (m!.art) {
          Lockart.rufen || Lockart.spielen => l.handgriff_herauslocken_halten,
          Lockart.duft => l.handgriff_herauslocken_wedeln,
          _ => l.handgriff_herauslocken_tippen,
        });
        _folge();
      case Locksagt.tut:
        Haptics.light();
        switch (m!.art) {
          case Lockart.klingel:
            _klinge('strab_klingel', 0.5, 1.15);
            if (s.zahl >= m.zahl) _klinge('ruettel', 0.4, 1.2, 160);
          case Lockart.bellen:
            _klinge('hand_wuff', 0.6, 0.95 + 0.04 * s.zahl);
          case Lockart.miau:
            _klinge('nacht_miau', 0.5, 1 + 0.06 * s.zahl);
          case Lockart.duft:
            _klinge('regung_stoff', 0.3);
          case Lockart.rufen:
            _klinge('eigen_raeusper', 0.3);
          case Lockart.spielen:
            _naechsterTon = 0;
            _ton = 0;
        }
      case Locksagt.zuleise:
        melde(m!.art == Lockart.rufen ? l.handgriff_herauslocken_leise : l.handgriff_herauslocken_halten);
      case Locksagt.verzaehlt:
        melde(m!.art == Lockart.miau ? l.handgriff_herauslocken_zweimal : l.handgriff_herauslocken_dreimal);
      case Locksagt.gelockt:
        ruheTasten();
        Haptics.medium();
        _geuebt = true;
        if (m!.art == Lockart.rufen) {
          _sagt(m.text, m.wer);
        } else {
          melde(null);
        }
        for (var i = 0; i < (s.passt ? 4 : 2); i++) {
          _klinge('schritte_innen', 0.3, 1, 500 + 260 * i);
        }
      case Locksagt.kommt:
        Haptics.medium();
        _klinge('tuer', 0.6, 1, 100);
        zeigeEffekt(p.haeuser[s.tuer!].tuer.center, funkeln: true);
        s.bleibt = math.max(2.2, _sagt(t!.kommt, t.wer));
      case Locksagt.nein:
        break;
      case Locksagt.sechs:
        _klinge('glocke', 0.5);
        _klinge('glocke', 0.45, 1, 900);
      case Locksagt.geschafft:
        melde(null);
        Haptics.medium();
        _klinge('erfolg', 0.4);
        ruheTasten();
    }
  }

  void _tipp() {
    final s = _spiel, erst = s.glimmt == null;
    s.tipp(_hoere);
    if (erst && s.glimmt != null) melde(L.of(context).handgriff_herauslocken_tipp);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (_plan == null || s.tueren.isEmpty || s.mittel.isEmpty) return true;
    (Locklage, int, bool) merke() => (s.lage, s.erledigt, s.seitEnde > 0.8);
    final vorher = merke(), tuer = s.tuer;
    s.schritt(dt, (was) {
      if (was == Locksagt.nein) {
        final t = s.tueren[tuer!];
        _nein = tuer;
        _seitNein = 0;
        Haptics.light();
        _klinge('pech', 0.3);
        _sagt(t.nein, t.wer);
        ruheTasten();
        _folge();
      }
      _hoere(was);
    });
    _seitNein += dt;
    _seitOhr += dt;
    // Die Drehorgel spielt, solange man dreht.
    if (s.haelt && s.nimmt?.art == Lockart.spielen && (_naechsterTon -= dt) <= 0) {
      const walzer = [67, 71, 74, 71, 74, 79, 78, 74, 71, 67];
      Klang.instanz.taste(walzer[_ton++ % walzer.length], art: 'spieluhr', laut: 0.5);
      _naechsterTon = 0.17;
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
      auftrag: widget.szene.text('auftrag', l.handgriff_herauslocken_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.fertig ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.erledigt}/${s.tueren.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Lockplan.teil,
      meldung: meldung ?? (_geuebt || s.lage != Locklage.strasse ? null : l.handgriff_herauslocken_anfang),
      fertig: s.fertig && s.seitEnde > 0.8 ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('herauslocken-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('herauslocken-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _HerauslockenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 5);
    if (s.tueren.isEmpty) return;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Lockmaler.bild(c, m.grund, Offset.zero & p.g);
    for (var i = 0; i < s.tueren.length; i++) {
      final waehlbar = s.lage == Locklage.strasse && s.hand != null && !s.tueren[i].offen;
      m.haus(
        c,
        i,
        t,
        schuettelt: z._nein == i ? (1.4 - z._seitNein).clamp(0.0, 1.0) : 0,
        ohr: z._horcht == i ? (z._seitOhr * 5).clamp(0.0, 1.0) * (4.2 - z._seitOhr).clamp(0.0, 1.0) : 0,
        an: s.glimmt?.tuer == i && s.lage == Locklage.strasse ? 0.55 + 0.45 * puls : (z._nah && s.tuer == i ? 1 : (waehlbar ? 0.25 + 0.3 * puls : 0)),
      );
    }
    Lockmaler.bild(c, m.vorn, Offset.zero & p.g);
    m.himmel(c, t);
    if (z._nah) {
      m.davor(c, t, z.zeigerSichtbar || s.vonSelbst ? p.mitte + Offset(math.sin(t * 7) * 3, 0) : z._zeiger);
    } else {
      for (var i = 0; i < s.mittel.length; i++) {
        m.karte(c, i, t, glimmt: s.glimmt?.mittel == i ? 0.5 + 0.5 * puls : 0);
      }
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar && !(z._nah && p.unten.contains(z._zeiger))) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
