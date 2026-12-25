import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' show RundenUhr, UhrAktion;

import '../../game/game_view.dart';
import '../../game/szenen_erweiterung.dart';
import '../../klang/regie.dart';
import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../stil/fokus_rahmen.dart';
import '../../stil/mappe/abend2_bausteine.dart' show MGanzwortText;
import '../../stil/stil.dart';
import '../erzaehler_szene.dart';
import '../gespraechsbuehne.dart';
import '../karten_quelle.dart';
import '../karten_teile.dart';
import '../klasse_wirkung.dart';
import '../party_stil.dart';
import '../personenkachel.dart';
import '../runden_uhr.dart';
import '../sitzung.dart';
import '../stand/befragung_stand.dart';
import '../streifzug_karte.dart';
import '../streifzug_steuerung.dart';
import '../szenen_tasten.dart';
import 'befragung.dart';
import 'einfluss_teile.dart';
import 'karte.dart';
import 'moment.dart';
import 'spickzettel.dart';

L get _de => oberflaeche;

/// Texte des Streifzugs: die ARB der App, ohne Lokalisierung im Baum (Tests,
/// Werkzeuge) die deutsche Fassung.
L streifzugTexte(BuildContext context) => Localizations.of<L>(context, L) ?? _de;

/// Was der Streifzug vom Abend liest und wohin er meldet (Langer Abend M7b):
/// am Tisch und beim Gastgeber die Sitzung ([SitzungsStreifzug]), beim
/// Gast-Detektiv seine Ansicht des Raums (`gast_streifzug.dart`).
abstract class StreifzugAbend implements Listenable {
  /// Sitzung für Texte, Figuren und Befragungskarten.
  PartySitzung get sitzung;

  /// Bedienung dieses Geräts (Skript, Tests).
  StreifzugSteuerung get steuerung;

  PartyPhase get phase;
  int get runde;

  /// Uhrzeit der Runde im Spiel („00:30“): die Lage der Welt.
  String get uhrzeit;

  /// Ein Gerät mit Menschen am Tisch (nicht solo, nicht online): Spickzettel
  /// gehen verdeckt herum, und die freie Erkundung ist je Runde gedeckelt.
  bool get reihum;

  /// Name am Tisch zu einer Figur.
  String person(String figur);

  List<BefragungKarte> get befragungen;
  int get befragungenFrei;
  void befragen(String id, int frage);
  void befragungErledigt(String id);

  /// Die Tischgespräche der Runde (wer mit wem worüber, nie Stichpunkte).
  List<TischPaarung> get tisch;

  /// Befragung → Treffpunkt in dieser Runde.
  Map<String, String> treffpunkte(Erkundung erkundung);
  Set<String> get erkundet;
  bool get erkundungFrei;
  void erkunden(String ort);
  void treffen(String befragung);

  /// Stichpunkte eines Erkundungsorts an diesem Abend.
  List<String> erkundungsPunkte(ErkundungsOrt ort);

  /// Kennung der laufenden Entscheidung (sonst `null`).
  String? get entscheidung;

  /// Läuft gerade kein Zug, kein Vorschlag, kein Fund, kein Randgespräch?
  bool get ruhig;

  bool get kannWeiter;
  void weiter();

  /// Namen derer, auf deren geheimen Zug („Dein Moment“) die Runde noch wartet.
  List<String> get momentOffen;

  /// Die Rundenuhr in voller Größe mit Knöpfen für den, der sie stellt; mit „Dein Moment“ steht die
  /// Liste darunter.
  Widget uhr(BuildContext context);

  /// Startet die Rundenuhr; `null`, wenn sie schon läuft oder jemand anders sie stellt.
  VoidCallback? get uhrStarten;

  /// Geht es nach dem Erzähler zuerst an die Uhr (dort liegt „Dein Moment“)?
  bool get uhrNachStart;

  /// Die Rundenuhr zum Mitlesen (Restzeit), sonst `null`.
  RundenUhr? get rundenUhr;
  int Function() get jetzt;

  /// Der unveränderte Ablauf einer Entscheidung (am Tisch der Kartenbildschirm).
  Widget entscheidungsAblauf(BuildContext context);

  /// Woher die Karte im Keller die Ziele der laufenden Entscheidung kennt.
  KartenQuelle? get kartenQuelle;
  SzenenKlasse? klasse(BuildContext context);
  String get detektivName;

  /// Detektivin (`w`) oder Detektiv (`m`) an diesem Abend.
  String? get detektivGeschlecht;

  /// Der Erzähler zum Anfang der Runde als ganze Seite; [los] führt hinaus. `null`: keiner.
  Widget? rundenstart(BuildContext context, VoidCallback los);
}

/// Der Streifzug am Tisch und beim Gastgeber: alles aus der [PartySitzung].
/// Online meldet der Gastgeber Erkundung und Treffen dem Raum
/// (`GastgeberSitzung`); an einem Gerät bleibt beides kosmetisch.
class SitzungsStreifzug implements StreifzugAbend {
  SitzungsStreifzug(this.sitzung);

  @override
  final PartySitzung sitzung;
  PartySitzung get s => sitzung;

  @override
  void addListener(VoidCallback l) => s.addListener(l);
  @override
  void removeListener(VoidCallback l) => s.removeListener(l);

