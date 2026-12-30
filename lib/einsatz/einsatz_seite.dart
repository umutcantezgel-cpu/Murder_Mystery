import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../game/game_view.dart';
import '../game/schleichen.dart';
import '../game/szenen_erweiterung.dart' show SzenenRand, SzenenUmgebung;
import '../handgriffe/handgriff_szene.dart';
import '../klang/geschichte.dart';
import '../klang/szenenstimmen.dart';
import '../klang/vorleser.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart' show oberflaeche;
import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../party/gespraechsbuehne.dart' show Antwortbalken;
import '../stil/schonung.dart';
import '../stil/stil.dart';
import 'bausteine.dart';
import 'dahinter.dart';
import 'einsatz.dart';
import 'karte.dart';
import 'kopf.dart';

/// Ein Nachteinsatz (Route `/einsatz/<id>`): Auftrag lesen, hineinschleichen,
/// sehen, wie es ausging.
class EinsatzSeite extends StatefulWidget {
  const EinsatzSeite({super.key, required this.id});

  /// Kennung, etwa `ravensmoor_1`.
  final String id;

  @override
  State<EinsatzSeite> createState() => _EinsatzSeiteState();
}

class _EinsatzSeiteState extends State<EinsatzSeite> {
  String get _akte => widget.id.replaceFirst(RegExp(r'_\d+$'), '');

  late final Future<(List<Einsatz>, PartyDaten)> _geladen = () async {
    final alle = await Einsaetze.laden();
    return (alle, await PartyDaten.laden(rootBundle, fall: _akte));
  }();

  /// 0 Auftrag, 1 im Haus, 2 danach.
  int _teil = 0;
  int _versuch = 0;
  EinsatzErgebnis? _ergebnis;
  bool _neueBestzeit = false;

  /// Der Erzähler. Er liest von selbst: den Auftrag, was man findet und wie es ausgeht.
  final _stimmen = Szenenstimmen(['einsaetze']);

  @override
  void initState() {
    super.initState();
    unawaited(_geladen.then((d) {
      final e = d.$1.where((e) => e.id == widget.id).firstOrNull;
      if (e != null && mounted && _teil == 0) _stimmen.lies(_auftragszeilen(e));
    }, onError: (_) {}));
  }

  @override
  void dispose() {
    _stimmen.dispose();
    super.dispose();
  }

  bool _gewarnt(MetaStore meta, Einsatz e) => _merker(meta, e).contains('gewarnt') && e.wachen.any((w) => w.wenn == 'gewarnt');

  List<(String?, String)> _auftragszeilen(Einsatz e) => [
    for (final z in e.auftrag) (null, z),
    if (_gewarnt(context.read<MetaStore>(), e)) (null, oberflaeche.einsatz_gewarnt),
  ];

  void _raus() => context.canPop() ? context.pop() : context.go(Routes.einsaetze);

  void _fertig(Einsatz e, EinsatzErgebnis r) {
    final meta = context.read<MetaStore>(), alt = meta.einsatz(e.id)?.bestzeit;
    _neueBestzeit = alt != null && r.sekunden < alt;
    meta.bucheEinsatz(
      e.id,
      sterne: (r.ungesehen ? EinsatzStand.ungesehen : 0) | (r.schnell ? EinsatzStand.schnell : 0) | (r.gruendlich ? EinsatzStand.gruendlich : 0),
      sekunden: r.sekunden,
      gesehen: !r.ungesehen,
    );
    setState(() {
      _ergebnis = r;
      _teil = 2;
    });
    unawaited(_stimmen.lies([for (final z in r.ungesehen ? e.gut : e.gesehen) (null, z)]));
  }

