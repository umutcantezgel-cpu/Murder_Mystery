import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/wartebild.dart';
import '../handgriffe/bild/fundstuecke.dart';
import '../kabinett/spieltisch.dart' show stempelTinte, stempelWort;
import '../kabinett/verschicken.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import '../tagesfall/tagesfall.dart';
import '../ui/als_bild.dart';
import '../ui/nachgereicht.dart';
import '../unruh/haus.dart' show Bauplan;
import 'ausgabe.dart';
import 'bote.dart';
import 'faelschung.dart';
import 'faelschung_spiel.dart';
import 'krimi.dart';
import 'krimi_seite.dart';
import 'kreuzwort.dart';
import 'kreuzwort_spiel.dart';
import 'papier.dart';
import 'roman.dart';
import 'roman_seite.dart';
import 'sammelband.dart';
import 'stand.dart';

part 'titelseite.dart';

enum _Offen { titel, kreuzwort, bild, fertigKreuzwort, fertigBild, mappe, krimi, sammelband, fall, roman }

/// Der Laternenbote (Route `/zeitung`): jeden Tag eine frische Zeitung mit Kreuzworträtsel, „Original und Fälschung“,
/// Neuigkeiten aus der Altstadt und allem, was es sonst täglich gibt.
class ZeitungSeite extends StatefulWidget {
  const ZeitungSeite({super.key, this.tag, this.spiel, required this.zurueck});

  /// Eine ältere Ausgabe (`?tag=2026-12-24`), sonst die von heute.
  final String? tag;

  /// Gleich ins Rätsel: `kreuzwort`, `bild`, `krimi`, `sammelband`, `roman` oder `roman2`.
  final String? spiel;
  final String zurueck;

  @override
  State<ZeitungSeite> createState() => _ZeitungSeiteState();
}

class _ZeitungSeiteState extends State<ZeitungSeite> with Inhaltholer<ZeitungSeite> {
  Blattvorrat? _vorrat;
  Ausgabe? _da;
  Loesungswort? _gestern;
  Krimivorrat? _krimis;
  late Wochenkrimi _krimi;
  late List<Roman> _romane;
  late Roman _roman;

  /// Die Hefte im Sammelband und das, das gerade aufgeschlagen ist.
  List<Wochenkrimi> _band = const [];
  Wochenkrimi? _fall;
  late DateTime _tag;
  var _offen = _Offen.titel;
  int _nr = 0;
  final _uhr = Stopwatch();
  int _guete = 0, _sekunden = 0;

  String get _kennung => Nachtkalender.schreibe(_tag);

  Widget? _titelseite;

  /// Die älteste Ausgabe, die noch herumliegt.
  static DateTime get _aelteste {
    final h = Nachtkalender.heute, alt = DateTime(h.year, h.month, h.day - Ausgabe.rueckblick);
    return alt.isBefore(Nachtkalender.erster) ? Nachtkalender.erster : alt;
  }

  @override
  void initState() {
    super.initState();
    final tag = widget.tag == null ? null : Nachtkalender.lies(widget.tag!);
    _tag = tag == null || tag.isBefore(_aelteste) ? Nachtkalender.heute : tag;
    hole(_lade);
  }

  Future<void> _lade() async {
    final (v, k, r) = await (Blattvorrat.laden(sprache.value), Krimivorrat.laden(sprache.value), Roman.alle(sprache.value)).wait;
    if (!mounted) return;
    _vorrat = v;
    _krimis = k;
    _romane = r;
    _schlageAuf(_tag);
    if (widget.spiel == 'kreuzwort') _oeffneKreuzwort();
    if (widget.spiel == 'bild') _spiele(_Offen.bild);
    if (widget.spiel == 'krimi') _spiele(_Offen.krimi);
    if (widget.spiel == 'sammelband') _spiele(_Offen.sammelband);
    for (final x in r) {
      if (widget.spiel == Roman.name(x.nr)) _liesRoman(x);
    }
  }

  void _liesRoman(Roman roman) {
    _roman = roman;
    _spiele(_Offen.roman);
  }

