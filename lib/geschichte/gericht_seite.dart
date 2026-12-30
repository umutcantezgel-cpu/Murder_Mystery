import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals, setEquals;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/wartebild.dart';
import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../ermittlung/bausteine.dart';
import '../ermittlung/beweishand.dart';
import '../ermittlung/fenster.dart' show HilfeSatz;
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart';
import '../ermittlung/gemeinsam/zugfolge.dart';
import '../ermittlung/gespraech.dart' show Fragestreifen;
import '../ermittlung/kapitel.dart';
import '../ermittlung/zitat.dart';
import '../ermittlung/fundfoto.dart';
import '../geraet/stimmen_anzeige.dart' show StimmenZeile;
import '../geraet/stimmlager.dart';
import '../geraet/wach_bleiben.dart' show Wachhalter;
import '../klang/eigene_stimme.dart';
import '../klang/geschichte.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/gespraechsbuehne.dart' show Bauchbinde;
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'abzeichen.dart';
import 'gericht_bilder.dart';
import 'gericht_lage.dart';
import 'gericht_runde.dart';
import 'schattenriss.dart';
import 'verhandlung.dart';

/// „Vor Gericht“: Nach einer gelösten Akte hören zwölf Geschworene nur halbe Sätze. Wer sie ergänzt,
/// die richtigen Zeugen das Richtige fragt und am Ende den passenden Ton trifft, gibt ihnen Gesichter.
/// Schlägt die Runde dieses Geräts die Verhandlung auf, sitzen zwei bis vier zusammen auf der Bank.
class GerichtSeite extends StatefulWidget {
  const GerichtSeite({super.key, required this.akte});
  final String akte;

  @override
  State<GerichtSeite> createState() => _GerichtSeiteState();
}

class _GerichtSeiteState extends State<GerichtSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.gerichtId(widget.akte);

  @override
  Widget build(BuildContext context) => _Saal(key: ValueKey(lauf), akte: widget.akte, runde: runde);
}

class _Saal extends StatefulWidget {
  const _Saal({super.key, required this.akte, this.runde});
  final String akte;
  final Ermittlungsrunde? runde;

  @override
  State<_Saal> createState() => _SaalState();
}

class _SaalState extends State<_Saal> with Inhaltholer<_Saal> {
  late final MetaStore _meta = context.read<MetaStore>();
  Verhandlung? _v;
  late final LookDef _look = _runde?.ichLook ?? detektivAussehen(_meta);

  /// Was dieses Gerät schon gesehen hat.
  late Gerichtslage _lage;
  Prozess get _p => _lage.p;
  bool _zu = false;

  /// Wer zu Gast ist, kennt die Lösung vielleicht noch nicht.
  bool _verraet = false;

  /// Was gerade gesprochen wird und was danach geschieht.
  List<Zeile>? _lesung;
  VoidCallback? _danach;
  int _nr = 0;

  /// Der eben ergänzte Satz; er bleibt liegen, bis man weitergeht.
  ({HalberSatz satz, Ergaenzung mit})? _ergaenzt;

  /// Was die Anklage zum falschen Beweis sagt.
  String? _spott;

  /// Erst sehen, wer sich umgedreht hat, dann weiter.
  bool _halt = false, _vorbei = false;
  List<Stuhl> _neu = const [];
  Stuhl? _weg, _schau;

  // --- Zu mehreren ---------------------------------------------------------------

  late final Ermittlungsrunde? _runde = widget.runde;
  late final RundenKapitel? _lauf = _runde?.kapitel;
  String get _ich => _runde?.ich ?? 'ich';
  Zugfolge? _folge;

  /// Alle Züge der Liste, auch die, die man hier noch nicht gesehen hat; danach entscheidet das führende Gerät.
  late Gerichtslage _vorn;
  int _pos = 0, _vornPos = 0, _fassung = 0;

  /// Was man gerade hochhält oder worauf man zeigt.
  String? _zeige;
  ({Mitspieler von, Fakt fakt})? _blick;
  bool _rufen = false;

  /// Wer noch liest, hält die anderen eine Weile auf, aber nicht für immer.
  static const geduld = Duration(seconds: 25);
  Timer? _geduldUhr;
  bool _langGenug = false;

  ({String text, Mitspieler? von})? _zettel;
  Timer? _zettelZeit;

  // --- Stimmen -------------------------------------------------------------------

  /// Richter, Anklage, Zeugen und Erzähler liegen je Verhandlung in einem Band.
  late final String _band = 'gericht_${widget.akte}';
  Kapitelstimme? _stimme;
  bool _holt = false;

  Future<void> _holeStimme() async {
    if (_holt || (_stimme?.gibtEs ?? false)) return;
    _holt = true;
    final neu = await Kapitelstimme.laden(_band);
    _holt = false;
    if (!mounted || _stimme != null && !neu.gibtEs) return neu.dispose();
    final alt = _stimme;
    setState(() => _stimme = neu);
    alt?.dispose();
  }

  /// Die Anklage liest ihren halben Satz vor, sobald er auf dem Tisch liegt.
  void _liesHalb() {
    if (_v != null && !_beschaeftigt && _p.teil == Prozessteil.halbe) _stimme?.sprich('anklage', _p.satz.satz);
  }

  /// Der Saal rührt sich: Stühle rücken nacheinander, oder es wird geraunt.
  void _ruecke(int stuehle) {
    for (var i = 0; i < stuehle; i++) {
      Timer(Duration(milliseconds: 260 + 210 * i), () => mounted ? Klang.instanz.spiele('regung_stuhl', laut: 0.55) : null);
    }
  }

  @override
  void initState() {
    super.initState();
    if (_runde != null) Wachhalter.instanz.an();
    Stimmlager.instanz
      ..vorbereiten(_band)
      ..addListener(_holeStimme);
    hole(_lade);
  }

