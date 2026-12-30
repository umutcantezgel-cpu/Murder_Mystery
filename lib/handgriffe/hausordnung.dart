import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../game/scene/palette.dart' show parseHex;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/hausordnung.dart';
import 'bild/mime.dart';
import 'handgriff.dart';
import 'hausordnung_spiel.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Eine Hausordnung beim Wort nehmen: Regeln auf Dinge legen, beweisen, dass sie gelten, und stempeln lassen ([HausordnungSpiel]).
class Hausordnung extends StatefulWidget {
  const Hausordnung({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Hausordnung> createState() => _HausordnungState();
}

enum _Griff { nichts, tafel, rollt, karte, zimmer }

class _HausordnungState extends HandgriffZustand<Hausordnung> {
  late final _spiel = HausordnungSpiel(widget.szene);

  /// Für Tests.
  HausordnungSpiel get spiel => _spiel;
  Ordnungsplan get plan => _plan!;
  double get rollen => _rollen;
  void zeigeKarte(int i) => _rollen = _rollziel = _plan!.zeigt(i, _rollen);

  Ordnungsplan? _plan;
  Ordnungsmaler? _maler;
  Mime? _wer;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _anfang = Offset.zero;
  _Griff _griff = _Griff.nichts;

  /// Die Karte in der Hand, die angetippte Karte und worüber sie gerade schwebt.
  int? _hand, _wahl;
  String? _ueber;
  double _rollen = 0, _rollziel = 0, _schwung = 0, _redet = 0, _tropfen = 0;
  bool _begonnen = false, _angesehen = false, _ende = false;
  Haltung? _von, _letzte;
  String _zuletzt = '';
  double _weich = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _maler?.dispose();
    _wer?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  String get _person => widget.szene.text('wer');

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Ordnungsplan(frei, flaeche, _spiel), d = math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide), l = L.of(context);
    _maler?.dispose();
    _maler = Ordnungsmaler(p, dichte: d, stempel: l.handgriff_hausordnung_stempel, tage: l.handgriff_hausordnung_tage.split(','));
    final look = widget.leute?.call(_person)?.look ?? const LookDef();
    _wer?.dispose();
    _wer = Mime(look, p.breit * p.k, d, haut: parseHex(look.skin));
    _rollen = _rollziel = _rollen.clamp(0, p.weit);
    if (!_begonnen) _zeiger = p.karte(0, 0).center;
  }

  // ------------------------------------------------------------------- Finger

  int? _karte(Offset p) {
    if (!_plan!.tafel.contains(p)) return null;
    for (var i = 0; i < _spiel.regeln.length; i++) {
      if (_plan!.karte(i, _rollen).inflate(0.5).contains(p)) return i;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    _zeiger = _anfang = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    _griff = _Griff.nichts;
    _schwung = 0;
    if (_spiel.geschafft) return;
    _griff = _plan!.tafel.contains(p) ? _Griff.tafel : _Griff.zimmer;
    _hand = _griff == _Griff.tafel ? _karte(p) : null;
  }

  @override
  void bewege(Offset p) {
    final um = p - _zeiger;
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    final plan = _plan!, weg = p - _anfang;
    if (_griff == _Griff.tafel && weg.distance > 1.4) {
      // Quer zur Tafel zieht man die Karte heraus, längs rollt man sie.
      final heraus = plan.hoch ? -weg.dy : -weg.dx, laengs = plan.hoch ? weg.dx.abs() : weg.dy.abs();
      if (_hand != null && !_gesperrt(_hand!) && (heraus > laengs * 0.8 || plan.weit == 0)) {
        _griff = _Griff.karte;
        _wahl = null;
        _spiel.zurueck();
        Haptics.selection();
        _klinge('hand_blatt', 0.4, 1.1);
        setState(() {});
      } else {
        _griff = _Griff.rollt;
      }
    }
    switch (_griff) {
      case _Griff.rollt:
        final d = plan.hoch ? um.dx : um.dy;
        _rollen = _rollziel = (_rollen - d).clamp(0, plan.weit);
        _schwung = _schwung * 0.5 - d * 30;
      case _Griff.karte:
        final war = _ueber;
        _ueber = plan.raum.contains(p) ? plan.treffer(p) : null;
        if (_ueber != war && _ueber != null) Haptics.selection();
      case _:
        break;
    }
  }

  bool _gesperrt(int i) => _spiel.regeln[i].erlaubt;

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final war = _griff, i = _hand, plan = _plan!;
    _griff = _Griff.nichts;
    _hand = null;
    _ueber = null;
    if (war == _Griff.karte && i != null) {
      _lege(i, plan.raum.contains(p) ? plan.treffer(p) : null);
    } else if (war == _Griff.tafel && i != null) {
      _waehle(i);
    } else if (war == _Griff.zimmer && kurz && plan.raum.contains(p)) {
      final was = plan.treffer(p);
      if (was != null) {
        if (_wahl case final w?) {
          _lege(w, was);
        } else {
          _zeige(was);
        }
      }
    }
    setState(() {});
  }

