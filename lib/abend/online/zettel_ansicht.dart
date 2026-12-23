import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_core/runden.dart' show Sitz, ZettelSatz, Zwischenruf;
import 'package:mordakte_netz/mordakte_netz.dart' show AbendFehler;

import '../../l10n/lookup.dart';
import '../../party/daten.dart';
import '../../stil/stil.dart';
import '../../ui/haptics.dart';
import 'ansicht.dart';
import 'gast_dienst.dart';
import 'gastgeber_dienst.dart' show gastgeberPlatz;
import 'gastgeber_sitzung.dart';
import 'online_fehler.dart';
import 'online_teile.dart';

/// Zettel unter dem Tisch und Zwischenrufe, wie ein Gerät sie sieht: ein Gast ([ZettelLage.gast]) oder
/// der Gastgeber ([ZettelLage.gastgeber]). Alles stammt aus der Ansicht des Raums (`ZettelModul`).
class ZettelLage {
  const ZettelLage({required this.ansicht, required this.ichId, required this.daten, required this.senden});

  factory ZettelLage.gast(GastDienst d) => ZettelLage(ansicht: d.ansicht, ichId: d.spielerId, daten: d.daten, senden: d.befehl);

  factory ZettelLage.gastgeber(GastgeberSitzung s) => ZettelLage(
        ansicht: s.dienst.ansicht,
        ichId: jText(s.dienst.ansicht['host'], gastgeberPlatz),
        daten: s.daten,
        senden: (n) async {
          try {
            await s.dienst.verb.befehl(n);
            return null;
          } on AbendFehler catch (e) {
            return e.key;
          }
        },
      );

  final Map<String, Object?> ansicht;
  final String ichId;
  final PartyDaten? daten;

  /// Schickt eine Raumnachricht; `null` bei Erfolg, sonst der Schlüssel der Ablehnung.
  final Future<String?> Function(Map<String, Object?>) senden;

  Map<String, Object?> get _tisch => jMap(ansicht['zettel']);
  Map<String, Object?> get _meine => jMap(jMap(ansicht['privat'])['zettel']);

  /// Gibt es an diesem Abend Zettel, und hat er schon begonnen?
  bool get da => ansicht['zettel'] is Map;

  /// Darf jetzt noch zugesteckt werden?
  bool get offen => _meine.containsKey('frei');
  int get frei => jZahl(_meine['frei']);
  int get zahl => jZahl(_tisch['zahl']);
  List<Map<String, Object?>> get post => jMaps(_meine['post']);
  List<Map<String, Object?>> get gesendet => jMaps(_meine['gesendet']);
  List<Map<String, Object?>> get rufe => jMaps(_tisch['rufe']);
  int get ungelesen => post.where((z) => z['gelesen'] != true).length;

  /// Ab der Auflösung liegt alles offen, mit Absender.
  bool get aufgedeckt => _tisch['alle'] is List;
  List<Map<String, Object?>> get alle => jMaps(_tisch['alle']);

  List<SpielerInfo> get spieler => spielerAusAnsicht(ansicht);
  SpielerInfo? platz(String id) => spieler.where((s) => s.id == id).firstOrNull;
  String nameVon(String id) => platz(id)?.name ?? '';

  LookDef? kopf(String? figur) =>
      onlineAussehen(daten, figur, detektiv: ansicht['detektivGeschlecht'] is String ? ansicht['detektivGeschlecht']! as String : null);

  LookDef? gesicht(String id) {
    final s = platz(id);
    return kopf(s?.rolle ?? (s?.sitz == Sitz.detektiv ? onlineDetektivId(daten) : null));
  }

  String figurName(String? id) => switch (daten?.kanon.figur(id ?? '')?['name']) { final String n => n, _ => id ?? '' };
  String ortName(String? id) => daten?.kanon.graph.raeume[id]?.anzeigename ?? id ?? '';