  @override
  void dispose() {
    _geduldUhr?.cancel();
    _zettelZeit?.cancel();
    Stimmlager.instanz.removeListener(_holeStimme);
    _stimme?.dispose();
    if (_runde case final r?) {
      Wachhalter.instanz.aus();
      r.removeListener(_rundeNeu);
      if (_folge case final z?) {
        r.verlasseSaal(z);
        z.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _lade() async {
    final ladung = (await Verhandlung.vorladungen()).where((x) => x.akte == widget.akte).firstOrNull;
    final geloest = ladung != null && _meta.ermittlungFertig(ladung.nach) != null;
    final v = ladung != null && (geloest || _runde != null) ? await Verhandlung.laden(_meta, widget.akte, mitgenommen: _lauf?.mitgenommen) : null;
    if (v != null) await _holeStimme();
    if (!mounted) return;
    setState(() {
      _zu = v == null;
      _verraet = v != null && !geloest;
      _v = v;
    });
    if (v != null && geloest) _eroeffne(_meta.prozess(widget.akte));
  }

  void _eroeffne(Map<String, Object?>? stand) {
    _verraet = _vorbei = false;
    _neu = const [];
    _weg = _schau = null;
    if (_runde != null) {
      _setzDich();
    } else {
      _lage = Gerichtslage(_v!, lauf: '', sitze: const ['ich'], stand: stand);
    }
    if (!_p.frisch) return _geheWeiter();
    _lies([...?_v!.szenen['auftakt'], ...?_v!.szenen['regeln'], if (_runde != null) Zeile(L.of(context).gericht_verteilt)], _geheWeiter);
  }

  /// Setzt sich zu den anderen. Was dieses Gerät von diesem Durchgang schon kennt, ist gleich geschehen.
  void _setzDich() {
    final r = _runde!, k = _lauf!;
    final alt = _meta.ermittlungsStand(rundenPlatz(k.id));
    _lage = Gerichtslage(_v!, lauf: k.lauf);
    _vorn = Gerichtslage(_v!, lauf: k.lauf);
    final z = _folge = r.verhandle(
      darf: (z) {
        _holeVorn();
        return _vorn.darf(z);
      },
      bisher: (alt?['runde'] as Map?)?['lauf'] == k.lauf ? Zugfolge.ausJson(alt!['zuege']) : const [],
    );
    z.zuege.forEach(_lage.wende);
    _pos = z.laenge;
    z.addListener(_zuegeNeu);
    r
      ..addListener(_rundeNeu)
      ..beiKommen = ((m) => _melde(L.of(context).gemeinsam_da(m.name), m))
      ..beiGehen = ((m) => _melde(L.of(context).gemeinsam_gegangen(m.name), m))
      ..beiZuruf = ((m, z) => _melde('${m.name}: ${zurufText(L.of(context), z)}', m));
    _platziere();
  }

  void _holeVorn() {
    if (_fassung != _folge!.fassung) {
      _vorn = Gerichtslage(_v!, lauf: _lauf!.lauf);
      _vornPos = 0;
    }
    _folge!.zuege.skip(_vornPos).forEach(_vorn.wende);
    _vornPos = _folge!.laenge;
  }

  List<Mitspieler> get _andere => [for (final m in _runde?.imKapitel ?? const <Mitspieler>[]) if (_lage.sitze.contains(m.id)) m];

  /// Wer die Liste führt, gibt allen einen Platz auf der Bank und verteilt neu, wenn jemand kommt oder geht.
  void _platziere() {
    final z = _folge!;
    if (!z.leitet() || _vorbei) return;
    _holeVorn();
    if (_vorn.p.teil == Prozessteil.urteil) return;
    final wer = [_ich, for (final m in _runde!.imKapitel) m.id]..sort();
    if (!listEquals(wer, _vorn.sitze)) z.ziehe(['sitz', ...wer]);
  }

  void _rundeNeu() {
    if (!mounted) return;
    _platziere();
    if (_blick case final b? when b.von.karte?.fakt != b.fakt.id) _blick = null;
    _zeichne();
  }

  void _zuegeNeu() {
    if (!mounted) return;
    final z = _folge!, neuGemischt = _fassung != z.fassung;
    _holeVorn();
    _meta.merkeErmittlung(rundenPlatz(_lauf!.id), {'runde': {'lauf': _lauf.lauf}, 'zuege': z.alsJson()});
    if (neuGemischt) {
      // Eine andere Liste gilt: noch einmal still von vorn.
      _fassung = z.fassung;
      _lage = Gerichtslage(_v!, lauf: _lauf.lauf);
      z.zuege.forEach(_lage.wende);
      _pos = z.laenge;
      if (!_vorbei) {
        _lesung = _danach = null;
        return _geheWeiter();
      }
    }
    if (!_beschaeftigt) _holeNach();
    _zeichne();
  }

  bool get _beschaeftigt => _lesung != null || _ergaenzt != null || _halt || _vorbei;

  /// Spielt nach, was die anderen inzwischen getan haben. Fehlt viel, sieht man nur den letzten Zug.
  /// `true`, wenn dabei etwas zu lesen oder anzusehen ist.
  bool _holeNach() {
    final z = _folge;
    if (z == null) return false;
    bool leise(Zug x) => x.was.first == 'sitz' || x.was.first == 'hilfe';
    while (_pos < z.laenge) {
      final x = z.zuege[_pos++];
      if (leise(x) || z.zuege.skip(_pos).any((y) => !leise(y))) {
        _lage.wende(x);
        continue;
      }
      _spiele(x);
      if (_beschaeftigt) return true;
    }
    return false;
  }

  /// Wer noch liest, während man selbst schon fertig ist.
  List<Mitspieler> get _leser => _langGenug ? const [] : [for (final m in _andere) if (m.tut == 'liest') m];
  bool get _frei => _folge == null || (_pos == _folge!.laenge && !_folge!.wartet && _leser.isEmpty);

  void _zeichne([VoidCallback? was]) {
    setState(was ?? () {});
    final r = _runde;
    if (r == null || _folge == null) return;
    final liest = _beschaeftigt;
    if (liest || _leser.isEmpty) {
      _geduldUhr?.cancel();
      _geduldUhr = null;
      if (liest) _langGenug = false;
    } else {
      _geduldUhr ??= Timer(geduld, () => setState(() => _langGenug = true));
    }
    if (liest) _zeige = null;
    r.tut(liest ? 'liest' : 'gericht');
  }

  void _melde(String text, Mitspieler? von) {
    if (!mounted) return;
    setState(() => _zettel = (text: text, von: von));
    _zettelZeit?.cancel();
    _zettelZeit = Timer(Duration(milliseconds: 3000 + text.length * 45), () => setState(() => _zettel = null));
  }

  /// Hält eine Karte hoch oder zeigt auf eine Antwort; noch einmal nimmt es zurück.
  void _halte(String? id) {
    _zeige = id;
    _runde?.halte(id);
    setState(() {});
  }

  /// Wer auf die Antwort [id] zeigt, man selbst eingeschlossen.
  List<Mitspieler> _zeigen(String id) => [
        for (final m in _andere)
          if (m.karte?.fakt == id) m,
        if (_zeige == id) _selbst,
      ];
  late final Mitspieler _selbst = Mitspieler(_ich)
    ..name = L.of(context).gemeinsam_du
    ..look = _runde!.ichLook
    ..farbe = _runde.farbe;

  /// Eine Antwort angetippt: Wer dran ist, nimmt sie; die anderen zeigen nur darauf.
  void _waehle(String id, List<Object?> zug) {
    if (_runde == null || (_lage.dran == _ich && _frei)) return _tu(zug);
    Haptics.selection();
    _halte(_zeige == id ? null : id);
  }

  // --- Ablauf --------------------------------------------------------------------

  /// Ein eigener Zug. Zu mehreren gilt er erst, wenn er in der gemeinsamen Liste steht.
  void _tu(List<Object?> was) {
    if (_folge case final z?) {
      if (_frei) z.ziehe(was);
    } else {
      _spiele((von: _ich, was: was));
    }
  }

  void _lies(List<Zeile> zeilen, VoidCallback danach) {
    if (zeilen.isEmpty) return danach();
    _zeichne(() {
      _nr++;
      _lesung = zeilen;
      _danach = danach;
    });
  }

  void _gelesen() {
    final danach = _danach;
    _zeichne(() => _lesung = _danach = null);
    danach?.call();
  }

  /// Nichts mehr zu lesen: Vielleicht haben die anderen schon weitergespielt.
  void _ruhig() {
    if (_holeNach()) return;
    _zeichne();
  }

  /// Schlägt auf, was als Nächstes dran ist.
  void _geheWeiter() {
    _zeichne(() {
      _ergaenzt = null;
      _spott = null;
      _halt = false;
    });
    if (_holeNach()) return;
    switch (_p.teil) {
      case Prozessteil.halbe:
        _lies(_p.satz.auftakt, () {
          _ruhig();
          _liesHalb();
        });
      case Prozessteil.zeugen:
        if (_p.gerufen.isEmpty && _lage.aufgerufen == null) _lies(_v!.szenen['zeugen']!, _ruhig);
      case Prozessteil.schluss:
        if (_p.gesagt.isEmpty) _lies(_v!.szenen['schluss']!, _ruhig);
      case Prozessteil.urteil:
        Klang.instanz.einmal('szene_saalredet', laut: 0.6);
        _lies([...?_v!.szenen['letztes'], ..._p.urteil.zeilen], _urteile);
    }
  }

  void _merke() {
    if (_runde == null) _meta.merkeProzess(widget.akte, _p.stand);
  }

  void _urteile() {
    final n = _p.gewonnen.length;
    // Wer nebenbei allein verhandelt, macht dort weiter, wo er war.
    _meta.merkeProzess(widget.akte, _runde == null ? null : _meta.prozess(widget.akte), stuehle: n);
    if (_runde != null) _meta.merkeErmittlung(rundenPlatz(_lauf!.id), null);
    if (n == _v!.stuehle.length) _meta.setzeGeschichte(Abzeichen.gericht.tat);
    Kapitelton.sterne(n == _v!.stuehle.length ? 3 : (n * 3 >= _v!.stuehle.length * 2 ? 2 : 1));
    _zeichne(() {
      _vorbei = true;
      _neu = const [];
      _weg = null;
    });
  }

  /// Führt einen Zug vor, den eigenen wie den der anderen.
  void _spiele(Zug z) {
    if (!_lage.darf(z)) return;
    final l = L.of(context), v = _v!, wer = z.von == _ich ? 'ich' : 'mit:${z.von}';
    final von = z.von == _ich ? null : _runde?.wer(z.von);
    switch (z.was) {
      case ['lege', final String fakt]:
        final satz = _p.satz, r = _lage.wende(z)!;
        if (von != null) _melde(l.gericht_legt(von.name, v.mappe.firstWhere((f) => f.id == fakt).titel), von);
        _merke();
        _stimme?.stopp();
        if (r.antwort case final a?) {
          a.stark ? Kapitelton.haelfte() : Kapitelton.treffer();
          if (von == null) unawaited(_stimme?.sprich('ich', Eigenrufe.zieh(l.rufe_gericht)));
          _ruecke(r.neu.length);
          return _zeichne(() {
            _ergaenzt = (satz: satz, mit: a);
            _spott = null;
            _zeigeStuehle(r.neu, null);
          });
        }
        Kapitelton.daneben();
        Klang.instanz.einmal('szene_saalredet', laut: 0.45);
        if (r.vorbei) return _lies([Zeile(satz.falsch, wer: 'anklage'), Zeile(l.gericht_weitergeht)], _geheWeiter);
        _zeichne(() => _spott = satz.falsch);
        final ruf = Eigenrufe.zieh(l.rufe_gericht);
        unawaited(_stimme?.sprichAlle([if (von == null && _stimme!.hat('ich', ruf)) ('ich', ruf), ('anklage', satz.falsch)]));
      case ['hilfe']:
        _lage.wende(z);
        _merke();
        _zeichne();
      case ['rufe', final String person]:
        final x = v.zeugen.firstWhere((x) => x.person == person);
        if (von != null) _melde(l.gericht_ruft(von.name, x.name), von);
        // Kommt niemand, ist der Aufruf trotzdem verbraucht.
        x.fragen.isEmpty ? _lies(x.auftakt, () => _bewege(z)) : _lies(x.auftakt, () => _stehtAuf(z));
      case ['frage', final String frage]:
        final f = _lage.aufgerufen!.fragen.firstWhere((f) => f.id == frage);
        _lies([Zeile(f.text, wer: wer), ...f.zeilen], () => _bewege(z));
      case ['sage', final int i]:
        _lies([Zeile(v.saetze[i].text, wer: wer), ...v.saetze[i].zeilen], () => _bewege(z));
    }
  }

  void _stehtAuf(Zug z) {
    _lage.wende(z);
    _ruhig();
  }

  void _zeigeStuehle(List<Stuhl> neu, Stuhl? weg) {
    _neu = neu;
    _weg = weg;
    _schau = null;
  }

  /// Nach einer Frage oder einem Satz: Wer sich bewegt hat, dreht sich vor aller Augen um.
  void _bewege(Zug z) {
    final teil = _p.teil, r = _lage.wende(z)!;
    _merke();
    if (r.neu.isNotEmpty) Kapitelton.treffer();
    if (r.weg != null) Kapitelton.daneben();
    _ruecke(r.neu.length + (r.weg == null ? 0 : 1));
    _zeichne(() {
      _zeigeStuehle(r.neu, r.weg);
      _halt = _p.teil != teil;
    });
    if (!_halt) _ruhig();
  }

  void _raus() {
    if (_runde != null) return context.go(Routes.gemeinsam);
    context.canPop() ? context.pop() : context.go(Routes.geschichteTeil(widget.akte));
  }

  /// Noch einmal: allein sofort, zu mehreren schlägt der Gastgeber neu auf.
  void _nochmal() {
    final r = _runde;
    if (r == null) return _eroeffne(null);
    r.beginne(RundenKapitel(id: _lauf!.id, lauf: Ermittlungsrunde.neuerLauf(), mitgenommen: _lauf.mitgenommen, merker: _lauf.merker));
  }

  Sprecher? _sprecher(String wer) {
    if (!wer.startsWith('mit:')) return _v!.leute[wer];
    final m = _runde?.wer(wer.substring(4));
    return m == null ? null : (name: m.name, rolle: '', look: m.look);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final v = _v;
    if (v == null) {
      return Scaffold(body: MRahmen(titel: l.gericht_titel, untertitel: _zu ? l.gericht_zu : gescheitert ? l.warte_fehler : l.abend_laedt, aktionen: [if (gescheitert) MKnopf(text: l.abend_nochmal, onPressed: nochmalHolen), MKnopf(text: _runde == null ? l.gericht_zurueck : l.gericht_zur_runde, onPressed: _raus)], child: const SizedBox.shrink()));
    }
    if (_verraet) {
      return Scaffold(
        body: MRahmen(
          titel: v.titel,
          untertitel: l.gericht_verraet,
          aktionen: [
            MKnopf(key: const ValueKey('gericht-trotzdem'), text: l.gericht_trotzdem, art: MKnopfArt.zweit, onPressed: () => _eroeffne(null)),
            MKnopf(text: l.gericht_draussen, onPressed: _raus),
          ],
          child: const SizedBox.shrink(),
        ),
      );
    }
    return KapitelMusik(
      akte: v.akte,
      szene: _vorbei || _p.frisch && _lesung != null ? Kapitelszene.titel : Kapitelszene.verhoer,
      saal: v.saal,
      druck: _druck,
      child: Material(
        color: const Color(0xFF14100D),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Mit jedem überzeugten Stuhl rückt das Licht ein Stück weiter.
            RepaintBoundary(
              child: TweenAnimationBuilder(
                tween: Tween<double>(end: _p.gewonnen.length.toDouble()),
                duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 1600),
                curve: Curves.easeInOutCubic,
                builder: (_, stand, _) => CustomPaint(painter: Gerichtssaal(art: Saalart.values.byName(v.saal), stand: stand)),
              ),
            ),
            // Während jemand spricht, wartet der Saal, wie er ist.
            Offstage(
              offstage: _lesung != null,
              child: ExcludeFocus(excluding: _lesung != null, child: MFokusFang(onZurueck: _raus, child: _saal(context, v))),
            ),
            if (_lesung case final zeilen?)
              Lesung(
                key: ValueKey(_nr),
                marke: v.titel,
                zeilen: zeilen,
                stimme: _stimme,
                kopf: _p.frisch ? StimmenZeile(kapitel: _band) : null,
                sprecher: _sprecher,
                ich: (name: l.ermittlung_du, rolle: '', look: _look),
                onFertig: _gelesen,
              ),
            if (_runde case final runde?) ..._darueber(context, runde),
          ],
        ),
      ),
    );
  }

