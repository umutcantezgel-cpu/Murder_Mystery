import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bild/fabrikhof.dart';
import 'bild/faehrte.dart';
import 'bild/stift.dart' show rastere;
import 'faehrte_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Nachts mit der Laterne über einen Hof gehen und lesen, was der Schnee oder der Reif aufgeschrieben hat ([FaehrteSpiel]).
class Faehrte extends StatefulWidget {
  const Faehrte({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Faehrte> createState() => _FaehrteState();
}

class _FaehrteState extends HandgriffZustand<Faehrte> {
  late final _spiel = FaehrteSpiel(widget.szene);

  /// Für Tests.
  FaehrteSpiel get spiel => _spiel;
  Hofplan get plan => _plan!;

  /// Wo die Schilder liegen, bis man sie braucht: auf der Mauer.
  Offset schildplatz(int i) => _plan!.zu(Offset(36.0 + 5.4 * i, 49.8)) + const Offset(0, 1);

  Hofplan? _plan;
  Size? _groesse;
  ui.Image? _hof, _nacht;
  late final ui.Image _stempel = Hofmaler.stempel(), _fleck = Hofmaler.fleck();
  final _koepfe = <String, ui.Image>{};
  late final _schnee = widget.szene.text('boden', 'schnee') == 'schnee';

  Offset _zeiger = Offset.zero, _hand = Offset.zero, _marke = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Ein Schild ist in der Hand, oder angetippt und wartet auf seine Spur.
  bool _haelt = false, _gewaehlt = false;

  // Sanfte Übergänge.
  late final _da = [for (final s in _spiel.spuren) List.filled(s.drucke.length, 0.0)];
  double _auf = 0, _drin = 0, _geht = 0, _huepft = 1, _hebt = 0, _namen = 0;
  (int, int)? _unterLupe;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    for (final b in [_hof, _nacht, _stempel, _fleck, ..._koepfe.values]) {
      b?.dispose();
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
    _hof?.dispose();
    _nacht?.dispose();
    final p = _plan = Hofplan(frei, flaeche), k = einheit * math.min(dichte, 2.0);
    _hof = rastere(FaehrteSpiel.feld * (p.f * k), (c) {
      c.scale(p.f * k);
      Hofmaler.hof(c, schnee: _schnee, fabrik: _spiel.fabrik, dinge: widget.szene.liste('dinge'));
    });
    _nacht = rastere(flaeche * k * 0.5, (c) {
      c.scale(k * 0.5);
      _spiel.fabrik ? Fabrikhof.daecher(c, p) : Hofmaler.wald(c, p);
    });
    final px = Size.square(math.max(48, 7 * p.f * k));
    for (final s in _spiel.spuren) {
      if (s.wer.isEmpty || _koepfe.containsKey(s.wer)) continue;
      _koepfe[s.wer] = rastere(px, (c) => PortraitPainter(look: widget.leute?.call(s.wer)?.look ?? const LookDef(), background: false).paint(c, px));
    }
    if (!_begonnen) _zeiger = p.zu(_spiel.licht);
  }

  bool _amSchild(Offset p) => _spiel.phase == Faehrtenphase.folge && (p - schildplatz(_spiel.schilder.length) + const Offset(0, 3)).distance < 5;

  /// Der Finger soll nicht verdecken, was er beleuchtet.
  Offset _davor(Offset p) => finger && gezogen ? p - const Offset(0, 4) : p;

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_amSchild(p)) {
      _haelt = true;
      _hand = p;
      Haptics.selection();
      Klang.instanz.spiele('karte', laut: 0.4, spuerbar: false);
    } else if (_spiel.lupe == null && !_gewaehlt) {
      _spiel.leuchte(_plan!.von(p));
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_haelt) {
      _hand = p + const Offset(0, 1.6);
      _gewaehlt = false;
    }
    // Eine Maus leuchtet schon, wenn sie nur darüberfährt.
    if (gedrueckt || !finger) {
      if (gezogen && !_begonnen) setState(() => _begonnen = true);
      _spiel.leuchte(_plan!.von(_haelt ? _hand : _davor(p)));
      lebe();
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    if (_haelt) {
      _haelt = false;
      if (kurz) {
        setState(() => _gewaehlt = true);
      } else {
        _hoere(_spiel.stecke(_plan!.von(_hand)));
      }
      return;
    }
    if (!kurz) return;
    if (_gewaehlt) {
      final was = _spiel.stecke(_plan!.von(p));
      if (was != null) _gewaehlt = false;
      _hoere(was);
      return;
    }
    _hoere(_spiel.tippe(_plan!.von(p)));
  }

  @override
  void verwerfe() => _haelt = false;

  void _tritt() {
    final (i, k) = _spiel.zuletzt!;
    final s = _spiel.spuren[i], a = s.drucke[k];
    if (s.tier) {
      Klang.instanz.spiele('schritt_schnee', laut: 0.16, tonhoehe: 1.7, spuerbar: false);
    } else {
      // Links weich, rechts hart, wenn ein Stollen fehlt.
      final weich = s.luecke && a.links;
      Klang.instanz.spiele('schritt_schnee', laut: weich ? 0.3 : 0.55, tonhoehe: (_schnee ? 1 : 1.14) * (weich ? 1.16 : 0.96), spuerbar: false);
    }
    Haptics.selection();
  }

  String _nah(L l) {
    final (i, k) = _spiel.lupe!;
    final s = _spiel.spuren[i], a = s.drucke[k];
    if (s.lohnt(k) && s.lupe.isNotEmpty) return s.lupe;
    return switch (s.art) {
      'pfote' => l.handgriff_faehrte_pfote,
      'huf' => l.handgriff_faehrte_huf,
      'filz' => l.handgriff_faehrte_filz,
      'schuh' || 'absatz' => l.handgriff_faehrte_schuh,
      _ => a.links ? (s.luecke ? l.handgriff_faehrte_luecke : l.handgriff_faehrte_links) : l.handgriff_faehrte_rechts,
    };
  }

  void _hoere(Faehrtending? was) {
    if (was == null) return;
    final k = Klang.instanz, w = widget.szene, l = L.of(context), p = _plan!;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void sage(String t) => t.isEmpty ? null : melde(t);
    Offset ort() => p.zu(_spiel.spuren[_spiel.zuletzt!.$1].drucke[_spiel.zuletzt!.$2].ort);
    switch (was) {
      case Faehrtending.gelesen:
      case Faehrtending.tritt:
        _tritt();
        if (was == Faehrtending.tritt) _huepft = 0;
      case Faehrtending.halt:
        _tritt();
        sage(_spiel.spuren[_spiel.zuletzt!.$1].halt);
      case Faehrtending.spur:
        _tritt();
        Haptics.medium();
        klinge('erfolg', 0.18);
        zeigeEffekt(ort(), funkeln: true);
        sage(_spiel.spuren[_spiel.zuletzt!.$1].text);
      case Faehrtending.lupe:
      case Faehrtending.andere:
        klinge('regung_glas', 0.35);
        if (was == Faehrtending.lupe) Haptics.light();
        _unterLupe = _spiel.zuletzt;
        melde(_spiel.lupe == null ? _spiel.spuren[_spiel.zuletzt!.$1].lupe : _nah(l));
      case Faehrtending.leer:
        klinge('regung_uhr', 0.3);
        sage(w.text('leer'));
      case Faehrtending.zuerst:
      case Faehrtending.gereiht:
        Haptics.medium();
        klinge('stufe', 0.6, 1.2);
        if (was == Faehrtending.gereiht) klinge('erfolg', 0.3);
        zeigeEffekt(p.zu(_spiel.schilder.first.$2), funkeln: true);
        if (was == Faehrtending.gereiht) sage(w.text('gereiht'));
      case Faehrtending.falsch:
        klinge('stufe', 0.4, 0.7);
        melde(w.text('falsch', l.handgriff_faehrte_oben));
      case Faehrtending.da:
        Haptics.medium();
        klinge('erfolg', 0.35);
        sage(w.text('da'));
        ruheTasten();
      case Faehrtending.nein:
        klinge('stufe', 0.4, 0.7);
        melde(w.text('nein', l.handgriff_faehrte_spitzen));
      case Faehrtending.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), was = _spiel.tipp();
    if (was == null && _spiel.glimmt != null) {
      melde(switch (_spiel.phase) {
        Faehrtenphase.wo => l.handgriff_faehrte_tipp_tuer,
        Faehrtenphase.folge => l.handgriff_faehrte_tipp_schild,
        Faehrtenphase.suche => l.handgriff_faehrte_tipp_dunkel,
        _ when _spiel.nurLupe => _spiel.frei ? l.handgriff_faehrte_tipp_tuer : l.handgriff_faehrte_lupe,
        _ => l.handgriff_faehrte_tipp,
      });
    }
    _hoere(was);
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, zu = s.fertig, phase = s.phase, n = s.gefunden, m = s.abgesucht.length;
    if (_begonnen) _hoere(s.schritt(dt));
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    for (final (i, l) in s.gelesen.indexed) {
      for (var k = 0; k < l.length; k++) {
        if (l[k] && _da[i][k] < 1) _da[i][k] = math.min(1, _da[i][k] + dt * 3);
      }
    }
    if (s.lupe != null) _unterLupe = s.lupe;
    _auf = hin(_auf, s.lupe == null ? 0 : 1, 12);
    _hebt = hin(_hebt, _haelt || _gewaehlt ? 1 : 0, 12);
    _namen = hin(_namen, s.phase == Faehrtenphase.wo || s.frei ? 1 : 0.55, 4);
    if (s.geschafft) {
      _geht = hin(_geht, s.gelaufen ? 0.0 : 1, 3);
      _huepft = math.min(1, _huepft + dt * 6);
      final i = s.laeufe[math.min(s.laufspur, s.laeufe.length - 1)], d = s.spuren[i].drucke, k = s.gelaufen ? d.length - 1 : math.max(0, s.schritte - 1);
      final ziel = k == 0 ? d.first.ort : (d[k].ort + d[k - 1].ort) / 2;
      _marke = s.schritte <= 1 && !s.gelaufen ? ziel : Offset.lerp(_marke, ziel, 1 - math.exp(-dt * 12))!;
      // Kommt jemand am Torhaus an, geht drinnen das Licht an.
      final tuer = s.fabrik ? s.orte[s.wo.isEmpty ? 'salon' : s.wo]! : FaehrteSpiel.tueren['torhaus']!;
      final kam = s.gelaufen || s.schritte == d.length, drin = [for (var j = 0; j < s.laufspur + (kam && !s.gelaufen ? 1 : 0) && j < s.laeufe.length; j++) s.laeufe[j]].where((j) => (s.spuren[j].drucke.last.ort - tuer).distance < 6).isNotEmpty;
      final raus = [for (var j = 0; j <= s.laufspur && j < s.laeufe.length; j++) s.laeufe[j]].any((j) => (s.spuren[j].drucke.first.ort - tuer).distance < 6 && !s.spuren[j].tier);
      _drin = hin(_drin, drin && !raus ? 1 : 0, 5);
    }
    if (zu != s.fertig || phase != s.phase || n != s.gefunden || m != s.abgesucht.length) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  /// Was unten steht, solange niemand sonst etwas sagt.
  String _zeile(L l) => switch (_spiel.phase) {
    Faehrtenphase.lesen when !_begonnen => widget.szene.text('anfang', l.handgriff_faehrte_hilfe),
    Faehrtenphase.lesen when _spiel.frei => widget.szene.text('frage'),
    Faehrtenphase.lesen => _spiel.nurLupe ? l.handgriff_faehrte_lupe : '',
    Faehrtenphase.suche => widget.szene.text('suchen'),
    Faehrtenphase.folge => l.handgriff_faehrte_schild(_spiel.schilder.length + 1),
    Faehrtenphase.wo => widget.szene.text('frage'),
    Faehrtenphase.nachspiel => '',
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = _zeile(l);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_faehrte_auftrag),
      stand: switch (s.phase) {
        Faehrtenphase.lesen when !s.frei => '${s.gefunden} / ${s.anzahl}',
        Faehrtenphase.suche => '${s.abgesucht.length * 100 ~/ s.zellen.length} %',
        _ => null,
      },
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Hofplan.teil(g),
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('faehrte-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('faehrte-flaeche'), maler: () => _Maler(this, s.fabrik ? {'lager': l.handgriff_faehrte_lager, 'probier': l.handgriff_faehrte_probier, 'fabriktor': l.handgriff_faehrte_fabriktor, 'pfoertner': l.handgriff_faehrte_pfoertner, 'kontor': l.handgriff_faehrte_kontor, 'salon': l.handgriff_faehrte_salon, 'muster': l.handgriff_faehrte_muster, 'mal': l.handgriff_faehrte_mal} : {'torhaus': l.handgriff_faehrte_torhaus, 'tor': l.handgriff_faehrte_tor, 'turm': l.handgriff_faehrte_turm, 'keller': l.handgriff_faehrte_keller})),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, this.namen) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _FaehrteState z;
  final Map<String, String> namen;

  static const _namensort = {'torhaus': Offset(19.5, 5.6), 'tor': Offset(50.5, 5.4), 'turm': Offset(77.4, 27.4), 'keller': Offset(27.4, 49), 'lager': Offset(13, 5.6), 'probier': Offset(61, 5.6), 'fabriktor': Offset(7, 22), 'pfoertner': Offset(11, 49.4), 'kontor': Offset(24, 49.4), 'salon': Offset(39, 49.4), 'muster': Offset(53, 49.4), 'mal': Offset(68, 49.4)};

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, hof = z._hof!, nacht = z._nacht!;
    final licht = s.geschafft ? z._marke : s.licht, r = FaehrteSpiel.radius * (s.geschafft ? 0.86 : 1) * (1 + 0.015 * math.sin(t * 9));
    final brennt = s.geschafft ? z._geht : 1.0;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(nacht, Rect.fromLTWH(0, 0, nacht.width.toDouble(), nacht.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium)
      ..save();
    p.stelle(c);
    c.drawImageRect(hof, Rect.fromLTWH(0, 0, hof.width.toDouble(), hof.height.toDouble()), Offset.zero & FaehrteSpiel.feld, Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = const ColorFilter.mode(Hofmaler.nacht, BlendMode.modulate));
    if (s.fabrik) {
      Fabrikhof.fensterlicht(c, t);
      Fabrikhof.tuerlicht(c, s.orte[s.wo.isEmpty ? 'salon' : s.wo]!, z._drin);
    } else {
      Hofmaler.brunnenlicht(c, t);
      Hofmaler.tuerlicht(c, z._drin);
    }
    // Wo man schon nachgesehen hat, bleibt es ein wenig heller.
    if (s.phase == Faehrtenphase.suche) Hofmaler.gegend(c, z._fleck, s.zellen, s.abgesucht, t);
    if (brennt > 0.02) {
      Hofmaler.schein(c, hof, licht, r, staerke: brennt);
      Hofmaler.glitzer(c, licht, r * 0.9, t);
    }
    Hofmaler.drucke(c, z._stempel, _drucke(s, licht, r * brennt), schnee: z._schnee);
    if (!s.geschafft) Hofmaler.laterne(c, licht, t);
    c.restore();

    // Aufrecht, wie auch immer der Hof liegt.
    if (s.phase == Faehrtenphase.wo) {
      for (final o in s.orte.values) {
        c.drawCircle(p.zu(o), (3.6 + 0.3 * math.sin(t * 3)) * p.f, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.4
          ..color = const Color(0xAAFFDFA0));
      }
    }
    for (final MapEntry(:key, :value) in namen.entries) {
      Hofmaler.name(c, p.zu(_namensort[key]!), value, 1.9, z._namen, p.rahmen);
    }
    for (final (i, x) in s.schilder.indexed) {
      Hofmaler.schild(c, p.zu(x.$2), i + 1, 2.6);
    }
    if (s.phase == Faehrtenphase.folge) {
      for (var i = s.folge.length - 1; i >= s.schilder.length; i--) {
        final dran = i == s.schilder.length;
        Hofmaler.schild(c, dran && z._haelt ? z._hand : z.schildplatz(i), i + 1, 3.2, hebt: dran ? z._hebt : 0, matt: !dran);
      }
      if (!z._haelt && !z._gewaehlt && s.schilder.isEmpty) maleTippRing(c, z.schildplatz(0) - const Offset(0, 4), t, r: 5);
    }
    if (s.geschafft && !s.gelaufen) {
      final spur = s.spuren[s.laeufe[s.laufspur]];
      Hofmaler.marke(c, p.zu(z._marke), (spur.tier ? 2.3 : 3.1) * p.f, z._koepfe[spur.wer], fuchs: spur.art == 'pfote', 0.35 * math.sin(z._huepft * math.pi));
    }
    _lupe(c, p, s);
    if (s.glimmt case final o?) maleTippRing(c, p.zu(o), t, r: 6);
    if (!z._begonnen) maleTippRing(c, p.zu(s.licht), t, r: 9);
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  Iterable<Druckbild> _drucke(FaehrteSpiel s, Offset licht, double r) sync* {
    for (final (i, spur) in s.spuren.indexed) {
      for (final (k, a) in spur.drucke.indexed) {
        final d = a.ort - licht, weit = d.distance, da = z._da[i][k], hell = r <= 0 ? 0.0 : (1.12 - weit / r).clamp(0.0, 1.0);
        final deckt = math.max(da * 0.82, math.max(da, 0.5) * hell);
        if (deckt < 0.02) continue;
        yield (spur: spur, druck: a, hell: hell, deckt: deckt, licht: weit < 0.4 ? const Offset(0.7, 0.7) : Offset.lerp(const Offset(0.6, 0.6), d / weit, math.min(1, hell * 2))!);
      }
    }
  }

  void _lupe(Canvas c, Hofplan p, FaehrteSpiel s) {
    final wo = z._unterLupe;
    if (wo == null || z._auf < 0.02) return;
    final a = s.spuren[wo.$1].drucke[wo.$2], o = p.zu(a.ort), r = math.min(13.0, p.g.shortestSide * 0.24), b = p.rahmen;
    // Über dem Abdruck, aber nie außerhalb des Hofs.
    var m = o - Offset(0, r * 0.35);
    m = Offset(m.dx.clamp(b.left + r + 1, b.right - r - 1), m.dy.clamp(b.top + r + 1, b.bottom - r - 1));
    final mass = r * 1.62 / (Hofmaler.laenge * s.spuren[wo.$1].gross * (s.spuren[wo.$1].tier ? 0.62 : 1));
    Hofmaler.lupe(c, m, r, z._auf, schnee: z._schnee, mass: mass, innen: () {
      c
        ..rotate(-a.dreh)
        ..translate(-a.ort.dx, -a.ort.dy);
      Hofmaler.drucke(c, z._stempel, [
        for (final (i, spur) in s.spuren.indexed)
          for (final (k, x) in spur.drucke.indexed)
            if (s.gelesen[i][k] && (x.ort - a.ort).distance < 4.5) (spur: spur, druck: x, hell: 1.0, deckt: 1.0, licht: Offset.fromDirection(a.dreh + 0.8, 0.8)),
      ], schnee: z._schnee);
    });
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