  @override
  Widget build(BuildContext context) => AkteThema(
    akte: _akte,
    child: Builder(
      builder: (context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          // Im Haus fragt das Spiel selbst nach.
          if (!didPop && _teil != 1) _raus();
        },
        child: FutureBuilder(
          future: _geladen,
          builder: (context, snap) {
            final l = L.of(context);
            final e = snap.data?.$1.where((e) => e.id == widget.id).firstOrNull;
            if (e == null) {
              return Scaffold(
                backgroundColor: MFarben.von(context).grund,
                body: MRahmen(
                  aktionen: [MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: _raus)],
                  child: Text(snap.hasError || snap.hasData ? l.einsatz_fehler : l.einsatz_laedt, style: MSchrift.von(context).leise),
                ),
              );
            }
            Widget spiel({required bool wartet}) => EinsatzSpiel(
              key: ValueKey(_versuch),
              einsatz: e,
              daten: snap.data!.$2,
              merker: _merker(context.read<MetaStore>(), e),
              stimmen: _stimmen,
              wartet: wartet,
              onFertig: (r) => _fertig(e, r),
              onRaus: () => setState(() {
                _versuch++;
                _teil = 0;
              }),
            );
            if (_teil == 1) return Dahinter(welt: spiel(wartet: false));
            final naechster = snap.data!.$1.where((x) => x.akte == e.akte && x.nr == e.nr + 1).firstOrNull;
            final seite = MKulisse(
              akte: _akte,
              bild: (e.nr - 1) % 4 + 1,
              offen: 0.5,
              child: Scaffold(backgroundColor: MFarben.von(context).grund, body: _teil == 0 ? _auftrag(context, e) : _danach(context, e, naechster)),
            );
            return Schonung.an && _teil == 0 ? Dahinter(welt: spiel(wartet: true), davor: seite) : seite;
          },
        ),
      ),
    ),
  );

  static Set<String> _merker(MetaStore meta, Einsatz e) => {
    ...meta.einsatzMerker,
    if (e.nr > 1 && (meta.einsatz('${e.akte}_${e.nr - 1}')?.gesehen ?? false)) 'gewarnt',
  };

  void _los() {
    _stimmen.still();
    setState(() {
      // Das Haus hinter dem Auftrag ist schon der neue Versuch.
      if (_teil != 0) _versuch++;
      _teil = 1;
    });
  }

  /// Absätze, die der Erzähler vorliest, daneben der Knopf dazu.
  Widget _erzaehlt(BuildContext context, List<(String, TextStyle)> saetze) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (text, stil) in saetze)
              Padding(
                padding: const EdgeInsets.only(bottom: MMass.s12),
                child: Lesezeile(stimmen: _stimmen, text: text, farbe: Color.lerp(MFarben.von(context).grund, MFarben.von(context).papier, 0.14)!, child: Text(text, style: stil)),
              ),
          ],
        ),
      ),
      Hoerknopf(key: const ValueKey('einsatz-hoeren'), stimmen: _stimmen, zeilen: [for (final (text, _) in saetze) (null, text)]),
    ],
  );

  Widget _auftrag(BuildContext context, Einsatz e) {
    final l = L.of(context), t = MSchrift.von(context), f = MFarben.von(context);
    final meta = context.watch<MetaStore>(), stand = meta.einsatz(e.id);
    return MRahmen(
      marke: '${l.einsatz_titel}  ·  ${l.einsatz_nacht(e.nr)}',
      titel: e.titel,
      untertitel: e.untertitel,
      aktionen: [
        MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: _raus),
        MKnopf(text: l.einsatz_beginnen, icon: Icons.nightlight_round, ganzeWorte: true, taste: 'E', onPressed: _los),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _erzaehlt(context, [
            for (final z in e.auftrag) (z, t.text.copyWith(fontSize: 19, height: 1.5)),
            if (_gewarnt(meta, e)) (l.einsatz_gewarnt, t.text.copyWith(color: f.akzentHell)),
          ]),
          const SizedBox(height: MMass.s8),
          _Sterne(einsatz: e, da: [for (final s in const [1, 2, 4]) stand?.hat(s) ?? false]),
          if (stand != null) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(l.einsatz_bestzeit(alsZeit(stand.bestzeit)), style: t.leise)),
          const SizedBox(height: MMass.s24),
          Text(l.einsatz_hilfe_titel, style: t.zwischentitel),
          const SizedBox(height: MMass.s8),
          for (final (icon, text) in [
            (Icons.south_rounded, l.einsatz_hilfe_ducken),
            (Icons.lightbulb_outline_rounded, l.einsatz_hilfe_licht),
            (Icons.radio_rounded, l.einsatz_hilfe_laerm),
            (Icons.directions_run_rounded, l.einsatz_hilfe_flucht),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 22, color: f.akzentHell),
                  const SizedBox(width: MMass.s12),
                  Expanded(child: Text(text, style: t.text)),
                ],
              ),
            ),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  Widget _danach(BuildContext context, Einsatz e, Einsatz? naechster) {
    final l = L.of(context), t = MSchrift.von(context), f = MFarben.von(context);
    final r = _ergebnis!;
    return MRahmen(
      marke: '${e.titel}  ·  ${l.einsatz_nacht(e.nr)}',
      titel: l.einsatz_geschafft,
      aktionen: [
        MKnopf(text: l.einsatz_alle, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: _raus),
        if (naechster == null)
          MKnopf(text: l.einsatz_nochmal, icon: Icons.replay_rounded, onPressed: _los)
        else ...[
          MKnopf(text: l.einsatz_nochmal, art: MKnopfArt.leise, icon: Icons.replay_rounded, onPressed: _los),
          MKnopf(text: l.einsatz_naechste, icon: Icons.nightlight_round, ganzeWorte: true, onPressed: () => context.pushReplacement(Routes.einsatzVon(naechster.id))),
        ],
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _erzaehlt(context, [for (final z in r.ungesehen ? e.gut : e.gesehen) (z, t.text.copyWith(fontSize: 20, height: 1.5))]),
          const SizedBox(height: MMass.s12),
          _Sterne(einsatz: e, da: [r.ungesehen, r.schnell, r.gruendlich]),
          const SizedBox(height: MMass.s12),
          Text(l.einsatz_deine_zeit(alsZeit(r.sekunden)), style: t.zwischentitel),
          if (_neueBestzeit) Text(l.einsatz_neue_bestzeit, style: t.text.copyWith(color: f.akzentHell)),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }
}

/// Wofür es die drei Sterne gibt.
class _Sterne extends StatelessWidget {
  const _Sterne({required this.einsatz, required this.da});
  final Einsatz einsatz;
  final List<bool> da;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context), f = MFarben.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, text) in [l.einsatz_stern_ungesehen, l.einsatz_stern_zeit(alsZeit(einsatz.zeit)), l.einsatz_stern_funde].indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Icon(da[i] ? Icons.star_rounded : Icons.star_outline_rounded, color: da[i] ? f.akzentHell : f.papierLeise, size: 26),
                const SizedBox(width: MMass.s8),
                Expanded(child: Text(text, style: da[i] ? t.text : t.text.copyWith(color: f.papierLeise))),
              ],
            ),
          ),
      ],
    );
  }
}