  /// Wen ein Satz nennen kann: wer am Tisch eine Figur spielt und alle Verdächtigen, in der Folge der Akte.
  List<String> get figuren {
    final d = daten;
    if (d == null) return const [];
    final da = {...d.kanon.kernverdaechtige, for (final s in spieler) ?s.rolle};
    return [for (final f in d.kanon.figuren) if (da.contains(f['id'])) f['id']! as String];
  }

  List<String> get orte => [...?daten?.kanon.graph.raeume.keys];

  String wortlaut(L l, Map<String, Object?> z) {
    final satz = ZettelSatz.lesen(z['satz']);
    return satz == null ? '' : zettelText(l, satz, figur: figurName(jText(z['figur'])), ort: ortName(jText(z['ort'])));
  }
}

String zettelText(L l, ZettelSatz satz, {String figur = '…', String ort = '…'}) => switch (satz) {
      ZettelSatz.weissWas => l.zettel_satz_weissWas,
      ZettelSatz.luegst => l.zettel_satz_luegst,
      ZettelSatz.schweige => l.zettel_satz_schweige,
      ZettelSatz.angebot => l.zettel_satz_angebot,
      ZettelSatz.hilfe => l.zettel_satz_hilfe,
      ZettelSatz.zusammen => l.zettel_satz_zusammen,
      ZettelSatz.beobachtet => l.zettel_satz_beobachtet,
      ZettelSatz.ablenken => l.zettel_satz_ablenken,
      ZettelSatz.verzeih => l.zettel_satz_verzeih,
      ZettelSatz.danke => l.zettel_satz_danke,
      ZettelSatz.ja => l.zettel_satz_ja,
      ZettelSatz.nein => l.zettel_satz_nein,
      ZettelSatz.traueNicht => l.zettel_satz_traueNicht(figur),
      ZettelSatz.luegt => l.zettel_satz_luegt(figur),
      ZettelSatz.gesehen => l.zettel_satz_gesehen(figur),
      ZettelSatz.fragNoch => l.zettel_satz_fragNoch(figur),
      ZettelSatz.treffen => l.zettel_satz_treffen(ort),
      ZettelSatz.schauNach => l.zettel_satz_schauNach(ort),
      ZettelSatz.warDort => l.zettel_satz_warDort(figur, ort),
    };

String rufText(L l, Zwischenruf ruf) => switch (ruf) {
      Zwischenruf.oh => l.ruf_oh,
      Zwischenruf.verdacht => l.ruf_verdacht,
      Zwischenruf.unsinn => l.ruf_unsinn,
      Zwischenruf.bravo => l.ruf_bravo,
      Zwischenruf.ruhe => l.ruf_ruhe,
    };

/// Liegt über einer Seite des Abends: Zwischenrufe springen mit Gesicht ins Bild, zugesteckte Zettel
/// schieben sich als Papierecke vom Rand herein, dazu der Knopf zum Schreiben ([mitKnopf]).
class ZettelBereich extends StatefulWidget {
  const ZettelBereich({super.key, required this.hoerer, required this.lage, required this.child, this.mitKnopf = true});

  /// Meldet jede neue Ansicht des Raums.
  final Listenable hoerer;
  final ZettelLage Function() lage;

  /// Aus, wenn der Knopf schon woanders steht (Leiste des Gastgebers).
  final bool mitKnopf;
  final Widget child;

  @override
  State<ZettelBereich> createState() => _ZettelBereichState();
}

class _ZettelBereichState extends State<ZettelBereich> {
  static const _dauer = Duration(milliseconds: 2800);

  final _rufe = <({int nr, String von, Zwischenruf art})>[];
  final _uhren = <Timer>{};
  int? _letzterRuf;
  int? _zahl;
  int _ungelesen = 0;
  bool _wandert = false;
  bool _allesGesehen = false;
  bool _auf = false;

  @override
  void initState() {
    super.initState();
    widget.hoerer.addListener(_neu);
    _neu();
  }

  @override
  void dispose() {
    widget.hoerer.removeListener(_neu);
    for (final u in _uhren) {
      u.cancel();
    }
    super.dispose();
  }

  void _spaeter(VoidCallback tun) {
    late final Timer u;
    u = Timer(_dauer, () {
      _uhren.remove(u);
      if (mounted) setState(tun);
    });
    _uhren.add(u);
  }

