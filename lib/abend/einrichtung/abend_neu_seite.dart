import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/runden.dart' show Abendfassung, AbstecherOrt, KartenKatalog, Sitz, TischVorrat;
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../detektei/filmplakat.dart';
import '../../detektei/akten.dart';
import '../../karten/katalog_laden.dart';
import '../../karten/widgets/deck_zeile.dart';
import '../../klang/regie.dart';
import '../../l10n/lookup.dart';
import '../../meta/meta_store.dart';
import '../../netz/ablage_prefs.dart';
import '../../party/daten.dart';
import '../../party/sitzung.dart';
import '../../stil/mappe/assistent_formular.dart';
import '../../stil/stil.dart';
import '../abend_halter.dart';
import '../abend_speicher.dart';
import '../nachspiel.dart';
import '../online/gastgeber_dienst.dart';
import '../online/online_halter.dart';
import '../rollen_uebersicht.dart';
import 'abschnitte.dart';
import 'klasse_zeile.dart';

/// Spielweise eines Abends. Sie wird im Assistenten vor den Einstellungen gewählt.
enum Spielweise {
  /// Du ermittelst allein, Bots spielen die Gäste.
  solo,

  /// Ein Gerät geht reihum.
  reihum,

  /// Jede Person am eigenen Gerät: online über einen Raumcode, ein Gerät führt.
  eigene,
}

/// Schritte des Assistenten.
enum _Schritt { akte, spielweise, einstellungen, start }

/// Eine geladene Akte samt Sitzung und Einstellungen.
class _Geladen {
  _Geladen(this.akteId, this.sitzung, this.werte, this.abstecher);

  final String akteId;
  final PartySitzung sitzung;
  final EinrichtungsWerte werte;

  /// Erkundungsorte der Akte (leer, wenn die Akte keine hat).
  final List<AbstecherOrt> abstecher;
}

/// Assistent für einen neuen Abend (Route `/abend/neu`): Akte, Spielweise,
/// Einstellungen, Start. Der Start richtet die Sitzung ein und öffnet `/abend`.
///
/// „Zum Drucken“ (Spielart einer druckbaren Akte, nur reihum) richtet keinen
/// Abend ein (E17): Die App begleitet das Kammerspiel nicht. Die Einstellungen
/// zeigen dann nur die Wahl der Spielart, der Start fasst zusammen, und sein
/// Knopf „Zur Druckmappe“ öffnet die Druckmappe der Akte.
class AbendNeuSeite extends StatefulWidget {
  const AbendNeuSeite({super.key, this.akteId, this.weise, this.leute});

  /// Vorgewählte Akte (von der Akte-Seite); der Assistent beginnt dann bei der Spielweise.
  final String? akteId;

  /// Schon gewählte Spielweise (von der Abendkasse); der Assistent beginnt dann bei den Einstellungen.
  final Spielweise? weise;

  /// So viele sitzen am Tisch, die ermittelnde Person mitgezählt.
  final int? leute;

  @override
  State<AbendNeuSeite> createState() => _AbendNeuSeiteState();
}

class _AbendNeuSeiteState extends State<AbendNeuSeite> {
  List<AkteInfo>? _akten;
  bool _aktenFehler = false;
  _Schritt _schritt = _Schritt.akte;
  String? _akteId;
  String? _blick;
  Spielweise? _weise;

  _Geladen? _geladen;
  String? _ladeId;
  bool _ladeFehler = false;
  bool _uebergeben = false;

  /// Der Raum für „Jeder am eigenen Gerät“ wird gerade geöffnet.
  bool _oeffnet = false;
  bool _oeffnenFehler = false;

  /// Katalog der Sammelkarten für die Zeile „Deck für diesen Abend“ (null, solange er lädt).
  KartenKatalog? _katalog;

  @override
  void initState() {
    super.initState();
    _akteId = widget.akteId;
    if (_akteId != null) _weise = widget.weise;
    _leseAkten();
    _leseKatalog();
  }

  Future<void> _leseKatalog() async {
    try {
      final k = await kartenBereit(context.read<MetaStore>());
      if (mounted) setState(() => _katalog = k);
    } catch (e, st) {
      // Ohne Katalog läuft der Abend ohne Karten weiter.
      debugPrint('ABEND karten fehler $e\n$st');
    }
  }

