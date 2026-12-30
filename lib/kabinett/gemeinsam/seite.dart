import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../alibi/auftritt.dart' show Kopf, Platz;
import '../../alibi/gemeinsam/am_tisch.dart';
import '../../alibi/gemeinsam/leiste.dart';
import '../../alibi/teile.dart' show Tischseite;
import '../../alibi/zeichen.dart' show stiftfarben;
import '../../app/router.dart';
import '../../app/wartebild.dart';
import '../../augenzeuge/tischrunde.dart' show Schritte;
import '../../ermittlung/gemeinsam/runde.dart';
import '../../ermittlung/gemeinsam/teile.dart';
import '../../grosse_buehne/saalseiten.dart';
import '../../handgriffe/handgriff_szene.dart';
import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../stammrunde/melden.dart';
import '../../stammrunde/stand.dart' show Glanz;
import '../../stil/stil.dart';
import '../ladenwahl.dart';
import '../schrank.dart';
import '../siegerehrung.dart';
import '../spieltisch.dart' show stempelTinte, stempelWort;
import '../verschicken.dart';
import '../werkstatt.dart';
import 'gross.dart';
import 'streich.dart';
import 'tisch.dart';

/// „Um die Wette“ (Route `/kabinett/runde`): das Rätselkabinett mit einem Gerät für jeden. Ohne Runde geht es dorthin, wo man sich trifft.
class WettrundeSeite extends StatefulWidget {
  const WettrundeSeite({super.key, this.werkstatt, this.sekunden});

  /// Nur für Tests und Bilder: die Schubladen, und eine Uhr, die nur tickt, wenn man es ihr sagt.
  final Werkstatt? werkstatt;
  final Stream<void>? sekunden;

  @override
  State<WettrundeSeite> createState() => _WettrundeSeiteState();
}

class _WettrundeSeiteState extends State<WettrundeSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.kabinett;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'kabinett', child: WettrundeTisch(key: ValueKey(lauf), runde: r, werkstatt: widget.werkstatt, sekunden: widget.sekunden));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.wettrundeTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

class WettrundeTisch extends StatefulWidget {
  const WettrundeTisch({super.key, required this.runde, this.werkstatt, this.sekunden, this.neben});
  final Ermittlungsrunde runde;
  final Nebentisch? neben;
  final Werkstatt? werkstatt;
  final Stream<void>? sekunden;

  @override
  State<WettrundeTisch> createState() => WettrundeTischState();
}