  @override
  StreifzugSteuerung get steuerung => s.streifzug;
  @override
  PartyPhase get phase => s.phase;
  @override
  int get runde => s.runde;
  @override
  String get uhrzeit => s.rundenUhrzeit;
  @override
  bool get reihum => !s.solo && !s.online;
  @override
  String person(String figur) => s.personAmTisch(figur);
  @override
  List<BefragungKarte> get befragungen => s.befragungen;
  @override
  int get befragungenFrei => s.befragungenFrei;
  @override
  void befragen(String id, int frage) => s.befragen(id, frage);
  @override
  void befragungErledigt(String id) => s.befragungErledigt(id);
  @override
  List<TischPaarung> get tisch => s.runde < 1 ? const [] : s.tisch(s.runde);
  @override
  Map<String, String> treffpunkte(Erkundung erkundung) => s.streifzugTreffpunkte(erkundung);
  @override
  Set<String> get erkundet => s.erkundet;
  @override
  bool get erkundungFrei => s.erkundungFrei;
  @override
  void erkunden(String ort) => s.erkunden(ort);
  @override
  void treffen(String befragung) => s.streifzugTreffen(befragung);
  @override
  List<String> erkundungsPunkte(ErkundungsOrt ort) => s.erkundungsPunkte(ort);
  @override
  String? get entscheidung => s.laufendeEntscheidung?.id;
  @override
  bool get ruhig => s.zug == null && s.vorschlag == null && s.letzterFund == null && s.gespraech == null;
  @override
  bool get kannWeiter => s.kannWeiter;
  @override
  List<String> get momentOffen => [for (final r in s.momentOffen) s.spielerName(r)];
  @override
  void weiter() => s.weiter();
  @override
  Widget uhr(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      SitzungsUhr(sitzung: s),
      // „Dein Moment“ in den Gesprächen: reihum die Liste, online der letzte Aufruf.
      if (s.einfluss && s.phase == PartyPhase.gespraeche) ...[const SizedBox(height: MMass.s32), s.online ? MomentAufruf(sitzung: s) : MomentListe(sitzung: s)],
    ],
  );
  @override
  VoidCallback? get uhrStarten => s.uhrInPhase && s.uhrSteuerbar && !s.uhr.gestartet ? () => s.uhrAktion(UhrAktion.start) : null;
  @override
  bool get uhrNachStart => s.einfluss && s.phase == PartyPhase.gespraeche;
  @override
  RundenUhr? get rundenUhr => s.uhrInPhase ? s.uhr : null;
  @override
  int Function() get jetzt => s.abendzeit;
  @override
  Widget entscheidungsAblauf(BuildContext context) => KartenBildschirm(sitzung: s);
  @override
  KartenQuelle? get kartenQuelle => SitzungsKartenQuelle(s);
  @override
  SzenenKlasse? klasse(BuildContext context) => KlasseWirkung.diesesGeraets(context, s);
  @override
  String get detektivName => s.personAmTisch((s.kanon.figurenJson['detektiv'] as Map)['id'] as String);
  @override
  String get detektivGeschlecht => s.einstellungen.detektiv;
  @override
  Widget? rundenstart(BuildContext context, VoidCallback los) {
    if (!s.erzaehler.any(s.hatText)) return null;
    final l = streifzugTexte(context);
    return ErzaehlerSzene(
      sitzung: s,
      kennungen: s.erzaehler,
      kulisse: 1 + s.runde,
      figuren: (context, nr) => nr == 0 ? rundenTitel(context, s) : null,
      onEnde: los,
      danach: [PartyKnopf(key: const ValueKey('streifzug-los'), text: l.streifzug_los, icon: Icons.explore_rounded, onPressed: los)],
      immer: [PartyKnopf(key: const ValueKey('streifzug-gleich'), text: l.streifzug_los, haupt: false, onPressed: los)],
    );
  }
}

/// Gespräche und Entscheidungen im langen Abend (M7b, Streifzug) am Tisch und
/// beim Gastgeber, der ermittelt: die Abend-Karte des ganzen Schlosses, die
/// Rundenuhr und unten die Karten des Streifzugs ([StreifzugAnsicht]).
class StreifzugBildschirm extends StatefulWidget {
  const StreifzugBildschirm({super.key, required this.sitzung, this.welt});

  final PartySitzung sitzung;

  /// Fertige Welt (Tests); sonst aus den Assets.
  final StreifzugWelt? welt;

  @override
  State<StreifzugBildschirm> createState() => _StreifzugBildschirmState();
}

class _StreifzugBildschirmState extends State<StreifzugBildschirm> {
  late final SitzungsStreifzug _abend = SitzungsStreifzug(widget.sitzung);

  @override
  Widget build(BuildContext context) => StreifzugAnsicht(abend: _abend, welt: widget.welt);
}

/// Der Streifzug (Langer Abend M7b): In den Gesprächen hat jede Befragung der
/// Runde einen Treffpunkt im Schloss („Triff Ahmet am Brunnen“). Ein Tipp auf
/// die Karte unten führt den Detektiv hin; dort öffnet sich dieselbe
/// Befragungskarte wie im kurzen Abend, darüber kurz, worüber die Figur gerade
/// am Tisch spricht (Impulskarte). Zwischendurch und zwischen den
/// Entscheidungen funkeln Erkundungsorte: Ankunft zeigt eine Karte mit
/// Stimmung, ohne Zeit, Würfel oder Fall. Vor jeder Entscheidung führt „Zur
/// Entscheidung“ den Detektiv zurück in den Keller, danach läuft die
/// Entscheidung unverändert ([StreifzugAbend.entscheidungsAblauf]).
///
/// Die Karte füllt die ganze Seite; Treffen, Funde, Tisch und Uhr liegen als
/// Szenen darüber.
///
/// Reihum (ein Gerät, Menschen am Tisch) gehen Spickzettel verdeckt herum wie
/// im kurzen Abend, und nach [streifzugDeckelReihum] freien Erkundungen in
/// einer Runde gehört die Zeit dem Tisch.
///
/// [vollbild]: der ganze Bildschirm (Tisch, Gastgeber); sonst eingebettet in
/// die Seite eines Gastes (Karte fester Höhe, Karten darunter).
class StreifzugAnsicht extends StatefulWidget {
  const StreifzugAnsicht({super.key, required this.abend, this.welt, this.vollbild = true});

  final StreifzugAbend abend;
  final StreifzugWelt? welt;
  final bool vollbild;

  /// Höhe der Karte, wenn sie eingebettet ist.
  static const eingebetteteHoehe = 340.0;

  @override
  State<StreifzugAnsicht> createState() => _StreifzugAnsichtState();
}

/// Kennung der Karte „Rundenstart“, der Tischkarte und der Uhr in [StreifzugSteuerung.offen].
const streifzugStart = 'start', streifzugTisch = 'tisch', streifzugUhr = 'uhr';

class _StreifzugAnsichtState extends State<StreifzugAnsicht> implements StreifzugBedienung {
  StreifzugWelt? _welt;
  Object? _fehler;
  StreifzugKarte? _karte;

  /// Offene Karte: eine Marke, [streifzugStart], [streifzugTisch], [streifzugUhr] oder `null`.
  String? _offen;

  /// Marke, zu der der Detektiv gerade geführt geht.
  String? _unterwegs;
  StreifzugModus _modus = StreifzugModus.streifzug;

  /// Entscheidung beim Eintritt in den Ablauf; ist sie entschieden, geht es zurück auf den Streifzug.
  String? _entscheidungBeiEintritt;

  /// Lief beim Eintritt ein Zug ohne Entscheidung (der Auftakt der ersten Runde)?
  bool _auftakt = false;

  /// Reihum: Rolle, deren Zwischenstufe offen ist, und die Befragung, die sie ausgelöst hat.
  String? _vorbereitet;
  String? _befragt;

  /// Fokus der Szene und der Bereich der Karten daneben (Tastatur und Controller).
  final _szene = FocusNode(debugLabel: 'MordakteScene');
  final _papier = FocusNode(canRequestFocus: false, skipTraversal: true);

  /// Treffen, die schon gemeldet sind (je Befragung einmal).
  final Set<String> _gemeldet = {};

  StreifzugAbend get a => widget.abend;
  PartySitzung get s => a.sitzung;

  /// Abschnitt, für den dieser Bildschirm gebaut ist. Wechselt er, blendet der
  /// nächste Bildschirm über diesen; bedient wird dann nur noch jener.
  late final PartyPhase _phase;
  late final int _runde;
  bool get _gilt => a.phase == _phase && a.runde == _runde;

