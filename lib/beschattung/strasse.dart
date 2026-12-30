import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../einsatz/bausteine.dart';
import '../einsatz/kopf.dart';
import '../game/game_view.dart';
import '../game/input/erste_schritte.dart';
import '../game/schleichen.dart';
import '../game/szenen_erweiterung.dart' show SzenenRand, SzenenUmgebung;
import '../klang/geschichte.dart';
import '../klang/szenenstimmen.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../stil/stil.dart';
import 'auftrag.dart';
import 'kamera.dart';
import 'karte.dart';
import 'strassenszene.dart';

export 'kamera.dart' show Abzug, guetetext;

/// Was auf der Straße herauskam.
typedef Strassenbilanz = ({List<Aufnahme> aufnahmen, int stutzer, int fehler});

/// Der Auftrag auf der Straße: alle Abschnitte nacheinander, mit Kamera.
class StrassenSpiel extends StatefulWidget {
  const StrassenSpiel({super.key, required this.auftrag, required this.daten, required this.onFertig, required this.onRaus, this.stimmen, this.ab = 0, this.wartet = false});
  final Beschattungsauftrag auftrag;

  /// Erster Abschnitt (Bildwerkstatt).
  final int ab;

  /// Davor liegt noch die Seite mit dem Auftrag: Die Stadt entsteht schon, zu sehen ist nichts.
  final bool wartet;

  /// Die Altstadt je Abschnitt (Wetter und Tageszeit können wechseln).
  final PartyDaten Function(int abschnitt) daten;
  final void Function(Strassenbilanz bilanz) onFertig;
  final VoidCallback onRaus;

  /// Damit man hört, was Leute auf der Straße vor sich hin sagen.
  final Szenenstimmen? stimmen;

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
    stimmen: widget.stimmen,
    onHinweis: sage,
  )
    ..eigenesAussehen = detektivAussehen(context.read<MetaStore>())
    ..halte(true);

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
    if (karte.abschnitt.art == AbschnittArt.folgen && (context.read<MetaStore?>()?.hinweisOffen(ErsteSchritte.folgen) ?? false)) karte.warteAufSpieler();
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
      case LogicalKeyboardKey.keyL when Eingabe.fernbedienung.value && Weltkopf.zuDenKnoepfen():
        break;
      case LogicalKeyboardKey.keyC || LogicalKeyboardKey.keyL:
        kamera();
      case LogicalKeyboardKey.keyM || LogicalKeyboardKey.keyN:
        _mantel();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// So viel nehmen am PC die Worte der Leute und der erste Hinweis unten weg: Die Person, der man
  /// folgen soll, darf nicht dahinter verschwinden.
  double _untenBelegt(BuildContext context) {
    if (!Weltkopf.amPc(context)) return 16;
    final hinweis = _frei && karte.abschnitt.art == AbschnittArt.folgen && (context.read<MetaStore?>()?.hinweisOffen(ErsteSchritte.folgen) ?? false);
    return hinweis ? 130 : 64;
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
        // Auch vor dem Losgehen und wenn man aufgeflogen ist; wer bleibt, steht wieder davor.
        if (!widget.wartet) _auf(() => _abbruch = true);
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
                            ? SzenenRand(oben: rand.top + Weltkopf.hoehe(context), unten: rand.bottom + _untenBelegt(context), links: rand.left + 24, rechts: rand.right + (Weltkopf.amPc(context) ? 24 : 120))
                            : SzenenRand(oben: rand.top + 72, unten: rand.bottom + 200),
                        umgebung: SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund),
                        ersteSchritte: true,
                        wem: karte.abschnitt.art == AbschnittArt.folgen ? karte.abschnitt.ziel.name : null,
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
                if (!_frei && !widget.wartet) Positioned.fill(child: _auflage(context)),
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
      // Solange der Auftrag noch darüberliegt, spielt die ruhige Musik weiter.
      return KapitelMusik(
        akte: widget.wartet ? 'haelfte' : 'beschattung',
        szene: widget.wartet ? Kapitelszene.gespraech : Kapitelszene.schleichen,
        kapitel: widget.wartet ? null : karte.lage,
        druck: druck,
        child: kind!,
      );
    },
    child: kind,
  );

  Widget _leiste(BuildContext context) {
    final l = L.of(context);
    final amPc = Weltkopf.amPc(context), kameraText = '${l.beschattung_kamera}. ${l.beschattung_film(karte.film)}', mantel = karte.kannUmziehen ? _mantel : null;
    return Stack(
      children: [
        Weltkopf(
          hinaus: l.beschattung_abbrechen,
          onHinaus: () => _auf(() => _abbruch = true),
          zettel: _zettel == null ? null : KopfZettel([_zettel!], key: ValueKey(_zettel)),
          rechts: [
            _Lage(karte),
            if (amPc) ...[
              KopfKnopf(key: const ValueKey('kamera'), icon: Icons.photo_camera_rounded, text: kameraText, kurz: l.beschattung_kamera, zahl: karte.film, an: karte.lohntBild, taste: 'C', pad: 'X', onTap: kamera),
              if (!karte.umgezogen)
                KopfKnopf(key: const ValueKey('mantel'), icon: Icons.checkroom_rounded, text: l.beschattung_mantel, kurz: l.beschattung_umziehen, taste: 'M', pad: 'Y', onTap: mantel),
            ],
          ],
        ),
        if (!amPc) ...[
          Positioned(
            right: 24 + 10,
            bottom: 24 + 88 + MMass.s16,
            child: SafeArea(child: RundKnopf(key: const ValueKey('kamera'), icon: Icons.photo_camera_rounded, text: kameraText, gross: true, zahl: karte.film, an: karte.lohntBild, onTap: kamera)),
          ),
          if (!karte.umgezogen)
            Positioned(
              right: 24 + 88 + MMass.s16,
              bottom: 24 + 10,
              child: SafeArea(child: RundKnopf(key: const ValueKey('mantel'), icon: Icons.checkroom_rounded, text: l.beschattung_mantel, gross: true, onTap: mantel)),
            ),
        ],
      ],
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
      return KopfSchild(
        icon: icon,
        farbe: farbe,
        text: text,
        ring: kalt ? g.kalt : g.argwohn,
        ringFarbe: kalt ? farbe : Color.lerp(f.akzentHell, rot, g.argwohn),
        warnt: farbe == rot || kalt,
      );
    },
  );
}