class WettrundeTischState extends State<WettrundeTisch> with Inhaltholer<WettrundeTisch>, AmTisch<WettrundeTisch, Wetttisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  Nebentisch? get neben => widget.neben;
  @override
  String get spielId => RundenKapitel.kabinett;
  @override
  Wetttisch neuerTisch() => Wetttisch(frische: _w!.frische);
  @override
  List<Tischruf> zurufe(L l) => [
    (id: 'gleich', text: l.wette_ruf_gleich),
    (id: 'hae', text: l.wette_ruf_hae),
    (id: 'gemein', text: l.wette_ruf_gemein),
    (id: 'stark', text: l.wette_ruf_stark),
    (id: 'leicht', text: l.wette_ruf_leicht),
    (id: 'nochmal', text: l.wette_ruf_nochmal),
    (id: 'schnell', text: l.alibi_ruf_schnell),
  ];

  static const _rundenWahl = [3, 5, 7], _stufen = [1, 3, 4], jeRunde = 2;

  Werkstatt? _w;
  bool _stelltAuf = false, _streiche = true;
  int _runden = 5, _stufe = 1;

  // --- Beim Lösen, nur auf diesem Gerät ---

  /// Zählt vor jeder Aufgabe herunter; bei null liegt sie da.
  int _gleich = 0;
  StreamSubscription<void>? _takt;
  final _uhr = Stopwatch();
  Object? _spielstand;

  /// Was den anderen noch an Zeit bleibt, sobald jemand fertig ist.
  int? _frist;

  /// Sekunden, seit die Aufgabe daliegt, auch nach dem eigenen Lösen.
  int _seit = 0;
  int _uebrig = jeRunde;
  final Map<String, int> _wuensche = {}, _geschickt = {};
  final List<({Streich streich, String von, int saat})> _kommt = [];

  /// Was oben im Bild kurz aufblitzt, während man knobelt.
  String? _meldung;
  Timer? _meldungsuhr;

  @override
  void initState() {
    super.initState();
    if (widget.werkstatt case final w?) {
      _w = w;
      setzDich();
    } else {
      hole(() async {
        final w = await Werkstatt.laden(sprache.value);
        if (!mounted) return;
        setState(() => _w = w);
        setzDich();
      });
    }
  }

  @override
  void dispose() {
    _takt?.cancel();
    _meldungsuhr?.cancel();
    super.dispose();
  }

  bool get _fertig => tisch.platz(meineId) == null || tisch.leute[tisch.platz(meineId)!].zug != null;
  bool get _knobelt => tisch.phase == Wettphase.loesen && !tisch.ruht && !_fertig;

  @override
  Object? stelle() => (tisch.phase, tisch.schritt, {for (final t in tisch.leute) if (t.zug != null) t.id});

  @override
  void geaendert(Object? vorher) {
    final (phase, schritt, geloest) = vorher! as (Wettphase, int, Set<String>);
    if (tisch.phase == Wettphase.loesen && schritt == tisch.schritt) {
      for (final t in tisch.leute) {
        if (t.zug case final z? when !geloest.contains(t.id) && t.id != meineId) _melde(z.guete > 0 ? L.of(context).wette_hat(t.name) : L.of(context).wette_passt(t.name), klang: z.guete > 0 ? 'stempel' : null);
      }
    }
    if (tisch.phase == phase) return;
    switch (tisch.phase) {
      case Wettphase.aussuchen:
        _stelltAuf = false;
        Klang.instanz.spiele(tisch.waehlt == meineId ? 'glocke' : 'schublade', laut: 0.6);
      case Wettphase.loesen:
        Klang.instanz.spiele('schublade', laut: 0.8);
      case Wettphase.stand:
        Klang.instanz.spiele('stempel', laut: 0.8);
      case Wettphase.ende:
        Klang.instanz.spiele('erfolg', laut: 0.8);
        final rang = tisch.rangfolge;
        insBuch([for (final p in rang) (p.id, p.name)], sieger: spitze(rang, (p) => p.punkte).take(1), glanz: {Glanz.flink: spitze(rang, (p) => p.siege), Glanz.sauber: spitze(rang, (p) => p.sauber)});
    }
  }

  @override
  void neuerSchritt() {
    _takt?.cancel();
    _uhr
      ..stop()
      ..reset();
    _spielstand = _frist = null;
    _seit = 0;
    _uebrig = jeRunde;
    _wuensche.clear();
    _geschickt.clear();
    _kommt.clear();
    if (tisch.phase != Wettphase.loesen) return;
    _gleich = 3;
    _takt = (widget.sekunden ?? Stream<void>.periodic(const Duration(seconds: 1))).listen(_sekunde);
  }

  /// Einmal in der Sekunde: erst herunterzählen, dann die Uhr, und wenn jemand fertig ist, die letzte Frist.
  void _sekunde(void _) => setState(() {
    if (_gleich > 0) {
      if (--_gleich > 0) return Klang.instanz.spiele('ticken', laut: 0.7);
      _uhr.start();
      return Klang.instanz.spiele('glocke', laut: 0.7);
    }
    _seit++;
    if (!tisch.gefunden) return;
    final rest = _frist = (_frist ?? tisch.frist + 1) - 1;
    if (!_knobelt) return;
    if (rest <= 0) return _gib(0);
    if (rest <= 5) Klang.instanz.spiele('ticken', laut: 0.8);
  });

  void _gib(int guete) {
    if (!_knobelt) return;
    _uhr.stop();
    if (guete > 0) meta.kabinett.merkeFrisch(tisch.aufgabe.art, tisch.aufgabe.stufe, guete);
    Klang.instanz.spiele(guete > 0 ? 'stempel' : 'blatt', laut: 0.9);
    _kommt.clear();
    zieh('geloest', guete, math.max(1, (_uhr.elapsedMilliseconds / 1000).round()));
  }

  Future<void> _gibAuf() async {
    final l = L.of(context), schritt = tisch.schritt;
    final ja = await frageKarteikarte(context, titel: l.kab_turnier_aufgeben, text: l.kab_turnier_aufgeben_text(runde.ichName), ja: l.kab_turnier_ja, nein: l.kab_turnier_doch, gefaehrlich: true);
    if (ja && mounted && schritt == tisch.schritt) _gib(0);
  }

  void _melde(String text, {String? klang}) {
    if (klang != null) Klang.instanz.spiele(klang, laut: 0.6);
    _meldungsuhr?.cancel();
    _meldungsuhr = Timer(const Duration(milliseconds: 2800), () => setState(() => _meldung = null));
    setState(() => _meldung = text);
  }

  // --- Winke: Wünsche und Streiche --------------------------------------------------

  @override
  void wink(String von, List<Object?> was) {
    switch (was) {
      case ['wunsch', final int schritt, final int welche] when schritt == tisch.schritt && tisch.phase == Wettphase.aussuchen && welche >= 0 && welche < tisch.auswahl.length:
        setState(() => _wuensche[von] = welche);
      case ['streich', final int schritt, final Object? name, final int saat] when schritt == tisch.schritt && _knobelt && _gleich == 0 && tisch.streiche:
        final s = Streich.von(name), i = tisch.platz(von);
        // Nur wer selbst fertig ist, hat Zeit für Unsinn, und auch dann nicht endlos.
        if (s == null || i == null || tisch.leute[i].zug == null || (_geschickt[von] ?? 0) >= jeRunde) return;
        _geschickt[von] = (_geschickt[von] ?? 0) + 1;
        setState(() => _kommt.add((streich: s, von: von, saat: saat)));
        _melde(s.satz(L.of(context), tisch.leute[i].name));
    }
  }

  void _wuenschDir(int welche) {
    Klang.instanz.spiele('tippen', varianten: 3, laut: 0.6);
    runde.winke(['wunsch', tisch.schritt, welche]);
    setState(() => _wuensche[meineId] = welche);
  }

  void _schicke(Streich s) {
    if (_uebrig <= 0) return;
    Klang.instanz.spiele('tippen', varianten: 3, laut: 0.8);
    runde.winke(['streich', tisch.schritt, s.name, math.Random().nextInt(1 << 20)]);
    setState(() => _uebrig--);
  }

  void los() => ziehFrei(['los', math.Random().nextInt(1 << 30), _runden, _stufe, _streiche, tisch.fassung]);

  // Für die große Bühne (`gross.dart`).
  Werkstatt get werkstatt => _w!;
  int get gleich => _gleich;
  int get seit => _seit;
  int? get frist => _frist;
  String? get aufruf => _meldung;
  Widget kopf(int i, double groesse) => Kopf(_platz(tisch.leute[i]), stiftVon(tisch.leute[i].id), groesse: groesse, name: false);

  /// Wer sich die Schublade [i] wünscht.
  Widget? wunschkoepfe(int i) {
    final wer = [for (final MapEntry(:key, :value) in _wuensche.entries) if (value == i && tisch.platz(key) != null) key];
    if (wer.isEmpty) return null;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 3,
      runSpacing: 3,
      children: [for (final id in wer) Kopf((look: lookVon(id), name: ''), stiftVon(id), groesse: 34, name: false)],
    );
  }

  /// Wer am Ende noch einen Satz bekommt.
  ({Wettknobler? hand, Wettknobler? sauber}) get ehren {
    Wettknobler? vorn(int Function(Wettknobler) wert) => tisch.rangfolge.where((p) => wert(p) > 0).fold<Wettknobler?>(null, (a, p) => a == null || wert(p) > wert(a) ? p : a);
    return (hand: vorn((p) => p.siege), sauber: vorn((p) => p.sauber));
  }

  String _namen(Iterable<int> plaetze) => [for (final i in plaetze) tisch.leute[i].name].join(', ');
  Platz _platz(Wettknobler t) => (look: lookVon(t.id), name: t.name);

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_w == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    if (runde.buehne) return MZurueck(onZurueck: raus, child: Wettsaal(this));
    return MZurueck(onZurueck: () => _knobelt && _gleich == 0 ? unawaited(_gibAuf()) : raus(), child: mitZuruf(context, tisch.leute.isEmpty || _stelltAuf ? _aufstellung(context) : _inhalt(context)));
  }

  Widget _inhalt(BuildContext context) {
    final l = L.of(context);
    if (tisch.andereFassung) return meldung(context, titel: l.wette_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (tisch.ruht) return meldung(context, titel: l.alibi_ruht, text: l.wette_ruht_text, zeichen: Icons.event_seat_rounded);
    return switch (tisch.phase) {
      Wettphase.aussuchen => _aussuchen(context),
      Wettphase.loesen when !_fertig => _gleich > 0 ? _zaehltAn(context) : _loest(context),
      Wettphase.loesen => _wartet(context),
      Wettphase.stand => _stand(context),
      Wettphase.ende => _ende(context),
    };
  }

  Widget _seite(BuildContext context, {Key? key, String? marke, required String titel, String? text, required List<Widget> knoepfe, bool rollt = true, required Widget child}) {
    final l = L.of(context), t = tisch, fehlen = t.fehlen, ich = t.platz(meineId);
    return Tischseite(
      key: key,
      marke: neben?.marke ?? marke ?? l.kab_turnier_runde(t.runde + 1, t.runden),
      titel: titel,
      text: text,
      rollt: rollt,
      onZu: raus,
      kopf: tischkopf(context, _leiste(context, blase: leistenruf(context))),
      knoepfe: [
        if (ungeduldig && fehlen.isNotEmpty && ich != null && !fehlen.contains(ich) && t.phase != Wettphase.loesen)
          MKnopf(key: const ValueKey('wette-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne')),
        ...knoepfe,
      ],
      child: child,
    );
  }

  Widget _leiste(BuildContext context, {Widget? blase}) {
    final t = tisch, fehlen = t.fehlen;
    return Tischleiste(
      leute: [for (final p in t.leute) _platz(p)],
      da: [for (final p in t.leute) t.sitzt(p.id)],
      dran: t.phase == Wettphase.aussuchen ? {?t.platz(t.waehlt)} : const {},
      fertig: t.phase == Wettphase.loesen || t.phase == Wettphase.stand ? {for (var i = 0; i < t.leute.length; i++) if (t.sitzt(t.leute[i].id) && !fehlen.contains(i)) i} : const {},
      blase: blase,
      rufe: zurufe(L.of(context)),
      onRuf: rufe,
    );
  }

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), fehlt = tisch.sitze.length < Wetttisch.mindestens;
    final ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15);
    List<Widget> wahl<T>(String titel, List<(T, String)> was, T jetzt, ValueChanged<T> setze) => [
      Text(titel, style: ueber),
      const SizedBox(height: MMass.s8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (wert, wort) in was)
            Semantics(
              selected: wert == jetzt,
              child: MKnopf(key: ValueKey('wette-wahl-$titel-$wert'), text: wort, art: wert == jetzt ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => setState(() => setze(wert))),
            ),
        ],
      ),
      const SizedBox(height: MMass.s20),
    ];
    return Tischseite(
      key: const ValueKey('wette-tisch'),
      marke: '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.wette_titel,
      text: fuehrt ? l.wette_text : l.alibi_stellt_auf(wirt),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('wette-los'), text: l.wette_los, icon: Icons.key_rounded, gross: true, onPressed: fehlt ? null : los)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [for (final (i, (id, name)) in tisch.sitze.indexed) Kopf((look: lookVon(id), name: name), stiftfarben[i % stiftfarben.length], groesse: breit ? 118 : 74)],
          ),
          const SizedBox(height: MMass.s12),
          if (fehlt) Text(l.gemeinsam_ab_zwei, style: s.text.copyWith(fontSize: breit ? 20 : 17, fontWeight: FontWeight.w700, color: MFarben.von(context).akzentHell)),
          const SizedBox(height: MMass.s20),
          Schritte([l.wette_1, l.wette_2, l.wette_3]),
          if (fuehrt) ...[
            const SizedBox(height: MMass.s16),
            ...wahl(l.kab_turnier_runden, [for (final n in _rundenWahl) (n, '$n')], _runden, (n) => _runden = n),
            ...wahl(l.kab_turnier_schwer, [(_stufen[0], l.kab_turnier_leicht), (_stufen[1], l.kab_turnier_mittel), (_stufen[2], l.kab_turnier_hart)], _stufe, (n) => _stufe = n),
            ...wahl(l.wette_streiche, [(true, l.wette_mit), (false, l.wette_ohne)], _streiche, (n) => _streiche = n),
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _aussuchen(BuildContext context) {
    final l = L.of(context), t = tisch, ich = t.waehlt == meineId, wer = t.leute[t.platz(t.waehlt)!].name;
    return _seite(
      context,
      key: ValueKey('wette-aussuchen-${t.runde}'),
      titel: ich ? l.wette_du : l.kab_turnier_sucht(wer),
      text: ich ? l.wette_du_text : l.wette_wunsch(wer),
      knoepfe: const [],
      child: Ladenwahl(
        werkstatt: _w!,
        auswahl: t.auswahl,
        kennung: 'wette-lade',
        onWahl: ich ? (i) => zieh('lade', i) : _wuenschDir,
        marken: wunschkoepfe,
      ),
    );
  }

  /// Drei, zwei, eins: Alle sehen schon, aus welcher Schublade es kommt.
  Widget _zaehltAn(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), fach = _w!.fach(tisch.aufgabe.art), breit = MRahmen.doppelseite(context);
    return _seite(
      context,
      key: ValueKey('wette-gleich-${tisch.runde}'),
      titel: fach.name,
      text: fach.text,
      rollt: false,
      knoepfe: const [],
      child: LayoutBuilder(
        builder: (context, box) {
          final b = math.min(math.min(box.maxWidth * 0.6, breit ? 340.0 : 230.0), math.max(90.0, (box.maxHeight - 110) / 1.3));
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Lade(name: fach.name, stand: '', dinge: [(fach.was, hexFarbe(fach.farbe))], rang: 3, breite: b, samen: 9),
                    Semantics(
                      liveRegion: true,
                      label: '$_gleich',
                      excludeSemantics: true,
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(_gleich),
                        tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 1.7, end: 1),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutBack,
                        builder: (context, g, kind) => Transform.scale(scale: g, child: kind),
                        child: Container(
                          width: b * 0.52,
                          height: b * 0.52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: f.signal, border: Border.all(color: f.papier, width: 4), boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 18, offset: Offset(0, 6))]),
                          child: Text('$_gleich', style: MSchrift.von(context).titel.copyWith(fontSize: b * 0.36, height: 1, color: f.papier)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: MMass.s20),
                Text(l.wette_gleich, textAlign: TextAlign.center, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 21 : 17, height: 1.3)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _loest(BuildContext context) {
    final a = tisch.aufgabe, w = _w!, f = MFarben.von(context), oben = MediaQuery.paddingOf(context).top, breit = MRahmen.doppelseite(context);
    return Scaffold(
      key: ValueKey('wette-loest-${tisch.runde}'),
      backgroundColor: f.grund,
      body: Stack(
        children: [
          Column(
            children: [
              Padding(padding: EdgeInsets.fromLTRB(14, oben + 5, 14, 3), child: _Stoppleiste(leute: [for (final (i, t) in tisch.leute.indexed) if (tisch.sitzt(t.id)) (platz: _platz(t), farbe: stiftfarben[i], fertig: t.zug != null)], uhr: _uhr, frist: _frist)),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: HandgriffSzene(
                    key: ValueKey('wette-spiel-${tisch.schritt}'),
                    szene: w.baue(a.art, a.saat, a.stufe),
                    leute: (id) => switch (w.leute[id]) { null => null, final p => (name: p.name, rolle: p.text, look: p.look) },
                    stand: _spielstand,
                    onStand: (s) => _spielstand = s,
                    onZurueck: () => unawaited(_gibAuf()),
                    onFertig: (e) => _gib(e.guete.clamp(1, 3)),
                  ),
                ),
              ),
            ],
          ),
          if (_kommt.firstOrNull case final s?)
            Positioned.fill(top: oben + 40, child: Streichbild(s.streich, key: ObjectKey(s), saat: s.saat, onVorbei: () => setState(() => _kommt.remove(s)))),
          if (_meldung case final m?)
            Positioned(
              top: oben + 48,
              left: 16,
              right: 16,
              child: IgnorePointer(
                child: Center(
                  child: Semantics(
                    liveRegion: true,
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(m),
                      tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0.7, end: 1),
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutBack,
                      builder: (context, g, kind) => Transform.scale(scale: g, child: kind),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                        decoration: BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.circular(3), boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 12, offset: Offset(0, 4))]),
                        child: Text(m, textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: breit ? 23 : 19, height: 1.2, fontWeight: FontWeight.w600)),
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

  Widget _wartet(BuildContext context) {
    final l = L.of(context), t = tisch, s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), meins = switch (t.platz(meineId)) { null => null, final i => t.leute[i].zug };
    final text = s.text.copyWith(fontSize: breit ? 21 : 17.5, height: 1.25);
    final reihe = [for (final p in t.leute) if (t.sitzt(p.id) || p.zug != null) p]..sort((a, b) => reihung(a).compareTo(reihung(b)));
    return _seite(
      context,
      key: ValueKey('wette-wartet-${t.runde}'),
      titel: meins == null ? l.wette_titel : (meins.guete > 0 ? l.wette_geschafft(uhrzeit(meins.sekunden)) : l.wette_vorbei),
      text: meins?.guete == 0 ? l.wette_vorbei_text : '${l.gemeinsam_fehlt(_namen(t.fehlen))}${(_frist ?? 0) > 0 ? '. ${l.wette_noch(uhrzeit(_frist!))}.' : ''}',
      knoepfe: [if (t.fehlen.isNotEmpty && meins != null && ((_frist ?? 0) < -4 || _seit > 240)) MKnopf(key: const ValueKey('wette-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne'))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final p in reihe)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Kopf(_platz(p), stiftVon(p.id), groesse: breit ? 62 : 48, name: false),
                  const SizedBox(width: 14),
                  Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.copyWith(fontWeight: FontWeight.w700))),
                  switch (p.zug) {
                    null => Text(l.wette_knobelt, style: text.copyWith(color: f.akzentHell)),
                    final z when z.guete == 0 => Text(l.kab_turnier_auf_wort, style: text),
                    final z => _Zeitzettel(z.sekunden, z.guete),
                  },
                ],
              ),
            ),
          if (t.streiche && meins != null && t.fehlen.isNotEmpty) ...[
            const SizedBox(height: MMass.s24),
            Text(l.wette_schick, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15)),
            const SizedBox(height: 4),
            Text(l.wette_uebrig(_uebrig), style: text),
            const SizedBox(height: MMass.s12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final x in Streich.values) MKnopf(key: ValueKey('streich-${x.name}'), text: x.wort(l), icon: x.zeichen, art: MKnopfArt.zweit, onPressed: _uebrig > 0 ? () => _schicke(x) : null),
              ],
            ),
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  /// Fertige nach Zeit, dann wer noch knobelt, zuletzt wer aufgegeben hat.
  static int reihung(Wettknobler t) => switch (t.zug) { null => 1 << 20, final z when z.guete == 0 => 1 << 21, final z => z.sekunden };

  Widget _stand(BuildContext context) {
    final l = L.of(context), t = tisch, s = MSchrift.von(context), breit = MRahmen.doppelseite(context), letzte = t.runde + 1 >= t.runden, bereit = t.fertig(meineId);
    return _seite(
      context,
      key: ValueKey('wette-stand-${t.runde}'),
      titel: l.kab_turnier_stand,
      text: bereit ? l.gemeinsam_fehlt(_namen(t.fehlen)) : l.wette_regel,
      knoepfe: [
        if (t.platz(meineId) != null && !bereit)
          MKnopf(key: const ValueKey('wette-weiter'), text: neben != null ? l.abend_weiter : letzte ? l.kab_turnier_zum_ende : l.kab_turnier_naechste, icon: neben != null ? Icons.arrow_forward_rounded : letzte ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded, onPressed: () => zieh('fertig')),
      ],
      child: schautHoch ? handblick(dazu: t.platz(meineId) == null ? null : t.leute[t.platz(meineId)!].dazu ?? 0, punkte: neben == null ? t.leute.elementAtOrNull(t.platz(meineId) ?? -1)?.punkte : null) : Punkteschienen(
        leute: [
          for (final p in t.leute)
            (
              look: lookVon(p.id),
              name: p.name,
              punkte: p.punkte,
              dazu: p.dazu ?? 0,
              zusatz: switch (p.zug) { null => null, final z when z.guete == 0 => Text(l.kab_turnier_auf_wort), final z => _Zeitzettel(z.sekunden, z.guete) },
            ),
        ],
        hoechstens: t.hoechstpunkte,
        schrift: s.text.copyWith(fontSize: breit ? 21 : 17, height: 1.2),
      ),
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), t = tisch, rang = t.rangfolge, f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 21 : 17.5, height: 1.25);
    final (:hand, :sauber) = ehren;
    final knapp = rang.length > 1 && rang[1].punkte == rang[0].punkte && rang[1].sekunden != rang[0].sekunden;
    return _seite(
      context,
      key: const ValueKey('wette-ende'),
      marke: l.wette_titel,
      titel: l.kab_turnier_sieg(rang.first.name),
      text: knapp ? l.kab_turnier_gleich(rang.first.name) : l.kab_turnier_sieg_text,
      knoepfe: [
        if (fuehrt) ...[
          MKnopf(key: const ValueKey('wette-nochmal'), text: l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: t.sitze.length < Wetttisch.mindestens ? null : los),
          MKnopf(text: l.alibi_andere_runden, art: MKnopfArt.leise, onPressed: () => setState(() => _stelltAuf = true)),
        ],
        Builder(
          builder: (knopf) => MKnopf(
            text: l.kab_tag_teilen,
            art: MKnopfArt.leise,
            icon: Icons.ios_share_rounded,
            onPressed: () => unawaited(verschickeTurnier(knopf, [for (final p in rang) (p.name, p.punkte)])),
          ),
        ),
        MKnopf(text: l.gemeinsam_runde, art: MKnopfArt.leise, icon: Icons.groups_rounded, onPressed: raus),
      ],
      child: Column(
        children: [
          LayoutBuilder(builder: (context, box) => Treppchen(rang: [for (final p in rang.take(3)) (lookVon(p.id), p.name)], breite: math.min(box.maxWidth, 720))),
          const SizedBox(height: MMass.s20),
          for (final (i, p) in rang.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 34, child: Text('${i + 1}.', style: text)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: text.copyWith(fontWeight: FontWeight.w700)),
                        for (final (wer, ehre) in [(hand, l.wette_ehre_hand), (sauber, l.wette_ehre_sauber)])
                          if (p == wer) Text(ehre, style: text.copyWith(color: f.akzentHell, fontSize: text.fontSize! - 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${l.kab_turnier_punkte(p.punkte)} · ${uhrzeit(p.sekunden)}', style: text),
                ],
              ),
            ),
          pokalzeile,
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Eine Zeit auf Papier, in der Tinte des Stempels.
class _Zeitzettel extends StatelessWidget {
  const _Zeitzettel(this.sekunden, this.guete);
  final int sekunden, guete;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${uhrzeit(sekunden)}, ${stempelWort(L.of(context), guete)}',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      decoration: BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.circular(2)),
      child: Text(uhrzeit(sekunden), style: MDruckSchrift.text.copyWith(fontSize: 16, height: 1.2, color: stempelTinte(guete))),
    ),
  );
}