  @override
  void verwerfe() {
    _griff = _Griff.nichts;
    _hand = null;
    _ueber = null;
  }

  void _waehle(int i) {
    final r = _spiel.regeln[i];
    Haptics.selection();
    _rollziel = _plan!.zeigt(i, _rollen);
    if (r.erlaubt) return melde(L.of(context).handgriff_hausordnung_schon);
    _spiel.zurueck();
    _wahl = _wahl == i ? null : i;
    _klinge('hand_blatt', 0.3, 1.3);
    if (_wahl != null) Vorleser.lies(context, r.text);
  }

  void _lege(int i, String? was) {
    final r = _spiel.regeln[i];
    _wahl = null;
    // Wer die Regel dem Wachdienst hinhält, hat noch nicht gesagt, wofür.
    final k = _spiel.lege(r, was == 'person' && r.ding != null && !r.abgelehnt ? null : was);
    if (k == null) {
      _klinge('hand_blatt', 0.25, 0.9);
      if (was == 'person') melde(L.of(context).handgriff_hausordnung_wofuer);
      return;
    }
    _hoere(k, r);
  }

  void _zeige(String was) {
    final s = _spiel;
    if (was == 'person' && s.offen != null) {
      _rede(s.fragetext);
      return;
    }
    final r = s.offen, k = s.zeige(was);
    if (k == Ordnungsklang.schaut) {
      _angesehen = true;
      Haptics.selection();
      final (n, laut, hoehe) = switch (was) {
        'fenster' => ('regung_glas', 0.24, 0.9),
        'streifen' => ('hand_blatt', 0.34, 1.6),
        'uhr' => ('rasten', 0.34, 1.2),
        'kalender' => ('hand_blatt', 0.3, 1.1),
        'vorhang' => ('regung_stoff', 0.4, 0.9),
        'lampe' => ('regung_glas', 0.2, 1.5),
        'decke' => ('hand_platsch', 0.24, 1.5),
        'ofen' => ('hand_eisen', 0.24, 0.9),
        'person' => ('eigen_raeusper', 0.4, 1.1),
        _ => ('diele', 0.24, 1.3),
      };
      _klinge(n, laut, hoehe);
      final t = s.sehen[was] ?? '';
      if (t.isNotEmpty) melde(t);
    } else if (k != null) {
      _hoere(k, r!);
    }
  }

  void _rad(double d) {
    _rollziel = (_rollziel + d.sign * 9).clamp(0, _plan!.weit);
    lebe();
  }

