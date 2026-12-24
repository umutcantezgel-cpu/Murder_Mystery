import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../einsatz/bausteine.dart';
import '../game/game_view.dart';
import '../game/schleichen.dart';
import '../game/szenen_erweiterung.dart' show SzenenRand, SzenenUmgebung;
import '../klang/geschichte.dart';
import '../l10n/lookup.dart';
import '../party/daten.dart';
import '../stil/stil.dart';
import 'auftrag.dart';
import 'kamera.dart';
import 'karte.dart';
import 'strassenszene.dart';

export 'kamera.dart' show Abzug, Zettel, guetetext;

/// Was auf der Straße herauskam.
typedef Strassenbilanz = ({List<Aufnahme> aufnahmen, int stutzer, int fehler});

/// Der Auftrag auf der Straße: alle Abschnitte nacheinander, mit Kamera.
class StrassenSpiel extends StatefulWidget {
  const StrassenSpiel({super.key, required this.auftrag, required this.daten, required this.onFertig, required this.onRaus, this.ab = 0});
  final Beschattungsauftrag auftrag;

  /// Erster Abschnitt (Bildwerkstatt).
  final int ab;

  /// Die Altstadt je Abschnitt (Wetter und Tageszeit können wechseln).
  final PartyDaten Function(int abschnitt) daten;
  final void Function(Strassenbilanz bilanz) onFertig;
  final VoidCallback onRaus;

  @override
  State<StrassenSpiel> createState() => StrassenSpielState();
}

class StrassenSpielState extends State<StrassenSpiel> with WidgetsBindingObserver, MitKamera {
  late StrassenKarte karte = _neueKarte(widget.ab);
  final List<Aufnahme> _aufnahmen = [];
  int _stutzer = 0, _fehler = 0;

  final _fokus = FocusNode(debugLabel: 'Beschattung');

  // Was gerade über der Szene liegt.
  bool _einblendung = true, _abbruch = false;
  SchleichEnde? _aus;

  /// Ein Satz, der kurz oben steht (Hinweise, Antworten von Passanten).
  String? _zettel;
  Timer? _zettelZeit;

  @override
  Strassenszene get szene => karte;
  @override
  bool get kameraFrei => _frei;

  bool get _frei => !_einblendung && !_abbruch && _aus == null;

  StrassenKarte _neueKarte(int nr, {int film = 12, bool umgezogen = false}) => StrassenKarte(
    widget.daten(nr),
    widget.auftrag,
    abschnittNr: nr,
    film: film,
    umgezogen: umgezogen,
    aufnahmen: _aufnahmen,
    onEnde: _ende,
    onHinweis: sage,
  )..halte(true);

  void _auf(VoidCallback was) {
    if (!mounted) return;
    setState(was);
    if (!_frei) karte.hebeKamera(false);
    karte.halte(!_frei);
  }

  @override
  void sage(String text, {int sekunden = 6}) {
    if (!mounted) return;
    _zettelZeit?.cancel();
    setState(() => _zettel = text);
    _zettelZeit = Timer(Duration(seconds: sekunden), () {
      if (mounted) setState(() => _zettel = null);
    });
  }