/// Schmal über der Aufgabe: wer schon fertig ist, und die Uhr. Ist jemand fertig, läuft sie rückwärts.
class _Stoppleiste extends StatelessWidget {
  const _Stoppleiste({required this.leute, required this.uhr, required this.frist});
  final List<({Platz platz, Color farbe, bool fertig})> leute;
  final Stopwatch uhr;
  final int? frist;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), eilt = frist != null, zeit = uhrzeit(frist ?? uhr.elapsed.inSeconds);
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final d = math.min(29.0, box.maxWidth / leute.length - 5);
                return Row(
                  children: [
                    for (final p in leute)
                      Padding(
                        padding: const EdgeInsets.only(right: 5),
                        child: Semantics(
                          label: p.platz.name,
                          checked: p.fertig,
                          excludeSemantics: true,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Kopf(p.platz, p.farbe, groesse: d, name: false),
                              if (p.fertig)
                                Positioned(
                                  right: -3,
                                  bottom: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(1.5),
                                    decoration: BoxDecoration(shape: BoxShape.circle, color: f.akzent, border: Border.all(color: f.grund, width: 1.5)),
                                    child: Icon(Icons.check_rounded, size: 11, color: f.akzentAuf),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(color: eilt ? f.signal : f.flaeche, borderRadius: BorderRadius.circular(3)),
            child: Row(
              children: [
                Icon(eilt ? Icons.hourglass_bottom_rounded : Icons.timer_rounded, size: 18, color: f.papier),
                const SizedBox(width: 6),
                Text(eilt ? l.wette_noch(zeit) : zeit, style: MSchrift.von(context).text.copyWith(fontSize: 17, height: 1.2, fontWeight: FontWeight.w700, color: f.papier, fontFeatures: const [FontFeature.tabularFigures()])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
