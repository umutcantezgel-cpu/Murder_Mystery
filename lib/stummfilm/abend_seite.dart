import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/kapitelstimme.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import 'abend.dart';
import 'dreh.dart';
import 'film.dart';
import 'film_seite.dart';
import 'gespraech.dart';
import 'leuchttisch_seite.dart';
import 'noten.dart';
import 'programm.dart';
import 'saal.dart';
import 'stand.dart';
import 'vorstellung.dart';
import 'wer_seite.dart';
import 'zuviel_seite.dart';

/// Ein Abend von der Kassa bis zum Leuchttisch: Gespräch, Film, Gespräch, der Schnitt, Schluss.
class AbendSeite extends StatefulWidget {
  const AbendSeite({super.key, required this.programm, required this.nr, required this.onZu, this.onWeiter, this.abschnitt = 0, this.dreh = false});
  final Kinoprogramm programm;

  /// Ab 1.
  final int nr;
  final VoidCallback onZu;

  /// Der nächste Abend, wenn es einen gibt.
  final VoidCallback? onWeiter;

  /// Wo es weitergeht: 0 davor, 1 Film, 2 danach, 3 Leuchttisch, 4 Schluss.
  final int abschnitt;

  /// Ein Drehtag statt eines Abends.
  final bool dreh;

  @override
  State<AbendSeite> createState() => _AbendSeiteState();
}

class _AbendSeiteState extends State<AbendSeite> {
  late int _teil = widget.abschnitt;
  Kapitelstimme _stimme = Kapitelstimme.stumm('stummfilm');
  Vorstellung? _v;
  bool _da = false;

  Abend get _a => (widget.dreh ? widget.programm.drehtage : widget.programm.abende)[widget.nr - 1];

  late final _worte = widget.dreh ? widget.programm.worte.beimDreh : widget.programm.worte;
  bool _geklaert = false;

  /// Am letzten Drehtag läuft der ganze Film, und nur das Ende entsteht vor allen Leuten.
  List<Szene> _szenen(Kinostand kino) => !widget.dreh || widget.nr < Kinoprogramm.anzahl ? _a.film : [...widget.programm.premiere((tag, sz) => kino.klappen(tag, sz).lastOrNull), ..._a.film];

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final s = await Kapitelstimme.laden('stummfilm');
    if (!mounted) return s.dispose();
    setState(() {
      _stimme = s;
      _da = true;
    });
    _betrete();
  }

  @override
  void dispose() {
    _stimme.dispose();
    _v?.dispose();
    super.dispose();
  }

  /// Leere Abschnitte überspringen und merken, wo wir sind.
  void _betrete() {
    while (_leer(_teil)) {
      _teil++;
    }
    final kino = context.read<MetaStore>().kino;
    if (_teil == 1 && _v == null) _v = Vorstellung(szenen: _szenen(kino), blaetter: widget.programm.blaetter, stufe: Stufe.alle[kino.stufe - 1], geduldig: kino.geduldig, selbst: kino.selbst, zuZweit: kino.zuZweit, erstes: kino.filme == 0);
    if (_teil > 4) {
      widget.dreh ? kino.merkeDrehtag(widget.nr) : kino.merkeAbend(widget.nr);
      return widget.onZu();
    }
    widget.dreh ? kino.merkeDrehstelle(widget.nr, _teil) : kino.merkeStelle(widget.nr, _teil);
    setState(() {});
  }

  bool _leer(int teil) => switch (teil) { 0 => _a.davor.isEmpty, 1 => _a.film.isEmpty, 2 => _a.danach.isEmpty, 3 => _a.tisch == null && _a.zuviel == null, 4 => _a.schluss.isEmpty, _ => false };

  void _weiter() {
    _teil++;
    _betrete();
  }

  void _nochmal() {
    final alt = _v;
    _v = null;
    _betrete();
    WidgetsBinding.instance.addPostFrameCallback((_) => alt?.dispose());
  }

  bool _gemerkt = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (!_da) return const ColoredBox(color: Color(0xFF120605), child: SizedBox.expand());
    return switch (_teil) {
      0 => _rede(context, _a.davor, titel: _a.titel.text, unter: widget.dreh ? l.kino_drehtag(widget.nr) : l.kino_abend(widget.nr), weiter: l.kino_ans_klavier),
      1 when _v != null => FilmSeite(key: ObjectKey(_v), v: _v!, worte: _worte, titel: _a.folge.text, schluss: _a.ende, dreh: widget.dreh ? _regie : null, onZu: widget.onZu, ende: _ende),
      2 => _rede(context, _a.danach, weiter: _leer(3) ? null : l.kino_an_tisch),
      3 when _a.zuviel != null => ZuvielSeite(key: ValueKey('zuviel-${widget.nr}'), abend: _a, onFertig: _weiter, onZu: widget.onZu),
      3 => LeuchttischSeite(key: ValueKey('tisch-${widget.nr}'), abend: _a, onFertig: (_) => _weiter(), onZu: widget.onZu),
      _ when _a.verdacht.isNotEmpty && !_geklaert => WerSeite(key: const ValueKey('wer'), abend: _a, worte: _worte, stimme: _stimme, onFertig: () => setState(() => _geklaert = true), onZu: widget.onZu),
      _ => _rede(context, _a.schluss, weiter: widget.dreh ? l.kino_naechster : l.kino_gute_nacht),
    };
  }

  Widget _rede(BuildContext context, List<Rede> reden, {String? titel, String? unter, String? weiter}) => Scaffold(
        key: ValueKey('rede-$_teil'),
        backgroundColor: MFarben.von(context).grund,
        body: Stack(
          children: [
            Positioned.fill(child: Gespraech(reden: reden, worte: _worte, stimme: _stimme, titel: titel, unter: unter, weiter: weiter, onFertig: _weiter)),
            Positioned(top: MediaQuery.paddingOf(context).top + 6, right: MediaQuery.paddingOf(context).right + 6, child: ZuKnopf(onZu: widget.onZu)),
          ],
        ),
      );

  /// Vor der letzten Szene kommen am Premierenabend die fertigen.
  int get _vorher => widget.dreh && widget.nr == Kinoprogramm.anzahl ? Kinoprogramm.anzahl - 1 : 0;

  late final _regie = Drehregie(
    live: _vorher > 0,
    stimme: _stimme,
    gesehen: (sz) => context.read<MetaStore>().kino.klappen(widget.nr, sz - _vorher).toSet(),
    fertig: (sz, blatt) => context.read<MetaStore>().kino.merkeKlappe(widget.nr, sz - _vorher, blatt),
  );

  Widget _ende(BuildContext context, Vorstellung v) {
    if (!_gemerkt) {
      _gemerkt = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<MetaStore>().kino.merkeFilm('${widget.dreh ? 'dreh' : ''}${widget.nr}', v.sterne);
      });
    }
    return Filmende(
      v: v,
      worte: _worte,
      blaetter: widget.programm.blaetter,
      onNochmal: () {
        _gemerkt = false;
        _nochmal();
      },
      onWeiter: _weiter,
    );
  }
}

