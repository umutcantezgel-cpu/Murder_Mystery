import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/wartebild.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../ermittlung/gemeinsam/runde.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'bausteine.dart';
import 'ding_bild.dart';
import 'kurzkrimi.dart';
import 'regie.dart';
import 'runde.dart';
import 'sendung_seite.dart';
import 'stueck.dart';
import 'tisch.dart';
import 'tisch_bild.dart';

/// Eine Folge zu mehreren, jeder am eigenen Gerät (Route `/auf-sendung/runde`): Wer die Runde eröffnet hat, führt
/// Regie; bei den anderen liegt ihr Teil vom Tisch.
class SendungsrundeSeite extends StatefulWidget {
  const SendungsrundeSeite({super.key, this.onZu, this.uhr});

  /// Für Bilder und Proben.
  final VoidCallback? onZu;
  final int Function()? uhr;

  @override
  State<SendungsrundeSeite> createState() => _SendungsrundeSeiteState();
}

class _SendungsrundeSeiteState extends State<SendungsrundeSeite> with Inhaltholer<SendungsrundeSeite> {
  final Ermittlungsrunde? _r = Ermittlungsrunde.laufend.value;
  late final String? _lauf = _r?.kapitel?.lauf;
  late final int? _nr = RundenKapitel.sendungAus(_r?.kapitel?.id);
  Programm? _programm;
  Kurzbuch? _kurzbuch;
  Sitzplan? _plan;
  bool _fern = false, _spieltMit = true, _los = false;
  Studioleitung? _leitung;
  Nebenstelle? _neben;
  Tisch? _probe;
  Timer? _anklopfen;

  bool get _gastgeber => _r!.gastgeber;
  late final Folge _folge = Kurzbuch.istKurz(_nr!) ? _kurzbuch!.folge(_nr) : _programm!.folgen[_nr - 1];