  void _schlageAuf(DateTime tag) => setState(() {
    _tag = tag;
    _da = Ausgabe.vom(tag, _vorrat!, geloest: context.read<MetaStore>().geloesteKapitel);
    _gestern = tag.isAfter(Nachtkalender.erster) ? Ausgabe.gestern(tag, _vorrat!) : null;
    _krimi = _krimis!.woche(tag);
    final stand = context.read<MetaStore>().zeitung;
    _band = _krimis!.sammelband(Nachtkalender.heute, dabei: (k) => stand.aufgeschlagen(k.kennung) > 0);
    _offen = _Offen.titel;
    _nr++;
  });

  void _blaettere(DateTime tag) {
    Klang.instanz.spiele('blatt', laut: 0.8);
    _schlageAuf(tag);
  }

  void _spiele(_Offen was) {
    Klang.instanz.spiele('blatt', laut: 0.7);
    _uhr
      ..reset()
      ..start();
    setState(() {
      _offen = was;
      _nr++;
    });
  }

  void _zurTitelseite() {
    if (_offen == _Offen.kreuzwort) _sichere();
    Klang.instanz.spiele('blatt', laut: 0.7);
    setState(() => _offen = _Offen.titel);
  }

  // --- Kreuzworträtsel ---

  String _buchstaben = '';
  int _hilfen = 0, _davor = 0;

  void _oeffneKreuzwort() {
    final (buchstaben, hilfen, sekunden) = context.read<MetaStore>().zeitung.entwurf(_kennung, sprache.value);
    _buchstaben = buchstaben;
    _hilfen = hilfen;
    _davor = sekunden;
    _spiele(_Offen.kreuzwort);
  }

  void _sichere() => context.read<MetaStore>().zeitung.merkeEntwurf(_kennung, sprache.value, _buchstaben, _hilfen, _davor + _uhr.elapsed.inSeconds);

  void _kreuzwortFertig(int hilfen) {
    _uhr.stop();
    _sekunden = _davor + _uhr.elapsed.inSeconds;
    _guete = hilfen == 0 ? 3 : (hilfen <= 3 ? 2 : 1);
    context.read<MetaStore>().zeitung.merkeKreuzwort(_kennung, _guete, _sekunden);
    Klang.instanz.spiele('stempel', laut: 0.9);
    setState(() => _offen = _Offen.fertigKreuzwort);
  }

  void _bildFertig(int daneben, int hilfen) {
    _uhr.stop();
    _sekunden = _uhr.elapsed.inSeconds;
    _guete = hilfen == 0 && daneben <= 2 ? 3 : (hilfen <= 1 && daneben <= 6 ? 2 : 1);
    context.read<MetaStore>().zeitung.merkeBild(_kennung, _guete, _sekunden);
    Klang.instanz.spiele('stempel', laut: 0.9);
    setState(() => _offen = _Offen.fertigBild);
  }

  // --- Sammelband ---

  void _schlageHeftAuf(Wochenkrimi k) {
    context.read<MetaStore>().zeitung.schlageAuf(k.kennung, 1);
    _fall = k;
    _spiele(_Offen.fall);
  }

  Wochenkrimi? _naechster(Zeitungsstand stand) => _band.where((k) => k.nummer != _fall?.nummer && !Sammelband.standVon(k, stand).gelesen).firstOrNull;