  @override
  void initState() {
    super.initState();
    _phase = a.phase;
    _runde = a.runde;
    a.addListener(_abendGeaendert);
    // Eine neue Runde beginnt mit dem Rundenstart (Erzähltext, Uhr), wenn es ihn gibt.
    final pos = a.steuerung.position;
    if (a.phase == PartyPhase.gespraeche && (pos == null || pos.runde != a.runde)) _offen = streifzugStart;
    final w = widget.welt ?? StreifzugWelt.vorgabe;
    if (w != null) {
      _welt = w;
    } else {
      StreifzugWelt.laden(rootBundle, s.daten).then(
        (w) {
          if (!mounted) return;
          setState(() => _welt = w);
        },
        onError: (Object e) {
          if (mounted) setState(() => _fehler = e);
        },
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_offen == streifzugStart && a.rundenstart(context, _los) == null) _offen = null;
    final k = _karte;
    if (k != null) k.bewegungReduziert = MediaQuery.disableAnimationsOf(context);
    _melden();
  }

  @override
  void dispose() {
    final k = _karte;
    if (k != null && !k.entsorgt && a.steuerung.angemeldet(this)) {
      a.steuerung.position = (runde: a.runde, ebene: k.aktuelleEbene, x: k.position.$1, y: k.position.$2);
    }
    a.removeListener(_abendGeaendert);
    a.steuerung.abmelden(this);
    unawaited(_karte?.dispose());
    _szene.dispose();
    _papier.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- Karte

  WeltLage get _lage => WeltLage(lang: true, uhr: Uhrzeit.parse(a.uhrzeit));

  /// Die Karte entsteht, sobald die Welt geladen ist; dieselbe Runde beginnt
  /// dort, wo der Detektiv zuletzt stand, eine neue im Keller.
  StreifzugKarte? _karteFuer(BuildContext context) {
    final w = _welt;
    if (w == null) return null;
    final vorhanden = _karte;
    if (vorhanden != null) return vorhanden;
    a.steuerung.orte = [for (final o in w.erkundung.orte) o.id];
    final pos = a.steuerung.position;
    final hier = pos != null && pos.runde == a.runde && w.szenarien.containsKey(pos.ebene) ? pos : null;
    final k = StreifzugKarte(
      s.daten,
      w.welt,
      w.szenarien,
      lage: _lage,
      quelle: a.kartenQuelle,
      ebene: hier?.ebene ?? kellerEbene,
      start: hier == null ? null : (hier.x, hier.y),
      klasse: a.klasse(context),
      detektivName: a.detektivName,
      detektivGeschlecht: a.detektivGeschlecht,
      onMarke: _marke,
      onZeichen: gehe,
      ansprechen: streifzugTexte(context).streifzug_ansprechen,
    )..bewegungReduziert = MediaQuery.disableAnimationsOf(context);
    _karte = k;
    _markenSetzen();
    // Bedienbar (Skript, Tests) erst mit der Karte und nur im eigenen Abschnitt.
    if (_gilt) a.steuerung.anmelden(this);
    _melden();
    return k;
  }

  /// Befragungen, die noch einen Treffpunkt brauchen: feste und gewählte, die
  /// nicht erledigt sind, und freie, solange die Runde Wahlen hat.
  List<BefragungKarte> get _offeneBefragungen => a.phase != PartyPhase.gespraeche
      ? const []
      : [
          for (final k in a.befragungen)
            if (!k.erledigt && (k.pflicht || k.gefragt || (a.befragungenFrei > 0 && k.waehlbar))) k,
        ];

  /// Erkundungsorte, die noch nicht besucht sind (solange die Erkundung frei ist).
  List<ErkundungsOrt> get _offeneErkundung {
    final w = _welt;
    if (w == null || !a.erkundungFrei) return const [];
    final besucht = a.erkundet;
    return [
      for (final o in w.erkundung.orte)
        if (!besucht.contains(o.id)) o,
    ];
  }

  void _markenSetzen() {
    final w = _welt, k = _karte;
    if (w == null || k == null) return;
    final treff = a.treffpunkte(w.erkundung);
    k.marken = [
      for (final b in _offeneBefragungen)
        if (w.erkundung.treffpunkt(treff[b.id] ?? '') case final t?)
          if (treffpunktStelle(w.welt, t) case final p?)
            () {
              final (fx, fy) = k.nebenOrt(t.ebene, p.$1, p.$2);
              return StreifzugMarke(id: '${StreifzugMarke.treffPraefix}${b.id}', ebene: t.ebene, x: p.$1, y: p.$2, ort: t.ort, figur: b.rolle, figurX: fx, figurY: fy);
            }(),
      for (final o in _offeneErkundung)
        if (erkundungsStelle(w.welt, o, raster: k.rasterVon(o.ebene)) case final p?)
          StreifzugMarke(id: '${StreifzugMarke.erkundePraefix}${o.id}', ebene: o.ebene, x: p.$1, y: p.$2, ort: o.ziel.ort),
    ];
  }

  void _abendGeaendert() {
    if (!mounted) return;
    if (!_gilt) {
      // Neuer Abschnitt: Dieser Bildschirm blendet nur noch aus.
      a.steuerung.abmelden(this);
      return;
    }
    // Ist die Entscheidung entschieden und alles still, geht es zurück auf den
    // Streifzug. Lief beim Eintritt noch der Auftakt (keine Entscheidung offen),
    // gilt danach die erste Entscheidung als die, um die es geht.
    if (_modus == StreifzugModus.entscheidung && a.ruhig) {
      if (_entscheidungBeiEintritt == null && _auftakt) {
        _entscheidungBeiEintritt = a.entscheidung;
        _auftakt = false;
      } else if (a.entscheidung != _entscheidungBeiEintritt) {
        _modus = StreifzugModus.streifzug;
        _entscheidungBeiEintritt = null;
      }
    }
    _markenSetzen();
    setState(() {});
    _melden();
  }

  /// Meldet den Stand an die Steuerung (Skript, Tests), mit der Stelle des Detektivs.
  void _melden() {
    if (!a.steuerung.angemeldet(this)) return;
    final k = _karte;
    if (k != null && !k.entsorgt) a.steuerung.position = (runde: a.runde, ebene: k.aktuelleEbene, x: k.position.$1, y: k.position.$2);
    a.steuerung.melde(offen: _offen, unterwegs: _unterwegs, modus: _modus);
  }

  /// Ankunft an einer Marke: Treffpunkt öffnet die Befragung, ein Erkundungsort seine Karte.
  void _marke(StreifzugMarke m) {
    if (!mounted) return;
    if (_offen != null && _offen != m.id) return;
    if (m.treffen) {
      if (!a.befragungen.any((k) => k.id == m.kennung)) return;
      _treffenMelden(m.kennung);
    } else {
      if (!a.erkundet.contains(m.kennung)) {
        if (!a.erkundungFrei) return;
        a.erkunden(m.kennung);
      }
    }
    setState(() {
      _offen = m.id;
      _unterwegs = null;
    });
    _melden();
  }

  void _treffenMelden(String befragung) {
    if (_gemeldet.add('${a.runde}:$befragung')) a.treffen(befragung);
  }

  // ---------------------------------------------------------------- Bedienung

  @override
  bool gehe(String id) {
    final k = _karte;
    final m = k?.marke(id);
    if (k == null || m == null || _modus != StreifzugModus.streifzug || !_gilt) return false;
    if (m.treffen) _treffenMelden(m.kennung);
    setState(() {
      _offen = null;
      _unterwegs = id;
    });
    _melden();
    if (k.steht(m)) {
      _marke(m);
      return true;
    }
    unawaited(
      k.geheZu(m).then((ok) {
        if (!ok && mounted && _unterwegs == id) {
          setState(() => _unterwegs = null);
          _melden();
        }
      }),
    );
    return true;
  }

  @override
  void schliessen() {
    if (!mounted) return;
    setState(() {
      _offen = null;
      _befragt = null;
      _vorbereitet = null;
    });
    _melden();
    if (!FokusRahmen.sichtbar) return;
    // Mit Tasten geht es in der Szene weiter, nicht auf dem Knopf, der zuletzt gewählt war.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _offen == null && _szene.context != null && (ModalRoute.of(context)?.isCurrent ?? true)) _szene.requestFocus();
    });
  }