  @override
  void initState() {
    super.initState();
    if (_r == null || _nr == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _weg() : null);
      return;
    }
    _r.beiFunk = _funk;
    _r.addListener(_leute);
    Ermittlungsrunde.laufend.addListener(_nochDa);
    hole(_lade);
  }

  Future<void> _lade() async {
    final p = await Programm.laden(), kurz = Kurzbuch.istKurz(_nr!) ? await Kurzbuch.laden() : null;
    if (!mounted) return;
    setState(() {
      _programm = p;
      _kurzbuch = kurz;
    });
    if (_gastgeber) {
      _teile();
    } else {
      void da() => _r!.funke({'da': 1});
      da();
      _anklopfen = Timer.periodic(const Duration(seconds: 2), (_) => _plan == null ? da() : null);
    }
  }

  @override
  void dispose() {
    _anklopfen?.cancel();
    Ermittlungsrunde.laufend.removeListener(_nochDa);
    if (_r case final r?) {
      r.removeListener(_leute);
      if (r.beiFunk == _funk) r.beiFunk = null;
      // Wer schon in der nächsten Folge ist, lässt die anderen in Ruhe.
      if (_gastgeber && _los && r.kapitel?.lauf == _lauf && Ermittlungsrunde.laufend.value == r) r.funke({'zu': 1});
    }
    _leitung?.dispose();
    _probe?.dispose();
    super.dispose();
  }

  void _weg() => widget.onZu != null ? widget.onZu!() : context.go(Routes.gemeinsam);

  void _nochDa() {
    if (Ermittlungsrunde.laufend.value != _r && mounted) _weg();
  }

  // --- Wer macht was ------------------------------------------------------------------------------

  /// Teilt den Tisch neu auf, solange noch nichts läuft.
  void _teile() {
    final r = _r!;
    setState(() {
      _plan = Sitzplan.fuer(
        _folge,
        [if (_spieltMit || r.anwesend.isEmpty) (id: r.ich, name: r.ichName), for (final m in r.anwesend) (id: m.id, name: m.name)],
        ich: _fern ? r.ich : null,
        ab: _nr! - 1,
      );
    });
    _schickePlan();
  }

  void _schickePlan() => _r!.funke({'plan': _plan!.alsJson(), 'fern': _fern ? 1 : 0, 'los': _los ? 1 : 0});

  Set<String> _warenDa = const {};
  void _leute() {
    if (!mounted || _programm == null) return;
    if (!_gastgeber) return setState(() {});
    final da = {for (final m in _r!.anwesend) m.id};
    if (da.length == _warenDa.length && da.containsAll(_warenDa)) return;
    _warenDa = da;
    if (!_los) return _teile();
    // Wer mitten in der Sendung geht, lässt seine Dinge liegen; dann greift das Studio zu.
    if (!_fern) return;
    final p = _plan!, fort = [for (final s in p.sitze) if (s.id != _r.ich && !da.contains(s.id)) ...s.dinge];
    if (fort.isEmpty) return;
    final meiner = p.sitze.any((s) => s.id == _r.ich);
    setState(() => _plan = Sitzplan([
          for (final s in p.sitze) (id: s.id, name: s.name, dinge: s.id == _r.ich ? [...s.dinge, ...fort] : (da.contains(s.id) ? s.dinge : const [])),
          if (!meiner) (id: _r.ich, name: _r.ichName, dinge: fort),
        ], ich: _r.ich));
    _schickePlan();
  }

  void _beginne() {
    Klang.instanz.spiele('bandtaste');
    setState(() => _los = true);
    _schickePlan();
  }

  void _funk(String von, Json m) {
    if (!mounted || _programm == null) return;
    if (_gastgeber) {
      if (m['da'] != null && _plan != null) {
        _schickePlan();
        _leitung?.schicke();
      }
      return _leitung?.hoere(von, m);
    }
    if (m['plan'] case final List<Object?> j) {
      final plan = Sitzplan.aus(j, ich: _r!.ich), los = m['los'] == 1, neu = _plan == null || '${_plan!.alsJson()}' != '$j';
      setState(() {
        _plan = plan;
        _fern = m['fern'] == 1;
        _los = los;
        _neben?.plan = plan;
        if (los) {
          _probe?.dispose();
          _probe = null;
        } else if (neu) {
          _probe?.dispose();
          _probe = Tisch(plan.meine!, jetzt: () => DateTime.now().millisecondsSinceEpoch)..laden();
        }
      });
    }
    if (m['zu'] != null) {
      setState(() {
        _los = false;
        _plan = null;
      });
    }
    _neben?.hoere(m);
  }

  // --- Ansicht --------------------------------------------------------------------------------------

  Vorgang _neuerVorgang() {
    final p = _programm!, stimmen = [_folge.band, 'sendung_stegreif'];
    if (!_gastgeber) return _neben = Nebenstelle(_folge, p.fuer(_folge), _fern ? Sprecher(stimmen) : Sprecher.stumm(), plan: _plan!, fern: _fern, sende: _r!.funke, uhr: widget.uhr);
    _leitung?.dispose();
    final r = Regie(_folge, p.fuer(_folge), Sprecher(stimmen), geduld: context.read<MetaStore>().sendungGeduldig, dinge: _plan!.tisch, uhr: widget.uhr);
    _leitung = Studioleitung(r, sende: _r!.funke, fern: _fern);
    return r;
  }

  @override
  Widget build(BuildContext context) => AkteThema(akte: 'auf_sendung', child: Builder(builder: _inhalt));

  Widget _inhalt(BuildContext context) {
    final p = _programm;
    if (p == null || _r == null) return MZurueck(onZurueck: _weg, child: wartebild(_weg));
    if (_los && _plan != null) {
      return SendungSeite(
        programm: p,
        folge: _folge,
        plan: _plan,
        neu: _neuerVorgang,
        stimmen: _gastgeber ? () => _leitung?.stimmen ?? const {} : null,
        onWeiter: _gastgeber && (_folge.kurz || _folge.nr < p.folgen.length) ? () => _r.beginne(RundenKapitel.sendung(_folge.kurz ? Kurzbuch.lose(math.Random().nextInt(900000)) : _folge.nr + 1)) : null,
        onZu: _weg,
      );
    }
    return _aufteilung(context, p);
  }

  Widget _aufteilung(BuildContext context, Programm p) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), plan = _plan;
    final leise = s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.35);
    final meiner = plan?.meinPlatz;
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: RollFlaeche(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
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
                              Text('${_folge.kurz ? _folge.datum.text : l.send_folge(_folge.nr)}, ${_folge.titel.text}', style: s.marke.copyWith(fontSize: breit ? 19 : 16)),
                              Semantics(header: true, child: Text(l.send_plan_titel, style: s.titel.copyWith(fontSize: breit ? 52 : 34, height: 1.05))),
                            ],
                          ),
                        ),
                        ZuKnopf(onZu: _weg),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_gastgeber) ...[
                      Text(_r!.anwesend.isEmpty ? l.gemeinsam_allein : l.send_plan_text, style: leise),
                      const SizedBox(height: 14),
                      Align(alignment: Alignment.centerLeft, child: MKnopf(key: const ValueKey('runde-los'), text: l.send_beginnen, icon: Icons.mic_rounded, onPressed: plan == null ? null : _beginne)),
                      const SizedBox(height: 10),
                      SendeSchalter(
                        key: const ValueKey('runde-fern'),
                        titel: l.send_plan_fern,
                        text: _fern ? l.send_plan_fern_text : l.send_plan_nah_text,
                        breit: breit,
                        wert: _fern,
                        onChanged: (v) {
                          _fern = v;
                          _teile();
                        },
                      ),
                      if (_r.anwesend.isNotEmpty)
                        SendeSchalter(
                          key: const ValueKey('runde-ich'),
                          titel: l.send_plan_ich,
                          text: l.send_plan_ich_text,
                          breit: breit,
                          wert: _spieltMit,
                          onChanged: (v) {
                            _spieltMit = v;
                            _teile();
                          },
                        ),
                    ] else
                      Text(plan == null ? l.gemeinsam_warte_studio(_r!.gastgeberName) : (meiner == null ? l.send_plan_zu : l.send_plan_deins(_r!.gastgeberName)), style: leise),
                    const SizedBox(height: 18),
                    if (plan != null && _probe != null && plan.meine!.isNotEmpty) ...[
                      SizedBox(height: breit ? 250 : 270, child: TischBild(key: ObjectKey(_probe), tisch: _probe!, namen: p.dinge, erklaere: true, ziffern: false)),
                      const SizedBox(height: 18),
                    ],
                    if (plan != null)
                      LayoutBuilder(
                        builder: (context, c) => Wrap(
                          spacing: 14,
                          runSpacing: 12,
                          children: [
                            for (final (i, x) in plan.sitze.indexed)
                              if (x.id != plan.ich || _gastgeber) SizedBox(width: breit ? (c.maxWidth - 14) / 2 : c.maxWidth, child: _platz(context, plan, i, x, p, breit)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _platz(BuildContext context, Sitzplan plan, int i, Sitz x, Programm p, bool breit) {
    final l = L.of(context), s = MSchrift.von(context);
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 18 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SitzZeichen(i, groesse: breit ? 36 : 30),
                const SizedBox(width: 10),
                Expanded(child: Text(x.id == _r!.ich ? l.gemeinsam_du : x.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.ueberschrift.copyWith(fontSize: breit ? 30 : 24, height: 1.1))),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                for (final d in x.dinge)
                  SizedBox(
                    width: breit ? 112 : 84,
                    child: Column(
                      children: [
                        DingBild(d, groesse: breit ? 74 : 54),
                        Text(p.dinge[d]!.ist.text, textAlign: TextAlign.center, style: s.text.copyWith(fontSize: breit ? 16.5 : 14.5, height: 1.15)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