  /// Was zu mehreren über allem liegt: eine hochgehaltene Karte, Zurufe, wer kommt, geht oder anklopft.
  List<Widget> _darueber(BuildContext context, Ermittlungsrunde r) {
    final l = L.of(context);
    final breit = MRahmen.doppelseite(context);
    final gast = r.gastgeber ? r.gruppe.klopfendeJetzt.firstOrNull : null;
    return [
      if (_blick case final b?)
        Kartenblick(
          name: b.von.name,
          fakt: b.fakt,
          onZu: () => setState(() => _blick = null),
          onNicken: (ja) {
            r.nicke(b.fakt.id, ja: ja);
            setState(() => _blick = null);
          },
        ),
      if (_rufen)
        ErmittlungsFenster(
          titel: l.gemeinsam_rufen,
          onZu: () => setState(() => _rufen = false),
          kinder: [
            Wrap(
              spacing: MMass.s8,
              runSpacing: MMass.s8,
              children: [
                for (final z in const [Zuruf.gefunden, Zuruf.warte, Zuruf.schau, Zuruf.gut])
                  Wortkarte(zurufText(l, z), onTap: () {
                    r.rufe(z);
                    setState(() => _rufen = false);
                  }),
              ],
            ),
          ],
        ),
      if (gast != null || _zettel != null || !r.verbunden)
        Positioned(
          left: breit ? 28 : MMass.s12,
          right: breit ? null : 64,
          top: MediaQuery.paddingOf(context).top + MMass.s12,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: MMass.s8,
              children: [
                if (gast != null) KlopfZettel(runde: r, gast: gast),
                if (!r.verbunden) RundenZettel(text: l.gemeinsam_getrennt, icon: Icons.cloud_off_rounded),
                if (_zettel case final z?) IgnorePointer(child: RundenZettel(key: ValueKey(z), text: z.text, look: z.von?.look, farbe: z.von?.farbe ?? 0)),
              ],
            ),
          ),
        ),
    ];
  }

  Widget _saal(BuildContext context, Verhandlung v) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final platz = MediaQuery.sizeOf(context).height >= 640 && MediaQuery.textScalerOf(context).scale(10) <= 13 && !MediaQuery.accessibleNavigationOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final seite = breit ? 56.0 : MMass.s16;
        final weite = math.min(box.maxWidth - 2 * seite, platz && breit ? (box.maxHeight * 1.5).clamp(900.0, 1240.0) : 1240.0);
        final kopf = Padding(
          padding: EdgeInsets.fromLTRB(seite, rand.top + (breit ? 18 : 6), breit ? 16 : 6, breit ? 12 : 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: () {
                        final titel = Text(v.titel, maxLines: platz ? 1 : 3, overflow: TextOverflow.ellipsis, style: s.titel.copyWith(fontSize: breit ? 38 : 23, height: 1.1));
                        return platz ? FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: titel) : titel;
                      }(),
                    ),
                    Text('${_punkt(l)}${l.gericht_stuehle(_p.gewonnen.length)}', style: s.marke.copyWith(fontSize: breit ? 17 : 14.5)),
                  ],
                ),
              ),
              if (_runde != null)
                IconButton(
                  key: const ValueKey('gericht-rufen'),
                  onPressed: () => setState(() => _rufen = true),
                  icon: const Icon(Icons.campaign_rounded, size: 26),
                  tooltip: l.gemeinsam_rufen,
                  style: IconButton.styleFrom(foregroundColor: MFarben.von(context).papier, backgroundColor: MFarben.von(context).grund.withValues(alpha: 0.6), minimumSize: const Size.square(MMass.tippflaeche)),
                ),
              ZuKnopf(onZu: _raus),
            ],
          ),
        );
        final bank = Center(
          child: Geschworenenbank(
            stuehle: v.stuehle,
            gewonnen: _p.gewonnen,
            gewaehlt: _schau?.id,
            breite: weite,
            spalten: breit ? 12 : 6,
            onTap: (x) {
              Haptics.selection();
              setState(() => _schau = _schau?.id == x.id ? null : x);
            },
          ),
        );
        final zeile = Padding(
          padding: EdgeInsets.fromLTRB(seite, 8, seite, breit ? 12 : 8),
          child: Semantics(liveRegion: true, child: _stuhlzeile(context, breit)),
        );
        if (!platz) return RollFlaeche(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [kopf, bank, zeile, _inhalt(context, v, breit: breit, platz: false, seite: seite), SizedBox(height: rand.bottom + MMass.s24)]));
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [kopf, bank, zeile, Expanded(child: _inhalt(context, v, breit: breit, platz: true, seite: seite))]);
      },
    );
  }

  String _punkt(L l) {
    if (_p.teil != Prozessteil.halbe && _ergaenzt == null) return '';
    return '${l.gericht_punkt(math.min(_p.runde + (_ergaenzt == null ? 1 : 0), _v!.halbe.length), _v!.halbe.length)} · ';
  }

  /// Je näher das Urteil rückt und je mehr Stühle noch leer sind, desto enger wird die Musik.
  double get _druck {
    final leer = 1 - _p.gewonnen.length / _v!.stuehle.length;
    final weit = switch (_p.teil) { Prozessteil.halbe => 0.5 * _p.runde / _v!.halbe.length, Prozessteil.zeugen => 0.6, Prozessteil.schluss => 0.85, Prozessteil.urteil => 1.0 };
    return (0.12 + weit * (0.35 + 0.6 * leer)).clamp(0.0, 1.0);
  }

  /// Unter der Bank steht, wer sich gerade bewegt hat oder wen man angetippt hat.
  Widget _stuhlzeile(BuildContext context, bool breit) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final stil = s.text.copyWith(fontSize: breit ? 19 : 16, height: 1.25);
    final wer = _schau;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: breit ? 28 : (MediaQuery.sizeOf(context).height < 760 ? 22 : 42)),
      child: Align(
        alignment: breit ? Alignment.center : Alignment.centerLeft,
        child: Text.rich(
          TextSpan(children: [
            if (wer != null) ...[
              TextSpan(text: '${wer.name}. ', style: TextStyle(color: f.akzentHell)),
              TextSpan(text: '${wer.text} '),
              TextSpan(text: traut(l, wer), style: TextStyle(color: f.papierLeise)),
            ] else ...[
              for (final n in _neu) TextSpan(text: '${l.gericht_gewonnen(n.name)} ', style: TextStyle(color: f.akzentHell)),
              if (_weg case final w?) TextSpan(text: l.gericht_verloren(w.name), style: TextStyle(color: f.papierLeise)),
            ],
          ]),
          // Im Saal wird es mit jedem Stuhl heller; der Satz muss trotzdem lesbar bleiben.
          style: stil.copyWith(shadows: const [Shadow(color: Color(0xE6000000), blurRadius: 3), Shadow(color: Color(0xCC000000), blurRadius: 12)]),
        ),
      ),
    );
  }

  /// Wer noch liest; `null`, wenn es weitergehen kann.
  String? _hoertZu(L l) => _leser.isEmpty ? null : l.gericht_hoert_zu(_leser.length, [for (final m in _leser) m.name].join(', '));

  /// Zu mehreren: wer dran ist.
  Widget? _reihe(L l, bool breit) {
    if (_runde == null || _lage.dran == null) return null;
    final ich = _lage.dran == _ich, wartet = _hoertZu(l);
    return Reihenzeile(leute: _andere, text: wartet ?? (ich ? l.gericht_du_dran : l.gericht_dran(_runde.nameVon(_lage.dran!))), hell: ich && wartet == null, breit: breit);
  }

  Widget _inhalt(BuildContext context, Verhandlung v, {required bool breit, required bool platz, required double seite}) {
    final l = L.of(context);
    final teil = _ergaenzt != null ? Prozessteil.halbe : _p.teil;
    if (_vorbei) return _Urteilsspruch(v: v, p: _p, beste: _meta.stuehle(v.akte) ?? 0, breit: breit, zurueck: _runde == null ? l.gericht_zurueck : l.gericht_zur_runde, onNochmal: _runde?.gastgeber ?? true ? _nochmal : null, onZurueck: _raus);
    if (_halt) return _rolle(platz, seite, breit, [Center(child: MKnopf(key: const ValueKey('gericht-weiter'), text: l.ermittlung_weiter, icon: Icons.chevron_right_rounded, onPressed: _geheWeiter))]);
    switch (teil) {
      case Prozessteil.halbe:
        return _Beweisfuehrung(
          key: ValueKey('punkt-${_ergaenzt?.satz.id ?? _p.satz.id}'),
          satz: _ergaenzt?.satz ?? _p.satz,
          mit: _ergaenzt?.mit,
          hand: _lage.handVon(_ich),
          mitbank: _runde == null
              ? null
              : Mitbank(
                  leute: _andere,
                  fakt: (id) => v.mappe.where((f) => f.id == id).firstOrNull,
                  eigene: _zeige,
                  breit: breit,
                  onSchau: (m, f) => setState(() => _blick = (von: m, fakt: f)),
                ),
          aufgabe: _runde == null ? l.gericht_aufgabe : l.gericht_aufgabe_runde,
          wartet: _hoertZu(l),
          onHoch: _runde == null ? null : _halte,
          anklage: v.leute['anklage'],
          stimme: _stimme,
          spott: _spott,
          hilfe: _p.hilfe,
          breit: breit,
          platz: platz,
          seite: seite,
          onLege: (f) => _tu(['lege', f]),
          onHilfe: () => _tu(const ['hilfe']),
          onWeiter: () => _lies(_ergaenzt!.mit.zeilen, _geheWeiter),
        );
      case Prozessteil.zeugen:
        if (_lage.aufgerufen case final z?) {
          return _Zeugenstand(z: z, wer: v.leute[z.person]!, breit: breit, platz: platz, seite: seite, reihe: _reihe(l, breit), zeigen: _zeigen, onFrage: (f) => _waehle('frage-${f.id}', ['frage', f.id]));
        }
        return _rolle(platz, seite, breit, [
          ?_reihe(l, breit),
          _aufgabe(context, _runde == null ? l.gericht_zeugen(v.aufrufe - _p.gerufen.length) : l.gericht_zeugen_runde(v.aufrufe - _p.gerufen.length), breit),
          _Zeugenliste(v: v, gerufen: _p.gerufen, breit: breit, zeigen: _zeigen, onRufe: (z) => _waehle('zeuge-${z.person}', ['rufe', z.person])),
        ]);
      case Prozessteil.schluss:
        return _rolle(platz, seite, breit, [
          ?_reihe(l, breit),
          _aufgabe(context, l.gericht_saetze(Verhandlung.schluss - _p.gesagt.length), breit),
          for (final i in _lage.satzfolge)
            if (!_p.gesagt.contains(i))
              Padding(
                padding: EdgeInsets.only(bottom: breit ? 12 : 9),
                child: Zeigende(
                  leute: _zeigen('schluss-$i'),
                  breit: breit,
                  child: Fragestreifen(key: ValueKey('schluss-$i'), text: zitat(l, v.saetze[i].text), gefragt: false, breit: breit, onSchau: (_) {}, onTap: () => _waehle('schluss-$i', ['sage', i])),
                ),
              ),
        ]);
      case Prozessteil.urteil:
        return const SizedBox.shrink();
    }
  }
}