  /// Vergleicht die neue Ansicht mit der letzten. Was beim Öffnen der Seite schon dalag, meldet sich nicht.
  void _neu() {
    if (!mounted) return;
    final z = widget.lage();
    if (!z.da) return;
    final erste = _zahl == null;
    final rufe = z.rufe;
    final hoechster = rufe.fold(_letzterRuf ?? 0, (int m, r) => math.max(m, jZahl(r['nr'])));
    final neueRufe = [
      for (final r in rufe)
        if (!erste && jZahl(r['nr']) > (_letzterRuf ?? 0))
          if (Zwischenruf.lesen(r['art']) case final art?) (nr: jZahl(r['nr']), von: jText(r['von']), art: art),
    ];
    final ungelesen = z.ungelesen;
    final fuerMich = ungelesen > _ungelesen;
    final fremd = !erste && !fuerMich && !z.aufgedeckt && z.zahl > _zahl! && jZahl(z.gesendet.lastOrNull?['nr']) != z.zahl;
    _letzterRuf = hoechster;
    _zahl = z.zahl;
    if (fuerMich && !erste) Haptics.medium();
    if (neueRufe.isNotEmpty) Haptics.light();
    if (neueRufe.isEmpty && !fremd && ungelesen == _ungelesen) return;
    setState(() {
      _ungelesen = ungelesen;
      if (fremd) {
        _wandert = true;
        _spaeter(() => _wandert = false);
      }
      for (final r in neueRufe) {
        _rufe.removeWhere((a) => a.von == r.von);
        _rufe.add(r);
        _spaeter(() => _rufe.removeWhere((a) => a.nr == r.nr));
      }
    });
  }