  @override
  void abkuerzen() => _karte?.abkuerzen();

  /// Ist eine Entscheidung offen (oder läuft noch ein Zug wie der Auftakt)?
  bool get _entscheidungOffen => a.phase == PartyPhase.entscheidungen && (a.entscheidung != null || !a.ruhig);

  @override
  bool zurEntscheidung() {
    if (!_entscheidungOffen || _modus != StreifzugModus.streifzug || !_gilt) return false;
    setState(() {
      _offen = null;
      _unterwegs = null;
      _modus = StreifzugModus.rueckweg;
    });
    _melden();
    final k = _karte;
    void dort() {
      if (!mounted || _modus != StreifzugModus.rueckweg) return;
      setState(() {
        _modus = StreifzugModus.entscheidung;
        _entscheidungBeiEintritt = a.entscheidung;
        _auftakt = a.entscheidung == null;
      });
      _melden();
    }

    if (k == null) {
      dort();
    } else {
      unawaited(k.zurueckInDenKeller().then((_) => dort()));
    }
    return true;
  }

  // ---------------------------------------------------------------- Aufbau

  /// Höhen von Kopf und Fuß am Handy; die Kamera legt den Ort in den freien Rest dazwischen.
  double _kopfHoehe = 120;
  double _fussHoehe = 260;

  /// Breite der Spalte links am PC.
  static const _dock = 440.0;

  @override
  Widget build(BuildContext context) {
    final l = streifzugTexte(context);
    if (a.reihum && widget.vollbild) {
      // „Dein Moment“ (Finale §3): Die verdeckte Ansicht einer Person geht vor.
      if (s.momentAnsicht case final r?) return MomentBildschirm(sitzung: s, rolle: r);
      final v = s.verdeckt;
      if (v != null) return SpickzettelSeite(sitzung: s, rolle: v, runde: a.runde, befragungZuerst: _befragt != null, onZu: () => _zudecken(v));
      final vorbereitet = _vorbereitet;
      if (vorbereitet != null) return _zwischenstufe(vorbereitet);
    }
    if (a.phase == PartyPhase.entscheidungen && _modus == StreifzugModus.entscheidung) return a.entscheidungsAblauf(context);
    if (!widget.vollbild) return _eingebettet(context, l);
    // Erst trägt der Erzähler die Runde vor; die Karte entsteht schon dahinter.
    if (_offen == streifzugStart) {
      _karteFuer(context);
      if (a.rundenstart(context, _los) case final start?) return start;
    }
    return _ganzeSeite(context, l);
  }

  /// Nach dem Erzähler: hinaus auf die Karte, mit „Dein Moment“ erst noch an die Uhr und die Liste.
  void _los() => a.uhrNachStart ? _oeffne(streifzugUhr) : schliessen();

  /// Das Schloss füllt die Seite. Links am PC (sonst oben und unten) steht auf dem Verlauf der
  /// Akte, wohin es gehen kann; Treffen, Funde, Tisch und Uhr sind Szenen darüber.
  Widget _ganzeSeite(BuildContext context, L l) {
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final offen = _modus == StreifzugModus.streifzug ? _offen : null;
    final szene = offen == null ? null : _szeneZu(l, offen);
    final aktionen = _aktionen(l);
    return SzenenTasten(
      szene: _szene,
      frei: szene == null && _modus == StreifzugModus.streifzug,
      liste: () => SzenenTasten.waehleIn(_papier),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            Positioned.fill(
              child: _karteWidget(
                context,
                l,
                rand: szene != null
                    ? SzenenRand(oben: rand.top + (breit ? 90 : 48), unten: rand.bottom + box.maxHeight * 0.45)
                    : breit
                    ? SzenenRand(links: _dock + rand.left, oben: rand.top + 24, unten: rand.bottom + 40)
                    : SzenenRand(oben: rand.top + _kopfHoehe, unten: rand.bottom + _fussHoehe),
              ),
            ),
            if (szene == null && breit) ...[
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: _dock + rand.left + 220,
                child: const KartenNacht(von: Alignment.centerLeft, bis: Alignment.centerRight),
              ),
              Positioned(
                left: MMass.s32,
                top: 0,
                bottom: 0,
                width: _dock - 12,
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: MMass.s32),
                      _kopf(l, breit: true),
                      const SizedBox(height: MMass.s16),
                      Expanded(
                        child: Focus(
                          focusNode: _papier,
                          child: _modus == StreifzugModus.rueckweg
                              ? const SizedBox.expand()
                              : RollFlaeche(
                                  padding: const EdgeInsets.only(right: MMass.s16, bottom: MMass.s16),
                                  child: _liste(l),
                                ),
                        ),
                      ),
                      for (final k in aktionen)
                        Padding(
                          padding: const EdgeInsets.only(top: MMass.s12, right: MMass.s16),
                          child: k,
                        ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
            ],
            if (szene == null && !breit) ...[
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: rand.top + _kopfHoehe + 56,
                child: const KartenNacht(von: Alignment.topCenter, bis: Alignment.bottomCenter),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: rand.bottom + _fussHoehe + 64,
                child: const KartenNacht(von: Alignment.bottomCenter, bis: Alignment.topCenter),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: SafeArea(
                  bottom: false,
                  child: Misst(
                    onSize: (g) {
                      if (mounted && (g.height - _kopfHoehe).abs() > 0.5) setState(() => _kopfHoehe = g.height);
                    },
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                      child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: _kopf(l, breit: false)),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Misst(
                    onSize: (g) {
                      if (mounted && (g.height - _fussHoehe).abs() > 0.5) setState(() => _fussHoehe = g.height);
                    },
                    child: ConstrainedBox(
                      // Auch bei doppelter Schrift bleibt oben das Schloss zu sehen.
                      constraints: BoxConstraints(maxHeight: box.maxHeight * 0.58),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_modus != StreifzugModus.rueckweg)
                            Flexible(
                              child: SingleChildScrollView(
                                child: Focus(focusNode: _papier, child: _streifen(l)),
                              ),
                            ),
                          if (aktionen.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                              child: MFussleiste(children: aktionen),
                            )
                          else
                            const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
            ?szene,
          ],
        ),
      ),
    );
  }

