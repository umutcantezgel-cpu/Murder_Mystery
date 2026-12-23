import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' hide Fakt;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../game/detektiv_look.dart';
import '../game/game_view.dart';
import '../game/schleich_plan.dart';
import '../game/schleichen.dart';
import '../game/szenen_erweiterung.dart' show SzenenRand, SzenenUmgebung;
import '../geschichte/nachtradio.dart';
import '../geraet/stimmen_anzeige.dart';
import '../geraet/stimmlager.dart';
import '../handgriffe/handgriff_szene.dart';
import '../handgriffe/lausch_tafel.dart';
import '../klang/geschichte.dart';
import '../klang/kapitelstimme.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../stil/stil.dart';
import 'bausteine.dart';
import 'fenster.dart';
import 'kapitel.dart';
import 'karte.dart';
import 'laden.dart';
import 'raetsel.dart';
import 'stand.dart';

/// Ein langes Ermittlungskapitel (Route `/ermittlung/<akte>/<nr>`).
class ErmittlungSeite extends StatefulWidget {
  const ErmittlungSeite({super.key, required this.kapitel});

  /// Kennung, etwa `ravensmoor_01`.
  final String kapitel;

  @override
  State<ErmittlungSeite> createState() => _ErmittlungSeiteState();
}

class _ErmittlungSeiteState extends State<ErmittlungSeite> {
  late final Future<GeladenesKapitel> _geladen = () async {
    final mitgenommen = context.read<MetaStore>().mitgenommen;
    return (await Ermittlungen.verzeichnis()).lade(widget.kapitel, mitgenommen: mitgenommen);
  }();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: FutureBuilder(
        future: _geladen,
        builder: (context, snap) => switch (snap.data) {
          final g? => _Spiel(g),
          null => MRahmen(
            aktionen: [MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.detektei))],
            child: Text(snap.hasError ? l.ermittlung_fehler : l.abend_laedt, style: MSchrift.von(context).leise),
          ),
        },
      ),
    );
  }
}

/// Was gerade zu lesen ist und was danach geschieht.
typedef _Szene = ({String? titel, List<Zeile> zeilen, List<Fakt> neu, VoidCallback? danach});

class _Spiel extends StatefulWidget {
  const _Spiel(this.geladen);
  final GeladenesKapitel geladen;

  @override
  State<_Spiel> createState() => _SpielState();
}

class _SpielState extends State<_Spiel> with WidgetsBindingObserver {
  late final MetaStore _meta = context.read<MetaStore>();
  late final Kapitel _k = widget.geladen.kapitel;
  PartyDaten get _daten => widget.geladen.daten;
  late final ErmittlungsStand _stand = ErmittlungsStand(_k, gemeinsam: _meta.merker, mitgebracht: widget.geladen.mitgebracht, stand: _meta.ermittlungsStand(_k.id));
  late final ErmittlungsKarte _karte = ErmittlungsKarte(_daten, _stand, onZiel: _ziel, onDing: (e) {
    if (_fenster == null && _szene == null) _zeige(e);
  });
  final _fokus = FocusNode(debugLabel: 'Ermittlung');
  late final Timer _uhr;
  Timer? _speichern;
  bool _wach = true;

  /// Offenes Fenster (über der Welt) und die laufende Szene (über dem Fenster).
  Widget Function()? _fenster;
  Kapitelszene _klang = Kapitelszene.erkunden;
  double _druck = 0;

  /// Die Stimmen des Kapitels; auf dem Handy kommen sie vielleicht erst nach.
  Kapitelstimme? _stimme;
  _Szene? _szene;
  int _szenenNr = 0;
  String? _spricht;
  bool _fertig = false;

  /// Die Folge des Nachtradios, die nach diesem Kapitel läuft.
  Radiofolge? _radio;

