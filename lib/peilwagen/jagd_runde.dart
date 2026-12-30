import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/wartebild.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../ermittlung/gemeinsam/runde.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../ohrenzeuge/band.dart' show Satz;
import '../stammrunde/melden.dart';
import '../stammrunde/stand.dart' show Glanz;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'funk.dart';
import 'jagd.dart';
import 'jagd_bild.dart' show wagenfarben;
import 'jagd_haus.dart';
import 'jagd_leitung.dart';
import 'jagd_seite.dart';
import 'nacht.dart';

/// „Die Fuchsjagd“ zu mehreren, jeder am eigenen Gerät (Route `/peilwagen/jagd/runde`). Wer die Runde eröffnet hat,
/// teilt ein, wer der Fuchs ist; auf seinem Gerät läuft die Jagd, die anderen sehen zu und sagen, was sie tun.
class JagdrundeSeite extends StatefulWidget {
  const JagdrundeSeite({super.key, this.onZu, this.zufall});

  /// Für Proben.
  final VoidCallback? onZu;
  final math.Random? zufall;

  @override
  State<JagdrundeSeite> createState() => _JagdrundeSeiteState();
}

class _JagdrundeSeiteState extends State<JagdrundeSeite> with Inhaltholer<JagdrundeSeite> {
  final Ermittlungsrunde? _r = Ermittlungsrunde.laufend.value;
  late final String? _lauf = _r?.kapitel?.lauf;
  late final math.Random _z = widget.zufall ?? math.Random();
  Peilbuch? _buch;
  Kapitelstimme _stimme = Kapitelstimme.stumm('peilwagen');
  Timer? _anklopfen;

  /// Wer der Fuchs ist; leer heißt: der Computer, und alle jagen zusammen.
  String? _fuchs;
  int _spiele = 0, _welcher = 0;
  Jagdleitung? _leitung;
  Jagdgast? _gast;
  bool _blatt = false;
  Map<String, int> _punkte = {};

  bool get _gastgeber => _r!.gastgeber;
  Jagdtisch? get _tisch => _gastgeber ? _leitung : ((_gast?.da ?? false) && _spiele > 0 ? _gast : null);

  List<({String id, String name})> get _alle => [(id: _r!.ich, name: _r.ichName), for (final m in _r.anwesend) (id: m.id, name: m.name)];