  /// In der Seite eines Gastes: die Karte als Bild über die Breite, darunter Kopf, Ziele oder was offen ist.
  Widget _eingebettet(BuildContext context, L l) {
    final offen = _modus == StreifzugModus.streifzug ? _offen : null;
    final inhalt = offen == null ? null : _inhalt(l, offen);
    final aktionen = _aktionen(l);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _kopf(l, breit: false),
        const SizedBox(height: MMass.s12),
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.farben.signal, width: 4)),
          ),
          child: SizedBox(
            height: StreifzugAnsicht.eingebetteteHoehe,
            child: ClipRect(child: _karteWidget(context, l)),
          ),
        ),
        const SizedBox(height: MMass.s16),
        if (inhalt != null) MFokusFang(key: ValueKey('fang-$offen'), onZurueck: schliessen, child: inhalt) else if (_modus != StreifzugModus.rueckweg) _streifen(l),
        if (aktionen.isNotEmpty) ...[const SizedBox(height: 12), Wrap(alignment: WrapAlignment.end, spacing: 12, runSpacing: 8, children: aktionen)],
      ],
    );
  }

  /// Runde, Uhrzeit und Rundenuhr, darüber groß der Titel; darunter, was gerade geschieht.
  Widget _kopf(L l, {required bool breit}) {
    final t = context.schrift;
    final stand = _modus == StreifzugModus.rueckweg
        ? l.streifzug_rueckweg
        : _unterwegs != null
        ? l.streifzug_unterwegs
        : a.phase == PartyPhase.gespraeche
        ? (_offeneBefragungen.isNotEmpty || a.befragungen.isEmpty ? null : (a.momentOffen.isEmpty ? l.streifzug_befragungen_fertig : l.streifzug_moment_fehlt))
        : (_entscheidungOffen ? l.streifzug_entscheidung_wartet : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const MSignalstrich(),
            const SizedBox(width: MMass.s12),
            Expanded(child: Text(s.ui('ui.allgemein.runde', {'nr': '${a.runde}'}), style: t.marke)),
          ],
        ),
        const SizedBox(height: MMass.s4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: MGanzwortText(
                l.streifzug_titel,
                style: t.titel.copyWith(
                  fontSize: breit ? 50 : 32,
                  height: 1.02,
                  shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 12)],
                ),
              ),
            ),
            if (a.rundenUhr case final uhr?)
              _UhrKurz(
                key: const ValueKey('streifzug-uhr'),
                uhr: uhr,
                jetzt: a.jetzt,
                text: l.streifzug_uhr_rest,
                onStart: a.uhrStarten,
                startText: l.streifzug_uhr_start,
                onTap: () => _oeffne(streifzugUhr),
              ),
          ],
        ),
        const SizedBox(height: MMass.s4),
        KartenStand(icon: Icons.schedule_rounded, text: s.ui('ui.allgemein.uhrzeit', {'uhrzeit': a.uhrzeit})),
        if (stand != null)
          Padding(
            padding: const EdgeInsets.only(top: MMass.s8),
            child: Text(
              stand,
              key: const ValueKey('streifzug-hinweis'),
              style: t.text.copyWith(color: context.farben.akzentHell),
            ),
          ),
      ],
    );
  }

  void _oeffne(String id) {
    setState(() => _offen = id);
    _melden();
  }

  Widget _karteWidget(BuildContext context, L l, {SzenenRand rand = SzenenRand.keiner}) {
    if (_fehler != null) return Center(child: Text(s.ui('ui.allgemein.fehler'), style: context.schrift.leise));
    final k = _karteFuer(context);
    if (k == null) return const Center(child: SizedBox(width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 3)));
    k.zeichenAus = _offen != null;
    final f = MFarben.von(context);
    return GameView(
      key: const ValueKey('streifzug-karte'),
      session: k,
      fokus: _szene,
      steuerung: _offen == null && _modus == StreifzugModus.streifzug,
      kameraPassend: true,
      sichtRand: rand,
      umgebung: SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund),
    );
  }

  /// Knöpfe im Fuß: zur Entscheidung, Abkürzen auf dem Weg, Weiter.
  List<Widget> _aktionen(L l) => [
    if (_modus == StreifzugModus.rueckweg) PartyKnopf(key: const ValueKey('streifzug-abkuerzen'), text: l.streifzug_abkuerzen, haupt: false, onPressed: abkuerzen),
    if (_modus == StreifzugModus.streifzug && _entscheidungOffen)
      PartyKnopf(key: const ValueKey('streifzug-zur-entscheidung'), text: l.streifzug_zur_entscheidung, onPressed: zurEntscheidung),
    // Eingebettet (Gast) steht „Weiter“ auf der Seite selbst.
    if (_wartetAufMomente)
      PartyKnopf(key: const ValueKey('streifzug-zu-momenten'), text: l.streifzug_zu_momenten, onPressed: () => _oeffne(streifzugUhr))
    else if (widget.vollbild && _modus == StreifzugModus.streifzug && !_entscheidungOffen)
      PartyKnopf(
        key: const ValueKey('streifzug-weiter'),
        text: a.phase == PartyPhase.gespraeche ? s.ui('ui.runde.weiter') : s.ui('ui.allgemein.weiter'),
        onPressed: a.kannWeiter ? a.weiter : null,
      ),
  ];

  // ---------------------------------------------------------------- Ziele

  /// Wohin es gehen kann: erst die Treffen, dann die Orte zum Erkunden.
  List<_Ziel> _treffen(L l) {
    final w = _welt;
    if (a.phase != PartyPhase.gespraeche) return const [];
    final treff = w == null ? const <String, String>{} : a.treffpunkte(w.erkundung);
    return [
      for (final b in _offeneBefragungen)
        () {
          final ort = w?.erkundung.treffpunkt(treff[b.id] ?? '')?.anzeige ?? '';
          return _Ziel(
            kennung: '${StreifzugMarke.treffPraefix}${b.id}',
            name: a.person(b.rolle),
            unter: ort,
            stand: b.gefragt ? l.streifzug_antwort_offen : (b.pflicht ? s.ui('ui.befragung.pflicht') : l.streifzug_frei),
            sprich: l.streifzug_triff(a.person(b.rolle), ort),
            look: s.figurAussehen(b.rolle),
            farbe: s.figurFarbe(b.rolle),
            onTap: () => gehe('${StreifzugMarke.treffPraefix}${b.id}'),
          );
        }(),
    ];
  }

  List<_Ziel> _orte(L l) => [
    for (final o in _offeneErkundung)
      _Ziel(
        kennung: '${StreifzugMarke.erkundePraefix}${o.id}',
        name: o.titel,
        unter: _raum(o) ?? '',
        sprich: l.streifzug_erkunde(o.titel),
        icon: _ortZeichen[o.id] ?? Icons.travel_explore_rounded,
        onTap: () => gehe('${StreifzugMarke.erkundePraefix}${o.id}'),
      ),
  ];

  String? _raum(ErkundungsOrt o) {
    final m = _karte?.marke('${StreifzugMarke.erkundePraefix}${o.id}');
    final (x, y) = m != null ? (m.x, m.y) : (_welt == null ? null : erkundungsStelle(_welt!.welt, o)) ?? (-1.0, -1.0);
    return _welt?.welt.ebenen[o.ebene]?.graph.raumAn(x, y)?.anzeigename;
  }

  /// Fehlt der Runde nur noch „Dein Moment“ einzelner Personen? Dann führt der Knopf im Fuß dorthin, statt gesperrt
  /// zu sein: Die Liste liegt sonst nur hinter der Uhr.
  bool get _wartetAufMomente =>
      widget.vollbild && _modus == StreifzugModus.streifzug && a.phase == PartyPhase.gespraeche && !a.kannWeiter && _offeneBefragungen.isEmpty && a.momentOffen.isNotEmpty;

  /// Wer noch geheim zieht, reihum der Tisch, dazu der Erzähler vom Anfang der Runde.
  List<_Ziel> _weiteres(L l) => [
    if (a.phase == PartyPhase.gespraeche && a.momentOffen.isNotEmpty)
      _Ziel(kennung: 'momente', name: l.moment_titel, unter: l.streifzug_moment_offen(a.momentOffen.join(', ')), icon: Icons.front_hand_rounded, onTap: () => _oeffne(streifzugUhr)),
    if (a.reihum && a.phase == PartyPhase.gespraeche)
      _Ziel(kennung: streifzugTisch, name: l.streifzug_tisch, unter: l.streifzug_tisch_unter, icon: Icons.groups_rounded, onTap: () => _oeffne(streifzugTisch)),
    if (a.phase == PartyPhase.gespraeche && a.rundenstart(context, _los) != null)
      _Ziel(kennung: 'rundenstart', name: l.streifzug_rundenstart, unter: l.streifzug_rundenstart_unter, icon: Icons.auto_stories_rounded, onTap: () => _oeffne(streifzugStart)),
  ];

  bool get _deckel => a.reihum && !a.erkundungFrei;

  /// PC: die Ziele untereinander, in Abschnitten.
  Widget _liste(L l) {
    Widget abschnitt(String? titel, List<Widget> zeilen) => zeilen.isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (titel != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: MMass.s8),
                  child: Text(titel, style: context.schrift.marke),
                ),
              for (final z in zeilen)
                Padding(
                  padding: const EdgeInsets.only(bottom: MMass.s8),
                  child: z,
                ),
              const SizedBox(height: MMass.s12),
            ],
          );
    Widget zeile(_Ziel z) => Semantics(
      container: true,
      identifier: 'streifzug-${z.kennung}',
      child: Wahlzeile(
        key: ValueKey('streifzug-${z.kennung}'),
        text: z.name,
        unter: [z.unter, ?z.stand].where((t) => t.isNotEmpty).join('  ·  '),
        sprich: z.sprich,
        look: z.look,
        farbe: z.farbe,
        icon: z.icon,
        aktiv: _unterwegs == z.kennung,
        onTap: z.onTap,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (Eingabe.tastatur)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(child: Text(l.rechner_taste_liste, style: context.schrift.leise)),
                const MTaste('L', pad: 'X', hell: true),
              ],
            ),
          ),
        abschnitt(l.streifzug_abschnitt_treffen, [for (final z in _treffen(l)) zeile(z)]),
        if (_deckel)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s24),
            child: _DeckelHinweis(titel: l.streifzug_deckel_titel, punkte: [l.streifzug_deckel_1, l.streifzug_deckel_2, l.streifzug_deckel_3]),
          ),
        abschnitt(l.streifzug_abschnitt_orte, [for (final z in _orte(l)) zeile(z)]),
        abschnitt(null, [for (final z in _weiteres(l)) zeile(z)]),
      ],
    );
  }

  /// Handy: dieselben Ziele als Bilder nebeneinander zum Wischen.
  Widget _streifen(L l) {
    const breite = 124.0;
    Widget kachel(_Ziel z) => Semantics(
      container: true,
      identifier: 'streifzug-${z.kennung}',
      label: z.sprich,
      child: z.look == null
          ? ZeichenKachel(key: ValueKey('streifzug-${z.kennung}'), name: z.name, unter: z.unter, icon: z.icon, breite: breite, gewaehlt: _unterwegs == z.kennung, onTap: z.onTap)
          : PersonenKachel(
              key: ValueKey('streifzug-${z.kennung}'),
              look: z.look!,
              farbe: z.farbe,
              name: z.name,
              dazu: z.unter,
              marke: z.stand,
              breite: breite,
              verhaeltnis: 1.36,
              gewaehlt: _unterwegs == z.kennung,
              onTap: z.onTap,
            ),
    );
    final ziele = [..._treffen(l), ..._orte(l), ..._weiteres(l)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_deckel)
          Padding(
            padding: EdgeInsets.fromLTRB(widget.vollbild ? 20 : 0, 0, widget.vollbild ? 20 : 0, MMass.s12),
            child: _DeckelHinweis(titel: l.streifzug_deckel_titel, punkte: [l.streifzug_deckel_1, l.streifzug_deckel_2, l.streifzug_deckel_3]),
          ),
        SingleChildScrollView(
          key: const ValueKey('streifzug-leiste'),
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: widget.vollbild ? 20 : 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final z in ziele) Padding(padding: const EdgeInsets.only(right: 10), child: kachel(z))],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- Szenen

  /// Was gerade offen ist, als Szene über dem Schloss; `null`, wenn es das nicht (mehr) gibt.
  Widget? _szeneZu(L l, String offen) {
    Widget? kind;
    var dunkel = 0.18;
    if (offen == streifzugUhr) {
      kind = _seite(l, titel: l.streifzug_uhr_titel, child: a.uhr(context));
    } else if (offen == streifzugTisch) {
      kind = _seite(l, titel: s.ui('ui.befragung.tisch_titel'), hinweis: s.ui('ui.befragung.tisch_hinweis'), weit: true, child: _tisch());
    } else if (offen.startsWith(StreifzugMarke.treffPraefix)) {
      final k = _karteZu(offen);
      if (k == null) return null;
      dunkel = 0.45;
      kind = VerhoerSzene(
        key: ValueKey('treffen-${k.id}'),
        sitzung: s,
        karte: k,
        marke: _treffpunktVon(k) ?? s.ui('ui.befragung.titel'),
        ueberKarte: true,
        onFrage: (f) => _frage(k, f),
        aktionen: [_zurueck(l), ..._befragungsKnoepfe(k)],
        dazu: _impuls(l, k),
      );
    } else if (offen.startsWith(StreifzugMarke.erkundePraefix)) {
      final o = _welt?.erkundung.ort(offen.substring(StreifzugMarke.erkundePraefix.length));
      if (o == null) return null;
      dunkel = 0.08;
      kind = MFilmszene(
        key: ValueKey('streifzug-erkundung-${o.id}'),
        durchsichtig: true,
        marke: _raum(o),
        aktionen: [_zurueck(l, text: l.streifzug_weiter_erkunden)],
        text: _entdeckt(o),
      );
    }
    return kind == null ? null : SzeneUeberKarte(key: ValueKey('fang-$offen'), onZurueck: schliessen, dunkel: dunkel, child: kind);
  }

  /// Dasselbe eingebettet in die Seite eines Gastes, ohne eigenes Bild.
  Widget? _inhalt(L l, String offen) {
    final kind = switch (offen) {
      streifzugUhr => a.uhr(context),
      streifzugTisch => _tisch(),
      _ when offen.startsWith(StreifzugMarke.treffPraefix) => switch (_karteZu(offen)) {
        final k? => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            BefragungsKarte(sitzung: s, karte: k, onFrage: (f) => _frage(k, f), aktionen: _befragungsKnoepfe(k)),
            const SizedBox(height: MMass.s16),
            _impuls(l, k),
          ],
        ),
        null => null,
      },
      _ when offen.startsWith(StreifzugMarke.erkundePraefix) => switch (_welt?.erkundung.ort(offen.substring(StreifzugMarke.erkundePraefix.length))) {
        final o? => KeyedSubtree(key: ValueKey('streifzug-erkundung-${o.id}'), child: _entdeckt(o)),
        null => null,
      },
      _ => null,
    };
    if (kind == null) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        kind,
        const SizedBox(height: MMass.s16),
        Align(
          alignment: Alignment.centerRight,
          child: _zurueck(l, text: offen.startsWith(StreifzugMarke.erkundePraefix) ? l.streifzug_weiter_erkunden : null),
        ),
      ],
    );
  }

  /// Wo die Befragung stattfindet („am Brunnen“).
  String? _treffpunktVon(BefragungKarte k) {
    final e = _welt?.erkundung;
    return e?.treffpunkt(a.treffpunkte(e)[k.id] ?? '')?.anzeige;
  }

  BefragungKarte? _karteZu(String offen) => a.befragungen.where((b) => b.id == offen.substring(StreifzugMarke.treffPraefix.length)).firstOrNull;

  Widget _zurueck(L l, {String? text}) => PartyKnopf(key: const ValueKey('streifzug-schliessen'), text: text ?? l.streifzug_zur_karte, haupt: text != null, onPressed: schliessen);

  /// Uhr und Tisch: eine ganze Seite, danach geht es zurück auf die Karte.
  Widget _seite(L l, {required String titel, String? hinweis, bool weit = false, required Widget child}) => MKulisse(
    bild: 1 + a.runde,
    offen: 0.5,
    child: PartyRahmen(marke: s.ui('ui.allgemein.runde', {'nr': '${a.runde}'}), titel: titel, untertitel: hinweis, weit: weit, aktionen: [_zurueck(l)], child: child),
  );

  /// Worüber die Person gerade am Tisch spricht (nie Stichpunkte), je Gespräch eine Zeile.
  Widget _impuls(L l, BefragungKarte k) {
    final paare = [
      for (final t in a.tisch)
        if (t.rolle == k.rolle || t.partner == k.rolle) t,
    ].take(3).toList();
    final t = context.schrift;
    return Column(
      key: const ValueKey('streifzug-impuls'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l.streifzug_impuls_titel, style: t.marke),
        const SizedBox(height: MMass.s4),
        if (paare.isEmpty) Text(l.streifzug_impuls_leer, style: t.leise),
        for (final p in paare)
          Text.rich(
            key: ValueKey('impuls-${p.id}'),
            TextSpan(
              children: [
                TextSpan(
                  text: '${s.ui('ui.runde.paarung', {'sprecher': s.spielerName(p.rolle), 'partner': s.personAmTisch(p.partner)})}  ',
                  style: t.maschine.copyWith(fontSize: 15),
                ),
                TextSpan(text: p.thema, style: t.leise),
              ],
            ),
          ),
      ],
    );
  }

  /// Was es an einem Ort zu sehen gibt: der Name groß, die Beobachtungen nacheinander.
  Widget _entdeckt(ErkundungsOrt o) {
    final breit = widget.vollbild && MRahmen.doppelseite(context);
    final ruhig = MBewegung.ruhig(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MGanzwortText(o.titel, style: context.schrift.titel.copyWith(fontSize: breit ? 48 : 30, height: 1.05)),
        const SizedBox(height: MMass.s16),
        for (final (i, p) in a.erkundungsPunkte(o).indexed)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: ruhig ? 1 : 0, end: 1),
            duration: Duration(milliseconds: 700 + 650 * i),
            curve: Interval(i == 0 ? 0 : 1 - 700 / (700 + 650 * i), 1, curve: Curves.easeOut),
            builder: (context, wert, kind) => Opacity(
              opacity: wert,
              child: Transform.translate(offset: Offset(18 * (1 - wert), 0), child: kind),
            ),
            child: Padding(
              padding: const EdgeInsets.only(bottom: MMass.s12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(left: BorderSide(color: context.farben.signal, width: 5)),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: MMass.s16),
                  child: Text(p, style: context.schrift.erzaehler.copyWith(fontSize: breit ? 25 : 19, height: 1.34)),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Eine Frage. Reihum antwortet die Person aus ihrem Spickzettel: Das Gerät geht kurz verdeckt zu ihr.
  void _frage(BefragungKarte k, int frage) {
    a.befragen(k.id, frage);
    if (a.reihum && k.mensch) {
      setState(() {
        _vorbereitet = k.rolle;
        _befragt = k.id;
      });
    }
  }

  List<Widget> _befragungsKnoepfe(BefragungKarte k) => [
    if (k.gefragt && k.mensch && !k.erledigt) ...[
      if (a.reihum)
        PartyKnopf(
          text: s.ui('ui.befragung.antwort_zeigen'),
          haupt: false,
          onPressed: () => setState(() {
            _vorbereitet = k.rolle;
            _befragt = k.id;
          }),
        ),
      Semantics(
        container: true,
        identifier: 'befragung-beantwortet-${k.id}',
        child: MKnopf(text: s.ui('ui.befragung.beantwortet'), onPressed: () => a.befragungErledigt(k.id)),
      ),
    ],
  ];

  /// Reihum: wer am Tisch mit wem worüber spricht, und die Spickzettel je Person.
  Widget _tisch() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      MSpalten(
        abstand: MMass.s12,
        ab: 620,
        kinder: [for (final t in a.tisch) TischZeile(sitzung: s, paarung: t)],
      ),
      const SizedBox(height: MMass.s24),
      Abschnittstitel(s.ui('ui.befragung.spickzettel'), hinweis: s.ui('ui.befragung.spickzettel_hinweis')),
      PersonenGitter(
        anzahl: s.besetzt.length,
        wunsch: 132,
        hoechstens: 7,
        bauen: (context, i, breite) => PersonenKachel(
          key: ValueKey('spickzettel-${s.besetzt[i]}'),
          look: s.figurAussehen(s.besetzt[i]),
          farbe: s.figurFarbe(s.besetzt[i]),
          name: s.spielerName(s.besetzt[i]),
          breite: breite,
          verhaeltnis: 1.12,
          onTap: () => setState(() {
            _vorbereitet = s.besetzt[i];
            _befragt = null;
          }),
        ),
      ),
    ],
  );

  // ---------------------------------------------------------------- Reihum verdeckt

  /// Zwischenstufe: Das Gerät geht an diese Person; erst ihr Knopf öffnet den Zettel.
  Widget _zwischenstufe(String rolle) {
    final name = s.spielerName(rolle);
    return GeraetAn(
      sitzung: s,
      rolle: rolle,
      marke: '${s.ui('ui.allgemein.runde', {'nr': '${a.runde}'})}  ·  ${s.rundenName}',
      text: s.ui(_befragt != null ? 'ui.befragung.geraet' : 'ui.verdeckt.weitergeben', {'name': name}),
      zeigen: s.ui('ui.verdeckt.frage', {'name': name}),
      onZeigen: () {
        setState(() => _vorbereitet = null);
        s.zeigeVerdeckt(rolle);
      },
      onZurueck: () => setState(() {
        _vorbereitet = null;
        _befragt = null;
      }),
    );
  }

  /// Zudecken; kam der Blick von einer Befragung, ist sie damit beantwortet.
  void _zudecken(String rolle) {
    final id = _befragt;
    setState(() => _befragt = null);
    s.verdecken();
    if (id != null && s.befragungVon(rolle)?.id == id) a.befragungErledigt(id);
  }
}