  Future<void> _leseAkten() async {
    if (_aktenFehler) setState(() => _aktenFehler = false);
    try {
      final liste = await AktenKatalog.laden();
      if (!mounted) return;
      setState(() {
        _akten = liste;
        final bekannt = liste.any((a) => a.id == _akteId);
        if (bekannt) {
          // Von der Akte-Seite: Akte steht fest, weiter bei der Spielweise. Die Abendkasse weiß auch die schon.
          _schritt = _weise == null ? _Schritt.spielweise : _Schritt.einstellungen;
          _sichereLaden();
        } else {
          _akteId = liste.isEmpty ? null : liste.first.id;
        }
      });
    } catch (e, st) {
      debugPrint('ABEND akten fehler $e\n$st');
      if (mounted) setState(() => _aktenFehler = true);
    }
  }

  AkteInfo? get _akte => _akten?.where((a) => a.id == _akteId).firstOrNull;

  /// Die Akte, über der gerade der Zeiger oder die Wahl der Tasten steht; sonst die gewählte.
  AkteInfo? get _betrachtet => _akten?.where((a) => a.id == _blick).firstOrNull ?? _akte;

  void _blicke(String id, bool drauf) {
    final neu = drauf ? id : (_blick == id ? null : _blick);
    if (neu != _blick) setState(() => _blick = neu);
  }

  /// Lädt die gewählte Akte (einmal je Akte) und baut Sitzung und Einstellungen.
  void _sichereLaden() {
    final id = _akteId;
    if (id == null || _geladen?.akteId == id || _ladeId == id) return;
    _verwerfeGeladene();
    _ladeId = id;
    _ladeFehler = false;
    Future.wait<Object>([PartyDaten.laden(rootBundle, fall: id), ladeAbstecher(id)])
        .then((r) {
          if (!mounted || _ladeId != id) return;
          final s = PartySitzung(r[0] as PartyDaten);
          // Eine Druckfassung gibt es nur für Akten mit Druckmappe.
          final druckbar = _akten?.where((a) => a.id == id).firstOrNull?.druckbar ?? false;
          // Die Gästeliste der Akte (Steckbrief-Seite, M5) füllt Personenzahl und Namen vor.
          final meta = context.read<MetaStore>();
          final werte = EinrichtungsWerte(s, druckbar: druckbar, gaeste: meta.gaesteliste(id))
            ..solo = _weise == Spielweise.solo
            ..zufallscode = () => neuerFallCode(meta.akten[id] ?? const AkteStand(), s.kanon.pfade);
          // Eine Person ermittelt, alle anderen bekommen eine Rolle.
          if (widget.leute case final n? when _weise == Spielweise.reihum && id == widget.akteId) werte.setzeRollen(n - 1);
          // Der Fußbereich hängt vom Fall-Code ab: bei jeder Eingabe neu zeichnen.
          werte.addListener(_werteGeaendert);
          setState(() => _geladen = _Geladen(id, s, werte, r[1] as List<AbstecherOrt>));
          _alsDuSelbst(werte);
        })
        .catchError((Object e, StackTrace st) {
          debugPrint('ABEND laden fehler $e\n$st');
          if (mounted && _ladeId == id) setState(() => _ladeFehler = true);
        });
  }

  void _werteGeaendert() {
    if (mounted) setState(() {});
  }

  void _verwerfeGeladene() {
    final g = _geladen;
    _geladen = null;
    _ladeId = null;
    if (g != null) {
      g.werte.dispose();
      g.sitzung.dispose();
    }
  }

  @override
  void dispose() {
    final g = _geladen;
    if (g != null) {
      g.werte.dispose();
      // Eine übergebene Sitzung gehört schon dem Abend.
      if (!_uebergeben) g.sitzung.dispose();
    }
    super.dispose();
  }

  /// Wer dieselbe Karte noch einmal drückt, meint „Weiter“: So reicht am PC und am Controller eine Taste.
  void _waehleAkte(String id) {
    if (id == _akteId) return _weiter();
    setState(() {
      _akteId = id;
      _verwerfeGeladene();
    });
  }

  /// Allein ermittelst du selbst: Name und Anrede kommen aus deinem Profil. Am Tisch ermittelt vielleicht jemand anders,
  /// dort bleibt das Feld leer.
  void _alsDuSelbst(EinrichtungsWerte werte) {
    final meta = context.read<MetaStore>(), name = (meta.name ?? '').trim(), feld = werte.detektivName;
    if (_weise == Spielweise.solo) {
      if (feld.text.trim().isEmpty) feld.text = name;
      if (meta.hasLoadout) werte.setzeDetektiv(meta.loadout.gesicht.weich ? 'w' : 'm');
    } else if (feld.text == name) {
      feld.clear();
    }
  }