Widget _rolle(bool platz, double seite, bool breit, List<Widget> kinder) {
  final inhalt = Padding(
    padding: EdgeInsets.fromLTRB(seite, breit ? 16 : 4, seite, MMass.s24),
    child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1000), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: kinder))),
  );
  return platz ? SafeArea(top: false, child: RollFlaeche(child: inhalt)) : inhalt;
}

Widget _aufgabe(BuildContext context, String text, bool breit) => Padding(
      padding: const EdgeInsets.only(bottom: MMass.s12),
      child: Text(text, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 26 : 20)),
    );

/// Halber Satz, Beweise in der Hand: ziehen oder antippen und vorlegen.
class _Beweisfuehrung extends StatefulWidget {
  const _Beweisfuehrung({
    super.key,
    required this.satz,
    this.mit,
    required this.hand,
    this.mitbank,
    required this.aufgabe,
    this.wartet,
    this.anklage,
    this.stimme,
    this.spott,
    required this.hilfe,
    required this.breit,
    required this.platz,
    required this.seite,
    this.onHoch,
    required this.onLege,
    required this.onHilfe,
    required this.onWeiter,
  });
  final HalberSatz satz;
  final Ergaenzung? mit;
  final List<Fakt> hand;

  /// Die anderen auf der Bank, wenn man nicht allein ist.
  final Widget? mitbank;
  final String aufgabe;