/// Zeichen der Orte zum Erkunden; was hier fehlt, bekommt die Lupe über der Welt.
const _ortZeichen = {
  'ek_brunnen': Icons.water_drop_rounded,
  'ek_einfahrtstor': Icons.door_sliding_rounded,
  'ek_hofbank': Icons.weekend_rounded,
  'ek_beet': Icons.local_florist_rounded,
  'ek_gartenbank': Icons.weekend_rounded,
  'ek_baum': Icons.park_rounded,
  'ek_standuhr': Icons.watch_later_rounded,
  'ek_buecherwand': Icons.auto_stories_rounded,
  'ek_herd': Icons.soup_kitchen_rounded,
  'ek_schreibtisch': Icons.history_edu_rounded,
  'ek_turmtruhe': Icons.inventory_2_rounded,
  'ek_ausblick': Icons.landscape_rounded,
  'ek_wehrgang_ende': Icons.fort_rounded,
  'ek_windfang': Icons.air_rounded,
  'ek_gewoelbe': Icons.foundation_rounded,
};

/// Ein Ziel im Schloss: ein Treffen (mit Gesicht), ein Ort oder eine Seite (mit Zeichen).
class _Ziel {
  const _Ziel({
    required this.kennung,
    required this.name,
    required this.unter,
    this.stand,
    this.sprich,
    this.look,
    this.farbe,
    this.icon = Icons.travel_explore_rounded,
    required this.onTap,
  });