/// Das Spiel im Haus.
class EinsatzSpiel extends StatefulWidget {
  const EinsatzSpiel({super.key, required this.einsatz, required this.daten, required this.merker, required this.onFertig, required this.onRaus, this.stimmen, this.wartet = false});
  final Einsatz einsatz;
  final PartyDaten daten;
  final Set<String> merker;

  /// Der Erzähler liest vor, was man findet und was daraus wird.
  final Szenenstimmen? stimmen;

  /// Davor liegt noch der Auftrag: Das Haus entsteht schon, aber nichts darin rührt sich.
  final bool wartet;
  final void Function(EinsatzErgebnis ergebnis) onFertig;
  final VoidCallback onRaus;

  @override
  State<EinsatzSpiel> createState() => EinsatzSpielState();
}

class EinsatzSpielState extends State<EinsatzSpiel> with WidgetsBindingObserver {
  late final EinsatzKarte karte = EinsatzKarte(
    widget.daten,
    widget.einsatz,
    merker: widget.merker,
    onHandgriff: ({aufgabe, schloss}) => _auf(() {
      _aufgabe = aufgabe;
      _schloss = schloss;
      _szene = 0;
    }),
    onMeldung: (m) {
      if (mounted) widget.stimmen?.sprich(null, m.text);
      _auf(() => _meldung = m);
    },
    onErwischt: () => _auf(() => _erwischt = true),
    onEnde: (r) {
      if (mounted) widget.onFertig(r);
    },
  )..eigenesAussehen = detektivAussehen(context.read<MetaStore>());
  final _fokus = FocusNode(debugLabel: 'Nachteinsatz');

  // Was gerade über der Szene liegt.
  Aufgabe? _aufgabe, _wahl;
  Schloss? _schloss;
  int _szene = 0;
  EinsatzMeldung? _meldung;
  String? _folge;
  bool _abbruch = false, _erwischt = false, _erstemuenze = true;

  bool get _frei => !widget.wartet && _aufgabe == null && _schloss == null && _meldung == null && _wahl == null && _folge == null && !_erwischt && !_abbruch;

