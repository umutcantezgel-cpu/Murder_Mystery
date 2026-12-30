import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../app/wartebild.dart';
import '../../ermittlung/gemeinsam/runde.dart';
import '../../ermittlung/gemeinsam/teile.dart';
import '../../ermittlung/gemeinsam/zugfolge.dart';
import '../../geraet/wach_bleiben.dart';
import '../../geschichte/abzeichen.dart';
import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../meta/meta_store.dart';
import '../../stammrunde/melden.dart';
import '../../stammrunde/stand.dart' show Glanz;
import '../../stil/stil.dart';
import '../code.dart';
import '../haeuser.dart';
import '../hausblatt.dart';
import '../knobel_seite.dart';
import '../nacht.dart';
import '../planer_seite.dart';
import 'lage.dart';

/// „Reihum der Dieb“ (Route `/puppenhaus/runde`): Jede Person plant am eigenen Gerät eine Nacht, dann knobeln die
/// anderen daran. Ohne Runde geht es zurück an den Tisch, an dem man sich trifft.
class PuppenrundeSeite extends StatefulWidget {
  const PuppenrundeSeite({super.key});

  @override
  State<PuppenrundeSeite> createState() => _PuppenrundeSeiteState();
}

class _PuppenrundeSeiteState extends State<PuppenrundeSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.puppenhaus;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'puppenhaus', child: _Tisch(key: ValueKey(lauf), runde: r));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.puppenrundeTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

class _Tisch extends StatefulWidget {
  const _Tisch({super.key, required this.runde});
  final Ermittlungsrunde runde;

  @override
  State<_Tisch> createState() => _TischState();
}

class _TischState extends State<_Tisch> with Inhaltholer<_Tisch> {
  late final MetaStore _meta = context.read<MetaStore>();
  late final Ermittlungsrunde _r = widget.runde;
  late final RundenKapitel _lauf = _r.kapitel!;
  Puppenwelt? _welt;
  late Diebesrunde _lage;
  Zugfolge? _folge;
  int _pos = 0, _fassung = 0;

  /// Hat jemand die Nacht gelöst, bleibt den anderen noch so viel Zeit.
  static const frist = Duration(seconds: 90);
  Timer? _uhr;
  int _uhrFuer = -1;
  DateTime _ende = DateTime.now();

  String get _ich => _r.ich;

  @override
  void initState() {
    super.initState();
    Wachhalter.instanz.an();
    hole(() async {
      final w = await Puppenwelt.laden();
      if (mounted) _setzDich(w);
    });
  }

  @override
  void dispose() {
    _uhr?.cancel();
    Wachhalter.instanz.aus();
    _r.removeListener(_rundeNeu);
    if (_folge case final z?) {
      _r.verlasseSaal(z);
      z.dispose();
    }
    super.dispose();
  }

  void _setzDich(Puppenwelt w) {
    _welt = w;
    _lage = Diebesrunde(lies: w.nacht);
    final alt = _meta.ermittlungsStand(rundenPlatz(_lauf.id));
    final z = _folge = _r.verhandle(
      darf: (z) {
        _hole();
        return _lage.darf(z);
      },
      bisher: (alt?['runde'] as Map?)?['lauf'] == _lauf.lauf ? Zugfolge.ausJson(alt!['zuege']) : const [],
    );
    _hole();
    z.addListener(_zuegeNeu);
    _r
      ..addListener(_rundeNeu)
      ..tut('puppen');
    _platziere();
    _stelleUhr();
    setState(() {});
  }

  void _hole() {
    final z = _folge;
    if (z == null) return;
    if (_fassung != z.fassung) {
      _fassung = z.fassung;
      _lage = Diebesrunde(lies: _welt!.nacht);
      _pos = 0;
    }
    z.zuege.skip(_pos).forEach(_lage.wende);
    _pos = z.laenge;
  }

  /// Wer die Liste führt, gibt allen einen Platz, auch wenn jemand kommt oder geht.
  void _platziere() {
    final z = _folge!;
    if (!z.leitet() || _lage.phase == Diebesphase.ende) return;
    _hole();
    final wer = [_ich, for (final m in _r.imKapitel) m.id]..sort();
    if (!listEquals(wer, _lage.sitze)) z.ziehe(['sitz', ...wer]);
  }

  void _rundeNeu() {
    if (!mounted) return;
    _platziere();
    setState(() {});
  }

  void _zuegeNeu() {
    if (!mounted) return;
    final vorher = _lage.phase;
    _hole();
    _meta.merkeErmittlung(rundenPlatz(_lauf.id), _lage.phase == Diebesphase.ende ? null : {'runde': {'lauf': _lauf.lauf}, 'zuege': _folge!.alsJson()});
    if (vorher != Diebesphase.ende && _lage.phase == Diebesphase.ende) _insBuch();
    if (vorher != _lage.phase) Klang.instanz.spiele(_lage.phase == Diebesphase.ende ? 'erfolg' : 'blatt', laut: 0.7);
    _amEnde();
    _stelleUhr();
    setState(() {});
  }