  final String kennung;
  final String name;
  final String unter;

  /// „Pflicht“, „Freie Wahl“, „Antwort steht noch aus“.
  final String? stand;

  /// Ganzer Satz für den Bildschirmleser.
  final String? sprich;
  final LookDef? look;
  final Color? farbe;
  final IconData icon;
  final VoidCallback onTap;
}

/// Reihum nach dem Deckel: Die Zeit gehört dem Tisch (R17, drei Stichpunkte).
class _DeckelHinweis extends StatelessWidget {
  const _DeckelHinweis({required this.titel, required this.punkte});

  final String titel;
  final List<String> punkte;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: const ValueKey('streifzug-deckel'),
    decoration: BoxDecoration(
      border: Border(left: BorderSide(color: context.farben.signal, width: 5)),
    ),
    child: Padding(
      padding: const EdgeInsets.only(left: MMass.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(titel, style: context.schrift.ueberschrift.copyWith(fontSize: 21)),
          const SizedBox(height: MMass.s4),
          for (final p in punkte) Text(p, style: context.schrift.text),
        ],
      ),
    ),
  );
}

/// Die Restzeit der Rundenuhr in einer Zeile. Steht sie noch, startet ein Tipp sie; läuft sie,
/// zeigt er die ganze Uhr.
class _UhrKurz extends StatefulWidget {
  const _UhrKurz({super.key, required this.uhr, required this.jetzt, required this.text, required this.startText, this.onStart, required this.onTap});