  void _waehleWeise(Spielweise w) {
    if (w == _weise) return _weiter();
    _weise = w;
    final werte = _geladen?.werte;
    werte?.solo = w == Spielweise.solo;
    if (werte != null) _alsDuSelbst(werte);
    // Zum Drucken gibt es nur reihum (Solo setzt es selbst zurück): online nie.
    if (w == Spielweise.eigene && werte?.spielart == Spielart.druck) werte!.setzeSpielart(Spielart.bildschirm);
    setState(() {});
  }

  /// „Zum Drucken“ gewählt (E17): Der Assistent führt zur Druckmappe der Akte,
  /// statt einen Abend einzurichten.
  bool get _zurDruckmappe => _weise == Spielweise.reihum && (_geladen?.werte.druck ?? false);

  bool get _kannWeiter => switch (_schritt) {
    _Schritt.akte => _akte != null,
    _Schritt.spielweise => _weise != null,
    // Zum Drucken zählt kein Fall-Code: Die Druckmappe kennt keinen.
    _Schritt.einstellungen => _geladen != null && (_zurDruckmappe || _geladen!.werte.codeOk),
    _Schritt.start => _geladen != null,
  };

  void _weiter() {
    if (!_kannWeiter) return;
    final naechster = _Schritt.values[(_schritt.index + 1).clamp(0, _Schritt.values.length - 1)];
    _geladen?.werte.solo = _weise == Spielweise.solo;
    setState(() {
      _schritt = naechster;
      if (naechster.index >= _Schritt.spielweise.index) _sichereLaden();
    });
  }

  void _zurueck() {
    if (_schritt == _Schritt.akte) {
      context.go(Routes.start);
    } else {
      setState(() => _schritt = _Schritt.values[_schritt.index - 1]);
    }
  }

  /// Startknopf: wie der alte Einrichtungsbildschirm richtet er die Sitzung ein
  /// ([EinrichtungsWerte.starten]) und übergibt sie dem Abend. Zum Drucken
  /// beginnt kein Abend: Der Knopf „Zur Druckmappe“ öffnet die Druckmappe der
  /// Akte (E17); ein abgelegter Abend bleibt unberührt.
  void _starten() {
    final g = _geladen;
    if (g == null || _weise == null || _uebergeben) return;
    if (_zurDruckmappe) {
      context.go(Routes.druckmappeVon(g.akteId));
      return;
    }
    if (_weise == Spielweise.eigene) {
      unawaited(_raumOeffnen());
      return;
    }
    unawaited(_abendBeginnen(g));
  }

  /// Solo und reihum: Liegt noch ein unterbrochener Abend ab, ersetzt der neue
  /// ihn; das fragt die Karteikarte vorher. Dann wie gehabt einrichten und
  /// dem Abend übergeben.
  Future<void> _abendBeginnen(_Geladen g) async {
    final abgelegt = await AbendSpeicher.lesen() != null;
    if (!mounted || _uebergeben) return;
    if (abgelegt) {
      final l = L.of(context);
      final ja = await frageKarteikarte(context, titel: l.abend_ersetzen_titel, text: l.abend_ersetzen_text, ja: l.abend_ersetzen_ja, nein: l.abend_ersetzen_nein);
      if (!ja || !mounted || _uebergeben) return;
    }
    g.werte.solo = _weise == Spielweise.solo;
    // Das Deck des Geräts ist der Kartenvorrat des Abends (Solo wie reihum);
    // die Erkundungsorte gehören zur Akte. Beides gilt vor der Einrichtung.
    final katalog = _katalog;
    g.sitzung.kartenAnlegen(vorrat: katalog == null ? null : TischVorrat.aus(context.read<MetaStore>().deck, katalog), abstecher: g.abstecher);
    g.werte.starten();
    _uebergeben = true;
    context.read<AbendHalter>().uebernehmen(g.sitzung);
    context.go(Routes.abend);
  }