  @override
  void initState() {
    super.initState();
    if (_r == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _weg() : null);
      return;
    }
    _fuchs = _r.gastgeber ? _r.ich : null;
    _r.beiFunk = _funk;
    _r.addListener(_leute);
    Ermittlungsrunde.laufend.addListener(_nochDa);
    hole(_lade);
  }

  Future<void> _lade() async {
    final (b, s, _) = await (Peilbuch.laden(), Kapitelstimme.laden('peilwagen'), Funkzeiten.laden()).wait;
    if (!mounted) return s.dispose();
    setState(() {
      _buch = b;
      _stimme = s;
    });
    if (_gastgeber) return _sagePlan();
    _gast = Jagdgast(b.stadt, _r!.ich, sende: _r.funke);
    void da() => _r.funke({'da': 1});
    da();
    _anklopfen = Timer.periodic(const Duration(seconds: 2), (_) => _hatPlan ? null : da());
  }

  bool _hatPlan = false;

  @override
  void dispose() {
    _anklopfen?.cancel();
    Ermittlungsrunde.laufend.removeListener(_nochDa);
    if (_r case final r?) {
      r.removeListener(_leute);
      if (r.beiFunk == _funk) r.beiFunk = null;
      if (_gastgeber && r.kapitel?.lauf == _lauf && Ermittlungsrunde.laufend.value == r) r.funke({'zu': 1});
    }
    _leitung?.dispose();
    _gast?.dispose();
    _stimme.dispose();
    super.dispose();
  }

  void _weg() => widget.onZu != null ? widget.onZu!() : context.go(Routes.gemeinsam);
  void _nochDa() {
    if (Ermittlungsrunde.laufend.value != _r && mounted) _weg();
  }

  // --- Einteilen -----------------------------------------------------------------------------------

  void _sagePlan() => _r!.funke({'plan': 1, 'fuchs': _fuchs, 'punkte': _punkte, 'los': _leitung == null ? 0 : 1, 'nr': _spiele, 'welcher': _welcher});

  Set<String> _warenDa = const {};
  void _leute() {
    if (!mounted || _buch == null) return;
    if (!_gastgeber) return setState(() {});
    final da = {for (final m in _r!.anwesend) m.id};
    for (final id in _warenDa.difference(da)) {
      _leitung?.ohne(id);
      if (_fuchs == id && _leitung == null) _fuchs = _r.ich;
    }
    _warenDa = da;
    setState(() {});
    _sagePlan();
  }

  void _beginne() {
    final b = _buch!, fuchs = _alle.where((p) => p.id == _fuchs).firstOrNull, leute = [for (final p in _alle) if (p.id != fuchs?.id) p]..shuffle(_z);
    final wagen = math.max(2, math.min(4, leute.length)), teile = Jagdfall.teile(wagen), l = L.of(context), alt = _leitung;
    Klang.instanz.spiele('glocke');
    setState(() {
      _blatt = false;
      _spiele++;
      _welcher = _z.nextInt(b.jagden.length);
      final fall = b.jagden[_welcher];
      _leitung = Jagdleitung(
        Jagd.neu(b.stadt, wagen, _z, teile: teile, vorrat: wagen > 3 ? const {Kniff.fluestern: 2, Kniff.vollgas: 2, Kniff.doppel: 2} : null),
        fahrer: [for (var i = 0; i < wagen; i++) i < leute.length ? (id: leute[i].id, name: leute[i].name) : (id: null, name: l.jagd_wagen(i + 1))],
        fuchs: (id: fuchs?.id, name: fuchs?.name ?? b.stimmen[fall.wer]!.name.text),
        ich: {_r!.ich},
        kopf: Fuchskopf(mut: fall.mut, schlau: math.max(0.6, fall.schlau)),
        fehler: 0.12,
        sende: (m) => _r.funke({...m, 'nr': _spiele, 'welcher': _welcher}),
        zufall: _z,
      );
    });
    _sagePlan();
    _leitung!.schicke();
    WidgetsBinding.instance.addPostFrameCallback((_) => alt?.dispose());
  }

  void _vorbei() {
    if (_gastgeber) {
      final t = _leitung!, j = t.jagd, neu = {..._punkte};
      void gib(String? id, int n) => id == null ? null : neu[id] = (neu[id] ?? 0) + n;
      gib(t.fuchs.id, j.gesendet);
      if (j.werHats case final n?) gib(t.fahrer[n].id, 5);
      _punkte = neu;
      _sagePlan();
    }
    _insBuch(_tisch!);
    setState(() => _blatt = true);
  }

  /// Jedes Gerät trägt die Jagd selbst ein. Gegen den Computerfuchs gewinnen oder verlieren alle zusammen, sonst gewinnt der
  /// Fuchs, wenn er entwischt, oder wer ihn erwischt hat. Wer nur zusah, steht nicht dabei.
  void _insBuch(Jagdtisch t) {
    final r = _r!, hat = t.jagd.werHats, faenger = hat == null ? null : t.fahrer[hat].id;
    final leute = [if (t.fuchs.id != null) t.fuchs, for (final f in t.fahrer) if (f.id != null) f], fing = leute.indexWhere((p) => p.id == faenger);
    if (leute.length < 2 || leute.every((p) => p.id != r.ich)) return;
    final allein = t.fuchs.id == null;
    meldeRunde(
      context.read<MetaStore>(),
      spiel: 'fuchsjagd',
      leute: [for (final p in leute) (name: p.name, look: p.id == r.ich ? r.ichLook : r.wer(p.id!)?.look ?? const LookDef())],
      sieger: allein ? const [] : (hat == null ? const [0] : [if (faenger != null) fing]),
      geschafft: allein ? hat != null : null,
      jeder: true,
      glanz: {if (faenger != null) Glanz.spuernase: [fing], if (hat == null && !allein) Glanz.geheim: const [0]},
      kennung: '${r.kapitel?.lauf}-$_spiele',
    );
  }

  /// Reihum ist jeder einmal der Fuchs.
  void _reihum() {
    final alle = _alle, i = alle.indexWhere((p) => p.id == _fuchs);
    _fuchs = alle[(i + 1) % alle.length].id;
    _beginne();
  }

  void _einteilen() {
    final alt = _leitung;
    setState(() {
      _leitung = null;
      _blatt = false;
    });
    _sagePlan();
    WidgetsBinding.instance.addPostFrameCallback((_) => alt?.dispose());
  }

  void _funk(String von, Map<String, Object?> m) {
    if (!mounted || _buch == null) return;
    if (_gastgeber) {
      if (m['da'] != null) {
        _sagePlan();
        _leitung?.schicke();
      }
      return _leitung?.hoere(von, m);
    }
    if (m['zu'] != null) {
      return setState(() {
        _spiele = 0;
        _hatPlan = _blatt = false;
      });
    }
    if (m['plan'] != null) {
      setState(() {
        _hatPlan = true;
        _fuchs = m['fuchs'] as String?;
        _punkte = {...(m['punkte'] as Map).cast<String, int>()};
        if (m['los'] != 1) {
          _spiele = 0;
          _blatt = false;
        }
      });
    }
    if (m['jagd'] != null) {
      final nr = m['nr'] as int? ?? 1;
      _welcher = (m['welcher'] as int? ?? 0).clamp(0, _buch!.jagden.length - 1);
      if (nr != _spiele) {
        // Eine neue Jagd bekommt einen neuen Tisch.
        final alt = _gast;
        _gast = Jagdgast(_buch!.stadt, _r!.ich, sende: _r.funke)..hoere(m);
        setState(() {
          _spiele = nr;
          _blatt = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) => alt?.dispose());
      } else {
        _gast!.hoere(m);
      }
    }
  }

  // --- Ansicht -------------------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => AkteThema(akte: 'peilwagen', child: Builder(builder: _inhalt));

  Widget _inhalt(BuildContext context) {
    final b = _buch, l = L.of(context), t = _tisch;
    if (b == null || _r == null) return wartebild(_weg);
    if (t == null) return _einteilung(context, b);
    final fall = b.jagden[_welcher], nachricht = Jagdfall.stuecke(fall.nachricht, t.jagd.teile);
    if (_blatt) return _ergebnis(context, t, nachricht);
    return JagdSeite(
      key: ValueKey('runde $_spiele'),
      buch: b,
      tisch: t,
      sender: fall.sender,
      nachricht: nachricht,
      stimme: _stimme,
      titel: l.jagd_titel,
      lernen: _spiele < 3,
      onEnde: _vorbei,
      onZu: _weg,
    );
  }

  Widget _ergebnis(BuildContext context, Jagdtisch t, List<Satz> nachricht) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), stand = [for (final p in _alle) (p.name, _punkte[p.id] ?? 0)]..sort((a, b) => b.$2.compareTo(a.$2));
    return Jagdblatt(
      jagd: t.jagd,
      titel: '${l.jagd_titel}, ${l.jagd_fuchs}: ${t.fuchs.name}',
      name: t.jagd.werHats == null ? l.jagd_entwischt : l.jagd_erwischt_von(t.jagd.spur.length - 1, t.fahrer[t.jagd.werHats!].name),
      nachricht: nachricht,
      dazu: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.jagd_punkte, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 26 : 20)),
            for (final (name, n) in stand)
              Row(children: [Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17))), Text('$n', style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 22 : 18))]),
            const SizedBox(height: 4),
            Text(l.jagd_punkte_text, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 16 : 14.5)),
            const Pokalzeile(hin: false, spiel: 'fuchsjagd'),
          ],
        ),
      ),
      knoepfe: [
        if (_gastgeber) ...[
          MKnopf(key: const ValueKey('jagd-reihum'), text: l.jagd_reihum, icon: Icons.replay_rounded, onPressed: _reihum),
          MKnopf(key: const ValueKey('jagd-einteilen'), text: l.jagd_wer_fuchs, art: MKnopfArt.zweit, onPressed: _einteilen),
        ],
        MKnopf(text: l.peil_heim, art: MKnopfArt.leise, onPressed: _weg),
      ],
    );
  }

  Widget _einteilung(BuildContext context, Peilbuch b) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    Widget wahl(String? id, String name, Widget bild) {
      final an = _fuchs == id;
      return SizedBox(
        width: breit ? 250 : 156,
        child: MTafelGrund(
          gewaehlt: an,
          child: InkWell(
            key: ValueKey('fuchs-wahl-${id ?? 'computer'}'),
            borderRadius: BorderRadius.circular(MMass.r14),
            onTap: !_gastgeber
                ? null
                : () {
                    setState(() => _fuchs = id);
                    _sagePlan();
                  },
            child: Padding(
              padding: EdgeInsets.all(breit ? 18 : 12),
              child: Column(
                children: [
                  bild,
                  const SizedBox(height: 8),
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.ueberschrift.copyWith(fontSize: breit ? 25 : 20, height: 1.1)),
                  Text(an ? l.jagd_fuchs : (id == null ? '' : l.peil_titel), style: s.marke.copyWith(fontSize: breit ? 17 : 14.5, color: an ? f.akzentHell : f.papierLeise)),
                  if (_punkte[id] case final n?) Text('$n ${l.jagd_punkte}', style: s.leise.copyWith(fontSize: breit ? 16 : 14)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final gross = breit ? 110.0 : 84.0;
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: RollFlaeche(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: EdgeInsets.fromLTRB(breit ? 40 : 14, rand.top + (breit ? 26 : 8), breit ? 40 : 14, rand.bottom + 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.jagd_titel, style: s.marke.copyWith(fontSize: breit ? 19 : 16)),
                              Semantics(header: true, child: Text(l.jagd_wer_fuchs, style: s.titel.copyWith(fontSize: breit ? 52 : 34, height: 1.05))),
                            ],
                          ),
                        ),
                        ZuKnopf(onZu: _weg),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(_gastgeber ? l.jagd_wer_fuchs_text : l.jagd_warte(_r!.gastgeberName), style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.35)),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 14,
                      runSpacing: 12,
                      children: [
                        wahl(_r!.ich, _r.ichName, Portrait(look: _r.ichLook, size: gross, circle: true, stimmung: PortraitStimmung.freundlich)),
                        for (final (i, m) in _r.anwesend.indexed) wahl(m.id, m.name, Container(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: wagenfarben[(i + 1) % 4], width: 2)), child: Portrait(look: m.look, size: gross - 4, circle: true, stimmung: PortraitStimmung.freundlich))),
                        wahl(null, l.jagd_computer, SizedBox.square(dimension: gross, child: Icon(Icons.smart_toy_outlined, size: gross * 0.6, color: f.papierLeise))),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (_gastgeber) Align(alignment: Alignment.centerLeft, child: MKnopf(key: const ValueKey('jagd-zaehlen'), text: l.jagd_beginnen, icon: Icons.cell_tower_rounded, onPressed: _fuchs == null && _alle.isEmpty ? null : _beginne)),
                    const SizedBox(height: 18),
                    Text(l.jagd_vorwort, style: s.leise.copyWith(fontSize: breit ? 18 : 15.5, height: 1.35)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