  void _auf(VoidCallback was) {
    if (!mounted) return;
    setState(was);
    karte.halte(!_frei);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.wartet) karte.halte(true);
  }

  @override
  void didUpdateWidget(EinsatzSpiel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.wartet == widget.wartet) return;
    karte.halte(!_frei);
    if (_frei) _fokus.requestFocus();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _frei) _auf(() => _abbruch = true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    karte.bewegungReduziert = MBewegung.ruhig(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fokus.dispose();
    unawaited(karte.dispose());
    super.dispose();
  }

  void _muenze() {
    if (karte.wirf()) setState(() => _erstemuenze = false);
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (!_frei || e is! KeyDownEvent) return KeyEventResult.ignored;
    switch (e.logicalKey) {
      case LogicalKeyboardKey.keyL when Eingabe.fernbedienung.value && Weltkopf.zuDenKnoepfen():
        break;
      case LogicalKeyboardKey.keyC || LogicalKeyboardKey.keyL || LogicalKeyboardKey.shiftLeft || LogicalKeyboardKey.controlLeft:
        karte.ducken();
      case LogicalKeyboardKey.keyF || LogicalKeyboardKey.keyN || LogicalKeyboardKey.keyQ:
        _muenze();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _handgriffFertig() {
    final a = _aufgabe, s = _schloss;
    if (a != null && _szene + 1 < a.szenen.length) return setState(() => _szene++);
    _auf(() {
      _aufgabe = null;
      _schloss = null;
    });
    if (a != null) karte.erledige(a);
    if (s != null) karte.schliesseAuf(s);
  }

  void _handgriffWeg() => _auf(() {
    _aufgabe = null;
    _schloss = null;
  });

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final rand = MediaQuery.paddingOf(context), quer = MediaQuery.orientationOf(context) == Orientation.landscape;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_aufgabe != null || _schloss != null) return _handgriffWeg();
        if (_abbruch) return _auf(() => _abbruch = false);
        if (!widget.wartet) _auf(() => _abbruch = true);
      },
      child: _mitMusik(Scaffold(
        backgroundColor: f.grund,
        body: Focus(
          onKeyEvent: _taste,
          canRequestFocus: false,
          child: Stack(
            children: [
              Positioned.fill(
                child: GameView(
                  session: karte,
                  fokus: _fokus,
                  steuerung: _frei,
                  verdeckt: !_frei,
                  // Ziele und Wegweiser bleiben neben den Knöpfen, nicht darunter.
                  sichtRand: quer
                      ? SzenenRand(oben: rand.top + Weltkopf.hoehe(context), unten: rand.bottom + 16, links: rand.left + 24, rechts: rand.right + (Weltkopf.amPc(context) ? 24 : 120))
                      : SzenenRand(oben: rand.top + 64, unten: rand.bottom + 200),
                  umgebung: SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund),
                  ersteSchritte: true,
                  vorhang: MLadevorhang(akte: widget.einsatz.akte, bild: 3, text: _frei ? L.of(context).abend_laedt : null),
                ),
              ),
              Positioned.fill(
                child: ValueListenableBuilder(valueListenable: karte.anzeige, builder: (context, _, _) => _frei ? _leiste(context) : const SizedBox.shrink()),
              ),
              if (!_frei && !widget.wartet) Positioned.fill(child: _auflage(context)),
            ],
          ),
        ),
      )),
    );
  }

  /// Je enger es wird, desto lauter die zweite Spur der Musik.
  Widget _mitMusik(Widget kind) => ValueListenableBuilder(
    valueListenable: karte.anzeige,
    builder: (_, _, kind) {
      final w = karte.wache;
      final druck = !_frei
          ? 0.0
          : w.gejagt
          ? 1.0
          : w.argwohn > 0.55
          ? 0.75
          : w.argwohn > 0.15 || w.gesucht
          ? 0.4
          : 0.0;
      return KapitelMusik(akte: widget.einsatz.akte, szene: Kapitelszene.schleichen, druck: druck, child: kind!);
    },
    child: kind,
  );

  // --- Leiste --------------------------------------------------------------------

  Widget _leiste(BuildContext context) {
    final l = L.of(context);
    final amPc = Weltkopf.amPc(context);
    final ducken = karte.versteckt ? null : karte.ducken, werfen = karte.muenzen > 0 && !karte.versteckt ? _muenze : null;
    final duckText = karte.geduckt ? l.einsatz_aufrecht : l.einsatz_ducken, wurfText = '${l.einsatz_muenze}. ${l.einsatz_muenzen(karte.muenzen)}';
    return Stack(
      children: [
        Weltkopf(
          hinaus: l.einsatz_abbrechen,
          onHinaus: () => _auf(() => _abbruch = true),
          zettel: KopfZettel([
            if (karte.fertig) l.einsatz_jetzt_hinaus,
            for (final a in karte.offeneAufgaben) if (karte.raumVon(a.ort) case final r?) l.einsatz_im_raum(r, a.titel) else a.titel,
          ]),
          rechts: [
            ListenableBuilder(listenable: karte.wache, builder: (context, _) => _Lage(karte)),
            if (amPc) ...[
              KopfKnopf(
                key: const ValueKey('ducken'),
                bild: DuckBild(look: karte.detektivAussehen!, hoehe: 40),
                text: duckText,
                an: karte.geduckt,
                taste: 'C',
                pad: 'X',
                onTap: ducken,
              ),
              KopfKnopf(key: const ValueKey('muenze'), icon: Icons.toll_rounded, text: wurfText, kurz: l.einsatz_muenze_kurz, zahl: karte.muenzen, taste: 'F', pad: 'Y', onTap: werfen),
            ],
          ],
        ),
        if (!amPc) ...[
          Positioned(
            right: 24 + 10,
            bottom: 24 + 88 + MMass.s16,
            child: SafeArea(
              child: RundKnopf(key: const ValueKey('ducken'), bild: DuckBild(look: karte.detektivAussehen!), text: duckText, gross: true, an: karte.geduckt, onTap: ducken),
            ),
          ),
          Positioned(
            right: 24 + 88 + MMass.s16,
            bottom: 24 + 10,
            child: SafeArea(
              child: RundKnopf(key: const ValueKey('muenze'), icon: Icons.toll_rounded, text: wurfText, gross: true, zahl: karte.muenzen, onTap: werfen),
            ),
          ),
          if (karte.muenzen < widget.einsatz.muenzen && _erstemuenze == false && karte.muenzen == widget.einsatz.muenzen - 1 && !Eingabe.tastatur)
            Positioned(
              left: MMass.s16,
              right: MMass.s16,
              bottom: 24 + 88 * 2 + MMass.s32,
              child: SafeArea(child: Center(child: Text(l.einsatz_muenze_hilfe, textAlign: TextAlign.center, style: MSchrift.von(context).leise))),
            ),
        ],
      ],
    );
  }

  // --- Was darüber liegt ------------------------------------------------------------

  Widget _auflage(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context), f = MFarben.von(context);
    final szene = _schloss?.szene ?? (_aufgabe == null ? null : _aufgabe!.szenen[_szene]);
    if (szene != null) {
      return HandgriffSzene(key: ValueKey('griff-${_aufgabe?.id ?? _schloss?.id}-$_szene'), szene: szene, daten: widget.daten, onFertig: (_) => _handgriffFertig(), onZurueck: _handgriffWeg);
    }
    Widget tafel(List<Widget> inhalt, {bool unten = false, Key? key}) => ColoredBox(
      color: const Color(0x66000000),
      child: Auflage(
        key: key,
        unten: unten,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: inhalt),
      ),
    );
    // Die Frage liegt über allem: Wer bleibt, steht wieder vor dem, was darunter war.
    if (_abbruch) {
      return tafel(key: const ValueKey('abbruch'), [
        Text(l.einsatz_abbruch_frage, style: t.text.copyWith(fontSize: 18, height: 1.45)),
        const SizedBox(height: MMass.s16),
        MKnopf(text: l.einsatz_dableiben, breit: true, taste: 'E', onPressed: () => _auf(() => _abbruch = false)),
        const SizedBox(height: MMass.s12),
        MKnopf(text: l.einsatz_abbrechen, art: MKnopfArt.zweit, breit: true, onPressed: widget.onRaus),
      ]);
    }
    if (_meldung case final m?) {
      final nr = karte.gefunden.length;
      return tafel(key: ValueKey(m), unten: true, [
        if (m.was case final w?) Center(child: ImLicht(w, farbe: m.farbe, hoehe: MediaQuery.sizeOf(context).height < 500 ? 84 : 130)),
        if (m.fund) Text(l.einsatz_kleinigkeit(widget.einsatz.funde.length, nr), textAlign: TextAlign.center, style: t.marke),
        Semantics(header: true, child: Text(m.titel, textAlign: m.was == null ? TextAlign.start : TextAlign.center, style: t.ueberschrift)),
        const SizedBox(height: MMass.s8),
        Semantics(liveRegion: true, child: Text(m.text, style: t.text.copyWith(fontSize: 18, height: 1.45))),
        const SizedBox(height: MMass.s16),
        MKnopf(
          text: l.einsatz_weiter,
          breit: true,
          taste: 'E',
          onPressed: () {
            widget.stimmen?.still();
            _auf(() {
              _meldung = null;
              if (m.aufgabe?.wahl != null) _wahl = m.aufgabe;
            });
          },
        ),
      ]);
    }
    if (_wahl?.wahl case final w?) {
      return tafel(key: const ValueKey('wahl'), [
        Semantics(header: true, child: Text(w.frage, style: t.ueberschrift)),
        const SizedBox(height: MMass.s16),
        for (final (i, o) in w.optionen.indexed) ...[
          if (i > 0) const SizedBox(height: MMass.s12),
          Antwortbalken(
            nummer: i + 1,
            text: o.text,
            onTap: () {
              context.read<MetaStore>().merkeEinsatz(o.id, [for (final x in w.optionen) x.id]);
              widget.stimmen?.sprich(null, o.folge);
              _auf(() {
                _wahl = null;
                _folge = o.folge;
              });
            },
          ),
        ],
      ]);
    }
    if (_folge case final text?) {
      return tafel(key: const ValueKey('folge'), unten: true, [
        Text(text, style: t.text.copyWith(fontSize: 18, height: 1.45)),
        const SizedBox(height: MMass.s16),
        MKnopf(
          text: l.einsatz_weiter,
          breit: true,
          taste: 'E',
          onPressed: () {
            widget.stimmen?.still();
            _auf(() => _folge = null);
          },
        ),
      ]);
    }
    if (_erwischt) {
      // Unten, damit man noch sieht, wer einen erwischt hat und was er sagt.
      return tafel(key: const ValueKey('erwischt'), unten: true, [
        Text(l.einsatz_erwischt, style: t.titel.copyWith(color: f.signal)),
        const SizedBox(height: MMass.s8),
        Text(l.einsatz_erwischt_text, style: t.text.copyWith(fontSize: 18, height: 1.45)),
        const SizedBox(height: MMass.s4),
        Text(l.einsatz_erwischt_muede, style: t.text.copyWith(color: f.akzentHell)),
        const SizedBox(height: MMass.s16),
        MKnopf(
          text: l.einsatz_nochmal,
          icon: Icons.replay_rounded,
          breit: true,
          taste: 'E',
          onPressed: () {
            karte.nochmal();
            _auf(() => _erwischt = false);
          },
        ),
        const SizedBox(height: MMass.s12),
        MKnopf(text: l.einsatz_abbrechen, art: MKnopfArt.leise, breit: true, onPressed: widget.onRaus),
      ]);
    }
    return const SizedBox.shrink();
  }
}

/// Wie die Wachen gestimmt sind, die Zeit und die kleinen Funde.
class _Lage extends StatelessWidget {
  const _Lage(this.karte);
  final EinsatzKarte karte;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    final w = karte.wache;
    final (text, icon, farbe) = w.gejagt
        ? (l.einsatz_status_jagt, Icons.directions_run_rounded, const Color(0xFFFF6A55))
        : karte.versteckt
        ? (l.einsatz_status_versteckt, Icons.visibility_off_rounded, f.papier)
        : w.gesucht || w.hinweis == SchleichHinweis.gesehen
        ? (l.einsatz_status_sucht, Icons.visibility_rounded, f.akzentHell)
        : (l.einsatz_status_ruhig, Icons.bedtime_rounded, f.papierLeise);
    final z = t.marke.copyWith(color: f.papier, fontSize: 18, height: 1.1);
    return KopfSchild(
      icon: icon,
      farbe: farbe,
      text: text,
      ring: w.argwohn,
      warnt: w.gejagt,
      zahlen: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(alsZeit(karte.sekunden.floor()), style: z.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          Text('${karte.gefunden.length}/${karte.einsatz.funde.length}', style: z.copyWith(color: f.akzentHell, fontSize: 15)),
        ],
      ),
    );
  }
}