  /// „Jeder am eigenen Gerät“: Raum und Schlüssel anlegen und in die Lobby
  /// wechseln. Das Relais wird erst dort verbunden.
  Future<void> _raumOeffnen() async {
    final g = _geladen;
    if (g == null || _oeffnet) return;
    final meta = context.read<MetaStore>();
    final online = context.read<OnlineHalter>();
    final router = GoRouter.of(context);
    final standardName = L.of(context).name_default;
    setState(() {
      _oeffnet = true;
      _oeffnenFehler = false;
    });
    try {
      final katalog = _katalog ?? await kartenBereit(meta);
      final name = (meta.name ?? '').trim();
      final dienst = await GastgeberDienst.neu(
        daten: g.sitzung.daten,
        akteId: g.akteId,
        name: name.isEmpty ? standardName : name,
        detektiv: g.werte.detektiv,
        ablage: const AblagePrefs(),
        abstecher: g.abstecher,
        katalog: katalog,
        fallCodeEingabe: g.werte.fallCode,
        detektivName: g.werte.detektivName.text.trim(),
        sitz: g.werte.mitErzaehler ? g.werte.platz : Sitz.detektiv,
        minuten: g.werte.minuten,
        stimme: g.werte.stimme,
        fassung: g.werte.langfassung ? g.werte.fassung : Abendfassung.kurz,
        einstimmung: g.werte.einstimmungAn,
        einfluss: g.werte.einflussAn,
        kombinieren: g.werte.kombinieren,
      );
      if (!mounted) {
        await dienst.schliessen();
        return;
      }
      online.uebernehmeDienst(dienst);
      router.go(Routes.abendLobby);
    } catch (e, st) {
      debugPrint('ABEND raum fehler $e\n$st');
      if (mounted) setState(() => _oeffnenFehler = true);
    } finally {
      if (mounted) setState(() => _oeffnet = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final nummer = _schritt.index + 1;
    final namen = [l.abend_schritt_akte, l.abend_schritt_spielweise, l.abend_schritt_einstellungen, l.abend_schritt_start];
    final (titel, untertitel) = switch (_schritt) {
      _Schritt.akte => (l.abend_akte_titel, l.abend_akte_hinweis),
      _Schritt.spielweise => (l.abend_spielweise_titel, l.abend_spielweise_hinweis),
      _Schritt.einstellungen => (
        l.abend_einstellungen_titel,
        _weise == Spielweise.eigene
            ? l.online_einstellungen_hinweis
            : _zurDruckmappe
            ? l.abend_einstellungen_druck_hinweis
            : _geladen?.sitzung.ui(_weise == Spielweise.solo ? 'ui.solo.einrichtung' : 'ui.einrichtung.hinweis'),
      ),
      _Schritt.start => (l.abend_start_titel, _zurDruckmappe ? l.abend_start_druck_hinweis : l.abend_start_hinweis),
    };
    final letzter = _schritt == _Schritt.start;
    // Der Startknopf: online öffnet er den Raum, zum Drucken die Druckmappe, sonst beginnt der Abend.
    final (startText, startIcon) = _weise == Spielweise.eigene
        ? (l.online_raum_oeffnen, Icons.meeting_room_outlined)
        : _zurDruckmappe
        ? (l.abend_zur_druckmappe, Icons.print_outlined)
        : (l.abend_start, Icons.play_arrow_rounded);
    // Beim Wählen zeigt der Raum hinter der Seite schon die Akte unter dem Zeiger.
    final bild = _schritt == _Schritt.akte ? _betrachtet?.id : _akteId;
    final seite = AkteThema(
      akte: bild ?? '',
      child: Builder(
        // Die Zurück-Taste (Android) geht wie der Knopf einen Schritt zurück, statt die App zu verlassen.
        builder: (context) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _zurueck();
          },
          child: Scaffold(
            backgroundColor: MFarben.von(context).grund,
            body: MKulisse(
              bild: letzter ? 1 : _schritt.index + 1,
              offen: letzter ? 0.85 : 0.5,
              child: MRahmen(
                marke: l.abend_schritt(nummer, _Schritt.values.length),
                titel: titel,
                untertitel: untertitel,
                linkeSpalte: switch (_schritt == _Schritt.akte ? _betrachtet : _akte) {
                  final akte? when MRahmen.doppelseite(context) =>
                    _schritt == _Schritt.akte ? _AkteVorschau(akte: akte) : _GewaehlteAkte(akte: akte, weise: letzter ? null : _weiseName(l)),
                  _ => null,
                },
                // Die Schritte als Registerreiter der Fallmappe.
                kopf: MRegisterSchritte(namen: namen, aktuell: _schritt.index, semantik: '${l.abend_schritt(nummer, namen.length)}: ${namen[_schritt.index]}'),
                aktionen: [
                  MKnopf(text: _schritt == _Schritt.akte ? l.common_cancel : l.common_back, art: MKnopfArt.zweit, onPressed: _zurueck),
                  MKnopf(
                    text: letzter ? startText : l.abend_weiter,
                    icon: letzter ? startIcon : null,
                    // „Zur Druckmappe“ bräche am kleinen Handy mit großer Schrift sonst mitten im Wort.
                    ganzeWorte: true,
                    onPressed: _kannWeiter && !_oeffnet ? (letzter ? _starten : _weiter) : null,
                  ),
                ],
                child: AnimatedSwitcher(
                  duration: MBewegung.normal(context),
                  layoutBuilder: (aktuell, vorher) => Stack(alignment: Alignment.topCenter, children: [...mVorher(aktuell, vorher), ?aktuell]),
                  child: KeyedSubtree(key: ValueKey(_schritt), child: _inhalt(context, l)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // Schon beim Einrichten läuft die Musik der gewählten Akte.
    return AktenMusik(akte: _akteId, child: seite);
  }

  String? _weiseName(L l) => switch (_weise) {
    Spielweise.solo => l.abend_spielweise_solo,
    Spielweise.eigene => l.abend_spielweise_eigene,
    Spielweise.reihum => l.abend_spielweise_reihum,
    null => null,
  };

  Widget _inhalt(BuildContext context, L l) {
    switch (_schritt) {
      case _Schritt.akte:
        final akten = _akten;
        if (_aktenFehler) return _Fehler(text: l.detektei_akten_fehler, nochmal: _leseAkten);
        if (akten == null) return _Laedt(text: l.appLoading);
        List<Widget> wahl(double breite) => [
          for (var i = 0; i < akten.length; i++)
            MouseRegion(
              onEnter: (_) => _blicke(akten[i].id, true),
              onExit: (_) => _blicke(akten[i].id, false),
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onFocusChange: (drauf) => _blicke(akten[i].id, drauf),
                child: _AkteWahl(akte: akten[i], breite: breite, gewaehlt: akten[i].id == _akteId, onTap: () => _waehleAkte(akten[i].id)),
              ),
            ),
        ];
        return LayoutBuilder(
          builder: (context, box) {
            // Alle Plakate auf einen Blick: am PC vier nebeneinander, am Handy zwei.
            final spalten = (box.maxWidth / 190).round().clamp(2, 4);
            const luecke = 14.0;
            final breite = ((box.maxWidth - luecke * (spalten - 1)) / spalten).floorToDouble();
            return Wrap(spacing: luecke, runSpacing: luecke, children: wahl(breite));
          },
        );
      case _Schritt.spielweise:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _WeiseKarte(
              icon: Icons.smart_toy_outlined,
              titel: l.abend_spielweise_solo,
              text: l.abend_spielweise_solo_text,
              gewaehlt: _weise == Spielweise.solo,
              onTap: () => _waehleWeise(Spielweise.solo),
            ),
            _WeiseKarte(
              icon: Icons.groups_2_outlined,
              titel: l.abend_spielweise_reihum,
              text: l.abend_spielweise_reihum_text,
              gewaehlt: _weise == Spielweise.reihum,
              onTap: () => _waehleWeise(Spielweise.reihum),
            ),
            _WeiseKarte(
              icon: Icons.devices_outlined,
              titel: l.abend_spielweise_eigene,
              text: l.abend_spielweise_eigene_text,
              gewaehlt: _weise == Spielweise.eigene,
              onTap: () => _waehleWeise(Spielweise.eigene),
            ),
            // Wer an welchem Platz was tut (M3), für die gewählte Spielweise.
            Align(
              alignment: Alignment.centerLeft,
              child: RollenUebersichtKnopf(
                weise: _weise ?? Spielweise.reihum,
                // Die Akte lädt ab diesem Schritt; Altakten kennen keinen Erzähler.
                mitErzaehler: _geladen?.sitzung.daten.mitErzaehlerSitz ?? true,
                // Vorgeschichte und Vorstellung (A-063), wenn der Abend sie spielt.
                mitEinstimmung: _geladen?.werte.einstimmungAn ?? false,
                detektivWort: switch (_geladen?.sitzung) {
                  final s? when s.hatText('ui.allgemein.detektiv') => s.text('ui.allgemein.detektiv'),
                  _ => null,
                },
                einfluss: _geladen?.werte.einflussAn ?? false,
              ),
            ),
          ],
        );
      case _Schritt.einstellungen:
        if (_ladeFehler) {
          return _Fehler(
            text: l.abend_fehler,
            nochmal: () => setState(() {
              _ladeId = null;
              _sichereLaden();
            }),
          );
        }
        final g = _geladen;
        if (g == null) return _Laedt(text: l.abend_laedt);
        return EinrichtungsAbschnitte(werte: g.werte, online: _weise == Spielweise.eigene, zurDruckmappe: true);
      case _Schritt.start:
        final g = _geladen;
        final akte = _akte;
        if (g == null || akte == null) return _Laedt(text: l.abend_laedt);
        // Zum Drucken (E17): Akte und Spielart; Klasse, Deck und Belohnung gehören zu einem Abend in der App.
        if (_zurDruckmappe) {
          return _Bereit(akte: akte, felder: [(l.abend_start_spielweise, g.sitzung.ui('ui.einrichtung.spiel_druck'))]);
        }
        return ListenableBuilder(
          listenable: g.werte,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Bereit(
                akte: akte,
                felder: [
                  (l.abend_start_spielweise, _weiseName(l) ?? l.abend_spielweise_reihum),
                  // Online legt die Lobby die Rollen fest, sobald klar ist, wer mitspielt.
                  if (_weise != Spielweise.eigene) (l.abend_start_personen, '${g.werte.rollen}'),
                  if (_weise != Spielweise.solo) (l.abend_start_dauer, l.common_minutes(g.werte.minuten)),
                  // Kurzer oder langer Abend und seine Länge (M7b), nur Akten mit Langfassung.
                  if (g.werte.langfassung) (l.abend_start_fassung, g.werte.fassung.istLang ? l.abend_fassung_lang : l.abend_fassung_kurz),
                  // Vorgeschichte und Vorstellung (A-063), nur Akten mit Einstimmung.
                  if (g.werte.hatEinstimmung) (l.abend_start_einstimmung, g.werte.einstimmung ? l.abend_einstimmung_an : l.abend_einstimmung_aus),
                  // „Dein Moment“ (Finale §3), nur Akten mit Regeln.
                  if (g.werte.einflussMoeglich) (l.abend_start_moment, g.werte.einflussAn ? l.abend_moment_an : l.abend_moment_aus),
                  if (g.werte.abendMinutenCa case final ca? when _weise != Spielweise.solo) (l.abend_start_laenge, l.abend_ca_minuten(ca)),
                  // Rollen am Tisch (M3): reihum der Erzähler, online der eigene Platz.
                  if (g.werte.mitErzaehler && _weise == Spielweise.reihum)
                    (l.abend_start_erzaehler, g.werte.erzaehlerName.text.trim().isEmpty ? l.abend_start_ohne : g.werte.erzaehlerName.text.trim()),
                  if (g.werte.mitErzaehler && _weise == Spielweise.eigene)
                    (l.abend_start_platz, g.werte.platz == Sitz.erzaehler ? l.abend_platz_erzaehler : l.abend_platz_detektiv),
                ],
              ),
              const SizedBox(height: MMass.s32),
              // Die Klasse wirkt auf der Karte (Akten mit Klassen) und bestimmt die Karte der
              // Belohnung; das Deck liegt am Abend als gemeinsame Hilfe auf dem Tisch.
              // Die Klasse reist mit dem Detektiv-Sitz (M6.4): Liest der Gastgeber vor, wählt sie der Gast-Detektiv.
              if (!(_weise == Spielweise.eigene && g.werte.mitErzaehler && g.werte.platz == Sitz.erzaehler)) ...[
                KlasseZeile(karte: akte.hat('klassen'), katalog: _katalog),
                const SizedBox(height: MMass.s24),
              ],
              DeckZeile(katalog: _katalog, onAendern: () => context.push(Routes.sammlungDeck)),
              if (_weise == Spielweise.eigene) ...[
                const SizedBox(height: MMass.s24),
                MBlatt(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Text(
                    '${l.online_start_hinweis} ${!g.werte.mitErzaehler
                        ? l.abend_platz_hinweis_allein
                        : g.werte.platz == Sitz.erzaehler
                        ? l.abend_platz_hinweis_erzaehler
                        : l.abend_platz_hinweis_detektiv}',
                    style: MPapierSchrift.text,
                  ),
                ),
                if (_oeffnenFehler) ...[const SizedBox(height: MMass.s16), _Fehler(text: l.online_oeffnen_fehler, nochmal: _raumOeffnen)],
              ],
            ],
          ),
        );
    }
  }
}

/// Eine Akte zur Wahl: ihr Filmplakat, die gewählte hell gerahmt mit Haken. Für den
/// Bildschirmleser eine Auswahl mit dem Titel als Beschriftung und dem Untertitel als Hinweis.
class _AkteWahl extends StatelessWidget {
  const _AkteWahl({required this.akte, required this.gewaehlt, required this.breite, required this.onTap});

  final AkteInfo akte;
  final bool gewaehlt;
  final double breite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: gewaehlt,
    label: akte.titel,
    hint: akte.untertitel,
    onTap: onTap,
    excludeSemantics: true,
    child: MTipp(
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: 1,
        duration: MBewegung.schnell(context),
        child: Filmplakat(akte: akte.id, titel: akte.titel, breite: breite, gewaehlt: gewaehlt, geloest: gewaehlt),
      ),
    ),
  );
}