  Future<void> _oeffnen() async {
    setState(() {
      _auf = true;
      _allesGesehen = widget.lage().aufgedeckt;
    });
    await zeigeZettel(context, hoerer: widget.hoerer, lage: widget.lage);
    if (mounted) setState(() => _auf = false);
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          Positioned.fill(
            child: SafeArea(
              child: ListenableBuilder(
                listenable: widget.hoerer,
                builder: (context, _) {
                  final z = widget.lage();
                  if (!z.da) return const SizedBox.shrink();
                  final l = L.of(context);
                  final offenlegen = z.aufgedeckt && z.alle.isNotEmpty && !_allesGesehen;
                  final ecke = _auf
                      ? null
                      : z.aufgedeckt
                          ? (offenlegen ? l.zettel_alle_offen : null)
                          : (z.ungelesen > 0 ? l.zettel_fuer_dich(z.ungelesen) : null);
                  return Stack(
                    children: [
                      if (widget.mitKnopf && (z.offen || z.post.isNotEmpty || z.alle.isNotEmpty))
                        Positioned(top: MMass.s4, right: MMass.s8, child: ZettelKnopf(lage: z, onTap: _oeffnen, hinterlegt: true)),
                      Positioned(
                        top: widget.mitKnopf ? 64 : MMass.s16,
                        right: 0,
                        child: _Hereinschieben(
                          vonRechts: true,
                          child: ecke == null ? null : _Papierecke(key: const ValueKey('zettel-ecke'), text: ecke, onTap: _oeffnen),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        // Am PC unten in der Ecke, dort steht kein Text; hochkant über der großen Figur.
                        top: MRahmen.doppelseite(context) ? null : (widget.mitKnopf ? 72 : MMass.s16) + (ecke == null ? 0 : 60),
                        bottom: MRahmen.doppelseite(context) ? MMass.s32 : null,
                        right: 56,
                        child: Semantics(
                          liveRegion: true,
                          child: IgnorePointer(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final r in _rufe)
                                  _Ruf(key: ValueKey('ruf-${r.nr}'), look: z.gesicht(r.von), name: z.nameVon(r.von), text: rufText(l, r.art)),
                                if (_wandert) _Hereinschieben(child: _Gefluester(text: l.zettel_unterwegs)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      );
}

/// Umschlag mit der Zahl der ungelesenen Zettel.
class ZettelKnopf extends StatelessWidget {
  const ZettelKnopf({super.key, required this.lage, required this.onTap, this.hinterlegt = false});

  final ZettelLage lage;
  final VoidCallback onTap;

  /// Dunkler Grund, wenn der Knopf frei über dem Raum steht.
  final bool hinterlegt;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final neu = lage.ungelesen;
    return Badge(
      isLabelVisible: neu > 0,
      label: Text('$neu'),
      backgroundColor: f.akzent,
      textColor: f.akzentAuf,
      offset: const Offset(-4, 4),
      child: IconButton(
        key: const ValueKey('zettel-knopf'),
        tooltip: L.of(context).zettel_knopf,
        onPressed: onTap,
        icon: const Icon(Icons.mail_outline_rounded),
        color: f.papier,
        style: hinterlegt ? IconButton.styleFrom(backgroundColor: f.grund.withValues(alpha: 0.6)) : null,
        constraints: const BoxConstraints(minWidth: MMass.tippflaeche, minHeight: MMass.tippflaeche),
      ),
    );
  }
}

/// Öffnet Post, Zwischenrufe und das Schreiben eines Zettels, ab der Auflösung alle Zettel des Abends.
Future<void> zeigeZettel(BuildContext context, {required Listenable hoerer, required ZettelLage Function() lage}) => showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.82),
      builder: (_) => _ZettelFenster(hoerer: hoerer, lage: lage),
    );

class _ZettelFenster extends StatefulWidget {
  const _ZettelFenster({required this.hoerer, required this.lage});

  final Listenable hoerer;
  final ZettelLage Function() lage;

  @override
  State<_ZettelFenster> createState() => _ZettelFensterState();
}

class _ZettelFensterState extends State<_ZettelFenster> {
  String? _an;
  ZettelSatz? _satz;
  String? _figur;
  String? _ort;
  bool _name = false;
  bool _laeuft = false;
  bool _stumm = false;
  String? _meldung;
  Timer? _rufPause;

  /// Was der Empfänger gerade aufgefaltet hat.
  final _gelesen = <int>{};

  @override
  void dispose() {
    _rufPause?.cancel();
    super.dispose();
  }

  bool get _fertig {
    final s = _satz;
    return _an != null && s != null && (!s.figur || _figur != null) && (!s.ort || _ort != null);
  }

  Future<bool> _senden(Map<String, Object?> nachricht) async {
    final fehler = await widget.lage().senden(nachricht);
    if (mounted) setState(() => _meldung = fehler == null ? null : befehlsFehlerText(L.of(context), fehler));
    return fehler == null;
  }

  Future<void> _zustecken() async {
    final satz = _satz!;
    setState(() => _laeuft = true);
    final ok = await _senden({
      'typ': 'zettel',
      'an': _an,
      'satz': satz.name,
      if (satz.figur) 'figur': _figur,
      if (satz.ort) 'ort': _ort,
      if (_name) 'unterschrieben': true,
    });
    if (!mounted) return;
    if (ok) Haptics.medium();
    setState(() {
      _laeuft = false;
      if (!ok) return;
      _satz = _figur = _ort = null;
      _meldung = L.of(context).zettel_zugesteckt;
    });
  }

  void _rufen(Zwischenruf ruf) {
    Haptics.selection();
    setState(() => _stumm = true);
    // So lange wartet auch der Raum zwischen zwei Rufen eines Platzes.
    _rufPause = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _stumm = false);
    });
    unawaited(_senden({'typ': 'ruf', 'art': ruf.name}));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.hoerer,
        builder: (context, _) {
          final l = L.of(context);
          final z = widget.lage();
          final schreiben = z.offen && z.frei > 0;
          return MKarteikartenDialog(
            titel: z.aufgedeckt ? l.zettel_alle_titel : l.zettel_titel,
            inhalt: z.aufgedeckt ? _alle(l, z) : _tisch(context, l, z),
            aktionen: [
              MKnopf(text: l.common_close, art: MKnopfArt.zweit, onPressed: () => Navigator.of(context).pop()),
              if (schreiben)
                MKnopf(
                  key: const ValueKey('zettel-zustecken'),
                  text: l.zettel_zustecken,
                  icon: Icons.mail_rounded,
                  onPressed: _fertig && !_laeuft ? () => unawaited(_zustecken()) : null,
                ),
            ],
          );
        },
      );

  Widget _alle(L l, ZettelLage z) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (z.alle.isEmpty) Text(l.zettel_alle_keine, style: MPapierSchrift.text),
          for (final (i, a) in z.alle.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      OnlineKopf(look: z.gesicht(jText(a['von'])), groesse: 44),
                      const SizedBox(width: MMass.s12),
                      Expanded(
                        child: Text(l.zettel_von_an(z.nameVon(jText(a['von'])), z.nameVon(jText(a['an']))), style: MPapierSchrift.zwischentitel),
                      ),
                    ],
                  ),
                  const SizedBox(height: MMass.s8),
                  ZettelPapier(
                    samen: i,
                    text: z.wortlaut(l, a),
                    fuss: [
                      if (jZahl(a['runde']) > 0) l.zettel_runde(jZahl(a['runde'])),
                      if (a['unterschrieben'] != true) l.zettel_ohne_namen,
                    ].join(' · '),
                  ),
                ],
              ),
            ),
        ],
      );

  Widget _tisch(BuildContext context, L l, ZettelLage z) {
    final post = z.post.reversed.toList();
    final satz = _satz;
    final andere = [for (final s in z.spieler) if (s.id != z.ichId) s];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_meldung case final m?)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s16),
            child: Semantics(liveRegion: true, child: Text(m, key: const ValueKey('zettel-meldung'), style: MPapierSchrift.kursiv)),
          ),
        if (post.isNotEmpty) ...[
          _Titel(l.zettel_post),
          for (final p in post)
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s12),
              child: ZettelPapier(
                key: ValueKey('zettel-${p['nr']}'),
                samen: jZahl(p['nr']),
                text: z.wortlaut(l, p),
                aufschrift: z.nameVon(z.ichId),
                fuss: jText(p['von']).isEmpty ? l.zettel_ohne_namen : z.nameVon(jText(p['von'])),
                onAuffalten: p['gelesen'] == true || _gelesen.contains(jZahl(p['nr']))
                    ? null
                    : () {
                        Haptics.light();
                        setState(() => _gelesen.add(jZahl(p['nr'])));
                        unawaited(_senden({'typ': 'zettelGelesen', 'nr': jZahl(p['nr'])}));
                      },
              ),
            ),
          const SizedBox(height: MMass.s16),
        ],
        _Titel(l.ruf_titel),
        Wrap(
          spacing: MMass.s8,
          runSpacing: MMass.s8,
          children: [
            for (final r in Zwischenruf.values)
              _Streifen(key: ValueKey('rufen-${r.name}'), text: rufText(l, r), laut: true, onTap: _stumm ? null : () => _rufen(r)),
          ],
        ),
        const SizedBox(height: MMass.s24),
        if (z.offen) ...[
          _Titel(l.zettel_schreiben),
          Text(l.zettel_hinweis, style: MPapierSchrift.leise),
          const SizedBox(height: MMass.s4),
          Text(l.zettel_rest(z.frei), key: const ValueKey('zettel-rest'), style: MPapierSchrift.leise),
        ],
        if (z.offen && z.frei > 0 && andere.isNotEmpty) ...[
          const SizedBox(height: MMass.s16),
          Text(l.zettel_an, style: MPapierSchrift.zwischentitel),
          const SizedBox(height: MMass.s8),
          _Koepfe(
            vorsilbe: 'zettel-an',
            koepfe: [
              for (final s in andere) (id: s.id, name: s.name, unter: s.rolle == null ? '' : z.figurName(s.rolle), look: z.gesicht(s.id)),
            ],
            gewaehlt: _an,
            onWahl: (id) => setState(() => _an = id),
          ),
          if (_an != null) ...[
            const SizedBox(height: MMass.s16),
            Text(l.zettel_was, style: MPapierSchrift.zwischentitel),
            const SizedBox(height: MMass.s8),
            Wrap(
              spacing: MMass.s8,
              runSpacing: MMass.s8,
              children: [
                for (final s in ZettelSatz.values)
                  if ((!s.figur || z.figuren.isNotEmpty) && (!s.ort || z.orte.isNotEmpty))
                    _Streifen(
                      key: ValueKey('satz-${s.name}'),
                      // „Treffpunkt: ….“ liest sich ohne den Schlusspunkt.
                      text: zettelText(l, s).replaceAll('….', '…'),
                      gewaehlt: satz == s,
                      onTap: () => setState(() => _satz = s),
                    ),
              ],
            ),
          ],
          if (satz != null && satz.figur) ...[
            const SizedBox(height: MMass.s16),
            Text(l.zettel_wer, style: MPapierSchrift.zwischentitel),
            const SizedBox(height: MMass.s8),
            _Koepfe(
              vorsilbe: 'zettel-figur',
              koepfe: [for (final f in z.figuren) (id: f, name: z.figurName(f), unter: '', look: z.kopf(f))],
              gewaehlt: _figur,
              onWahl: (id) => setState(() => _figur = id),
            ),
          ],
          if (satz != null && satz.ort) ...[
            const SizedBox(height: MMass.s16),
            Text(l.zettel_wo, style: MPapierSchrift.zwischentitel),
            const SizedBox(height: MMass.s8),
            Wrap(
              spacing: MMass.s8,
              runSpacing: MMass.s8,
              children: [
                for (final o in z.orte)
                  _Streifen(key: ValueKey('ort-$o'), text: z.ortName(o), gewaehlt: _ort == o, onTap: () => setState(() => _ort = o)),
              ],
            ),
          ],
          if (_fertig) ...[
            const SizedBox(height: MMass.s24),
            ZettelPapier(
              samen: z.gesendet.length + 3,
              text: zettelText(l, satz!, figur: z.figurName(_figur), ort: z.ortName(_ort)),
              fuss: _name ? z.nameVon(z.ichId) : l.zettel_ohne_namen,
            ),
            const SizedBox(height: MMass.s12),
            MSchalterZeile(
              key: const ValueKey('zettel-name'),
              text: l.zettel_unterschreiben,
              wert: _name,
              onChanged: (w) => setState(() => _name = w),
              semantik: l.zettel_unterschreiben,
            ),
          ],
        ],
        if (z.gesendet.isNotEmpty) ...[
          const SizedBox(height: MMass.s16),
          for (final g in z.gesendet.reversed)
            Text(
              g['gelesen'] == true ? l.zettel_an_gelesen(z.nameVon(jText(g['an']))) : l.zettel_an_ungelesen(z.nameVon(jText(g['an']))),
              style: MPapierSchrift.leise,
            ),
        ],
      ],
    );
  }
}