  /// Warum man noch nichts vorlegen kann.
  final String? wartet;
  final Sprecher? anklage;
  final Kapitelstimme? stimme;
  final String? spott;
  final bool hilfe, breit, platz;
  final double seite;

  /// Welche Karte man gewählt hat; die anderen sehen sie dann.
  final ValueChanged<String?>? onHoch;
  final ValueChanged<String> onLege;
  final VoidCallback onHilfe, onWeiter;

  @override
  State<_Beweisfuehrung> createState() => _BeweisfuehrungState();
}

class _BeweisfuehrungState extends State<_Beweisfuehrung> with SingleTickerProviderStateMixin {
  late var _hand = kartenstand(widget.hand);

  late final _flug = AnimationController(vsync: this)..addListener(_fliege);
  final _ort = ValueNotifier<({Offset mitte, double neigung, double groesse})>((mitte: Offset.zero, neigung: 0, groesse: 1));
  final _blatt = GlobalKey(), _knoepfe = GlobalKey();
  final _blick = ValueNotifier<Offset?>(null);
  String? _karte, _gezogen;
  bool _ueber = false, _gibt = false;
  Offset _griff = Offset.zero, _von = Offset.zero, _nach = Offset.zero;
  late var _start = _ort.value;

  @override
  void didUpdateWidget(_Beweisfuehrung alt) {
    super.didUpdateWidget(alt);
    if (!setEquals({for (final f in alt.hand) f.id}, {for (final f in widget.hand) f.id})) _hand = kartenstand(widget.hand);
    if (alt.spott != widget.spott || widget.mit != null || (_karte != null && _hand.fakt(_karte!) == null)) _karte = null;
    if (alt.mit == null && widget.mit != null) _zeigeKnoepfe();
  }