  /// Belauschen oder Folgen, solange es läuft.
  Schleichen? _gang;
  Timer? _gangEnde;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _stand.addListener(_geaendert);
    _uhr = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_wach && !_fertig && ++_stand.sekunden % 20 == 0) _sichere();
    });
    Stimmlager.instanz
      ..vorbereiten(_k.id, danach: widget.geladen.danach)
      ..addListener(_holeStimme);
    unawaited(Radiofolge.laden().then((alle) => _radio = alle.where((f) => f.ab == _k.id).firstOrNull));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _holeStimme();
      if (!mounted) return;
      if (_stand.weiss('m_vorspann')) return _weiter();
      Kapitelton.kapitel();
      _zeige((zeilen: _k.vorspann, neu: const []), titel: _k.titel, danach: () => _stand.merke('m_vorspann'));
    });
  }

  bool _holt = false;

  /// Lädt die Stimmen, sobald sie da sind.
  Future<void> _holeStimme() async {
    if (_holt || (_stimme?.gibtEs ?? false)) return;
    _holt = true;
    final neu = await Kapitelstimme.laden(_k.id);
    _holt = false;
    if (!mounted) return neu.dispose();
    if (_stimme != null && !neu.gibtEs) return neu.dispose();
    final alt = _stimme;
    setState(() => _stimme = neu);
    alt?.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _karte.bewegungReduziert = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _wach = state == AppLifecycleState.resumed;
    if (!_wach) _sichere();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _uhr.cancel();
    _speichern?.cancel();
    _gangEnde?.cancel();
    _sichere();
    _stand.removeListener(_geaendert);
    _karte.dispose();
    _fokus.dispose();
    _stand.dispose();
    Stimmlager.instanz.removeListener(_holeStimme);
    _stimme?.dispose();
    super.dispose();
  }

  void _geaendert() {
    if (mounted) setState(() {});
    _speichern?.cancel();
    _speichern = Timer(const Duration(milliseconds: 400), _sichere);
  }

  void _sichere() {
    if (!_fertig) _meta.merkeErmittlung(_k.id, _stand.alsJson());
  }

  // --- Ablauf ------------------------------------------------------------------

  void _halte() => _karte.halte(still: _fenster != null || _szene != null, spricht: _spricht);

  void _zeige(Ertrag e, {String? titel, VoidCallback? danach}) {
    if (e.zeilen.isEmpty && e.neu.isEmpty) {
      danach?.call();
      return _weiter();
    }
    setState(() {
      _szenenNr++;
      _szene = (titel: titel, zeilen: e.zeilen, neu: e.neu, danach: danach);
    });
    _halte();
  }

  void _szeneFertig() {
    final danach = _szene?.danach;
    setState(() => _szene = null);
    danach?.call();
    if (_szene == null) _weiter();
  }

  /// Nach jedem Schritt: Geschieht etwas, steht eine Wahl an, ist das Kapitel zu Ende?
  void _weiter() {
    if (_stand.anstehend case final e?) {
      final umzug = e.personen.isNotEmpty || e.zu != null || e.zeit != null || e.wahl != null;
      if (umzug) _schliesse();
      return _zeige(
        _stand.geschieht(e),
        titel: e.titel,
        danach: () {
          if (e.zu case final zu?) _karte.versetze(zu);
        },
      );
    }
    if (_stand.offeneWahl case final e?) {
      _oeffne(
        () => WahlFenster(
          wahl: e.wahl!,
          onWahl: (o) {
            _schliesse();
            _zeige(_stand.waehle(e, o));
          },
        ),
      );
      return;
    }
    if (_stand.zuEnde && !_fertig) {
      _schliesse();
      return _beende();
    }
    _halte();
    if (_fenster == null) _fokus.requestFocus();
  }

  void _beende() {
    void ende() {
      _fertig = true;
      _meta.schliesseErmittlung(_k.id, sterne: _stand.sterne, minuten: (_stand.sekunden / 60).round(), merker: _stand.neueMerker, mitgenommen: [for (final f in _stand.bleibende) f.id]);
      final danach = widget.geladen.danach;
      final radio = _radio;
      _oeffne(() => EndeFenster(
            stand: _stand,
            onZurueck: _raus,
            onWeiter: danach == null ? null : () => context.go(Routes.ermittlungVon(danach)),
            onRadio: radio == null || _meta.geschichteGetan(radio.gehoert) ? null : () => context.go(Routes.geschichteRadio(radio.nr)),
          ));
    }

    if (_k.abspann.isEmpty) return ende();
    setState(() {
      _szenenNr++;
      _szene = (titel: null, zeilen: _k.abspann, neu: const [], danach: ende);
    });
    _halte();
  }

  void _oeffne(Widget Function() f, {Kapitelszene klang = Kapitelszene.erkunden, double druck = 0}) {
    setState(() {
      _fenster = f;
      _klang = klang;
      _druck = druck;
    });
    _halte();
  }

  void _schliesse() {
    if (_fenster == null) return;
    setState(() {
      _fenster = null;
      _spricht = null;
      _klang = Kapitelszene.erkunden;
      _druck = 0;
    });
    _halte();
  }

  void _zu() {
    _schliesse();
    _weiter();
  }

  void _raus() => context.canPop() ? context.pop() : context.go(Routes.akteVon(_k.akte));

  // --- Handlungen --------------------------------------------------------------

  void _ziel({Stelle? stelle, String? person}) {
    if (_fenster != null || _szene != null || _gang != null) return;
    if (stelle != null) return _stelle(stelle);
    if (person != null) _person(person);
  }

  void _stelle(Stelle s) {
    void fenster() {
      if (_stand.handgriffe(s).isEmpty) return;
      _oeffne(() => StellenFenster(stand: _stand, stelle: s, onZu: _zu, onGriff: (h) => _griff(s, h)));
    }

    if (_stand.weiss('stelle:${s.id}')) {
      return _stand.handgriffe(s).isEmpty ? _zeige((zeilen: s.text, neu: const []), titel: s.titel) : fenster();
    }
    _zeige(_stand.untersuche(s), titel: s.titel, danach: fenster);
  }

  void _griff(Stelle s, Handgriff h) {
    final r = h.raetsel;
    final frei = h.braucht == null || _stand.weiss(h.braucht!);
    if (r == null || !frei || _stand.raetselGeloest(r)) return _zeige(_stand.greife(s, h));
    final raetsel = _k.raetselVon[r]!;
    final zurueck = _fenster;
    void zu() => _oeffne(zurueck!);
    void geloest([Set<String> gefunden = const {}]) {
      final a = _stand.loese(raetsel, gefunden: gefunden);
      final b = _stand.greife(s, h);
      if (raetsel.art != RaetselArt.schleichen) zu();
      _zeige((zeilen: [...a.zeilen, ...b.zeilen], neu: [...a.neu, ...b.neu]));
    }

    if (raetsel.art == RaetselArt.schleichen) return _schleiche(raetsel, geloest);
    _oeffne(
      klang: Kapitelszene.raetsel,
      () => raetsel.art == RaetselArt.handgriff
          ? ColoredBox(
              key: ValueKey('handgriff-$r'),
              color: MFarben.von(context).grund,
              child: HandgriffSzene(
                szene: raetsel.daten['szene'] as Json,
                daten: _daten,
                onZurueck: zu,
                onFertig: (e) {
                  if (e.guete < 2) _stand.fehler++;
                  geloest(e.gefunden);
                },
              ),
            )
          : RaetselFenster(key: ValueKey('raetsel-$r'), stand: _stand, raetsel: raetsel, onZu: zu, onGeloest: geloest),
    );
  }

  /// Der Gang läuft in der Spielwelt selbst. Wer entdeckt wird, darf es noch
  /// einmal versuchen, aber die Leute wissen es dann.
  void _schleiche(Raetsel r, VoidCallback geloest) {
    final plan = r.daten['gang'] as Json;
    _schliesse();
    // Wer die Karte nicht sieht, hört gleich alles.
    if (MediaQuery.accessibleNavigationOf(context)) {
      return _zeige((zeilen: [...r.text, ...Zeile.liste(plan['saetze'])], neu: const []), titel: r.titel, danach: geloest);
    }
    _zeige(
      (zeilen: r.text, neu: const []),
      titel: r.titel,
      danach: () {
        if (plan['ich'] case final ich?) _karte.versetze(Platz.aus(ich));
        final gang = SchleichPlan.fromJson(plan).baue(
          _karte,
          onEnde: (e) => _gangEnde = Timer(const Duration(milliseconds: 1600), () {
            _gangAus();
            if (e == SchleichEnde.gelungen) return geloest();
            if (e == SchleichEnde.entdeckt) _stand.entdeckt(r.id);
            _zeige((zeilen: Zeile.liste(r.daten[e.name]), neu: const []));
          }),
        );
        _karte.schleiche(gang);
        setState(() => _gang = gang);
      },
    );
  }

  void _gangAus() {
    _gangEnde?.cancel();
    _karte.schleiche(null);
    if (mounted) setState(() => _gang = null);
  }

  void _person(String p) {
    _spricht = p;
    void fenster() => _oeffne(
      klang: Kapitelszene.gespraech,
      () => GespraechsFenster(stand: _stand, person: p, sprecher: _sprecher(p)!, onZu: _zu, onThema: (t) => _zeige(_stand.frage(t)), onZeigen: () => _vorlegen(p), onVerhoer: (v) => _verhoer(v)),
    );
    if (_stand.gegruesst(p)) return fenster();
    _zeige(_stand.gruesse(p), danach: fenster);
  }

  /// Etwas aus dem Notizbuch wählen; danach geht es zurück ins vorige Fenster.
  void _waehleFakt(String frage, void Function(String fakt) dann) {
    final zurueck = _fenster!;
    final (klang, druck) = (_klang, _druck);
    void wieder() => _oeffne(zurueck, klang: klang, druck: druck);
    _oeffne(
      klang: klang,
      druck: druck,
      () => NotizbuchFenster(
        key: const ValueKey('vorlegen'),
        stand: _stand,
        frage: frage,
        onErtrag: (_) {},
        onZu: wieder,
        onWahl: (f) {
          wieder();
          dann(f);
        },
      ),
    );
  }

  void _vorlegen(String p) => _waehleFakt(L.of(context).ermittlung_vorlegen(_sprecher(p)!.name), (f) => _zeige(_stand.zeige(p, f)));

  void _verhoer(Verhoer v) {
    // Je weiter das Verhör und je dünner die Geduld, desto enger wird die Musik.
    double druck() {
      final st = _stand.verhoerStand(v);
      return (0.15 + 0.5 * st.runde / v.runden.length + 0.4 * (1 - st.geduld / v.geduld)).clamp(0, 1);
    }

    void fenster() => _oeffne(
      klang: Kapitelszene.verhoer,
      druck: druck(),
      () => VerhoerFenster(
        key: ValueKey('verhoer-${v.id}-${_stand.verhoerStand(v).runde}'),
        stand: _stand,
        verhoer: v,
        sprecher: _sprecher(v.person)!,
        onZu: () => _person(v.person),
        onNachhaken: (i) => _zeige(_stand.nachhaken(v, i)),
        onWidersprechen: (i) => _waehleFakt(v.runden[_stand.verhoerStand(v).runde].behauptungen[i].text, (f) {
          final e = _stand.widersprich(v, i, f);
          if (e.gebrochen) Kapitelton.treffer();
          if (!e.fertig) setState(() => _druck = druck());
          if (e.fertig) _person(v.person);
          _zeige(
            e.ertrag,
            danach: () {
              if (e.gebrochen && !e.fertig) _auftakt(v, fenster);
            },
          );
        }),
      ),
    );
    _auftakt(v, fenster);
  }

  void _auftakt(Verhoer v, VoidCallback fenster) => _zeige((zeilen: v.runden[_stand.verhoerStand(v).runde].auftakt, neu: const []), titel: v.titel, danach: fenster);

  void _notizbuch() => _oeffne(() => NotizbuchFenster(key: const ValueKey('notizbuch'), stand: _stand, onZu: _zu, onErtrag: _zeige));
  void _ziele() => _oeffne(() => ZieleFenster(stand: _stand, onZu: _zu));
  void _bericht() => _oeffne(() => BerichtFenster(stand: _stand, onZu: _zu, onRichtig: _zu));

  void _orte() => _oeffne(() {
    final hier = _karte.raumHier;
    final leute = <String, List<Sprecher>>{};
    final offen = <String>{};
    _stand.personen.forEach((p, o) {
      final r = _karte.raumVon(o);
      if (r == null) return;
      if (_sprecher(p) case final wer? when !_k.tot.contains(p)) (leute[r] ??= []).add(wer);
      if (_stand.hatNeues(p)) offen.add(r);
    });
    // Wer nicht auf die Karte tippen kann, erreicht hier alles; sonst führt ein
    // kurzer Weg zu allen, die man schon kennt.
    final alles = MediaQuery.accessibleNavigationOf(context);
    final wege = <String, List<({String name, VoidCallback los})>>{};
    void weg(Platz o, String name, VoidCallback los) {
      if (_karte.raumVon(o) case final r?) {
        (wege[r] ??= []).add((
          name: name,
          los: () {
            _schliesse();
            _karte.versetze(o);
            los();
          },
        ));
      }
    }

    _stand.personen.forEach((p, o) {
      if (_stand.gespraechMit(p) != null && (alles || _stand.gegruesst(p))) weg(o, _sprecher(p)?.name ?? p, () => _person(p));
    });
    for (final s in _stand.stellen) {
      if (_stand.offen(s)) if (_karte.raumVon(s.platz) case final r?) offen.add(r);
      if (alles || (_stand.weiss('stelle:${s.id}') && _stand.offen(s))) weg(s.platz, s.titel, () => _stelle(s));
    }
    return OrteFenster(
      onZu: _zu,
      onGeh: (r) {
        _karte.geheIn(r);
        _zu();
      },
      raeume: [
        // Der Raum, in dem man steht, kommt zuerst.
        for (final r in [..._daten.kanon.graph.raeume.values.where((r) => r.id == hier), ..._daten.kanon.graph.raeume.values.where((r) => r.id != hier)])
          if (_daten.kanon.graph.orte.values.any((o) => o.raum == r.id) && _karte.betretbar(r.id))
            (id: r.id, name: r.anzeigename, hier: r.id == hier, leute: leute[r.id] ?? const [], wege: wege[r.id] ?? const [], offen: offen.contains(r.id)),
      ],
    );
  });

  // --- Personen ----------------------------------------------------------------

  late final Map<String, Sprecher> _neue = {for (final n in _k.neue) n.id: (name: n.name, rolle: n.titel, look: LookDef.fromJson(n.look))};
  late final Sprecher _ich = () {
    final d = _daten.kanon.figur((_daten.kanon.figurenJson['detektiv'] as Map)['id'] as String)!;
    return (name: L.of(context).ermittlung_du, rolle: '', look: detektivLook(d, null));
  }();

  Sprecher? _sprecher(String wer) {
    if (_neue[wer] case final n?) return n;
    final s = _daten.szenario.suspectById[_daten.npcKennung[wer] ?? wer];
    return s == null ? null : (name: s.name.resolve(), rolle: s.role.resolve(), look: s.look);
  }

  // --- Bild --------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => KapitelMusik(akte: _k.akte, szene: _stand.weiss('m_vorspann') ? _klang : Kapitelszene.titel, druck: _druck, child: _bild(context));

  Widget _bild(BuildContext context) {
    final f = MFarben.von(context);
    final l = L.of(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final szene = _szene;
    final frei = _fenster == null && szene == null, ruhig = frei && _gang == null;
    final ziel = _stand.ziele.where((z) => !_stand.erreicht(z)).firstOrNull;
    return CallbackShortcuts(
      bindings: ruhig
          ? {const SingleActivator(LogicalKeyboardKey.keyN): _notizbuch, const SingleActivator(LogicalKeyboardKey.keyO): _orte, const SingleActivator(LogicalKeyboardKey.keyZ): _ziele}
          : const {},
      child: Stack(
        children: [
          Positioned.fill(
            child: GameView(
              session: _karte,
              fokus: _fokus,
              steuerung: frei,
              kameraPassend: true,
              sichtRand: SzenenRand(
                oben: rand.top + 72,
                unten: rand.bottom + (frei ? 40 : MediaQuery.sizeOf(context).height * (breit ? 0.1 : 0.45)),
                rechts: breit && _fenster != null && szene == null ? 560 : 0,
              ),
              umgebung: SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund),
            ),
          ),
          if (_stand.weiss('m_vorspann'))
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(MMass.s8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _KopfKnopf(icon: Icons.arrow_back_rounded, text: l.common_back, onTap: _gang == null ? _raus : _gangAus),
                      const SizedBox(width: MMass.s8),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: _gang != null || (ziel == null && !_stand.berichtOffen)
                              ? const SizedBox.shrink()
                              : ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 520),
                                  child: _stand.berichtOffen
                                      ? MKnopf(text: l.ermittlung_bericht_schreiben, icon: Icons.edit_note_rounded, onPressed: frei ? _bericht : null)
                                      : _ZielZettel(ziel!.text, onTap: frei ? _ziele : null),
                                ),
                        ),
                      ),
                      const SizedBox(width: MMass.s8),
                      _KopfKnopf(icon: Icons.menu_book_rounded, text: l.ermittlung_notizbuch, zahl: _stand.ungelesen, onTap: ruhig ? _notizbuch : null),
                      const SizedBox(width: MMass.s8),
                      _KopfKnopf(icon: Icons.map_outlined, text: l.ermittlung_wohin, onTap: ruhig ? _orte : null),
                    ],
                  ),
                ),
              ),
            ),
          if (_gang case final g? when frei) Positioned.fill(child: LauschTafel(g, nameVon: (id) => _sprecher(_daten.kanonKennung[id] ?? id)?.name ?? id)),
          if (!frei)
            const Positioned.fill(
              child: IgnorePointer(child: ColoredBox(color: Color(0x55000000))),
            ),
          if (_fenster case final w? when szene == null) Positioned.fill(child: w()),
          if (szene != null)
            Positioned.fill(
              child: Lesung(
                key: ValueKey('szene-$_szenenNr'),
                titel: szene.titel,
                zeilen: szene.zeilen,
                neu: szene.neu,
                stimme: _stimme,
                kopf: _stand.weiss('m_vorspann') ? null : StimmenZeile(kapitel: _k.id),
                sprecher: _sprecher,
                ich: _ich,
                onFertig: _szeneFertig,
              ),
            ),
        ],
      ),
    );
  }
}