class _Titel extends StatelessWidget {
  const _Titel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: MMass.s8),
        child: Semantics(header: true, child: Text(text.toUpperCase(), style: MPapierSchrift.marke)),
      );
}

/// Ein Stück liniertes Papier mit Handschrift. Mit [onAuffalten] liegt es noch gefaltet da und klappt beim
/// Antippen auf.
class ZettelPapier extends StatelessWidget {
  const ZettelPapier({super.key, required this.text, this.fuss = '', this.samen = 0, this.aufschrift = '', this.onAuffalten});

  final String text;
  final String fuss;
  final int samen;

  /// Steht außen auf dem gefalteten Zettel.
  final String aufschrift;
  final VoidCallback? onAuffalten;

  @override
  Widget build(BuildContext context) {
    final zu = onAuffalten != null;
    final schief = MediaQuery.disableAnimationsOf(context) ? 0.0 : (samen.isEven ? -1 : 1) * (0.006 + (samen % 3) * 0.004);
    final blatt = CustomPaint(
      painter: _PapierMaler(samen: samen, gefaltet: zu),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
        child: zu
            ? Text(aufschrift, maxLines: 1, overflow: TextOverflow.ellipsis, style: MDruckSchrift.hand.copyWith(fontSize: 27, height: 1.15))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: MDruckSchrift.hand.copyWith(fontSize: 27, height: 1.15)),
                  if (fuss.isNotEmpty) ...[const SizedBox(height: MMass.s8), Text(fuss, style: MDruckSchrift.leise)],
                ],
              ),
      ),
    );
    return Transform.rotate(
      angle: schief,
      child: AnimatedSize(
        duration: MBewegung.normal(context),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: zu
            ? Semantics(
                button: true,
                label: L.of(context).zettel_auffalten,
                excludeSemantics: true,
                onTap: onAuffalten,
                child: Material(type: MaterialType.transparency, child: InkWell(onTap: onAuffalten, child: blatt)),
              )
            : blatt,
      ),
    );
  }
}