  void _ende(SchleichEnde e) {
    if (!mounted) return;
    if (e != SchleichEnde.gelungen) return _auf(() => _aus = e);
    _stutzer += karte.stutzer;
    _fehler += karte.fehler;
    final naechster = karte.abschnittNr + 1;
    if (naechster >= widget.auftrag.abschnitte.length) return widget.onFertig((aufnahmen: _aufnahmen, stutzer: _stutzer, fehler: _fehler));
    final alt = karte;
    setState(() {
      karte = _neueKarte(naechster, film: math.max(alt.film, 8), umgezogen: alt.umgezogen)..bewegungReduziert = MBewegung.ruhig(context);
      _einblendung = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(alt.dispose()));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
    _zettelZeit?.cancel();
    _fokus.dispose();
    unawaited(karte.dispose());
    super.dispose();
  }

  /// Die Einblendung ist gelesen, es geht los.
  void beginne() {
    _auf(() => _einblendung = false);
    _fokus.requestFocus();
    if (karte.abschnitt.tipp case final tipp?) sage(tipp, sekunden: 9);
  }

  void _mantel() {
    if (!_frei || karte.sucher || !karte.kannUmziehen) return;
    karte.ziehDichUm();
    sage(L.of(context).beschattung_mantel_getauscht, sekunden: 3);
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (!_frei || e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (karte.sucher) return sucherTaste(e);
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    switch (k) {
      case LogicalKeyboardKey.keyC || LogicalKeyboardKey.keyL:
        kamera();
      case LogicalKeyboardKey.keyM || LogicalKeyboardKey.keyN:
        _mantel();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // --- Aufbau --------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final rand = MediaQuery.paddingOf(context), quer = MediaQuery.orientationOf(context) == Orientation.landscape;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (karte.sucher) return karte.hebeKamera(false);
        if (_abbruch) return _auf(() => _abbruch = false);
        if (_frei) _auf(() => _abbruch = true);
      },
      child: _mitMusik(
        Scaffold(
          backgroundColor: f.grund,
          body: Focus(
            onKeyEvent: _taste,
            canRequestFocus: false,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ValueListenableBuilder(
                    valueListenable: karte.anzeige,
                    builder: (context, _, _) => RepaintBoundary(
                      key: bildRand,
                      child: GameView(
                        session: karte,
                        fokus: _fokus,
                        steuerung: _frei && !karte.sucher,
                        verdeckt: !_frei,
                        sichtRand: quer
                            ? SzenenRand(oben: rand.top + 64, unten: rand.bottom + 16, links: rand.left + 24, rechts: rand.right + 120)
                            : SzenenRand(oben: rand.top + 72, unten: rand.bottom + 200),
                        umgebung: SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund),
                        vorhang: MLadevorhang(akte: 'strasse', text: _frei ? L.of(context).beschattung_laedt : null),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: ValueListenableBuilder(
                    valueListenable: karte.anzeige,
                    builder: (context, _, _) => !_frei ? const SizedBox.shrink() : (karte.sucher ? sucherBild(context) : _leiste(context)),
                  ),
                ),
                if (_frei) untertitel(context),
                abzug(context),
                blitz,
                if (!_frei) Positioned.fill(child: _auflage(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mitMusik(Widget kind) => ValueListenableBuilder(
    valueListenable: karte.anzeige,
    builder: (_, _, kind) {
      final g = karte.gang;
      final druck = !_frei ? 0.0 : math.max(g.argwohn > 0.5 ? 0.8 : (g.argwohn > g.gemerkt + 0.1 ? 0.45 : 0.0), g.kalt > 0.4 ? 0.7 : 0.0);
      return KapitelMusik(akte: 'haelfte', szene: Kapitelszene.schleichen, druck: druck, child: kind!);
    },
    child: kind,
  );

  Widget _leiste(BuildContext context) {
    final l = L.of(context);
    final amPc = Eingabe.tastatur && MRahmen.doppelseite(context);
    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            top: MMass.s8,
            left: MMass.s8,
            right: MMass.s8,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RundKnopf(icon: Icons.arrow_back_rounded, text: l.beschattung_abbrechen, onTap: () => _auf(() => _abbruch = true)),
                const SizedBox(width: MMass.s8),
                Expanded(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: _zettel == null ? const SizedBox.shrink() : Zettel(_zettel!, key: ValueKey(_zettel)),
                  ),
                ),
                const SizedBox(width: MMass.s8),
                _Lage(karte),
              ],
            ),
          ),
          Positioned(
            right: 24 + 10,
            bottom: 24 + 88 + MMass.s16,
            child: MitTaste(
              taste: amPc ? const MTaste('C', pad: 'X', hell: true) : null,
              child: RundKnopf(key: const ValueKey('kamera'), icon: Icons.photo_camera_rounded, text: '${l.beschattung_kamera}. ${l.beschattung_film(karte.film)}', gross: true, zahl: karte.film, onTap: kamera),
            ),
          ),
          if (!karte.umgezogen)
            Positioned(
              right: 24 + 88 + (amPc ? 44 : MMass.s16),
              bottom: 24 + 10,
              child: MitTaste(
                taste: amPc ? const MTaste('M', pad: 'Y', hell: true) : null,
                child: RundKnopf(key: const ValueKey('mantel'), icon: Icons.checkroom_rounded, text: l.beschattung_mantel, gross: true, onTap: karte.kannUmziehen ? _mantel : null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _auflage(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context), f = MFarben.von(context);
    Widget tafel(List<Widget> inhalt, {bool unten = false, required Key key, Color grund = const Color(0x66000000)}) => ColoredBox(
      color: grund,
      child: Auflage(
        key: key,
        unten: unten,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: inhalt),
      ),
    );
    if (_abbruch) {
      return tafel(key: const ValueKey('abbruch'), [
        Text(l.beschattung_abbruch_frage, style: t.text.copyWith(fontSize: 18, height: 1.45)),
        const SizedBox(height: MMass.s16),
        MKnopf(text: l.beschattung_bleiben, breit: true, onPressed: () => _auf(() => _abbruch = false)),
        const SizedBox(height: MMass.s12),
        MKnopf(text: l.beschattung_abbrechen, art: MKnopfArt.zweit, breit: true, onPressed: widget.onRaus),
      ]);
    }
    if (_aus case final e?) {
      final verloren = e == SchleichEnde.verloren;
      final hier = verloren ? karte.abschnitt.verloren : karte.abschnitt.entdeckt;
      final texte = hier.isNotEmpty ? hier : (verloren ? widget.auftrag.verloren : widget.auftrag.entdeckt);
      return tafel(key: const ValueKey('aus'), [
        Text(verloren ? l.beschattung_verloren : l.beschattung_entdeckt, style: t.titel.copyWith(color: f.signal)),
        const SizedBox(height: MMass.s8),
        for (final z in texte) Text(z, style: t.text.copyWith(fontSize: 18, height: 1.45)),
        const SizedBox(height: MMass.s16),
        MKnopf(
          text: l.beschattung_weiter_ab,
          icon: Icons.replay_rounded,
          breit: true,
          onPressed: () {
            karte.nochmal();
            _auf(() => _aus = null);
          },
        ),
      ]);
    }
    final a = karte.abschnitt;
    return tafel(key: ValueKey('einblendung-${karte.abschnittNr}'), unten: true, grund: const Color(0x4D000000), [
      for (final z in a.einblendung) Padding(padding: const EdgeInsets.only(bottom: MMass.s8), child: Text(z, style: t.text.copyWith(fontSize: 19, height: 1.45))),
      const SizedBox(height: MMass.s8),
      MKnopf(
        text: l.beschattung_weiter,
        breit: true,
        onPressed: beginne,
      ),
    ]);
  }
}

/// Wie die Person gestimmt ist, ob man sie noch sieht, und ob man getarnt ist.
class _Lage extends StatelessWidget {
  const _Lage(this.karte);
  final StrassenKarte karte;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: karte.gang,
    builder: (context, _) {
      final l = L.of(context), f = MFarben.von(context), g = karte.gang;
      const rot = Color(0xFFFF6A55);
      final (text, icon, farbe) = g.art == AbschnittArt.entdecken
          ? (l.beschattung_lage_belegt(StrassenKarte.belegeNoetig, karte.belegt.length), Icons.photo_library_rounded, f.akzentHell)
          : g.art == AbschnittArt.fuehren && g.ziel.folgt
          ? (g.schautHin
                ? (l.beschattung_lage_umgedreht, Icons.visibility_rounded, rot)
                : g.kalt > 0.12
                ? (l.beschattung_lage_verliert, Icons.ac_unit_rounded, const Color(0xFF9FD4F2))
                : (l.beschattung_lage_vorn, Icons.directions_walk_rounded, f.papierLeise))
          : !g.ziel.da
          ? (l.beschattung_lage_warten, Icons.hourglass_empty_rounded, f.papierLeise)
          : g.hinweis == SchleichHinweis.gesehen
          ? (l.beschattung_lage_gesehen, Icons.visibility_rounded, rot)
          : g.kalt > 0.12
          ? (l.beschattung_lage_kalt, Icons.ac_unit_rounded, const Color(0xFF9FD4F2))
          : g.tarnung != null
          ? (l.beschattung_lage_getarnt, Icons.newspaper_rounded, f.papier)
          : g.ziel.unruhe > 0
          ? (l.beschattung_lage_dreht, Icons.priority_high_rounded, f.akzentHell)
          : (l.beschattung_lage_gut, Icons.directions_walk_rounded, f.papierLeise);
      final kalt = g.kalt > 0.12 && g.hinweis != SchleichHinweis.gesehen;
      final breit = MediaQuery.sizeOf(context).width > 620;
      return Semantics(
        liveRegion: true,
        label: text,
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
          padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: MMass.s4),
          decoration: BoxDecoration(
            color: f.flaeche.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(MMass.r10),
            border: Border.all(color: farbe == rot || kalt ? farbe : f.linieStark, width: farbe == rot || kalt ? 2 : 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 32,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(value: kalt ? g.kalt : g.argwohn, strokeWidth: 3, color: kalt ? farbe : Color.lerp(f.akzentHell, rot, g.argwohn), backgroundColor: f.linie),
                    Icon(icon, size: 18, color: farbe),
                  ],
                ),
              ),
              if (breit) ...[
                const SizedBox(width: MMass.s8),
                Text(text, style: MSchrift.von(context).text.copyWith(fontSize: 15, height: 1.2)),
              ],
            ],
          ),
        ),
      );
    },
  );
}