  @override
  bool taste(KeyEvent e) {
    final d = switch (e.logicalKey) {
      LogicalKeyboardKey.pageUp => -1.0,
      LogicalKeyboardKey.pageDown => 1.0,
      _ => null,
    };
    if (d == null) return false;
    if (e is! KeyUpEvent) _rad(d * 1);
    return true;
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _rede(String t) {
    if (t.isEmpty) return;
    _redet = 0.6 + t.length * 0.045;
    melde(t, wer: _person);
  }

  String _einer(String feld, String sonst) {
    final l = widget.szene.worte(feld);
    return l.isEmpty ? sonst : l[_spiel.fehler % l.length];
  }

  void _hoere(Ordnungsklang was, Paragraf r) {
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Ordnungsklang.frage || Ordnungsklang.weiter:
        Haptics.light();
        _klinge(was == Ordnungsklang.frage ? 'zettel' : 'rasten', 0.4);
        _rede(s.fragetext);
      case Ordnungsklang.genehmigt:
        ruheTasten();
        Haptics.medium();
        _klinge('stempel', 0.7, 1, 290);
        Klang.instanz.taste(62 + s.erlaubt * 3, art: 'klavier', laut: 0.34, nach: const Duration(milliseconds: 900));
        if (s.geschafft) _klinge('erfolg', 0.35, 1, 1300);
        _rede(r.gut);
      case Ordnungsklang.nein:
        Haptics.light();
        _klinge('eigen_raeusper', 0.4, 1.1);
        _rede(r.nein.isEmpty ? l.handgriff_hausordnung_nichts : r.nein);
      case Ordnungsklang.falschding:
        Haptics.light();
        _klinge('eigen_raeusper', 0.35, 1.1);
        _rede(_einer('falschding', l.handgriff_hausordnung_falschding));
      case Ordnungsklang.falschzeichen:
        Haptics.light();
        _klinge('diele', 0.3, 1.2);
        _rede(_einer('falschzeichen', l.handgriff_hausordnung_falschzeichen));
      case Ordnungsklang.stimmtnicht:
        Haptics.light();
        _klinge('eigen_seufzt', 0.4, 1.1);
        _rede(_einer('stimmtnicht', l.handgriff_hausordnung_stimmtnicht));
      case Ordnungsklang.schon:
        melde(l.handgriff_hausordnung_schon);
      case Ordnungsklang.schaut || Ordnungsklang.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _begonnen = true;
    _wahl = null;
    final l = L.of(context), offen = _spiel.offen;
    final (was, r) = _spiel.tipp();
    if (r != null) {
      if (was == Ordnungsklang.stimmtnicht) {
        melde(l.handgriff_hausordnung_tippweg);
      } else if (was != null) {
        _hoere(was, r);
      } else {
        melde(offen != null ? l.handgriff_hausordnung_tippbeweis : l.handgriff_hausordnung_tippkarte);
        if (offen == null) _rollziel = _plan!.zeigt(_spiel.regeln.indexOf(r), _rollen);
      }
    }
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  Haltung _haltung() {
    final s = _spiel;
    final was = s.seitStempel < 1
        ? 'stempelt'
        : s.geschafft
        ? 'froh'
        : s.offen != null
        ? 'frage'
        : s.seitNein < 2.4
        ? 'nein'
        : 'wartet';
    if (was != _zuletzt) {
      _von = _zuletzt.isEmpty || was == 'stempelt' ? null : _letzte;
      _weich = 0;
      _zuletzt = was;
    }
    final h = wacht(_wer!, zeit.value, was: was, seit: s.seitStempel, redet: _redet > 0);
    return _letzte = _von == null || _weich >= 1 ? h : Haltung.mische(_von!, h, Curves.easeInOut.transform(_weich));
  }

  @override
  bool schritt(double dt) {
    final p = _plan;
    if (p == null) return true;
    final zu = _spiel.fertig;
    _spiel.schritt(dt);
    _redet = math.max(0, _redet - dt);
    _weich = math.min(1, _weich + dt / 0.24);
    if (_griff != _Griff.rollt) {
      if (_schwung.abs() > 1) {
        _rollziel = _rollen = (_rollen + _schwung * dt).clamp(0, p.weit);
        _schwung *= math.exp(-dt * 5);
      } else {
        _rollen += (_rollziel - _rollen) * (1 - math.exp(-dt * 12));
      }
    }
    // Mit Tasten rollt die Tafel von selbst, wenn der Zeiger an ihren Rand kommt.
    if (zeigerSichtbar && p.weit > 0 && p.tafel.contains(_zeiger) && _griff != _Griff.karte) {
      final v = p.hoch ? _zeiger.dx / p.g.width : (_zeiger.dy - p.tafel.top) / p.tafel.height;
      if (v < 0.12 || v > 0.88) _rollziel = (_rollziel + (v < 0.5 ? -1 : 1) * 36 * dt).clamp(0, p.weit);
    }
    if (_spiel.zimmer.tropft ?? false) {
      _tropfen += dt;
      if (_tropfen > 6) {
        _tropfen = 0;
        _klinge('hand_platsch', 0.1, 1.8);
      }
    }
    if (zu != _spiel.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : !_begonnen
        ? widget.szene.text('anfang', l.handgriff_hausordnung_hilfe)
        : s.offen != null
        ? '${s.fragetext} ${l.handgriff_hausordnung_beweis}'
        : _wahl != null
        ? l.handgriff_hausordnung_wofuer
        : s.erlaubt == 0
        ? (_angesehen ? l.handgriff_hausordnung_hilfe : l.handgriff_hausordnung_umsehen)
        : '';
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_hausordnung_auftrag),
      stand: s.geschafft ? null : '${s.erlaubt} / ${s.gesucht.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Ordnungsplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('hausordnung-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('hausordnung-flaeche'), maler: () => _Maler(this), onRad: _rad),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _HausordnungState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, m = z._maler!, p = z._plan!, t = z.zeit.value;
    double wirkt(String ding) => s.wirkt && s.erlaubtFuer(ding) != null ? Curves.easeInOut.transform(s.wirkung) : 0;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Rect.fromLTWH(0, 0, m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(p.raum, Radius.circular(p.k)))
      ..translate(p.raum.left, p.raum.top)
      ..scale(p.k);
    m
      ..lebendes(c, t, wirkt)
      ..dunkel(c, math.min(1, (wirkt('lampe') + wirkt('vorhang')) * 0.7));
    _wachdienst(c, m, p);
    final hin = s.hilfe > 0 ? (s.offen != null ? Zimmer.zeichen[s.frage] : s.naechste?.ding) : null;
    if (!s.geschafft) {
      if (s.wirkt || s.hilfe > 0) {
        for (final d in s.gewuenscht) {
          if (s.erlaubtFuer(d) == null && (s.wirkt || d == hin)) m.anhaenger(c, p.schein(d), t);
        }
      }
      if (hin != null) m.schimmer(c, hin, t);
      if (z._ueber case final u?) m.schimmer(c, u, 0.3, farbe: const Color(0xFFFFFFFF));
    }
    for (final r in s.regeln) {
      if (!r.erlaubt) continue;
      final ziel = p.schein(r.ding!), neu = r == s.gestempelt, seit = neu ? s.seitStempel : 9.0;
      final flug = Curves.easeInOutCubic.transform(((seit - 0.6) / 0.6).clamp(0, 1)), o = Offset.lerp(p.ablage, ziel, flug)! - Offset(0, 7 * math.sin(flug * math.pi));
      m.schein(c, o, r.nr, g: 0.92 + 0.5 * math.sin(flug * math.pi), dreh: seit < 0.6 ? 0.04 : 0.06 * math.sin(t * 1.3 + r.nr) + 0.5 * math.exp(-(seit - 0.6) * 2.4) * math.sin((seit - 0.6) * 9), tinte: ((seit - 0.3) / 0.08).clamp(0, 1));
    }
    if (s.offen case final r?) {
      c
        ..save()
        ..translate(p.ablage.dx, p.ablage.dy - 1)
        ..scale(1 / p.k);
      m.karte(c, s.regeln.indexOf(r), Rect.fromCenter(center: Offset.zero, width: 12 * p.k, height: 12 * p.k * p.kb.height / p.kb.width), dreh: -0.05);
      c.restore();
    }
    c.restore();
    final offen = s.offen == null ? null : s.regeln.indexOf(s.offen!), hand = z._griff == _Griff.karte ? z._hand : null;
    m.regeln(c, z._rollen, ohne: hand ?? offen, gewaehlt: z._wahl, leuchtet: s.hilfe > 0 && s.offen == null && s.naechste != null ? s.regeln.indexOf(s.naechste!) : null, t: t);
    if (hand != null) {
      final b = p.kb * (z._ueber == null ? 0.86 : 0.62);
      m.karte(c, hand, Rect.fromCenter(center: z._zeiger - Offset(0, z.finger ? b.height * 0.42 : 0), width: b.width, height: b.height), dreh: -0.05);
    }
    if (!z._begonnen) maleTippRing(c, p.karte(0, 0).center, t, r: 5);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  void _wachdienst(Canvas c, Ordnungsmaler m, Ordnungsplan p) {
    final w = z._wer!, h = z._haltung(), b = p.breit, q = w.masse;
    final o = Offset(p.px - b / 2, Ordnungsplan.pult - b / 100 * (q.hoch + (q.schulterY + 32 - 50) * q.mass));
    w.male(
      c,
      o,
      b,
      h,
      davor: () {
        // Das Pult gehört ins Zimmer, nicht zur Büste.
        c
          ..save()
          ..translate(-h.weg.dx, -h.weg.dy)
          ..translate(50, 50)
          ..scale(1 / q.mass)
          ..translate(-50, -q.hoch)
          ..scale(100 / b)
          ..translate(-o.dx, -o.dy);
        m.pult(c, stempel: z._zuletzt != 'stempelt');
        c.restore();
        if (z._zuletzt == 'stempelt') {
          c
            ..save()
            ..translate(h.b.dx - 1, h.b.dy + 3)
            ..rotate(h.hb.w + 1.5);
          Ordnungsmaler.stempelding(c, 1.5);
          c.restore();
        }
      },
    );
  }

  @override
  bool shouldRepaint(_Maler oldDelegate) => true;
}