class _PapierMaler extends CustomPainter {
  const _PapierMaler({required this.samen, required this.gefaltet});

  final int samen;
  final bool gefaltet;

  @override
  void paint(Canvas canvas, Size size) {
    final zufall = math.Random(samen + 11);
    // Oben und an den Seiten sauber, unten aus dem Block gerissen.
    final pfad = Path()
      ..moveTo(0, 1)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - 2, size.height - 4);
    for (var x = size.width - 2; x > 0; x -= 7 + zufall.nextDouble() * 9) {
      pfad.lineTo(x, size.height - 6 + zufall.nextDouble() * 6);
    }
    pfad
      ..lineTo(0, size.height - 4)
      ..close();
    canvas
      ..drawShadow(pfad, const Color(0xFF000000), 5, false)
      ..drawPath(pfad, Paint()..color = MDruck.karteikarte)
      ..save()
      ..clipPath(pfad);
    if (gefaltet) {
      // Die obere Hälfte liegt über der unteren: ein weicher Schatten unter der Kante.
      final falz = size.height * 0.74;
      canvas
        ..drawRect(Rect.fromLTWH(0, falz, size.width, size.height), Paint()..color = MDruck.blattSchatten)
        ..drawRect(
          Rect.fromLTWH(0, falz, size.width, 10),
          Paint()
            ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x55000000), Color(0x00000000)])
                .createShader(Rect.fromLTWH(0, falz, size.width, 10)),
        );
    } else {
      final linie = Paint()
        ..color = MDruck.linieBlau.withValues(alpha: 0.22)
        ..strokeWidth = 1;
      for (var y = 46.0; y < size.height; y += 31) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), linie);
      }
      canvas.drawLine(const Offset(14, 0), Offset(14, size.height), Paint()..color = MDruck.linieRot.withValues(alpha: 0.35));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PapierMaler alt) => alt.samen != samen || alt.gefaltet != gefaltet;
}