/// Eine Spielweise zur Wahl: links das Sinnbild auf einem schrägen Feld, daneben Name und
/// Beschreibung. Die gewählte steht im Signalton.
class _WeiseKarte extends StatelessWidget {
  const _WeiseKarte({required this.icon, required this.titel, required this.text, required this.gewaehlt, required this.onTap});

  final IconData icon;
  final String titel;
  final String text;
  final bool gewaehlt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s12),
      child: Semantics(
        button: true,
        selected: gewaehlt,
        label: titel,
        hint: text,
        onTap: onTap,
        excludeSemantics: true,
        child: MBlatt(
          onTap: onTap,
          hervorgehoben: gewaehlt,
          padding: EdgeInsets.zero,
          child: LayoutBuilder(
            builder: (context, box) {
              // Schmal oder mit großer Schrift steht das Sinnbild über dem Text.
              final skala = math.max(1.0, MediaQuery.textScalerOf(context).scale(1));
              final schmal = box.maxWidth < 270 * skala;
              final bild = AnimatedContainer(
                duration: MBewegung.schnell(context),
                decoration: ShapeDecoration(
                  color: gewaehlt ? f.signal : f.akzent.withValues(alpha: 0.16),
                  shape: MSchraege(schraege: schmal ? 8 : 18),
                ),
                width: schmal ? 72 : 104,
                height: schmal ? 44 : null,
                child: Icon(icon, size: schmal ? 28 : 42, color: gewaehlt ? f.signalAuf : f.akzent),
              );
              final worte = Padding(
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MGanzeWorte(titel, stil: MPapierSchrift.ueberschrift),
                    const SizedBox(height: MMass.s4),
                    Text(text, style: MPapierSchrift.text),
                  ],
                ),
              );
              if (schmal) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [bild, worte]);
              return Stack(
                children: [
                  Positioned(left: 0, top: 0, bottom: 0, child: bild),
                  Padding(padding: const EdgeInsets.only(left: 104), child: worte),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Der Start als Vorspann: der Schriftzug der Akte, darunter die Angaben des Abends.
class _Bereit extends StatelessWidget {
  const _Bereit({required this.akte, required this.felder});

  final AkteInfo akte;

  /// Feldname und Wert in Lesereihenfolge.
  final List<(String, String)> felder;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    // Am breiten Bildschirm steht der Schriftzug schon links.
    final kopf = !MRahmen.doppelseite(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (kopf) ...[
          MAktentitel(akte: akte.id, titel: akte.titel, groesse: 58),
          if (akte.untertitel.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: MMass.s8),
              child: Text(akte.untertitel, style: MPapierSchrift.erzaehler),
            ),
          const SizedBox(height: MMass.s20),
        ],
        LayoutBuilder(
          builder: (context, box) {
            final skala = math.max(1.0, MediaQuery.textScalerOf(context).scale(1));
            final spalten = (box.maxWidth / (190 * skala)).floor().clamp(1, 3);
            final breite = ((box.maxWidth - MMass.s20 * (spalten - 1)) / spalten).floorToDouble();
            return Wrap(
              spacing: MMass.s20,
              runSpacing: MMass.s20,
              children: [
                for (final (name, wert) in felder)
                  Container(
                    key: ValueKey('bereit-$name'),
                    width: breite,
                    padding: const EdgeInsets.only(left: 12),
                    decoration: BoxDecoration(
                      border: Border(left: BorderSide(color: f.signal, width: 4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: MPapierSchrift.leise),
                        MGanzeWorte(wert, stil: MPapierSchrift.ueberschrift),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Ladeanzeige; bei „Bewegung reduzieren“ ohne drehenden Kreis.
class _Laedt extends StatelessWidget {
  const _Laedt({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: MMass.s32),
    child: Column(
      children: [
        if (!MBewegung.ruhig(context)) ...[
          const SizedBox(width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 3, color: MRoh.stempelRot)),
          const SizedBox(height: MMass.s16),
        ],
        Text(text, textAlign: TextAlign.center, style: MSchrift.von(context).leise),
      ],
    ),
  );
}

/// Fehlermeldung mit „Nochmal versuchen“.
class _Fehler extends StatelessWidget {
  const _Fehler({required this.text, required this.nochmal});

  final String text;
  final VoidCallback nochmal;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return MBlatt(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline, color: MRoh.stempelRot),
              const SizedBox(width: MMass.s12),
              Expanded(child: Text(text, style: MPapierSchrift.text)),
            ],
          ),
          const SizedBox(height: MMass.s16),
          Align(
            alignment: Alignment.centerLeft,
            child: MKnopf(text: l.abend_nochmal, art: MKnopfArt.zweit, onPressed: nochmal),
          ),
        ],
      ),
    );
  }
}

/// Blick in eine Akte, bevor sie gewählt ist: Schriftzug, Zeitpunkt und zwei Stimmungssätze.
/// Folgt auf dem breiten Bildschirm dem Zeiger und der Wahl der Tasten.
class _AkteVorschau extends StatefulWidget {
  const _AkteVorschau({required this.akte});

  final AkteInfo akte;

  @override
  State<_AkteVorschau> createState() => _AkteVorschauState();
}

class _AkteVorschauState extends State<_AkteVorschau> {
  final _lagen = <String, AkteLage>{};

  @override
  void initState() {
    super.initState();
    unawaited(_lies());
  }

  @override
  void didUpdateWidget(_AkteVorschau alt) {
    super.didUpdateWidget(alt);
    if (alt.akte.id != widget.akte.id) unawaited(_lies());
  }

  Future<void> _lies() async {
    final id = widget.akte.id;
    if (_lagen.containsKey(id)) return;
    final lage = (await AkteAuszug.laden(id)).lage;
    if (mounted && lage != null) setState(() => _lagen[id] = lage);
  }

  @override
  Widget build(BuildContext context) {
    final akte = widget.akte, lage = _lagen[akte.id];
    return AnimatedSwitcher(
      duration: MBewegung.normal(context),
      layoutBuilder: (aktuell, vorher) => Stack(alignment: Alignment.topCenter, children: [...mVorher(aktuell, vorher), ?aktuell]),
      child: Column(
        key: ValueKey((akte.id, lage != null)),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MAktentitel(akte: akte.id, titel: akte.titel, groesse: 58),
          const SizedBox(height: MMass.s12),
          Text(aktenAngaben(L.of(context), akte), style: MPapierSchrift.marke.copyWith(color: MFarben.von(context).akzentHell)),
          const SizedBox(height: MMass.s12),
          Text(akte.untertitel, style: MPapierSchrift.erzaehler),
          if (lage != null) ...[
            const SizedBox(height: MMass.s16),
            if (lage.datum.isNotEmpty) Text(lage.datum, style: MPapierSchrift.leise.copyWith(color: MFarben.von(context).akzentHell)),
            for (final satz in lage.atmosphaere.take(2))
              Padding(
                padding: const EdgeInsets.only(top: MMass.s8),
                child: Text(satz, style: MPapierSchrift.text),
              ),
          ],
        ],
      ),
    );
  }
}

/// Die gewählte Akte in der linken Spalte des breiten Bildschirms: Schriftzug, Untertitel und,
/// sobald gewählt, die Spielweise.
class _GewaehlteAkte extends StatelessWidget {
  const _GewaehlteAkte({required this.akte, this.weise});

  final AkteInfo akte;
  final String? weise;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      MAktentitel(akte: akte.id, titel: akte.titel, groesse: 58),
      const SizedBox(height: MMass.s12),
      Text(akte.untertitel, style: MPapierSchrift.erzaehler),
      if (weise case final w?) ...[
        const SizedBox(height: MMass.s20),
        Text(L.of(context).abend_start_spielweise, style: MPapierSchrift.leise),
        Text(w, style: MPapierSchrift.ueberschrift),
      ],
    ],
  );
}