  /// Jedes Gerät führt sein eigenes Buch der Stammrunde.
  void _insBuch() {
    final rang = _lage.rangliste;
    if (!rang.contains(_ich)) return;
    meldeRunde(
      _meta,
      spiel: 'puppenhaus',
      leute: [for (final id in rang) (name: id == _ich ? _r.ichName : _r.nameVon(id), look: _look(id))],
      sieger: spitze(rang, _lage.gesamt),
      glanz: {Glanz.flink: spitze(rang, _lage.zuerst)},
      jeder: true,
      kennung: _lauf.lauf,
    );
  }

  Set<Abzeichen> _abzeichen = const {};
  void _amEnde() {
    if (_lage.phase == Diebesphase.ende && _lage.naechte.any((x) => x.von == _ich)) {
      _abzeichen = {..._abzeichen, ...neueAbzeichen(_meta, () => _meta.setzeGeschichte(Abzeichen.reihum.tat))};
    }
  }

  /// Zählt für alle herunter; wer die Liste führt, schließt die Nacht, sobald die Zeit um ist.
  void _stelleUhr() {
    if (_lage.phase != Diebesphase.knobeln || _lage.erster == null) {
      _uhr?.cancel();
      _uhrFuer = -1;
      return;
    }
    if (_uhrFuer == _lage.nr) return;
    _uhrFuer = _lage.nr;
    _ende = DateTime.now().add(frist);
    _uhr?.cancel();
    _uhr = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_rest <= 0 && _folge!.leitet()) _folge!.ziehe(['zeit', _lage.nr]);
      setState(() {});
    });
  }

  int get _rest => _ende.difference(DateTime.now()).inSeconds;

  /// Alle ziehen zugleich, darum bleibt die Liste an jedem Zug dran, bis er steht.
  void _zieh(List<Object?> was) => _folge!.bestehe(was);

  void _raus() => context.go(Routes.gemeinsam);

  // --- Wer ist wer ---------------------------------------------------------------

  String _name(String id) => id == _ich ? L.of(context).gemeinsam_du : _r.nameVon(id);
  LookDef _look(String id) => id == _ich ? _r.ichLook : _r.wer(id)?.look ?? const LookDef();
  int _farbe(String id) => id == _ich ? _r.farbe : _r.wer(id)?.farbe ?? 1;
  String _namen(Iterable<String> ids) => ids.map(_name).join(', ');

  Widget _bild(String id, double groesse, {IconData? zeichen}) => RundenBild(look: _look(id), farbe: _farbe(id), groesse: groesse, da: _lage.sitze.contains(id), zeichen: zeichen);

  /// Eine Zeile mit den Gesichtern der anderen und dem, was gerade zählt.
  Widget _leiste(Iterable<String> leute, String text, {bool hell = false, bool ansagen = true, IconData? Function(String id)? zeichen}) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(0, 6, breit ? 24 : 12, 4),
      child: Row(
        children: [
          for (final id in leute) Padding(padding: const EdgeInsets.only(right: 8), child: _bild(id, breit ? 46 : 34, zeichen: zeichen?.call(id))),
          const SizedBox(width: 2),
          Expanded(child: Semantics(liveRegion: hell && ansagen, child: Text(text, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 15, height: 1.2, color: hell ? f.akzentHell : f.papier)))),
        ],
      ),
    );
  }

  // --- Seiten --------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final w = _welt;
    if (w == null || _folge == null) return MZurueck(onZurueck: _raus, child: wartebild(_raus));
    return switch (_lage.phase) {
      Diebesphase.planen => _lage.abgegeben(_ich) ? _warten(w) : _planen(w),
      Diebesphase.knobeln => _lage.jetzt.von == _ich ? _zusehen(w) : _knobeln(w),
      Diebesphase.stand => _stand(w),
      Diebesphase.ende => _schluss(w),
    };
  }

  List<String> get _andere => [for (final s in _lage.sitze) if (s != _ich) s];

  Widget _planen(Puppenwelt w) {
    final l = L.of(context), fertig = _andere.where(_lage.abgegeben);
    return PlanerSeite(
      welt: w,
      leiste: _leiste(_andere, fertig.isEmpty ? l.phaus_runde_text : l.phaus_runde_unterwegs(_namen([_ich, for (final a in _andere) if (!_lage.abgegeben(a)) a])), zeichen: (id) => _lage.abgegeben(id) ? Icons.check_rounded : null),
      onFertig: (n) => _zieh(['plan', Nachtcode.schreibe(n)]),
      onZu: _raus,
    );
  }

  Widget _warten(Puppenwelt w) {
    final l = L.of(context), n = _lage.planVon(_ich)!, fehlen = [for (final a in _andere) if (!_lage.abgegeben(a)) a];
    return Hausblatt(
      titel: l.phaus_runde_titel,
      unter: l.phaus_plan_fertig,
      onZu: _raus,
      haus: NachtFilm(welt: w, nacht: n),
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _leiste(_andere, _andere.isEmpty ? l.gemeinsam_allein : l.phaus_runde_unterwegs(_namen(fehlen)), hell: true, zeichen: (id) => _lage.abgegeben(id) ? Icons.check_rounded : null),
          Text(l.phaus_runde_text, style: MSchrift.von(context).text),
          if (_lage.darf((von: _ich, was: const ['los'])))
            Padding(padding: const EdgeInsets.only(top: MMass.s16), child: MKnopf(key: const ValueKey('runde-los'), text: l.phaus_runde_ohne, art: MKnopfArt.zweit, onPressed: () => _zieh(const ['los']))),
        ],
      ),
    );
  }

  String? get _uhrText => _uhrFuer < 0 || _lage.erster == null ? null : L.of(context).phaus_runde_zeit(_lage.erster == _ich ? 'ja' : 'nein', _name(_lage.erster!), _rest < 0 ? 0 : _rest);

  Widget _knobeln(Puppenwelt w) {
    final l = L.of(context), x = _lage.jetzt, nr = _lage.nr, ich = _lage.versuch(nr, _ich);
    final mit = [for (final s in _lage.knobler) if (s != _ich) s];
    IconData? zeichen(String id) => _lage.versuch(nr, id).platz != null ? Icons.check_rounded : null;
    return KnobelSeite(
      key: ValueKey('nacht-$nr'),
      welt: w,
      nacht: x.nacht,
      titel: l.phaus_runde_nacht(_name(x.von)),
      entlastet: {...ich.falsch, ...ich.tipps},
      leiste: mit.isEmpty && _uhrText == null ? null : _leiste(mit, _uhrText ?? l.phaus_runde_warte(_namen(mit)), hell: _uhrText != null, ansagen: false, zeichen: zeichen),
      onFalsch: (p) => _zieh(['falsch', nr, p]),
      onTipp: (p) => _zieh(['tipp', nr, p]),
      onGeloest: () => _zieh(['richtig', nr]),
      fuss: _leiste(_lage.offen, l.phaus_runde_warte(_namen(_lage.offen)), hell: true),
      onZu: _raus,
    );
  }

  Widget _zusehen(Puppenwelt w) {
    final l = L.of(context), s = MSchrift.von(context), n = _lage.jetzt.nacht;
    return Hausblatt(
      titel: l.phaus_runde_deine,
      unter: _uhrText ?? '',
      onZu: _raus,
      haus: NachtFilm(key: ValueKey('film-${_lage.nr}'), welt: w, nacht: n),
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.phaus_runde_zusehen, style: s.text),
          const SizedBox(height: MMass.s12),
          for (final id in _lage.knobler) _wer(w, id, n, _lage.versuch(_lage.nr, id).platz != null ? l.phaus_runde_durchschaut : l.phaus_runde_knobelt),
        ],
      ),
    );
  }

  /// Eine Person mit dem, was sie zu dieser Nacht gemeint hat, und ihren Punkten.
  Widget _wer(Puppenwelt w, String id, Nacht n, String was, {int? punkte}) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    final v = _lage.versuch(_lage.nr, id);
    return Padding(
      key: ValueKey('wer-$id'),
      padding: const EdgeInsets.only(bottom: MMass.s12),
      child: Row(
        children: [
          _bild(id, breit ? 64 : 48, zeichen: v.platz == null ? null : Icons.check_rounded),
          const SizedBox(width: MMass.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(TextSpan(children: [TextSpan(text: _name(id), style: TextStyle(color: rundenFarbe(_farbe(id)))), if (was.isNotEmpty) TextSpan(text: '  $was', style: s.text)]), style: s.ueberschrift.copyWith(fontSize: breit ? 25 : 20, height: 1.15)),
                if (v.falsch.isNotEmpty) Text(l.phaus_runde_verdacht([for (final p in v.falsch) w.puppen[p].name].join(', ')), style: s.leise.copyWith(fontSize: breit ? 17 : 15)),
              ],
            ),
          ),
          if (punkte != null) Text('+$punkte', style: s.titel.copyWith(fontSize: breit ? 34 : 27, color: punkte > 0 ? f.akzentHell : f.papierLeise)),
        ],
      ),
    );
  }

  Widget _stand(Puppenwelt w) {
    final l = L.of(context), s = MSchrift.von(context), nr = _lage.nr, x = _lage.jetzt, breit = MRahmen.doppelseite(context);
    final e = Erzaehler(l, w, w.haeuser[x.nacht.haus]);
    final fehlen = [for (final a in _lage.sitze) if (!_lage.bereit(a)) a];
    return Hausblatt(
      titel: x.von == _ich ? l.phaus_runde_deine : l.phaus_runde_nacht(_name(x.von)),
      unter: l.phaus_war_es(e.name(x.nacht.dieb)),
      onZu: _raus,
      haus: NachtFilm(key: ValueKey('stand-$nr'), welt: w, nacht: x.nacht),
      fuss: _lage.bereit(_ich)
          ? _leiste(fehlen, l.phaus_runde_bereit(_namen(fehlen)), hell: true)
          : MKnopf(key: const ValueKey('runde-weiter'), text: l.phaus_runde_weiter, icon: Icons.chevron_right_rounded, onPressed: () => _zieh(['weiter', nr])),
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.phaus_wahrheit(e.name(x.nacht.dieb), e.stunden[x.nacht.zeit], e.haus.zimmer[x.nacht.ort].wo), style: s.text.copyWith(fontSize: breit ? 20 : 16.5, height: 1.28)),
          const SizedBox(height: MMass.s12),
          for (final id in [for (final a in _lage.rangliste) if (a != x.von) a, x.von])
            if (id == x.von || _lage.versuch(nr, id).platz != null || _lage.knobler.contains(id))
              _wer(w, id, x.nacht, id == x.von || _lage.versuch(nr, id).platz != null ? '' : l.phaus_runde_zeit_um, punkte: _lage.punkte(nr, id)),
          const SizedBox(height: MMass.s4),
          Text(l.phaus_runde_stand, style: s.marke),
          _tabelle(),
        ],
      ),
    );
  }

  Widget _tabelle() {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    final alle = _lage.rangliste, hoechste = _lage.gesamt(alle.first);
    return Column(
      children: [
        for (final id in alle)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                _bild(id, breit ? 40 : 32),
                const SizedBox(width: MMass.s8),
                SizedBox(width: breit ? 130 : 92, child: Text(_name(id), maxLines: 1, overflow: TextOverflow.ellipsis, style: s.text.copyWith(fontSize: breit ? 19 : 16.5))),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedFractionallySizedBox(
                      duration: MBewegung.langsam(context),
                      curve: Curves.easeOutCubic,
                      widthFactor: hoechste == 0 ? 0.02 : (_lage.gesamt(id) / hoechste).clamp(0.02, 1),
                      child: Container(height: breit ? 16 : 12, color: rundenFarbe(_farbe(id))),
                    ),
                  ),
                ),
                const SizedBox(width: MMass.s8),
                Text(l.phaus_runde_punkte(_lage.gesamt(id)), style: s.marke.copyWith(fontSize: breit ? 18 : 15)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _schluss(Puppenwelt w) {
    final l = L.of(context), alle = _lage.rangliste, hoechste = _lage.gesamt(alle.first);
    final vorn = [for (final a in alle) if (_lage.gesamt(a) == hoechste) a], breit = MRahmen.doppelseite(context);
    return Hausblatt(
      titel: vorn.length > 1 ? l.phaus_runde_gleich : (vorn.single == _ich ? l.phaus_runde_du_gewinnst : l.phaus_runde_gewinnt(_name(vorn.single))),
      unter: l.phaus_runde_titel,
      onZu: _raus,
      haus: NachtFilm(key: const ValueKey('schluss'), welt: w, nacht: (_lage.naechte.where((x) => x.von == vorn.first).firstOrNull ?? _lage.jetzt).nacht),
      fuss: Wrap(
        spacing: MMass.s8,
        runSpacing: MMass.s8,
        children: [
          if (_r.gastgeber) MKnopf(key: const ValueKey('runde-nochmal'), text: l.phaus_runde_nochmal, icon: Icons.replay_rounded, onPressed: () => _r.beginne(RundenKapitel.spiel(RundenKapitel.puppenhaus))),
          MKnopf(text: l.gemeinsam_runde, art: MKnopfArt.zweit, onPressed: _raus),
        ],
      ),
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(spacing: MMass.s12, children: [for (final v in vorn) _bild(v, breit ? 150 : 104, zeichen: Icons.star_rounded)]),
          const SizedBox(height: MMass.s16),
          _tabelle(),
          const Pokalzeile(hin: false, spiel: 'puppenhaus'),
          if (_abzeichen.isNotEmpty) Padding(padding: const EdgeInsets.only(top: MMass.s24), child: AbzeichenZeilen(_abzeichen)),
        ],
      ),
    );
  }
}