/// Kurzer Satz zum Antippen, schräg geschnitten wie alles Bedienbare.
class _Streifen extends StatelessWidget {
  const _Streifen({super.key, required this.text, required this.onTap, this.gewaehlt = false, this.laut = false});

  final String text;
  final VoidCallback? onTap;
  final bool gewaehlt;

  /// Plakatschrift für Zwischenrufe.
  final bool laut;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final form = MSchraege(schraege: 10, side: BorderSide(color: gewaehlt ? f.akzent : f.linieStark, width: 1.4));
    final stil = laut ? MPapierSchrift.ueberschrift.copyWith(fontSize: 22, height: 1.1) : MPapierSchrift.text.copyWith(fontSize: 17, height: 1.2);
    return Semantics(
      button: true,
      selected: gewaehlt,
      enabled: onTap != null,
      child: AnimatedOpacity(
        opacity: onTap == null ? 0.4 : 1,
        duration: MBewegung.schnell(context),
        child: Material(
          color: gewaehlt ? f.akzent : f.flaecheHoch.withValues(alpha: 0.6),
          shape: form,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap == null
                ? null
                : () {
                    Haptics.selection();
                    onTap!();
                  },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 20, 10),
                child: Align(
                  widthFactor: 1,
                  heightFactor: 1,
                  alignment: Alignment.centerLeft,
                  child: Text(text, style: stil.copyWith(color: gewaehlt ? f.akzentAuf : f.papier)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gesichter zum Antippen, in einer Reihe zum Wischen.
class _Koepfe extends StatelessWidget {
  const _Koepfe({required this.vorsilbe, required this.koepfe, required this.gewaehlt, required this.onWahl});

  final String vorsilbe;
  final List<({String id, String name, String unter, LookDef? look})> koepfe;
  final String? gewaehlt;
  final ValueChanged<String> onWahl;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final k in koepfe)
            Semantics(
              button: true,
              selected: gewaehlt == k.id,
              child: InkWell(
                key: ValueKey('$vorsilbe-${k.id}'),
                onTap: () {
                  Haptics.selection();
                  onWahl(k.id);
                },
                child: AnimatedOpacity(
                  opacity: gewaehlt == null || gewaehlt == k.id ? 1 : 0.55,
                  duration: MBewegung.schnell(context),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
                    child: SizedBox(
                      width: 92,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OnlineKopf(look: k.look, groesse: 84, farbe: gewaehlt == k.id ? f.akzent : null),
                          const SizedBox(height: MMass.s4),
                          Text(k.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: MPapierSchrift.text.copyWith(fontSize: 16, height: 1.15)),
                          if (k.unter.isNotEmpty) Text(k.unter, maxLines: 2, overflow: TextOverflow.ellipsis, style: MPapierSchrift.leise.copyWith(height: 1.15)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Schiebt [child] vom Rand herein und wieder hinaus (`null`). Bei „Bewegung reduzieren“ steht es sofort da.
class _Hereinschieben extends StatelessWidget {
  const _Hereinschieben({required this.child, this.vonRechts = false});

  final Widget? child;
  final bool vonRechts;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: MBewegung.normal(context),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (c, a) => SlideTransition(position: Tween(begin: Offset(vonRechts ? 1.1 : -1.1, 0), end: Offset.zero).animate(a), child: c),
        child: child ?? const SizedBox.shrink(),
      );
}

/// Ein gefalteter Zettel, der vom Rand hereinragt.
class _Papierecke extends StatelessWidget {
  const _Papierecke({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        liveRegion: true,
        child: Transform.rotate(
          angle: -0.05,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: CustomPaint(
                painter: const _PapierMaler(samen: 5, gefaltet: false),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 26, 14),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.6),
                    child: Text(text, style: MDruckSchrift.hand.copyWith(fontSize: 24)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Ein Zwischenruf: das Gesicht am Rand, das Wort groß daneben.
class _Ruf extends StatelessWidget {
  const _Ruf({super.key, required this.look, required this.name, required this.text});

  final LookDef? look;
  final String name;
  final String text;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s8),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MBewegung.normal(context),
        curve: Curves.easeOutBack,
        builder: (context, t, kind) => FractionalTranslation(translation: Offset(t - 1, 0), child: kind),
        child: DecoratedBox(
          decoration: ShapeDecoration(color: f.akzent, shape: const MSchraege(schraege: 22), shadows: const [BoxShadow(color: Color(0x99000000), blurRadius: 18, offset: Offset(0, 6))]),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OnlineKopf(look: look, groesse: 76, farbe: f.akzentAuf),
              const SizedBox(width: MMass.s12),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(right: 34),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: MPapierSchrift.leise.copyWith(color: f.akzentAuf, height: 1.1)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(text, style: MPapierSchrift.titel.copyWith(fontSize: 38, height: 1.05, color: f.akzentAuf)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Gefluester extends StatelessWidget {
  const _Gefluester({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return DecoratedBox(
      decoration: ShapeDecoration(color: f.grund.withValues(alpha: 0.88), shape: const MSchraege(schraege: 14)),
      child: Padding(padding: const EdgeInsets.fromLTRB(MMass.s16, MMass.s12, MMass.s32, MMass.s12), child: Text(text, style: MPapierSchrift.kursiv)),
    );
  }
}