/// Was der Saal von diesem Abend hielt: Sterne, dazu zu jeder Szene ein Satz.
class Filmende extends StatelessWidget {
  const Filmende({super.key, required this.v, required this.worte, required this.blaetter, required this.onNochmal, required this.onWeiter});
  final Vorstellung v;
  final Kinoworte worte;
  final Map<String, Blatt> blaetter;
  final VoidCallback onNochmal, onWeiter;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    const hell = Color(0xFFF7E9CF), leise = Color(0xFFDCC9A6);
    String urteil(int i) {
      final (id, note) = v.zeugnis[i];
      if (v.szenen[i].drehbuch) return v.szenen[i].klappe(id).kurz.text;
      final passt = v.szenen[i].passung(blaetter[id]!.passt);
      return passt == 0
          ? l.kino_urteil_falsch
          : note > 0.86
              ? l.kino_urteil_gross
              : note > 0.65
                  ? (passt == 1 ? l.kino_urteil_schief : l.kino_urteil_gut)
                  : l.kino_urteil_holprig;
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 52, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Semantics(label: l.kino_sterne(v.sterne), child: Sterne(v.sterne, groesse: 54))),
            const SizedBox(height: 10),
            for (var i = 0; i < v.zeugnis.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 30, child: Text('${i + 1}', style: s.titel.copyWith(fontSize: 26, height: 1, color: const Color(0xFFC9923C)))),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(blaetter[v.zeugnis[i].$1]!.titel.text, style: s.text.copyWith(fontSize: 18, height: 1.15, fontWeight: FontWeight.w700, color: hell)),
                          Text(urteil(i), style: s.text.copyWith(fontSize: 16.5, height: 1.25, color: leise)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            MKnopf(key: const ValueKey('film-weiter'), text: l.kino_naechster, icon: Icons.chevron_right_rounded, onPressed: onWeiter),
            const SizedBox(height: 8),
            MKnopf(key: const ValueKey('film-nochmal'), text: l.kino_nochmal, art: MKnopfArt.zweit, icon: Icons.replay_rounded, onPressed: onNochmal),
          ],
        ),
      ),
    );
  }
}