  @override
  void dispose() {
    _flug.dispose();
    _ort.dispose();
    _blick.dispose();
    super.dispose();
  }

  Offset _lokal(Offset global) => (context.findRenderObject()! as RenderBox).globalToLocal(global);

  void _hebe(String id, Offset finger, Offset mitte) {
    if (_gibt || widget.mit != null) return;
    _flug.stop();
    _von = _lokal(mitte);
    _griff = _von - _lokal(finger);
    _ort.value = (mitte: _von, neigung: 0, groesse: 1.05);
    Haptics.light();
    widget.onHoch?.call(id);
    setState(() => _gezogen = id);
  }

  void _ziehe(Offset finger, Offset delta) {
    if (_gezogen == null || _gibt || !mounted) return;
    final wo = _lokal(finger), groesse = (context.findRenderObject()! as RenderBox).size;
    _ort.value = (mitte: wo + _griff, neigung: (_ort.value.neigung * 0.8 + delta.dx * 0.012).clamp(-0.28, 0.28), groesse: 1.05);
    _blick.value = Offset(((wo.dx - groesse.width * 0.8) / 400).clamp(-1.1, 1.1), ((wo.dy - groesse.height * 0.4) / 300).clamp(-0.5, 1));
    final feld = _blatt.currentContext?.findRenderObject();
    bool unter(Offset p) => feld is RenderBox && (Offset.zero & feld.size).inflate(8).contains(feld.globalToLocal(p));
    final ueber = unter(finger) || unter(finger + const Offset(0, -46));
    if (ueber == _ueber) return;
    if (ueber) Haptics.selection();
    setState(() => _ueber = ueber);
  }

  void _lass(Velocity v) {
    if (_gezogen == null || _gibt || !mounted) return;
    _blick.value = null;
    _ueber && widget.wartet == null ? _knalle() : _fliegeNach(_von, 260);
  }

  void _knalle() {
    final feld = _blatt.currentContext!.findRenderObject()! as RenderBox;
    _gibt = true;
    Klang.instanz.spiele('karte');
    _fliegeNach(_lokal(feld.localToGlobal(feld.size.bottomCenter(const Offset(0, -30)))), 190);
  }

  void _fliegeNach(Offset nach, int ms) {
    _nach = nach;
    _start = _ort.value;
    _flug
      ..duration = MBewegung.ruhig(context) ? Duration.zero : Duration(milliseconds: ms)
      ..forward(from: 0).whenComplete(_gelandet);
  }

  void _fliege() {
    final t = (_gibt ? Curves.easeInCubic : Curves.easeOutCubic).transform(_flug.value);
    _ort.value = (mitte: Offset.lerp(_start.mitte, _nach, t)!, neigung: _start.neigung * (1 - t), groesse: _start.groesse + ((_gibt ? 0.72 : 1) - _start.groesse) * t);
  }

  void _gelandet() {
    if (!mounted) return;
    final id = _gezogen, gibt = _gibt;
    setState(() {
      _gibt = _ueber = false;
      _gezogen = null;
    });
    if (!gibt) widget.onHoch?.call(_karte);
    if (!gibt || id == null) return;
    Haptics.medium();
    widget.onLege(id);
  }

  void _nimm(String id) {
    if (widget.mit != null) return;
    Klang.instanz.spiele('karte', laut: 0.4);
    setState(() => _karte = _karte == id ? null : id);
    widget.onHoch?.call(_karte);
    _zeigeKnoepfe();
  }