  void _zurueck() => switch (_offen) {
    _Offen.titel => context.go(widget.zurueck),
    _Offen.fall => _spiele(_Offen.sammelband),
    _ => _zurTitelseite(),
  };

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (weg, _) {
      if (!weg) _zurueck();
    },
    child: AkteThema(akte: 'zeitung', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), da = _da;
    if (da == null) return wartebild(() => context.go(widget.zurueck));
    final stand = context.watch<MetaStore>().zeitung, vorn = _offen == _Offen.titel;
    if (vorn) {
      _titelseite = _Titelseite(
        key: ValueKey(_kennung),
        ausgabe: da,
        gestern: _gestern,
        krimi: _krimi,
        stand: stand,
        aelteste: _aelteste,
        onKreuzwort: _oeffneKreuzwort,
        onBild: () => _spiele(_Offen.bild),
        onTag: _blaettere,
        onMappe: () => _spiele(_Offen.mappe),
        onKrimi: () => _spiele(_Offen.krimi),
        offeneFaelle: _band.where((k) => !Sammelband.standVon(k, stand).gelesen).length,
        onSammelband: () => _spiele(_Offen.sammelband),
        romane: _romane,
        onRoman: _liesRoman,
        onZu: () => context.go(widget.zurueck),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        // Die Titelseite bleibt hinter einem Rätsel liegen, wie sie war: Wer zurückkommt, ist sofort wieder an derselben Stelle.
        if (_titelseite != null) Offstage(offstage: !vorn, child: TickerMode(enabled: vorn, child: ExcludeFocus(excluding: !vorn, child: _titelseite!))),
        ?_davorliegend(l, da, stand),
      ],
    );
  }

  /// Rätsel, Ergebnis oder Schnipselmappe. `null`, solange die Titelseite vorn liegt.
  Widget? _davorliegend(L l, Ausgabe da, Zeitungsstand stand) => switch (_offen) {
      _Offen.kreuzwort => KreuzwortSpiel(
        key: ValueKey(_nr),
        raetsel: da.kreuzwort,
        titel: l.zeitung_kw_titel,
        buchstaben: _buchstaben,
        hilfen: _hilfen,
        onStand: (b, h) {
          _buchstaben = b;
          _hilfen = h;
          _sichere();
        },
        onFertig: _kreuzwortFertig,
        onZu: _zurTitelseite,
      ),
      _Offen.bild => FaelschungSpiel(key: ValueKey(_nr), bild: da.bild, titel: l.zeitung_bild_titel, text: da.bildtext, onFertig: _bildFertig, onZu: _zurTitelseite),
      _Offen.fertigKreuzwort || _Offen.fertigBild => _Abschluss(
        ausgabe: da,
        stand: stand,
        kreuzwort: _offen == _Offen.fertigKreuzwort,
        guete: _guete,
        sekunden: _sekunden,
        onWeiter: _offen == _Offen.fertigKreuzwort ? (stand.bild(_kennung) == 0 ? () => _spiele(_Offen.bild) : null) : (stand.kreuzwort(_kennung) == 0 ? _oeffneKreuzwort : null),
        onZu: _zurTitelseite,
      ),
      _Offen.mappe => _Mappe(vorrat: _vorrat!, stand: stand, onZu: _zurTitelseite),
      _Offen.krimi => KrimiSpiel(key: ValueKey(_nr), krimi: _krimi, stand: stand, heute: Nachtkalender.heute, onZu: _zurTitelseite, onSammelband: () => _spiele(_Offen.sammelband)),
      _Offen.sammelband => Sammelband(faelle: _band, stand: stand, onFall: _schlageHeftAuf, onZu: _zurTitelseite),
      _Offen.fall => KrimiSpiel(
        key: ValueKey(_nr),
        krimi: _fall!,
        stand: stand,
        heute: Nachtkalender.heute,
        onZu: _zurueck,
        onSammelband: _zurueck,
        onNaechster: switch (_naechster(stand)) { final k? => () => _schlageHeftAuf(k), null => null },
      ),
      _Offen.roman => RomanSeite(key: ValueKey(_nr), roman: _roman, stand: stand, onZu: _zurTitelseite),
      _Offen.titel => null,
  };
}