/// Runder Knopf im Kopf der Spielwelt.
class _KopfKnopf extends StatelessWidget {
  const _KopfKnopf({required this.icon, required this.text, required this.onTap, this.zahl = 0});
  final IconData icon;
  final String text;
  final VoidCallback? onTap;
  final int zahl;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Badge(
      isLabelVisible: zahl > 0,
      label: Text('$zahl'),
      backgroundColor: f.akzent,
      textColor: f.akzentAuf,
      child: IconButton.filled(
        onPressed: onTap,
        tooltip: text,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          backgroundColor: f.flaeche.withValues(alpha: 0.92),
          foregroundColor: f.papier,
          disabledBackgroundColor: f.flaeche.withValues(alpha: 0.5),
          minimumSize: const Size(MMass.tippflaeche, MMass.tippflaeche),
          side: BorderSide(color: f.linieStark),
        ),
      ),
    );
  }
}

/// Das nächste Ziel, antippbar für Hilfen.
class _ZielZettel extends StatelessWidget {
  const _ZielZettel(this.text, {required this.onTap});
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Material(
      color: f.flaeche.withValues(alpha: 0.92),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MMass.r10),
        side: BorderSide(color: f.linieStark),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: MMass.s8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.flag_outlined, size: 20, color: f.akzentHell),
                const SizedBox(width: MMass.s8),
                Flexible(
                  child: Text(text, style: MSchrift.von(context).text.copyWith(fontSize: 15), maxLines: 3, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