  final RundenUhr uhr;
  final int Function() jetzt;
  final String Function(String zeit) text;
  final String startText;
  final VoidCallback? onStart;
  final VoidCallback onTap;

  @override
  State<_UhrKurz> createState() => _UhrKurzState();
}

class _UhrKurzState extends State<_UhrKurz> {
  Timer? _takt;

  @override
  void initState() {
    super.initState();
    _pruefen();
  }

  @override
  void didUpdateWidget(_UhrKurz alt) {
    super.didUpdateWidget(alt);
    _pruefen();
  }

  @override
  void dispose() {
    _takt?.cancel();
    super.dispose();
  }

  void _pruefen() {
    final soll = widget.uhr.laeuft && !widget.uhr.abgelaufen(widget.jetzt());
    if (soll && _takt == null) {
      _takt = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {});
        Musikregie.instanz.uhr(widget.uhr.rest(widget.jetzt()));
        if (widget.uhr.abgelaufen(widget.jetzt())) {
          _takt?.cancel();
          _takt = null;
        }
      });
    } else if (!soll) {
      _takt?.cancel();
      _takt = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rest = widget.uhr.rest(widget.jetzt()) ~/ 1000;
    final zeit = '${rest ~/ 60}:${(rest % 60).toString().padLeft(2, '0')}';
    final f = context.farben;
    final start = widget.onStart;
    return Semantics(
      button: true,
      label: start == null ? widget.text(zeit) : widget.startText,
      excludeSemantics: true,
      child: Material(
        color: start == null ? f.flaeche.withValues(alpha: 0.86) : f.signal,
        shape: MSchraege(schraege: 11, side: BorderSide(color: start == null ? Colors.white.withValues(alpha: 0.28) : f.signal)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: start ?? widget.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 24, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(start == null ? Icons.timer_outlined : Icons.play_arrow_rounded, size: 21, color: start == null ? f.akzent : f.signalAuf),
                  const SizedBox(width: 6),
                  Text(zeit, style: MRohSchrift.knopf.copyWith(fontSize: 21, color: start == null ? MRoh.papier : f.signalAuf)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