  /// Auf kleinen Bildschirmen liegen die Knöpfe sonst unter dem Rand.
  void _zeigeKnoepfe() {
    if (!widget.platz) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ort = _knoepfe.currentContext;
      if (ort == null || !ort.mounted) return;
      Scrollable.ensureVisible(ort, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd, duration: MBewegung.schnell(ort), curve: Curves.easeOut);
    });
  }

  void _spiele(String id) {
    if (_gibt) return;
    if (!widget.platz) return widget.onLege(id);
    final groesse = (context.findRenderObject()! as RenderBox).size;
    _ort.value = (mitte: Offset(groesse.width / 2, groesse.height - 40), neigung: 0, groesse: 1);
    setState(() {
      _gezogen = id;
      _ueber = true;
    });
    _knalle();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = widget.breit, mit = widget.mit, seite = widget.seite;
    final karte = _karte == null ? null : _hand.fakt(_karte!);
    final blatt = Padding(
      padding: EdgeInsets.fromLTRB(seite, 8, seite, 0),
      child: Schnittblatt(key: _blatt, satz: widget.satz.satz, rand: widget.satz.rand, rest: mit?.rest, wartet: _gezogen != null, getroffen: _ueber, breit: breit),
    );
    final spott = widget.spott;
    final unter = Padding(
      padding: EdgeInsets.fromLTRB(seite, MMass.s12, seite, MMass.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mit == null) ...[
            AnimatedSwitcher(
              duration: MBewegung.schnell(context),
              layoutBuilder: mBlendstapel,
              child: SizedBox(
                key: ValueKey('${karte?.id}|$spott'),
                width: double.infinity,
                child: karte == null && spott != null
                    ? Semantics(
                        liveRegion: true,
                        child: Text.rich(
                          TextSpan(children: [TextSpan(text: '${widget.anklage?.name ?? ''}: ', style: TextStyle(color: f.akzentHell)), TextSpan(text: zitat(l, spott))]),
                          style: s.erzaehler.copyWith(fontSize: breit ? 21 : 17.5, height: 1.25),
                        ),
                      )
                    : Text(
                        karte == null ? widget.aufgabe : (karte.text.isEmpty ? karte.titel : karte.text),
                        maxLines: widget.platz ? (breit ? 4 : 3) : null,
                        overflow: widget.platz ? TextOverflow.ellipsis : null,
                        style: s.text.copyWith(fontSize: breit ? 19 : 16, height: 1.28, color: karte == null ? f.papierLeise : f.papier),
                      ),
              ),
            ),
            if (widget.hilfe) HilfeSatz(widget.satz.hilfe),
            if (widget.wartet case final w?)
              Padding(
                padding: const EdgeInsets.only(top: MMass.s8),
                child: Semantics(
                  liveRegion: true,
                  child: Row(children: [Icon(Icons.hearing_rounded, size: 20, color: f.akzentHell), const SizedBox(width: 8), Expanded(child: Text(w, style: s.text.copyWith(fontSize: breit ? 18 : 15.5, color: f.akzentHell)))]),
                ),
              ),
            const SizedBox(height: MMass.s8),
          ],
          Wrap(
            key: _knoepfe,
            spacing: MMass.s8,
            runSpacing: MMass.s8,
            children: [
              if (mit != null)
                MKnopf(key: const ValueKey('gericht-weiter'), text: l.ermittlung_weiter, icon: Icons.chevron_right_rounded, onPressed: widget.onWeiter)
              else ...[
                if (karte != null) MKnopf(key: const ValueKey('gericht-vorlegen'), text: l.gericht_vorlegen, onPressed: widget.wartet != null ? null : () => _spiele(karte.id)),
                if (!widget.hilfe) MKnopf(key: const ValueKey('gericht-hilfe'), text: l.ermittlung_hilfe, art: MKnopfArt.leise, onPressed: widget.onHilfe),
              ],
            ],
          ),
        ],
      ),
    );
    if (!widget.platz) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          blatt,
          unter,
          if (widget.mitbank case final b?) Padding(padding: EdgeInsets.symmetric(horizontal: seite, vertical: MMass.s8), child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: b)),
          if (mit == null)
            for (final k in _hand.notizbuch.reversed)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: seite),
                child: WahlZeile(k.titel, key: ValueKey('karte-${k.id}'), icon: faktZeichen(k.art), unter: k.text.isEmpty ? null : k.text, gewaehlt: _karte == k.id, onTap: () => _nimm(k.id)),
              ),
        ],
      );
    }
    final rand = MediaQuery.paddingOf(context);
    final mass = breit ? 1.02 : 0.9;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth, h = box.maxHeight;
        final hand = (breit ? 168.0 : (h * (h < 480 && widget.mitbank != null ? 0.22 : 0.27)).clamp(88.0, 142.0)) + rand.bottom;
        final figur = breit ? math.min(h * 0.86, w * 0.36) : math.min(h * 0.42, w * 0.56);
        final look = widget.anklage?.look;
        return Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            if (look != null)
              Positioned(
                right: breit ? w * 0.05 : -figur * 0.08,
                bottom: breit ? hand * 0.5 : hand * 0.72,
                width: figur,
                height: figur,
                child: ExcludeSemantics(
                  child: ListenableBuilder(
                    listenable: Listenable.merge([widget.stimme]),
                    builder: (_, _) => LebendesPortrait(look: look, size: figur, stimmung: mit != null ? PortraitStimmung.erschrocken : (spott != null ? PortraitStimmung.freundlich : PortraitStimmung.ruhig), spricht: widget.stimme?.spricht ?? false, schaut: _blick, kante: sprecherFarbe(look), accent: sprecherFarbe(look)),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              top: 0,
              width: breit ? w * 0.62 : w,
              bottom: hand + 4 + (widget.mitbank == null || breit ? 0 : 54),
              child: RollFlaeche(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [blatt, unter])),
            ),
            // Auf breiten Seiten ist zwischen dem Blatt und der Anklage Platz.
            if (widget.mitbank case final b?) breit ? Positioned(left: w * 0.62, top: 8, bottom: hand + 8, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.topLeft, child: b)) : Positioned(left: seite, bottom: hand + 4, child: b),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: hand,
              child: AnimatedOpacity(
                duration: MBewegung.schnell(context),
                opacity: mit != null ? 0.35 : (_gezogen == null ? 1 : 0.55),
                child: Beweishand(stand: _hand, sprecher: (_) => null, mass: mass, gewaehlt: _karte, gezogen: _gezogen, onTippen: _nimm, onHeben: _hebe, onZiehen: _ziehe, onLassen: _lass),
              ),
            ),
            if (_gezogen case final id? when _hand.fakt(id) != null)
              IgnorePointer(
                child: ValueListenableBuilder(
                  valueListenable: _ort,
                  child: Handkarte(_hand.fakt(id)!, stand: _hand, herkunft: const {}, sprecher: (_) => null, mass: mass, hell: true),
                  builder: (context, o, kind) => Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: o.mitte.dx - 78 * mass,
                        top: o.mitte.dy - Handkarte.hoehe(_hand.fakt(id)!, const {}, mass) / 2,
                        child: Transform.rotate(angle: o.neigung, child: Transform.scale(scale: o.groesse, child: kind)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Wen man aufrufen kann: Gesichter, wie sie auf den Bänken sitzen.
class _Zeugenliste extends StatelessWidget {
  const _Zeugenliste({required this.v, required this.gerufen, required this.breit, required this.zeigen, required this.onRufe});
  final Verhandlung v;
  final List<String> gerufen;
  final bool breit;
  final List<Mitspieler> Function(String antwort) zeigen;
  final ValueChanged<Zeuge> onRufe;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    return LayoutBuilder(
      builder: (context, box) {
        final spalten = MediaQuery.textScalerOf(context).scale(10) > 15 ? 2 : 3;
        final luecke = breit ? 12.0 : 5.0;
        final b = (box.maxWidth - (spalten - 1) * luecke) / spalten, bild = math.min(b, breit ? 170.0 : 104.0);
        return Wrap(
          spacing: luecke,
          runSpacing: breit ? 18 : 12,
          children: [
            for (final z in v.zeugen)
              () {
                final war = gerufen.contains(z.person);
                return Semantics(
                  button: !war,
                  enabled: !war,
                  label: '${z.name}. ${z.rolle}',
                  excludeSemantics: true,
                  onTap: war ? null : () => onRufe(z),
                  child: Opacity(
                    opacity: war ? 0.35 : 1,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        key: ValueKey('zeuge-${z.person}'),
                        onTap: war ? null : () => onRufe(z),
                        child: SizedBox(
                          width: b,
                          child: Zeigende(
                            leute: zeigen('zeuge-${z.person}'),
                            breit: breit,
                            oben: 0,
                            child: Column(
                            children: [
                              DecoratedBox(
                                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF5A3A22), width: 7))),
                                child: switch (v.leute[z.person]) {
                                  final p? => Portrait(look: p.look, size: bild, background: false),
                                  _ when z.bild != null => SizedBox.square(dimension: bild, child: ClipRect(child: Fundfoto(z.bild!, 7))),
                                  // Von manchen kennt man nur den Umriss.
                                  null => SizedBox.square(dimension: bild, child: Center(child: Schattenriss(wer: z.person, breite: bild * 0.72))),
                                },
                              ),
                              const SizedBox(height: 6),
                              Text(z.name, textAlign: TextAlign.center, style: s.text.copyWith(fontSize: breit ? 20 : 16, height: 1.15, color: f.papier)),
                              Text(z.rolle, textAlign: TextAlign.center, style: s.leise.copyWith(fontSize: breit ? 16 : 13.5, height: 1.2)),
                            ],
                          ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }(),
          ],
        );
      },
    );
  }
}

/// Im Zeugenstand: ein Gesicht und eine einzige Frage.
class _Zeugenstand extends StatelessWidget {
  const _Zeugenstand({required this.z, required this.wer, required this.breit, required this.platz, required this.seite, this.reihe, required this.zeigen, required this.onFrage});
  final Zeuge z;
  final Sprecher wer;
  final bool breit, platz;
  final double seite;
  final Widget? reihe;
  final List<Mitspieler> Function(String antwort) zeigen;
  final ValueChanged<Zeugenfrage> onFrage;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final farbe = sprecherFarbe(wer.look);
    final fragen = _rolle(platz, seite, breit, [
      Bauchbinde(name: z.name, dazu: z.rolle, farbe: farbe),
      const SizedBox(height: MMass.s12),
      ?reihe,
      _aufgabe(context, reihe == null ? l.gericht_frage : l.gericht_frage_runde, breit),
      for (final x in z.fragen)
        Padding(
          padding: EdgeInsets.only(bottom: breit ? 12 : 9),
          child: Zeigende(leute: zeigen('frage-${x.id}'), breit: breit, child: Fragestreifen(key: ValueKey('frage-${x.id}'), text: zitat(l, x.text), gefragt: false, breit: breit, onSchau: (_) {}, onTap: () => onFrage(x))),
        ),
    ]);
    Widget figur(double groesse) => ExcludeSemantics(child: LebendesPortrait(look: wer.look, size: groesse, stimmung: PortraitStimmung.ruhig, spricht: false, kante: farbe, accent: farbe));
    if (!platz) return Column(children: [Center(child: figur(180)), fragen]);
    return LayoutBuilder(
      builder: (context, box) => breit
          ? Row(children: [Expanded(flex: 11, child: Align(alignment: Alignment.bottomCenter, child: figur(math.min(box.maxHeight, box.maxWidth * 0.42)))), Expanded(flex: 13, child: Center(child: fragen))])
          : Column(children: [figur(math.min(box.maxHeight * 0.42, box.maxWidth * 0.8)), Expanded(child: fragen)]),
    );
  }
}

class _Urteilsspruch extends StatelessWidget {
  const _Urteilsspruch({required this.v, required this.p, required this.beste, required this.breit, required this.zurueck, this.onNochmal, required this.onZurueck});
  final Verhandlung v;
  final Prozess p;
  final int beste;
  final bool breit;
  final String zurueck;

  /// Fehlt zu mehreren allen außer dem Gastgeber.
  final VoidCallback? onNochmal;
  final VoidCallback onZurueck;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final n = p.gewonnen.length;
    final look = v.leute[v.angeklagt]!.look, farbe = sprecherFarbe(look);
    final bild = breit ? 250.0 : 190.0;
    return SafeArea(
      top: false,
      child: RollFlaeche(
        padding: EdgeInsets.fromLTRB(MMass.s20, breit ? 20 : 8, MMass.s20, MMass.s24),
        child: Column(
          children: [
            // Um wen es die ganze Zeit ging.
            SizedBox(
              width: double.infinity,
              height: bild,
              child: Center(
                child: ExcludeSemantics(
                  child: LebendesPortrait(look: look, size: bild, stimmung: n == v.stuehle.length ? PortraitStimmung.freundlich : (n >= 8 ? PortraitStimmung.ruhig : PortraitStimmung.traurig), spricht: false, kante: farbe, accent: farbe),
                ),
              ),
            ),
            const SizedBox(height: MMass.s12),
            Text(p.urteil.titel, textAlign: TextAlign.center, style: s.titel.copyWith(fontSize: breit ? 64 : 36, height: 1.05)),
            const SizedBox(height: MMass.s12),
            Text(l.gericht_stuehle(n), textAlign: TextAlign.center, style: s.ueberschrift.copyWith(color: f.akzentHell, fontSize: breit ? 30 : 22)),
            if (beste > n) Text(l.gericht_beste(beste), textAlign: TextAlign.center, style: s.leise.copyWith(fontSize: 17)),
            const SizedBox(height: MMass.s24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: MMass.s12,
              runSpacing: MMass.s12,
              children: [
                MKnopf(key: const ValueKey('gericht-zurueck'), text: zurueck, onPressed: onZurueck),
                if (onNochmal != null) MKnopf(key: const ValueKey('gericht-nochmal'), text: l.gericht_nochmal, art: MKnopfArt.zweit, onPressed: onNochmal),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