/// Nach einem Rätsel: der Stempel, die Zeit und beim Kreuzwort das Lösungswort mit seinem Satz.
class _Abschluss extends StatelessWidget {
  const _Abschluss({required this.ausgabe, required this.stand, required this.kreuzwort, required this.guete, required this.sekunden, required this.onWeiter, required this.onZu});
  final Ausgabe ausgabe;
  final Zeitungsstand stand;
  final bool kreuzwort;
  final int guete, sekunden;
  final VoidCallback? onWeiter;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), tag = Nachtkalender.schreibe(ausgabe.tag);
    final schluss = ausgabe.kreuzwort.schluss, serie = _serie(stand);
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: SafeArea(
          child: Center(
            child: RollFlaeche(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: breit ? 720 : 520),
                  child: Column(
                    children: [
                      AlsBild(
                        rand: 14,
                        child: CustomPaint(
                          painter: const _Blatt(),
                          foregroundPainter: const _Zacken(),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: breit ? 48 : 20, vertical: breit ? 36 : 26),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(kreuzwort ? l.zeitung_kw_titel : l.zeitung_bild_titel, textAlign: TextAlign.center, style: MDruckSchrift.titel.copyWith(fontSize: breit ? 42 : 29, height: 1.1)),
                                const Druckstrich(doppelt: true, luft: 10),
                                if (kreuzwort) ...[
                                  Text(l.zeitung_kw_loesung, textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17, fontStyle: FontStyle.italic)),
                                  const SizedBox(height: 8),
                                  Center(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          for (final c in schluss.gitter.split(''))
                                            Container(
                                              width: breit ? 54 : 42,
                                              height: breit ? 60 : 47,
                                              margin: const EdgeInsets.all(2),
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(color: const Color(0xFFFBF6EA), border: Border.all(color: MDruck.tinte, width: 1.6)),
                                              child: Text(c, style: MDruckSchrift.hand.copyWith(fontSize: breit ? 43 : 34, height: 1)),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(schluss.satz, textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: breit ? 22 : 18, height: 1.35)),
                                ] else
                                  Text(l.zeitung_bild_gefunden(ausgabe.bild.unterschiede.length), textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: breit ? 22 : 18, height: 1.35)),
                                const SizedBox(height: 24),
                                Center(child: MStempel(text: stempelWort(l, guete), farbe: stempelTinte(guete), groesse: breit ? 32 : 26, aufschlagen: true)),
                                const SizedBox(height: 18),
                                Text(l.kab_zeit(uhrzeit(sekunden)), textAlign: TextAlign.center, style: MDruckSchrift.text),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: MMass.s20),
                      if (serie > 1) Text(l.zeitung_serie(serie), textAlign: TextAlign.center, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 26 : 21, color: f.akzentHell)),
                      const SizedBox(height: MMass.s16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: MMass.s8,
                        runSpacing: MMass.s8,
                        children: [
                          if (onWeiter != null)
                            MKnopf(key: const ValueKey('zeitung-weiter'), text: kreuzwort ? l.zeitung_bild_titel : l.zeitung_kw_titel, icon: kreuzwort ? Icons.image_search_rounded : Icons.grid_on_rounded, onPressed: onWeiter),
                          Builder(
                            builder: (knopf) => MKnopf(
                              key: const ValueKey('zeitung-teilen'),
                              text: l.kab_tag_teilen,
                              icon: Icons.ios_share_rounded,
                              art: onWeiter == null ? MKnopfArt.haupt : MKnopfArt.zweit,
                              onPressed: () => unawaited(_verschicke(knopf, ausgabe.tag, stand, tag)),
                            ),
                          ),
                          MKnopf(key: const ValueKey('zeitung-titelseite'), text: l.zeitung_zur_titelseite, art: MKnopfArt.leise, onPressed: onZu),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tage in Folge, an denen mindestens ein Rätsel gelöst ist. Der heutige darf noch fehlen.
int _serie(Zeitungsstand s) {
  final h = Nachtkalender.heute;
  bool da(int vor) => switch (Nachtkalender.schreibe(DateTime(h.year, h.month, h.day - vor))) { final t => s.kreuzwort(t) > 0 || s.bild(t) > 0 };
  var n = 0;
  for (var i = da(0) ? 0 : 1; da(i); i++) {
    n++;
  }
  return n;
}

/// Was gelöst ist, mit Zeit. Das Lösungswort verrät die Nachricht nicht.
Future<void> _verschicke(BuildContext knopf, DateTime tag, Zeitungsstand s, String kennung) {
  final l = L.of(knopf);
  String kreis(int g) => g == 3 ? '●' : (g == 2 ? '◐' : '○');
  return gibWeiter(
    knopf,
    '${l.zeitung_teilen(DateFormat.MMMMd(sprache.value).format(tag))}\n'
    '${[if (s.kreuzwort(kennung) case final g when g > 0) '${kreis(g)} ${l.zeitung_kw_titel}, ${uhrzeit(s.sekundenKreuzwort(kennung))}', if (s.bild(kennung) case final g when g > 0) '${kreis(g)} ${l.zeitung_bild_titel}, ${uhrzeit(s.sekundenBild(kennung))}'].join('\n')}\n'
    '${spielAdresse('/zeitung?tag=$kennung')}',
  );
}
