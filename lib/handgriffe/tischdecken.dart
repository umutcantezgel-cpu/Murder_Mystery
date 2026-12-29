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
import 'bild/tischdecken.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tischdecken_spiel.dart';
import 'zustand.dart';

/// Einen Tisch decken und selbst herausfinden, für wie viele ([DeckSpiel]).
class TischDecken extends StatefulWidget {
  const TischDecken({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<TischDecken> createState() => _TischDeckenState();
}

class _TischDeckenState extends HandgriffZustand<TischDecken> {
  late final _spiel = DeckSpiel(widget.szene);

  /// Für Tests.
  DeckSpiel get spiel => _spiel;
  Deckplan get plan => _plan!;

  Deckplan? _plan;
  Size? _groesse;
  ui.Image? _raum;
  final _koepfe = <String, ui.Image>{};

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false, _haelt = false;

  /// Von welchem Platz der Teller in der Hand kommt, oder null, wenn vom Stapel.
  int? _von;

  // Sanfte Übergänge.
  late final _hell = List<double>.filled(_spiel.fenster.length, 0);
  final _steht = List<double>.filled(DeckSpiel.plaetze, 0), _liegt = List<double>.filled(DeckSpiel.plaetze, 0), _gefaltet = List<double>.filled(DeckSpiel.plaetze, 0);
  double _gaeste = 0, _kerzen = 0, _laeutet = 9;

  /// „Stille Nacht“, je Löffel und je Serviette ein Ton. Der Rest kommt von allein.
  static const _lied = [67, 69, 67, 64, 67, 69, 67, 64, 74, 74, 71, 72, 72, 67, 69, 69, 72, 71], _schluss = [69, 67, 69, 67, 64];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _raum?.dispose();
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
    _raum?.dispose();
    final p = _plan = Deckplan(frei, flaeche, _spiel.fenster), k = einheit * math.min(dichte, 2.0);
    _raum = rastere(flaeche * k, (c) {
      c.scale(k);
      Deckmaler.raum(c, p);
    });
    final px = Size.square(math.max(48, p.r * 2.2 * k));
    for (final id in {..._spiel.gaeste, for (final f in _spiel.fenster) ...f.leute}) {
      final look = widget.leute?.call(id)?.look;
      if (_koepfe.containsKey(id) || look == null && id == 'ich') continue;
      _koepfe[id] = rastere(px, (c) => PortraitPainter(look: look ?? const LookDef(), background: false).paint(c, px));
    }
    if (!_begonnen) _zeiger = p.scheibe.first.center;
  }

  bool get _stellt => _spiel.phase == Deckphase.teller;
  bool _amStapel(Offset p) => (p - _plan!.stapel + const Offset(0, 1.4)).distance < _plan!.r * 1.7;
  bool _anGlocke(Offset p) => (p - _plan!.glocke).distance < _plan!.r * 1.7;

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.geschafft) return;
    if (!_stellt) {
      _streicht(p);
      return;
    }
    final i = _plan!.beiPlatz(p);
    if (_amStapel(p) || i != null && _spiel.teller.contains(i)) {
      _haelt = true;
      _von = _amStapel(p) ? null : i;
      Haptics.selection();
      Klang.instanz.spiele('regung_geschirr', laut: 0.25, tonhoehe: 1.2, spuerbar: false);
    }
  }

  /// Mit der Hand um den Tisch: An jedem Teller bleibt ein Löffel oder eine Serviette liegen.
  void _streicht(Offset p) {
    final i = _plan!.beiPlatz(p);
    if (i != null) _hoere(_spiel.lege(i));
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    if (!_stellt && !_spiel.geschafft) _streicht(p);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final hielt = _haelt, von = _von;
    _haelt = false;
    _von = null;
    if (!_stellt) return;
    final i = _plan!.beiPlatz(p);
    if (hielt && !kurz) {
      if (von != null && i != von) _hoere(_spiel.nimm(von));
      if (i != null && i != von) _hoere(_spiel.stelle(i), wo: i);
      return;
    }
    if (!kurz) return;
    if (_plan!.beiFenster(p) case final f?) {
      _hoere(_spiel.oeffne(f), wo: f);
    } else if (_anGlocke(p)) {
      _hoere(_spiel.laeute());
    } else if (i != null) {
      _hoere(_spiel.teller.contains(i) ? _spiel.nimm(i) : _spiel.stelle(i), wo: i);
    } else if (_amStapel(p)) {
      // Wer nur auf den Stapel tippt, stellt den nächsten hin.
      final n = [for (var i = 0; i < DeckSpiel.plaetze; i++) i].where((i) => !_spiel.teller.contains(i)).firstOrNull;
      if (n != null) _hoere(_spiel.stelle(n), wo: n);
    }
  }

  @override
  void verwerfe() {
    _haelt = false;
    _von = null;
  }

  void _hoere(Deckding? was, {int? wo}) {
    if (was == null) return;
    final k = Klang.instanz, w = widget.szene;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void sage(String t) => t.isEmpty ? null : melde(t);
    void ton() => k.taste(_lied[(_spiel.loeffel.length + _spiel.servietten.length - 1) % _lied.length], art: 'spieluhr', laut: 0.7);
    switch (was) {
      case Deckding.fenster:
        Haptics.light();
        klinge('schalter', 0.35, 1.1);
        if (wo != null) sage(_spiel.fenster[wo].text);
      case Deckding.teller:
        Haptics.medium();
        klinge('regung_geschirr', 0.6, 0.96 + 0.02 * _spiel.teller.length);
      case Deckding.weg:
        Haptics.light();
        klinge('regung_geschirr', 0.35, 0.85);
      case Deckding.zuwenig || Deckding.mitte || Deckding.hocker:
        _laeutet = 0;
        klinge('tisch_glocke', 0.6);
        sage(w.text(was.name));
      case Deckding.stimmt:
        _laeutet = 0;
        Haptics.heavy();
        klinge('tisch_glocke', 0.7);
        sage('${w.text('stimmt')} ${w.text('loeffel')}'.trim());
      case Deckding.loeffel || Deckding.alleLoeffel:
        Haptics.light();
        klinge('tisch_besteck', 0.4);
        ton();
        if (was == Deckding.alleLoeffel) sage(w.text('servietten'));
      case Deckding.serviette || Deckding.gedeckt:
        Haptics.light();
        klinge('hand_tuch', 0.4);
        ton();
        if (was == Deckding.gedeckt) {
          for (final (i, m) in _schluss.indexed) {
            k.taste(m, art: 'spieluhr', laut: 0.6, nach: Duration(milliseconds: 420 * (i + 1) + (i > 1 ? 160 : 0)));
          }
          klinge('streichholz', 0.3);
          zeigeEffekt(_plan!.tafel.center, funkeln: true);
          sage(w.text('gedeckt'));
          ruheTasten();
        }
      case Deckding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), war = _spiel.glimmt, was = _spiel.tipp();
    if (was == null) {
      if (_spiel.glimmt case (final art, final i)) {
        melde(art == 'f' ? l.handgriff_tischdecken_tipp_fenster : (art == 'g' ? l.handgriff_tischdecken_tipp_glocke : (_spiel.teller.contains(i) ? l.handgriff_tischdecken_tipp_weg : l.handgriff_tischdecken_tipp_hin)));
      }
    }
    _hoere(was, wo: war?.$2);
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, zu = s.fertig;
    _hoere(s.schritt(dt));
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    for (var i = 0; i < _hell.length; i++) {
      _hell[i] = hin(_hell[i], s.offen.contains(i) ? 1 : 0, 6);
    }
    for (var i = 0; i < DeckSpiel.plaetze; i++) {
      _steht[i] = hin(_steht[i], s.teller.contains(i) ? 1 : 0, 14);
      _liegt[i] = hin(_liegt[i], s.loeffel.contains(i) ? 1 : 0, 12);
      _gefaltet[i] = hin(_gefaltet[i], s.servietten.contains(i) ? 1 : 0, 12);
    }
    _gaeste = math.min(9, _gaeste + (s.phase == Deckphase.teller ? 0 : dt * 6));
    _kerzen = hin(_kerzen, s.geschafft ? 1 : 0, 2);
    _laeutet += dt;
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_tischdecken_auftrag),
      stand: switch (s.phase) {
        Deckphase.teller => '${s.teller.length}',
        Deckphase.loeffel => '${s.loeffel.length} / ${s.teller.length}',
        _ => '${s.servietten.length} / ${s.teller.length}',
      },
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Deckplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_tischdecken_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('tischdecken-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('tischdecken-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _TischDeckenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, r = p.r;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(z._raum!, Rect.fromLTWH(0, 0, z._raum!.width.toDouble(), z._raum!.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    for (final (i, f) in s.fenster.indexed) {
      Deckmaler.fenster(c, p.scheibe[i], z._hell[i], [for (final id in f.leute) ?z._koepfe[id]], f.ding, t);
    }
    Deckmaler.kerzen(c, p, z._kerzen, t);
    for (var i = 0; i < DeckSpiel.plaetze; i++) {
      final u = z._haelt && z._von == i ? 0.0 : z._steht[i];
      if (u > 0.02) Deckmaler.teller(c, p.platz[i], r * (0.8 + 0.2 * u), hebt: 1 - u);
      final quer = i < DeckSpiel.stuehle ? p.hinaus(i) : const Offset(0, 1), w = quer.direction - math.pi / 2, neben = Offset(quer.dy, -quer.dx);
      // Der Löffel liegt auf dem Tellerrand, die Serviette daneben.
      if (z._gefaltet[i] > 0.02) Deckmaler.serviette(c, p.platz[i] - neben * (r * 0.2), r * 0.86, w, deckt: z._gefaltet[i]);
      if (z._liegt[i] > 0.02) Deckmaler.loeffel(c, p.platz[i] + neben * (r * 0.6), r * 0.84, w, deckt: z._liegt[i]);
    }
    for (var i = 0; i < s.gaeste.length; i++) {
      Deckmaler.gast(c, p.stuhl(i), r * 0.86, z._koepfe[s.gaeste[i]], Curves.easeOutBack.transform((z._gaeste - i * 0.7).clamp(0.0, 1.0)));
    }
    // Auf dem Stapel liegt, was gerade dran ist.
    switch (s.phase) {
      case Deckphase.teller:
        Deckmaler.stapel(c, p, DeckSpiel.plaetze + 1 - s.teller.length - (z._haelt && z._von == null ? 1 : 0));
      case Deckphase.loeffel:
        for (var i = s.loeffel.length; i < s.teller.length; i++) {
          Deckmaler.loeffel(c, p.stapel + Offset((i - 4) * r * 0.2, 0), r, 0.1 * (i - 4));
        }
      case Deckphase.servietten:
        for (var i = s.servietten.length; i < s.teller.length; i++) {
          Deckmaler.serviette(c, p.stapel - Offset(0, i * 0.24), r * 1.1, 0.04 * (i % 3 - 1));
        }
      case Deckphase.gedeckt:
        break;
    }
    if (s.phase == Deckphase.teller || z._laeutet < 1.4) Deckmaler.glocke(c, p.glocke, r * 1.05, z._laeutet < 1.4 ? math.sin(z._laeutet * 22) * (1 - z._laeutet / 1.4) : 0);
    if (z._haelt) {
      final i = p.beiPlatz(z._zeiger);
      if (i != null && !s.teller.contains(i)) {
        c.drawCircle(p.platz[i], r * 1.1, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = const Color(0xFFE9B44C));
      }
      Deckmaler.teller(c, z._zeiger, r, hebt: 1);
    } else if (z.gedrueckt && s.phase == Deckphase.loeffel) {
      Deckmaler.loeffel(c, z._zeiger, r, 0.4);
    } else if (z.gedrueckt && s.phase == Deckphase.servietten) {
      Deckmaler.serviette(c, z._zeiger, r, 0.2);
    }
    if (s.glimmt case (final art, final i)) {
      final (o, g) = switch (art) { 'f' => (p.scheibe[i].center, p.scheibe[i].height * 0.8), 'g' => (p.glocke, r * 1.5), _ => (p.platz[i], r * 1.3) };
      maleTippRing(c, o, t, r: g);
    }
    if (!z._begonnen) maleTippRing(c, p.scheibe.first.center, t, r: p.scheibe.first.height * 0.8);
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
