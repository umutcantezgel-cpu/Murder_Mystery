import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import '../game/detektiv_look.dart';
import '../handgriffe/bild/fundstuecke.dart' show fundstuecke;
import '../handgriffe/bild/stift.dart' show farbeAus;
import '../handgriffe/handgriff.dart' show SzenenFelder;
import 'daten.dart';
import 'einfluss_sicht.dart';
import 'erzaehler_begleitung.dart';
import 'runden_texte.dart';
import 'stand/befragung_stand.dart';
import 'streifzug_steuerung.dart';

/// Ein Partyabend in der App (F4-ORCH-02). Hält den Spielzustand ([Spiel]),
/// Einstellungen, Spielernamen, die verdeckte Einzelansicht, die laufende
/// Gruppenwahl und den Vorschlag auf der Karte.
///
/// Feste API für alle Bildschirme in `lib/party/bildschirme/`:
/// - Kein Bildschirm erzeugt Text. Story-Texte kommen über [text], Texte der
///   Oberfläche über [ui] (Kennungen `ui.*` in `texte/ui*.json`, F-11).
/// - Was nur eine Person sehen darf (Dossier, Täterfassung, Wahl), gibt es nur
///   in der verdeckten Einzelansicht ([verdeckt]); vor dem Finale verrät keine
///   andere Methode den Täter-Pfad (E-008).
class PartySitzung extends ChangeNotifier {
  /// [vorrat] (Deck des Geräts) und [abstecher] (Erkundungsorte der Akte) sind
  /// optional; ohne sie läuft der Abend wie bisher ohne Karten und Abstecher.
  ///
  /// Mit [partie] liest die Sitzung eine schon eingerichtete Partie, die ein
  /// anderer führt (Online-Abend: der Raum des Gastgebergeräts, siehe
  /// `GastgeberSitzung`). [salz] muss dann das Salz dieses Raums sein.
  PartySitzung(
    this.daten, {
    WuerfelQuelle? wuerfel,
    String? salz,
    TischVorrat? vorrat,
    List<AbstecherOrt> abstecher = const [],
    RundenPartie? partie,
  }) {
    // Das Salz ist unabhängig von Fall-Code, Pfad, Besetzung und Optionswahl.
    // Eine Vorgabe dient reproduzierbaren Tests, nicht dem Einrichtungsbildschirm.
    final zufall = math.Random.secure();
    _salz = salz ?? List.generate(16, (_) => zufall.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    if (_salz.isEmpty) throw ArgumentError('leeres Salz');
    _quelle = wuerfel ?? SalzWuerfel(_salz);
    if (partie != null) {
      _partie = partie;
      // Die Partie ist schon eingerichtet; der Fall-Code steht in ihren Einstellungen.
      if (partie.phase.index > PartyPhase.einrichtung.index) _code = partie.spiel.einstellungen.code;
    } else {
      _partie = RundenPartie(daten.kanon, quelle: _quelle, ermittlung: daten.karte.ermittlung, vorrat: vorrat, abstecher: abstecher);
      if (vorrat != null || abstecher.isNotEmpty) {
        _merke('karten', {'vorrat': [for (final k in vorrat?.karten ?? const <KartenDef>[]) k.id], 'abstecher': [for (final a in abstecher) a.id]});
      }
    }
  }

  /// Läuft der Abend online über einen Raum (Gastgebergerät)? Dann gehen alle
  /// Eingaben als Raumnachrichten hinaus, und Bildschirme, die auf Gäste warten,
  /// zeigen den Fortschritt statt der Geräteübergabe.
  bool get online => false;

  /// Darf dieses Gerät jetzt würfeln? Offline immer; online nur die Würfelpatin
  /// oder der Würfelpate des Raums.
  bool get darfWuerfeln => true;

  /// Online: Namen, auf die der ganze Tisch schon lange wartet; dann darf der Gastgeber mit [vertreten]
  /// weitermachen. Sonst leer.
  List<String> get langeGewartetAuf => const [];

  /// Wartet nicht länger auf [langeGewartetAuf]: Die App würfelt, stimmt oder blättert für sie weiter.
  void vertreten() {}

  final PartyDaten daten;
  late final String _salz;
  late final WuerfelQuelle _quelle;
  late RundenPartie _partie;
  Spiel? _druckSpiel;
  bool _solo = false;
  bool get solo => _solo;

  /// Lesemodell für bestehende Kanon-Ansichten. Änderungen nur über die Sitzung.
  Spiel get spiel => _druckSpiel ?? _partie.spiel;
  bool get mitWuerfel => _druckSpiel == null;
  RundenZug? get zug => mitWuerfel ? _partie.zug : null;
  int get restMinuten => _partie.restMinuten;
  int get reserveMinuten => _partie.reserveMinuten;
  int get marken => _partie.marken;
  List<Wurf> get wuerfe => _partie.wuerfe;

  // ---------------------------------------------------------------------------
  // Karten und Abstecher

  /// Legt das Deck (Tischvorrat) und die Erkundungsorte fest. Nur vor der
  /// Einrichtung des Abends, denn der Assistent lädt die Akte, bevor das Deck
  /// feststeht; danach ändert sich der Vorrat nur noch durch Ausspielen.
  void kartenAnlegen({TischVorrat? vorrat, List<AbstecherOrt> abstecher = const []}) {
    if (_druckSpiel != null || phase.index > PartyPhase.einrichtung.index) {
      throw StateError('Karten lassen sich nur vor der Einrichtung des Abends festlegen.');
    }
    _partie = RundenPartie(daten.kanon, quelle: _quelle, ermittlung: daten.karte.ermittlung, vorrat: vorrat, abstecher: abstecher);
    _merke('karten', {'vorrat': [for (final k in vorrat?.karten ?? const <KartenDef>[]) k.id], 'abstecher': [for (final a in abstecher) a.id]});
    notifyListeners();
  }

  /// Karten des Tisches (höchstens drei; je Art eine); leer ohne Deck und im Druckspiel.
  TischVorrat get vorrat => mitWuerfel ? _partie.vorrat : TischVorrat.leer();

  /// Liegt mindestens eine Karte auf dem Tisch?
  bool get hatKarten => mitWuerfel && _partie.vorrat.karten.isNotEmpty;

  /// Spielt eine Sofortkarte (Zeit, Marke, Erinnerung). Zeit und Marke wirken nur
  /// in der Ermittlung, einmal je Runde bzw. Ladung; nichts berührt Wahl oder Wertung.
  KartenDef karteSpielen(String id) {
    final k = _partie.karteSpielen(id);
    _merke('karte', {'id': id});
    _melde();
    notifyListeners();
    return k;
  }

  /// Erkundungsorte dieser Akte (auch bereits besuchte).
  List<AbstecherOrt> get abstecherOrte => _partie.abstecherOrte;

  /// Erkundungsorte, die jetzt besucht werden dürfen (ohne laufenden Zug und
  /// ohne offenes Randgespräch).
  List<AbstecherOrt> get abstecherOffen => mitWuerfel && _gespraech == null ? _partie.abstecherOffen : const [];

  /// Ergebnis je besuchtem Erkundungsort.
  Map<String, Stufe> get abstecherErgebnis => Map.unmodifiable(_partie.abstecherErgebnis);

  /// Gelungene Erkundungen (Erfolg oder Teilerfolg), Quelle der Kartenfunde.
  Set<String> get abstecherFunde => _partie.abstecherFunde;

  /// Beginnt eine Erkundung: sichtbarer Weg, dann Würfelbühne, dann der Nebenfund.
  /// Mit [karte] (Art Abstecher) kostet der Gang keine Nachtminuten.
  void starteAbstecher(String id, {String? karte}) {
    if (!mitWuerfel) throw StateError('Abstecher gibt es nur mit Würfeln.');
    if (_gespraech != null) throw StateError('Erst das Randgespräch beenden.');
    _partie.starteAbstecher(id, karte: karte);
    _merke('abstecher', {'id': id, 'karte': karte});
    _vorschlag = null;
    _zugGeaendert();
  }

  /// Der Erkundungsort des laufenden Zugs (sonst null).
  AbstecherOrt? get abstecherLaufend {
    final id = zug?.abstecher;
    if (id == null) return null;
    for (final a in _partie.abstecherOrte) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// Stabile Kennung dieses Abends für die Belohnungsbuchung: aus dem Salz
  /// abgeleitet (zwei FNV-Hashes), verrät es nicht.
  String get abendId {
    String hex(String s) => Rng.hashString(s).toRadixString(16).padLeft(8, '0');
    return '${hex('abend:a:$_salz')}${hex('abend:b:$_salz')}';
  }

  /// Samen der Welt des langen Abends (M7b): kosmetischer Zufall auf den
  /// Welt-Ebenen (Erkundung, Wege, Wetter) zieht nur aus
  /// `Rng(Rng.hashString('lang:$weltSamen:…'))`. Er kommt aus dem Salz des
  /// Abends wie [abendId], berührt den Würfelstrom ([SalzWuerfel]) nie und ist
  /// an einem Gerät, nach dem Fortsetzen und online beim Gastgeber (gleiches
  /// Salz des Raums) derselbe. Er verrät das Salz nicht und geht nie an Gäste.
  int get weltSamen => weltSamenAus(_salz);

  /// Ergebnis dieses Abends aus Sicht eines Geräts (erst nach dem Finale):
  /// Grundlage der Kartenbelohnung. [rolle] ist die gespielte Rolle oder
  /// `klasse:<name>` für den Detektiv.
  AbendErgebnis abendErgebnis({String spielerId = 'me', String? rolle}) {
    _nurNachFinale();
    return AbendErgebnis(
      akte: daten.fall,
      salz: _salz,
      spielerId: spielerId,
      rolle: rolle,
      pfad: spiel.pfad,
      anklageRichtig: spiel.ende.richtig,
      ende: spiel.ende.id,
      abstecherFunde: abstecherFunde,
      tischFiguren: {...besetzt},
    );
  }

  /// Würfelpate wechselt mit jedem Wurf; Rollen haben keinen Einfluss auf die Augen.
  String get wuerfelPate => solo ? personAmTisch(Besetzung.detektiv) : spielerName(wuerfelRolle!);

  /// Rolle der Person, die als Nächste würfelt (reihum der Reihe nach); im Solo
  /// würfelt der Detektiv (`null`).
  String? get wuerfelRolle => solo ? null : besetzt[wuerfe.length % besetzt.length];

  /// Schreibt bei jedem Schritt eine Zeile `PARTY …` in die Konsole
  /// (Entwickler-Einstieg und E2E-Läufe).
  static bool protokoll = false;

  Kanon get kanon => daten.kanon;
  PartyKarte get karte => daten.karte;

  PartyPhase get phase => spiel.phase;
  int get runde => spiel.runde;
  bool get eingerichtet => phase.index > PartyPhase.einrichtung.index;

  // ---------------------------------------------------------------------------
  // Texte

  /// Wortlaut eines Bausteins (Erzähler, Detektiv, Hinweis, Oberfläche).
  String text(String kennung) => rundenTexte[kennung] ?? daten.texte.baustein(kennung);

  /// Text der Oberfläche; Platzhalter `{name}` werden aus [werte] gefüllt.
  String ui(String kennung, [Map<String, String> werte = const {}]) {
    var t = text(kennung);
    for (final e in werte.entries) {
      t = t.replaceAll('{${e.key}}', e.value);
    }
    return t;
  }

  /// Gibt es den Baustein? (für optionale Texte der Oberfläche)
  bool hatText(String kennung) {
    try {
      text(kennung);
      return true;
    } on ArgumentError {
      return false;
    }
  }

  /// Bausteine, die der Erzähler beim letzten Schritt ausgegeben hat. Kombiniert
  /// der Tisch selbst, lässt das Resümee Restverdächtige und Lage weg.
  List<String> get erzaehler {
    final alle = spiel.bausteine.sublist(_erzaehlerAb);
    if (!kombinieren || phase != PartyPhase.resuemee) return alle;
    return [for (final k in alle) if (resuemeeOhneHilfe(k)) k];
  }
  int _erzaehlerAb = 0;

  // ---------------------------------------------------------------------------
  // Sitze und Vorleser (Langer Abend M3)

  /// Liest dieses Gerät die Erzähltexte vor? An einem Gerät ja (mit einem
  /// Erzähler am Tisch über das verdeckte Pult, [erzaehlerAmPult]), außer der
  /// Erzähler liest am eigenen Handy mit ([begleitung]); ab dem Finale lesen
  /// alle. Online nur der Vorleser-Sitz des Raums. Wer nicht vorliest, sieht
  /// nur, dass gerade vorgelesen wird (`ErzaehlerFeld`).
  bool get istVorleser => nachFinale || !(_begleitung?.liest ?? false);

  /// Name dessen, der gerade vorliest, wenn es nicht dieses Gerät ist; sonst
  /// leer. Liest der Erzähler am Handy, der Name, mit dem er beigetreten ist:
  /// So sieht der Tisch, wer wirklich liest ([ErzaehlerBegleitung.name]).
  String get vorleserName {
    if (istVorleser) return '';
    final amHandy = _begleitung?.name.trim() ?? '';
    return amHandy.isNotEmpty ? amHandy : erzaehlerName;
  }

  ErzaehlerBegleitung? _begleitung;

  /// Erzähler-Begleiter (nur reihum mit Erzähler am Tisch): Das Gerät öffnet
  /// einen Raum nur mit dem Erzählersitz, der Erzähler liest am eigenen Handy.
  /// Gehört dem Bildschirm des Abends, der ihn auch entsorgt; liegt nie im Journal.
  ErzaehlerBegleitung? get begleitung => _begleitung;

  set begleitung(ErzaehlerBegleitung? b) {
    if (identical(b, _begleitung)) return;
    _begleitung?.removeListener(_begleitungGeaendert);
    _begleitung = b;
    b?.addListener(_begleitungGeaendert);
  }

  void _begleitungGeaendert() => notifyListeners();

  /// Darf dieses Gerät „Weiter“ drücken? An einem Gerät immer; online nur, wer
  /// gerade leitet (der Erzähler, sonst der Detektiv, sonst der Gastgeber).
  bool get leitet => true;

  /// Ist der Abschnitt fertig, egal welches Gerät weiterführt? An einem Gerät
  /// dasselbe wie [kannWeiter].
  bool get abschnittFertig => kannWeiter;

  /// Läuft gerade die Frist, bevor dieses Gerät für einen getrennten Erzähler
  /// übernimmt (online, zwei Minuten)? Bis dahin liest und leitet es noch nicht.
  bool get uebernahmeFrist => false;

  /// Führt dieses Gerät den Detektiv? An einem Gerät immer; online nur der
  /// Detektiv-Sitz oder wer ihn vertritt. Nur dort liegen Detektivkarte,
  /// Klassenwirkung und Klassen-Belohnung.
  bool get detektivAmGeraet => true;

  /// Klasse des Detektiv-Sitzes, wenn der Abend sie festlegt (online: der Raum,
  /// die Klasse reist mit dem Sitz); `null`: die Ausrüstung dieses Geräts.
  String? get detektivKlasse => null;

  /// Sitzt an einem Gerät ein Erzähler mit am Tisch ([erzaehlerName])? Dann
  /// liegen die Erzähltexte vor dem Finale im verdeckten Erzählerpult: Das Gerät
  /// geht an den Erzähler, nur er schaut hin (Muster [zeigeVerdeckt]). Die
  /// Auflösung lesen danach alle. Solo und Akten ohne Erzähler-Sitz nie.
  bool get erzaehlerAmPult => !online && !solo && erzaehlerName.isNotEmpty && daten.mitErzaehlerSitz && !nachFinale;

  bool _pult = false;

  /// Ist das Erzählerpult offen (nur der Erzähler schaut hin)?
  bool get pultOffen => _pult && erzaehlerAmPult;

  /// „Ich bin der Erzähler, zeig her“: öffnet das Pult mit den Texten dieses Schritts.
  void pultZeigen() {
    if (!erzaehlerAmPult) throw StateError('Kein Erzähler am Tisch');
    _pult = true;
    notifyListeners();
  }

  /// Pult zudecken; der Bildschirm ist wieder neutral.
  void pultSchliessen() {
    if (!_pult) return;
    _pult = false;
    notifyListeners();
  }

  /// Für Online-Abende: Der Raum hat die Partie verändert (eigener Befehl oder
  /// ein Gast). Gleicht Erzählerfenster und letzten Fund mit der Partie ab und
  /// meldet allen Zuhörern die Änderung. [erzaehlerAb] ist der Beginn des
  /// Erzählerfensters in `spiel.bausteine`.
  @protected
  void raumGeaendert({required int erzaehlerAb}) {
    _erzaehlerAb = erzaehlerAb.clamp(0, spiel.bausteine.length);
    final z = zug;
    if (z != null && z.phase == RundenZugPhase.fund && z.option != null) {
      final ziel = karte.ziele[z.option];
      if (ziel != null) {
        _funde[z.id] = z.funde;
        _letzterFund = (entscheidung: z.id, ziel: ziel, funde: z.funde);
      }
    } else {
      _letzterFund = null;
    }
    _melde();
    notifyListeners();
  }

  /// Für Online-Abende: das gewählte, noch nicht bestätigte Ziel vergessen.
  @protected
  void vorschlagLoeschen() => _vorschlag = null;

  // ---------------------------------------------------------------------------
  // Figuren

  Map<String, Object?> figur(String id) => kanon.figur(id) ?? (throw ArgumentError('unbekannte Figur $id'));
  String figurName(String id) => figur(id)['name'] as String;
  String figurTitel(String id) => (figur(id)['roleTitle'] ?? figur(id)['title'] ?? '') as String;
  Color figurFarbe(String id) => Color(int.parse((figur(id)['colorCode'] as String).substring(1), radix: 16) | 0xFF000000);

  /// Aussehen einer Figur für Porträts und Fotoabzüge (aus `look` und Farbcode).
  LookDef figurAussehen(String id) => id == (kanon.figurenJson['detektiv'] as Map)['id']
      ? _aussehen['$id-$detektivGeschlecht'] ??= detektivLook(figur(id), detektivGeschlecht)
      : _aussehen[id] ??= LookDef.fromJson(renderLook(figur(id)));
  final Map<String, LookDef> _aussehen = {};

  /// Name am Tisch: Spielername, sonst Figurenname.
  String spielerName(String rolle) {
    final n = namen[rolle];
    return n == null || n.trim().isEmpty ? figurName(rolle) : n.trim();
  }

  // ---------------------------------------------------------------------------
  // Einrichtung

  int get minRollen => spiel.besetzung.minRollen;
  int get maxRollen => spiel.besetzung.maxRollen;

  /// Besetzte Rollen bei [n] Personen (feste Besetzungsreihenfolge).
  List<String> rollenBei(int n) => spiel.besetzung.besetzt(n);

  /// Spielernamen je Rolle.
  final Map<String, String> namen = {};

  /// Name des Detektivs am Tisch (leer: „Detektiv“ der Akte).
  String detektivName = '';

  /// Früherer Name von [detektivName] (vor Langer Abend M3).
  @Deprecated('detektivName')
  String get geburtstagskind => detektivName;
  @Deprecated('detektivName')
  set geburtstagskind(String wert) => detektivName = wert;

  /// Name des Erzählers beim Spiel an einem Gerät (Langer Abend M3); leer heißt:
  /// kein Erzähler, das Gerät zeigt die Texte offen wie bisher. Nie im Solo und
  /// nur in Akten mit Erzähler-Sitz ([PartyDaten.mitErzaehlerSitz]).
  String erzaehlerName = '';

  /// Erzähler-Stimme an (lokal, abschaltbar).
  bool get stimmeAn => _stimmeAn;
  set stimmeAn(bool wert) {
    _stimmeAn = wert;
    _merke('stimmeAn', {'wert': wert});
  }

  bool _stimmeAn = false;

  /// Rundendauer; im Entwickler-Einstieg auch in Sekunden.
  Duration rundendauer = const Duration(minutes: 30);

  // ---------------------------------------------------------------------------
  // Fassung (Langer Abend M7b)

  Abendfassung _fassung = Abendfassung.kurz;

  /// Kurzer oder langer Abend ([einrichten]); nur Akten mit dem Zusatz
  /// `langfassung` können lang sein. Die Fassung ändert nie Fall, Wertung,
  /// Würfe oder Nachtminuten, nur Zeit und Darstellung: Lang deckt die
  /// Rundenuhr den ganzen Streifzug ab ([uhrInPhase]).
  Abendfassung get fassung => _fassung;

  /// Online übernimmt die Sitzung des Gastgebers die Fassung des Raums.
  @protected
  set fassung(Abendfassung f) {
    if (f.istLang && !daten.hat('langfassung')) throw ArgumentError('Diese Akte hat keinen langen Abend');
    _fassung = f;
  }

  /// Läuft der lange Abend?
  bool get lang => _fassung.istLang;

  // ---------------------------------------------------------------------------
  // Streifzug (Langer Abend M7b): Gespräche und Entscheidungen als Gang durchs
  // Schloss. Erkundung und Treffpunkte sind reine Stimmung: keine
  // Nachtminuten, kein Würfel, kein Kern-Aufruf.

  StreifzugSteuerung? _streifzug;

  /// Bedienung des Streifzugs auf diesem Gerät (Bildschirm, Skript, Tests).
  StreifzugSteuerung get streifzug => _streifzug ??= StreifzugSteuerung();

  /// Läuft gerade der Streifzug (langer Abend, Gespräche oder Entscheidungen)?
  bool get streifzugLaeuft => lang && (phase == PartyPhase.gespraeche || phase == PartyPhase.entscheidungen);

  final List<({int runde, String ort})> _erkundet = [];

  /// Orte, die der Detektiv an diesem Abend erkundet hat (Erkundung, M7b).
  Set<String> get erkundet => {for (final e in _erkundet) e.ort};

  /// Erkundungen in Runde [r] (ohne Angabe: der laufenden).
  int erkundetInRunde([int? r]) => _erkundet.where((e) => e.runde == (r ?? runde)).length;

  /// Darf der Detektiv gerade frei erkunden? Reihum höchstens
  /// [streifzugDeckelReihum] Orte je Runde, danach gehört die Zeit dem Tisch;
  /// solo und online ohne Deckel.
  bool get erkundungFrei => solo || online || erkundetInRunde() < streifzugDeckelReihum;

  /// Der Detektiv hat den Erkundungsort [ort] besucht. Nur im Streifzug, jeder
  /// Ort einmal; kosmetisch, im Journal nur beim langen Abend.
  void erkunden(String ort) {
    if (!streifzugLaeuft) throw StateError('Erkunden gibt es nur im Streifzug des langen Abends');
    if (erkundet.contains(ort)) return;
    if (!erkundungFrei) throw StateError('Reihum ist die Zeit für den Tisch');
    _erkundet.add((runde: runde, ort: ort));
    _merke('erkundet', {'ort': ort});
    notifyListeners();
  }

  /// Der Detektiv geht zur Befragung [befragung] an ihren Treffpunkt. An einem
  /// Gerät nur Anzeige; online meldet der Gastgeber es dem Raum.
  void streifzugTreffen(String befragung) {}

  /// Treffpunkte der Befragungen dieser Runde (Befragung → Treffpunkt) aus dem
  /// Samen der Welt ([weltSamen], [Erkundung.treffpunkteFuer]).
  Map<String, String> streifzugTreffpunkte(Erkundung erkundung) => {
        for (final e in erkundung.treffpunkteFuer(weltSamen, [for (final k in befragungen) k.id]).entries) e.key: e.value.id,
      };

  /// Stichpunkte eines Erkundungsorts an diesem Abend (Variante aus dem Samen der Welt).
  List<String> erkundungsPunkte(ErkundungsOrt ort) => ort.stichpunkteFuer(weltSamen);

  @override
  void dispose() {
    _streifzug?.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Rundenuhr und Diashow (Langer Abend M4)

  /// Uhr des Abends in Millisekunden ([RundenUhr]): an einem Gerät seine
  /// Wanduhr, online die des Gastgebers (dieselbe, mit der der Transport jeden
  /// Befehl stempelt). Tests setzen eine eigene.
  int Function() abendzeit = () => DateTime.now().millisecondsSinceEpoch;

  /// Uhr der laufenden Gespräche, sobald jemand sie gestellt hat; sonst steht
  /// sie auf der vollen [rundendauer]. Mit jeder Runde wieder gestellt; nicht im
  /// Journal: Nach dem Fortsetzen steht die Uhr wieder auf voller Zeit.
  RundenUhr? _uhr;

  /// Die gemeinsame Rundenuhr der Gespräche. An einem Gerät hält sie die
  /// Sitzung, online der Raum (`GastgeberSitzung`); jedes Gerät rechnet die
  /// Restzeit selbst aus [abendzeit]. Im langen Abend ist es die Uhr des ganzen
  /// Streifzugs: Sie wird beim Eintritt in die Gespräche gestellt und läuft in
  /// den Entscheidungen derselben Runde weiter ([uhrInPhase]).
  RundenUhr get uhr => _uhr ?? RundenUhr.neu(rundendauer.inMilliseconds.clamp(1000, RundenUhr.hoechstDauer));

  /// Gehört die Rundenuhr zur laufenden Phase? Kurz nur in den Gesprächen
  /// (wie bisher), lang im ganzen Streifzug: Gespräche und Entscheidungen
  /// einer Runde teilen sich eine Uhr. Der Streifzug-Bildschirm zeigt sie dann
  /// in beiden Phasen ([SitzungsUhr]).
  bool get uhrInPhase => phase == PartyPhase.gespraeche || (lang && phase == PartyPhase.entscheidungen);

  /// Stellt dieses Gerät die Uhr? An einem Gerät immer; online nur, wer leitet.
  bool get uhrSteuerbar => leitet;

  /// Wer die Uhr stellt, wenn es nicht dieses Gerät ist (online); sonst leer.
  String get uhrStellerName => '';

  /// Start, Pause, Weiter oder Zugabe ([minuten]) an der Uhr, zur Abendzeit
  /// [zeit] (ohne Angabe jetzt). `false`, wenn die Aktion gerade nicht passt.
  bool uhrAktion(UhrAktion aktion, {int? minuten, int? zeit}) {
    try {
      _uhr = uhr.aktion(aktion, zeit: zeit ?? abendzeit(), minuten: minuten);
    } on StateError {
      return false;
    } on ArgumentError {
      return false;
    }
    notifyListeners();
    return true;
  }

  /// Diashow zur Einleitung der Akte (`daten.diashow`), sonst `null`.
  Diashow? get diashow => daten.diashow;

  int _dia = 0;

  /// Laufendes Bild der Diashow in der Einleitung (ab 0). An einem Gerät hält
  /// es die Sitzung, online der Raum.
  int get dia => _dia;

  /// Schaltet dieses Gerät die Bilder? An einem Gerät immer; online nur, wer leitet.
  bool get diaSteuerbar => leitet;

  /// Zeigt Bild [nr] der Diashow (nur in der Einleitung, nur gültige Bilder).
  void diaSetzen(int nr) {
    final d = diashow;
    if (d == null || phase != PartyPhase.intro || nr < 0 || nr >= d.dias.length || nr == _dia) return;
    _dia = nr;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Vorspiel und Morgen (Langer Abend M7b)

  /// Vorspiel und Morgen der Akte ([PartyDaten.vorspielMorgen]), nur im langen
  /// Abend; sonst `null`, und kurze Abende bleiben, wie sie waren.
  VorspielMorgen? get vorspielMorgen => lang ? daten.vorspielMorgen : null;

  /// Rundgänge, die an diesem Abend fertig sind (zu Ende gegangen oder übersprungen).
  final Set<RundgangTeil> _rundgangFertig = {};
  int _rundgangStation = 0;

  /// Der laufende Rundgang: das Vorspiel in der Einleitung, bevor die Diashow
  /// kommt, und der Morgen im Ende, bevor das Schlussbild kommt. Die Phasen
  /// bleiben dabei, wie sie sind (`PARTY phase=`); der Rundgang ist ein
  /// Unterzustand. `null` ohne Rundgang (kurzer Abend, Akte ohne Inhalt) und
  /// sobald er fertig ist.
  RundgangTeil? get rundgang {
    final teil = switch (phase) {
      PartyPhase.intro => RundgangTeil.vorspiel,
      PartyPhase.ende => RundgangTeil.morgen,
      _ => null,
    };
    if (teil == null || vorspielMorgen == null || _rundgangFertig.contains(teil)) return null;
    // Das Vorspiel wartet, bis die Einstimmung fertig ist (A-063).
    if (teil == RundgangTeil.vorspiel && einstimmung != null) return null;
    return teil;
  }

  /// Station des laufenden Rundgangs (ab 0). An einem Gerät hält sie die
  /// Sitzung, online der Raum.
  int get rundgangStation => _rundgangStation;

  /// Stationen des laufenden Rundgangs (leer ohne Rundgang).
  List<RundgangStation> get rundgangStationen {
    final teil = rundgang;
    final v = vorspielMorgen;
    return teil == null || v == null ? const [] : v.rundgang(teil).stationen;
  }

  /// Die laufende Station, sonst `null`.
  RundgangStation? get rundgangAktuell {
    final stationen = rundgangStationen;
    return stationen.isEmpty ? null : stationen[rundgangStation.clamp(0, stationen.length - 1)];
  }

  /// Karte und Vorlesetext der laufenden Station; am Morgen zum gezogenen Ende.
  RundgangText? get rundgangText => rundgangAktuell?.textFuer(phase == PartyPhase.ende ? spiel.ende.id : null);

  /// Führt dieses Gerät durch den Rundgang? An einem Gerät immer; online, wer leitet.
  bool get rundgangSteuerbar => leitet;

  /// Zur nächsten Station; nach der letzten ist der Rundgang fertig, und es
  /// geht zur Diashow (Vorspiel) bzw. zum Schlussbild (Morgen). Nichts davon
  /// berührt Partie, Würfel, Nachtminuten, Punkte oder Ende. Das Journal merkt
  /// den Schritt; es gibt ihn nur im langen Abend.
  void rundgangWeiter() {
    final teil = rundgang ?? (throw StateError('Gerade läuft kein Rundgang.'));
    final station = _rundgangStation;
    if (station + 1 >= rundgangStationen.length) {
      _rundgangFertig.add(teil);
    } else {
      _rundgangStation = station + 1;
    }
    _merke('rundgang', {'station': station});
    notifyListeners();
  }

  /// Überspringt den Rest des laufenden Rundgangs.
  void rundgangUeberspringen() {
    final teil = rundgang ?? (throw StateError('Gerade läuft kein Rundgang.'));
    _rundgangFertig.add(teil);
    _merke('rundgang', {'ueberspringen': true});
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Einstimmung (Finale Schlosskeller, A-063): Vorgeschichte und Vorstellung zu
  // Beginn der Einleitung, vor Vorspiel und Diashow. Ein Unterzustand von
  // `PartyPhase.intro` wie der Rundgang; nichts davon berührt Partie, Würfel,
  // Nachtminuten, Punkte oder Ende, und kein Text geht in `spiel.bausteine`.

  EinstimmungLauf? _einstimmung;

  /// Spielt dieser Abend eine Einstimmung ([einrichten] mit `einstimmung: true`)?
  bool get mitEinstimmung => _einstimmung != null;

  /// Der laufende Schritt der Einstimmung (in der Einleitung, bis sie fertig
  /// ist), sonst `null`. Solange er steht, geht es nicht weiter ([kannWeiter]),
  /// und das Vorspiel wartet ([rundgang]).
  EinstimmungSchritt? get einstimmung => phase == PartyPhase.intro ? _einstimmung?.aktuell : null;

  /// Alle Schritte der Einstimmung dieses Abends (leer ohne).
  List<EinstimmungSchritt> get einstimmungSchritte => _einstimmung?.schritte ?? const [];

  /// Nummer des laufenden Schritts (ab 0) und Zahl der Schritte.
  int get einstimmungNr => _einstimmung?.schritt ?? 0;
  int get einstimmungAnzahl => einstimmungSchritte.length;

  /// Führt dieses Gerät durch die Einstimmung? An einem Gerät immer; online, wer leitet.
  bool get einstimmungSteuerbar => leitet;

  /// Zum nächsten Schritt; nach dem letzten ist die Einstimmung fertig, und es
  /// geht zum Vorspiel (langer Abend) bzw. zur Diashow. Das Journal merkt den Schritt.
  void einstimmungWeiter() {
    final lauf = _einstimmung;
    if (einstimmung == null || lauf == null) throw StateError('Gerade läuft keine Einstimmung.');
    do {
      final nr = lauf.schritt;
      lauf.weiter(nr);
      _merke('einstimmung', {'schritt': nr});
    } while (begruesst.contains(einstimmung?.figur));
    notifyListeners();
  }

  /// Wem man auf dem Gang durchs Haus schon Hallo gesagt hat ([begruesse]). Steht nicht im Journal: Wer den Abend
  /// mittendrin schließt, begrüßt danach höchstens jemanden noch einmal.
  final Set<String> begruesst = {};

  /// [figur] hat sich vorgestellt, egal wer eigentlich an der Reihe war. Der Lauf rückt weiter, sobald alle bis
  /// dahin begrüßt sind.
  void begruesse(String figur) {
    begruesst.add(figur);
    if (einstimmung?.figur == figur) return einstimmungWeiter();
    notifyListeners();
  }

  /// Überspringt den Rest des laufenden Teils: aus der Vorgeschichte zur
  /// Vorstellung, aus der Vorstellung ans Ende.
  void einstimmungUeberspringen() {
    final lauf = _einstimmung;
    if (einstimmung == null || lauf == null) throw StateError('Gerade läuft keine Einstimmung.');
    lauf.ueberspringen();
    _merke('einstimmung', {'ueberspringen': true});
    notifyListeners();
  }

  /// Darf dieses Gerät die Erzählerakte zeigen (A-063)? Nur dem Erzähler-Platz:
  /// an einem Gerät dem Erzähler am Tisch (über Rollenphase und offenes Pult,
  /// [erzaehlerAmPult]), online dem Erzähler-Sitz. Nie im Solo, nie ab dem
  /// Finale, nie in Akten ohne Erzählerakte.
  bool get erzaehlerakteSichtbar => daten.erzaehlerakte != null && erzaehlerAmPult;

  /// Spielsekunden je echter Sekunde in der Rückblende.
  double zeitraffer = 25;

  FallCode? _code;
  FallCode get fallCode => _code ?? (throw StateError('Spiel ist noch nicht eingerichtet'));

  /// Ein neuer zufälliger Fall-Code.
  static FallCode zufallsCode([int? seed]) => FallCode.zufall(Rng(seed ?? DateTime.now().microsecondsSinceEpoch ^ math.Random().nextInt(1 << 30)));

  /// Titel → Einrichtung.
  void zurEinrichtung() {
    if (phase != PartyPhase.titel) return;
    _weiter();
    _merke('titel');
  }

  /// Einrichtung abschließen. [code] leer oder ungültig heißt: Zufall.
  /// [erzaehlerName] (an einem Gerät, optional) setzt einen Erzähler an den
  /// Tisch; im Solo gibt es keinen. [geburtstagskind] ist der frühere Name von
  /// [detektivName] und gilt nur, wenn dieser fehlt. [fassung] lang gibt es nur
  /// in Akten mit dem Zusatz `langfassung` und nicht im Druckspiel; das Journal
  /// merkt sie nur bei lang, kurze Abende bleiben bytegleich. [einstimmung]
  /// (Vorgeschichte und Vorstellung, A-063) nur in Akten mit Einstimmung; das
  /// Journal merkt sie nur, wenn sie an ist. Mit [kombinieren] zieht der Tisch die
  /// Schlüsse selbst ([PartySitzung.kombinieren]), nicht im Druckspiel.
  void einrichten({
    required int rollen,
    required String detektiv,
    String? code,
    bool druck = false,
    bool solo = false,
    int rundendauerMinuten = 30,
    Map<String, String> namen = const {},
    String detektivName = '',
    String erzaehlerName = '',
    Abendfassung fassung = Abendfassung.kurz,
    bool einstimmung = false,
    bool einfluss = false,
    bool kombinieren = false,
    @Deprecated('detektivName') String? geburtstagskind,
  }) {
    if (solo && druck) throw ArgumentError('Solo ist kein Druckspiel');
    _einflussPruefen(einfluss: einfluss, druck: druck);
    if (fassung.istLang && !daten.hat('langfassung')) throw ArgumentError('Diese Akte hat keinen langen Abend');
    if (fassung.istLang && druck) throw ArgumentError('Das Druckspiel ist ein kurzer Abend');
    if (solo && erzaehlerName.trim().isNotEmpty) throw ArgumentError('Im Solo gibt es keinen Erzähler');
    if (erzaehlerName.trim().isNotEmpty && !daten.mitErzaehlerSitz) throw ArgumentError('Diese Akte hat keinen Erzähler-Sitz');
    if (einstimmung && daten.einstimmung == null) throw ArgumentError('Diese Akte hat keine Einstimmung');
    final detektivname = detektivName.trim().isEmpty ? (geburtstagskind ?? '') : detektivName;
    if (phase == PartyPhase.titel) _weiter();
    final c = (code == null ? null : FallCode.lesen(code)) ?? zufallsCode();
    final einstellung = Einstellungen(rollen: rollen, detektiv: detektiv, code: c, druck: druck, rundendauerMinuten: rundendauerMinuten);
    if (druck) {
      if (phase != PartyPhase.einrichtung) throw StateError('Der Abend ist bereits eingerichtet.');
      final papier = Spiel(daten.kanon, ermittlung: daten.karte.ermittlung)..einrichten(einstellung);
      _druckSpiel = papier;
    } else {
      if (einfluss) _einflussPartie();
      _partie.einrichten(einstellung);
    }
    _code = c;
    _solo = solo;
    _kombinieren = kombinieren && !druck;
    _handkreuze.clear();
    _gestrichen.clear();
    // Modell befragung (A-051): Der Detektiv führt eigene Befragungen. Im Druckspiel stehen sie auf
    // seinem Bogen; die App zeigt sie dann nur ([befragungAufPapier]).
    _befragung = befragungsmodell ? BefragungStand(daten.texte, rollen: rollen, mensch: !solo) : null;
    _erzaehlFlags.clear();
    _gefuehrteGespraeche.clear();
    _gespraech = null;
    this.namen
      ..clear()
      ..addAll({for (final r in besetzt) if (namen[r] != null) r: namen[r]!});
    this.detektivName = detektivname;
    this.erzaehlerName = erzaehlerName.trim();
    _pult = false;
    rundendauer = Duration(minutes: rundendauerMinuten);
    _fassung = fassung;
    begruesst.clear();
    _einstimmung = einstimmung ? EinstimmungLauf(daten.einstimmung!.schritte(rollen: rollen, detektiv: detektiv)) : null;
    _merke('einrichten', {
      'rollen': rollen,
      'detektiv': detektiv,
      'code': c.code,
      'druck': druck,
      'solo': solo,
      'minuten': rundendauerMinuten,
      'namen': {...this.namen},
      'detektivName': detektivname,
      if (this.erzaehlerName.isNotEmpty) 'erzaehler': this.erzaehlerName,
      // Nur der lange Abend steht im Journal; kurze Abende bleiben bytegleich wie vor M7b.
      if (fassung.istLang) 'fassung': fassung.name,
      // Nur eine eingeschaltete Einstimmung steht im Journal (A-063); alte Stände bleiben, wie sie waren.
      if (einstimmung) 'einstimmung': true,
      // „Dein Moment“ nur, wenn er an ist; Stände ohne den Eintrag laufen ohne Schicht.
      if (einfluss) 'einfluss': true,
      if (_kombinieren) 'kombinieren': true,
    });
    _melde();
    notifyListeners();
  }

  Einstellungen get einstellungen => spiel.einstellungen;

  /// `w` für eine Detektivin, `m` für einen Detektiv.
  String get detektivGeschlecht => einstellungen.detektiv;
  List<String> get besetzt => spiel.besetzt;

  // ---------------------------------------------------------------------------
  // Verdeckte Einzelansicht

  String? _verdeckt;

  /// Rolle, deren verdeckte Ansicht gerade offen ist.
  String? get verdeckt => _verdeckt;

  /// „Ich bin `Name`, zeig her“.
  void zeigeVerdeckt(String rolle) {
    if (solo && !nachFinale) throw StateError('Bot-Dossiers bleiben verdeckt');
    if (!besetzt.contains(rolle)) throw ArgumentError('$rolle ist nicht besetzt');
    _verdeckt = rolle;
    // Das Gerät geht an eine Person: Das Pult des Erzählers (Zug-Tafel, Erzählerakte) ist zu (Finale §3.12).
    _pult = false;
    _merke('zeigen', {'rolle': rolle});
    notifyListeners();
  }

  /// Ansicht schließen; der Bildschirm ist danach wieder neutral.
  void verdecken() {
    _verdeckt = null;
    _momentRolle = null;
    _merke('verdecken');
    notifyListeners();
  }

  void _nurVerdeckt(String rolle) {
    if ((solo || _verdeckt != rolle) && !nachFinale) throw StateError('nur in der verdeckten Ansicht von $rolle');
  }

  /// Dossier (nur verdeckt). Kernrollen bekommen im eigenen Pfad die Täterfassung.
  Dossier dossier(String rolle) {
    _nurVerdeckt(rolle);
    return daten.texte.dossier(rolle, spiel.pfad, einstellungen.rollen);
  }

  /// Ist [rolle] die Täterrolle? Nur verdeckt oder nach dem Finale.
  bool istTaeter(String rolle) {
    _nurVerdeckt(rolle);
    return rolle == spiel.pfad;
  }

  /// Die zwei Möglichkeiten der Rundenwahl (nur verdeckt): A kooperativ, B
  /// eigennützig. Bei der Täterrolle ist B die Sabotage (G-1).
  ({String a, String b}) wahl(String rolle) {
    _nurVerdeckt(rolle);
    final w = daten.texte.sammlung.wahlen['gw_${rolle}_$runde']!;
    return (a: w.a, b: rolle == spiel.pfad && w.sabotage != null ? w.sabotage! : w.b);
  }

  // ---------------------------------------------------------------------------
  // Runden

  Map<String, Object?> get _rundeKanon => (kanon.fall['runden'] as List).cast<Map>().firstWhere((r) => r['nr'] == runde).cast<String, Object?>();
  String get rundenName => _rundeKanon['name'] as String;

  /// Uhrzeit der Runde im Spiel („00:30“); gleich in Bild, Erzähler und Dossier.
  String get rundenUhrzeit => _rundeKanon['uhrzeit'] as String;

  /// Pflichtgespräche der besetzten Rollen in [r] mit dem tatsächlichen Partner.
  List<({Gespraech gespraech, String partner})> gespraeche(int r) {
    final plan = daten.texte.gespraechsplan(einstellungen.rollen);
    final b = besetzt.toSet();
    return [
      for (final g in daten.texte.sammlung.gespraeche)
        if (g.runde == r && b.contains(g.rolle)) (gespraech: g, partner: plan[g.id] ?? g.partner),
    ]..sort((x, y) => besetzt.indexOf(x.gespraech.rolle) != besetzt.indexOf(y.gespraech.rolle)
        ? besetzt.indexOf(x.gespraech.rolle).compareTo(besetzt.indexOf(y.gespraech.rolle))
        : x.gespraech.nr.compareTo(y.gespraech.nr));
  }

  /// Name einer Gesprächsperson am Tisch (Rolle oder Detektiv).
  String personAmTisch(String id) => id == (kanon.figurenJson['detektiv'] as Map)['id']
      ? (detektivName.trim().isEmpty ? ui('ui.allgemein.detektiv') : detektivName.trim())
      : spielerName(id);

  final Map<int, List<BotGespraech>> _soloGespraeche = {};
  final Set<String> _soloGelesen = {};

  /// Nur öffentliche Sprechblasen der aktuellen Runde, keine künftigen Texte.
  /// Nur im Modell legacy; im Modell befragung antworten die Bots auf Fragen ([befragungen]).
  /// Zuerst die Aussagen zur Nacht ([soloPflicht]), dahinter die Gespräche am Rande ([soloAmRande]).
  List<BotGespraech> get soloGespraeche => !solo || runde < 1 || befragungsmodell ? const [] : _soloGespraeche.putIfAbsent(runde, () {
    // Gäste ohne Stimmrolle sagen in einer späteren Runde manchmal dasselbe noch einmal: Das steht schon im Notizbuch.
    final alle = [
      for (final g in botGespraeche(daten.texte, rollen: einstellungen.rollen, runde: runde, mitNpc: true))
        if (!_soloGelesen.contains(g.id)) g,
    ];
    final vorn = {for (final g in alle) if (g.preisgaben.isNotEmpty) g.id};
    // Eine stille Runde beginnt trotzdem mit ein paar Stimmen, jede von einer anderen Person.
    final still = <String>{};
    for (final g in alle) {
      if (vorn.length < _soloMindestens && !vorn.contains(g.id) && still.add(g.rolle)) vorn.add(g.id);
    }
    _soloVorn[runde] = vorn.length;
    return List.unmodifiable([for (final g in alle) if (vorn.contains(g.id)) g, for (final g in alle) if (!vorn.contains(g.id)) g]);
  });

  static const _soloMindestens = 4;
  final Map<int, int> _soloVorn = {};

  /// Was vor der Ermittlung gehört sein will. Die Auswahl hängt nicht davon ab, wer es war,
  /// und Lügen stehen hier genauso wie die Wahrheit.
  List<BotGespraech> get soloPflicht => switch (soloGespraeche) { [] => const [], final alle => alle.sublist(0, _soloVorn[runde]) };

  /// Gespräche ohne Aussage zur Nacht: freiwillig, bis zur Ermittlung offen.
  List<BotGespraech> get soloAmRande => soloGespraeche.sublist(soloPflicht.length);

  /// Bereits gehörte Aussagen bleiben im Notizbuch erreichbar.
  List<BotGespraech> get soloNotizen => List.unmodifiable({
    for (final liste in _soloGespraeche.values)
      for (final g in liste) if (_soloGelesen.contains(g.id)) g.id: g,
  }.values);

  void soloGespraechGelesen(String id) {
    if (!solo || phase != PartyPhase.gespraeche || !soloGespraeche.any((g) => g.id == id)) {
      throw StateError('kein aktuelles Solo-Gespräch');
    }
    if (_soloGelesen.add(id)) {
      _merke('gelesen', {'id': id});
      notifyListeners();
    }
  }

  final Set<String> _soloZweifel = {};

  /// Glaubt der Detektiv die Aussage [id] nicht?
  bool zweifelt(String id) => _soloZweifel.contains(id);

  /// Kann der Detektiv [g] anzweifeln? Nur, was jemand über die Nacht behauptet, und nur, bis die
  /// Wahrheit ans Licht kommt. Ob es stimmt, spielt hier keine Rolle: Sonst verriete es der Knopf.
  bool zweifelhaft(BotGespraech g) => solo && g.preisgaben.isNotEmpty && phase.index >= PartyPhase.gespraeche.index && phase.index < PartyPhase.finale.index;

  /// Hält im Notizbuch fest, dass die Aussage [id] nicht zu glauben ist, oder nimmt es zurück. Für
  /// den Fall zählt das nicht; die Auflösung zeigt, ob das Gespür stimmte.
  void zweifeln(String id, {required bool an}) {
    if (![...soloGespraeche, ...soloNotizen].any((g) => g.id == id && zweifelhaft(g))) throw StateError('nichts anzuzweifeln: $id');
    if (an ? _soloZweifel.add(id) : _soloZweifel.remove(id)) {
      _merke('zweifel', {'id': id, 'an': an});
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Befragungen (A-051, Modell befragung): Der Detektiv befragt je Runde drei bis
  // fünf Rollen, feste und frei gewählte. Er sieht Thema und Fragen; antwortet
  // die App (Solo), kommt die Antwort erst nach der Frage. Reihum antwortet die
  // Person am Tisch aus ihrem verdeckten Spickzettel.

  /// Hat diese Akte das Gesprächsmodell befragung?
  bool get befragungsmodell => daten.texte.besetzung.befragungsmodell;

  BefragungStand? _befragung;

  /// Befragungskarten der laufenden Runde (leer ohne Modell befragung und außerhalb der Runden).
  List<BefragungKarte> get befragungen => _befragung == null || runde < 1 ? const [] : _befragung!.karten(runde);

  /// Freie Wahlen, die in dieser Runde noch offen sind.
  int get befragungenFrei => _befragung == null || runde < 1 ? 0 : _befragung!.freiOffen(runde);

  /// Druckspiel im Modell befragung: Die Befragungen stehen auf dem Bogen des
  /// Detektivs. Die App zeigt sie nur zum Lesen, und „Weiter“ wartet nicht.
  bool get befragungAufPapier => _befragung != null && einstellungen.druck;

  /// Sind alle Befragungen der Runde geführt? Erst dann geht es aus den Gesprächen weiter.
  bool get befragungenFertig => _befragung == null || runde < 1 || befragungAufPapier || _befragung!.fertig(runde);

  void _nurBefragung() {
    if (_befragung == null || befragungAufPapier || phase != PartyPhase.gespraeche) throw StateError('keine Befragung in diesem Abschnitt');
  }

  /// Der Detektiv stellt die Frage [frage] der Befragung [id]. Eine freie
  /// Befragung ist damit gewählt; im Solo ist sie erledigt, reihum erst nach
  /// [befragungErledigt].
  void befragen(String id, int frage) {
    _nurBefragung();
    _befragung!.befragen(runde, id, frage);
    _merke('befragt', {'id': id, 'frage': frage});
    notifyListeners();
  }

  /// Die befragte Person hat am Tisch geantwortet.
  void befragungErledigt(String id) {
    _nurBefragung();
    if (_befragung!.verlauf.erledigt(id)) return;
    _befragung!.erledigen(runde, id);
    _merke('befragtFertig', {'id': id});
    notifyListeners();
  }

  /// Antworten, die die App bisher gegeben hat (Notizbuch des Solo-Detektivs).
  List<BefragungKarte> get befragungsNotizen => List.unmodifiable(_befragung?.aufgedeckt ?? const <BefragungKarte>[]);

  /// Modell befragung (E-044): Das Wissen unbesetzter Gäste spricht der Erzähler
  /// nur zum Rundenstart; das Erzählerfenster trägt es danach nicht mehr. Damit
  /// der Detektiv es bei den Entscheidungen nachlesen kann, wie eine Antwort aus
  /// einer Befragung, bleibt es im Notizbuch: die npc-Bausteine dieses Abends in
  /// der Reihenfolge, in der der Erzähler sie sprach. Sie hängen nur an Runde und
  /// Besetzung (S-1) und entstehen beim Fortsetzen und online mit der Partie neu.
  List<String> get erzaehlerNotizen => !befragungsmodell ? const [] : List.unmodifiable({
        for (final k in spiel.bausteine) if (k.startsWith('npc.')) k,
      });

  /// Die Tischgespräche der Runde [r]: nur Paarung und Thema.
  List<TischPaarung> tisch(int r) => tischPaarungen(daten.texte, n: einstellungen.rollen, runde: r);

  /// Die Befragungskarte von [rolle] in dieser Runde (öffentlich: Thema, Stand), sonst null.
  BefragungKarte? befragungVon(String rolle) {
    for (final k in befragungen) {
      if (k.rolle == rolle) return k;
    }
    return null;
  }

  /// Ist die Befragung von [rolle] in Runde [r] fest? Null ohne Befragungen an diesem Gerät (online, Altakte).
  bool? befragungFest(String rolle, int r) => _befragung?.verlauf.runde(r).pflicht.contains(rolle);

  /// Spickzettel der Befragung von [rolle] in Runde [r] (nur verdeckt): was sie dem Detektiv sagt.
  BefragungsZettel spickzettel(String rolle, int r) {
    _nurVerdeckt(rolle);
    final b = daten.texte.sammlung.befragungen[BefragungText.kennung(rolle, r)] ?? (throw StateError('keine Befragung von $rolle'));
    return befragungsZettel(daten.texte, b);
  }

  // ---------------------------------------------------------------------------
  // Ablauf

  /// Kann der Abend zum nächsten Abschnitt? Solo-Wissen kommt vor der Wahl;
  /// eine Uhr oder eine verdeckte Bot-Karte kann diese Schranke nicht umgehen.
  bool get kannWeiter {
    // Ein offenes Randgespräch endet erst mit „Gespräch beenden“.
    if (_gespraech != null) return false;
    // Erst die Einstimmung (A-063), dann das Vorspiel, dann die Einleitung (langer Abend, M7b).
    if (einstimmung != null) return false;
    if (rundgang != null) return false;
    if (solo && phase == PartyPhase.gespraeche && soloPflicht.any((g) => !_soloGelesen.contains(g.id))) return false;
    if (phase == PartyPhase.gespraeche && !befragungenFertig) return false;
    // „Dein Moment“: aus den Gesprächen erst, wenn alle Menschen am Tisch gezogen haben.
    if (phase == PartyPhase.gespraeche && !momentFertig) return false;
    return mitWuerfel ? _partie.kannWeiter && _vorschlag == null : switch (phase) {
        PartyPhase.titel => true,
        PartyPhase.einrichtung => false,
        PartyPhase.entscheidungen => karte.laufend(spiel) == null && _vorschlag == null && _letzterFund == null,
        PartyPhase.gruppenwahl => spiel.qualitaeten.containsKey(runde),
        PartyPhase.anklage => spiel.angeklagt != null,
        PartyPhase.ende => false,
        _ => true,
      };
  }

  /// Zum nächsten Abschnitt.
  void weiter() {
    if (phase == PartyPhase.einrichtung) throw StateError('Einrichtung über einrichten() abschließen');
    _weiter();
    _merke('weiter');
  }

  void _weiter() {
    if (!kannWeiter) throw StateError('Der aktuelle Abschnitt ist noch nicht abgeschlossen.');
    final vorher = spiel.bausteine.length;
    final folgenRunde = _einflussVorFolgen();
    if (mitWuerfel) {
      _partie.weiter();
    } else {
      spiel.weiter();
    }
    _einflussNachFolgen(folgenRunde);
    _erzaehlerAb = vorher;
    _verdeckt = null;
    // Neue Texte liegen wieder zugedeckt im Pult, bis der Erzähler hinschaut.
    _pult = false;
    // Jede Einleitung beginnt mit dem ersten Bild, jede Runde mit gestellter Uhr.
    // Im langen Abend läuft dieselbe Uhr in den Entscheidungen weiter ([uhrInPhase]).
    _dia = 0;
    _rundgangStation = 0;
    if (phase == PartyPhase.gespraeche) _uhr = null;
    if (phase == PartyPhase.gruppenwahl) {
      _stimmen.clear();
      if (solo) {
        for (final rolle in besetzt) {
          _stimmen[rolle] = botKooperativ(salz: _salz, rolle: rolle, runde: runde);
        }
        _auswerten();
      }
    }
    _letzterFund = null;
    _melde();
    notifyListeners();
  }

  void _melde() {
    if (!protokoll) return;
    final e = laufendeEntscheidung?.id;
    debugPrint('PARTY phase=${phase.name} runde=$runde${e == null ? '' : ' entscheidung=$e'}');
  }

  // ---------------------------------------------------------------------------
  // Entscheidungen auf der Karte

  /// Laufende Entscheidung (Frage und Optionen in gemischter Reihenfolge).
  Entscheidung? get laufendeEntscheidung {
    if (mitWuerfel) return _partie.naechsteEntscheidung;
    final id = karte.laufend(spiel);
    return id == null ? null : spiel.ermittlung.entscheidung(id);
  }

  List<EntscheidungsOption> optionen(String entscheidungId) => spiel.optionen(entscheidungId);

  KartenZiel? _vorschlag;

  /// Gewähltes, noch nicht bestätigtes Ziel („Das ist endgültig“).
  KartenZiel? get vorschlag => _vorschlag;

  /// Handlung an einem Hotspot oder einer Person (Kanon-Kennung).
  bool schlageVorAn(String kennung) {
    if (laufendeEntscheidung == null || _letzterFund != null) return false;
    final z = karte.zielFuer(spiel, kennung);
    if (z == null) return false;
    _vorschlag = z;
    _merke('an', {'kennung': kennung});
    notifyListeners();
    return true;
  }

  /// Vorschlag über die Option (Liste statt Karte).
  void schlageVor(String optionId) {
    final z = karte.ziele[optionId];
    if (z == null || z.entscheidung != laufendeEntscheidung?.id || _letzterFund != null) {
      throw ArgumentError('$optionId gehört nicht zur laufenden Entscheidung');
    }
    _vorschlag = z;
    _merke('vor', {'option': optionId});
    notifyListeners();
  }

  void verwerfen() {
    _vorschlag = null;
    _merke('verwerfen');
    notifyListeners();
  }

  /// Endgültige Auswahl. Digital beginnt jetzt erst der sichtbare Laufweg;
  /// weder Fundtext noch die nächste Entscheidung sind bereits freigegeben.
  void bestaetigen({bool gruendlich = false, String? karte}) {
    final z = _vorschlag ?? (throw StateError('kein Vorschlag'));
    if (mitWuerfel) {
      _partie.waehle(z.option, gruendlich: gruendlich, karte: karte);
    } else {
      final funde = spiel.waehle(z.entscheidung, z.option);
      _funde[z.entscheidung] = funde;
      _letzterFund = (entscheidung: z.entscheidung, ziel: z, funde: funde);
    }
    _vorschlag = null;
    _merke('bestaetigen', {'gruendlich': gruendlich, 'karte': karte});
    _zugGeaendert();
  }

  /// Rückruf der sichtbaren Kartenaktion, nie ein Timer des Bildschirms.
  bool aktionFertig(int nummer) {
    if (!mitWuerfel || !_partie.aktionFertig(nummer)) return false;
    _merke('aktion', {'nummer': nummer});
    _zugGeaendert();
    return true;
  }

  /// Chancen vor dem Wurf; [werkzeug] zeigt sie mit einer Werkzeug-Karte (+1).
  ({int mod, bool garantie, bool markeWirkt, Map<Stufe, int> prozent}) wuerfelVorschau({bool marke = false, bool werkzeug = false}) =>
      _partie.vorschau(werkzeug: werkzeug, marke: marke);

  /// Wirft. [karte] (Art Werkzeug) ist die Quelle des +1 und wird mit dem Wurf verbraucht.
  void wuerfeln({bool marke = false, String? karte}) {
    _partie.wuerfeln(marke: marke, karte: karte);
    _merke('wurf', {'marke': marke, 'karte': karte});
    _zugGeaendert();
  }

  /// Szenen, mit denen man die gewählte Stelle selbst absucht, statt zu würfeln;
  /// leer, wenn es dort keine gibt. Online würfelt der Raum, nicht das Gerät.
  List<Map<String, Object?>> get handszenen {
    final z = zug, stelle = z?.option ?? z?.abstecher;
    return z == null || stelle == null || z.phase != RundenZugPhase.wurf ? const [] : handszenenBei(stelle);
  }

  /// Dasselbe für eine [stelle], die noch nicht fest gewählt ist.
  List<Map<String, Object?>> handszenenBei(String stelle) =>
      online ? const [] : daten.handarbeit?.szenen(stelle, (f) => spiel.ermittlung.gibtEs(f, spiel.pfad)) ?? const [];

  /// Ist der eigene Zug an der gewählten Stelle ein Gespräch und keine Suche?
  bool get selbstFragen => _istGespraech(zug?.option ?? zug?.abstecher);

  /// Wurde bei dieser Entscheidung selbst gefragt statt gesucht?
  bool selbstGefragt(Wurf w) => w.vonHand && _istGespraech(spiel.gewaehlt[w.id]);

  bool _istGespraech(String? stelle) => stelle != null && daten.handarbeit?.roh(stelle).firstOrNull?['handgriff'] == 'befragen';

  /// Wie die eigenen Gespräche ausgingen, je Entscheidung: `true`, wenn jeder Ton saß.
  final Map<String, bool> _gefragt = {};

  /// Das Gespräch mit der Person, bei der man gerade angekommen ist. Es kommt vor
  /// ihrer Aussage und ist vorbei, wenn es geführt oder übersprungen wurde.
  Map<String, Object?>? get gespraechsszene {
    final z = zug;
    if (online || z == null || z.phase != RundenZugPhase.fund || z.suche || z.wurf != null) return null;
    if (_gefragt.containsKey(z.id) || !_istGespraech(z.option)) return null;
    return daten.handarbeit!.roh(z.option!).first;
  }

  /// So viele Nachtminuten spart ein Gespräch, in dem jeder Ton sitzt.
  int get gespraechGewinn => const ZugParameter().gespraechGewinn;

  /// Das Gespräch ist vorbei. [gut]: Jeder Ton saß, das spart Nachtminuten.
  /// Die Aussage danach ist immer dieselbe.
  void gespraechGefuehrt({required bool gut}) {
    final z = zug;
    if (z == null || gespraechsszene == null) return;
    _gefragt[z.id] = gut;
    if (gut) _partie.gutGefragt();
    _merke('gefragt', {'gut': gut});
    _melde();
    notifyListeners();
  }

  /// Was die Person im Gespräch dieser Wahl herzeigt oder wovon sie erzählt (Feld `fund` ihrer Szene).
  ({String was, Color? farbe})? gezeigt(String option) {
    final szene = daten.handarbeit?.roh(option).firstOrNull;
    final was = szene?.text('fund') ?? '';
    return was.isEmpty ? null : (was: was, farbe: farbeAus(szene!.text('fundfarbe')));
  }

  /// Bild des wichtigsten Fundes der Stelle, an der man gerade war (Wort der
  /// Handgriffe), für das Ergebnisblatt: das gesuchte Beweisstück selbst,
  /// sonst das erste Ding, sonst die erste Spur der letzten Szene. Fragt man eine Person, ist es das,
  /// was sie herzeigt, sonst das Notizbuch.
  ({String was, Color? farbe}) get handfund {
    final z = zug, stelle = z?.option ?? z?.abstecher;
    if (selbstFragen) return (stelle == null ? null : gezeigt(stelle)) ?? (was: 'notizbuch', farbe: null);
    final szenen = stelle == null ? null : daten.handarbeit?.szenen(stelle, (f) => spiel.ermittlung.gibtEs(f, spiel.pfad));
    ({String was, Color? farbe}) bild(Map<String, Object?> f) => (was: f.text('was'), farbe: farbeAus(f.text('farbe')));
    ({String was, Color? farbe})? erster, ding;
    for (final s in szenen ?? const <Map<String, Object?>>[]) {
      final funde = s.liste('funde');
      for (final f in funde) {
        if (f.text('fakt').startsWith('f_fundort')) return bild(f);
      }
      if (funde.isNotEmpty) erster = bild(funde.first);
      // Ein Ding sagt mehr als ein Abdruck daneben.
      ding ??= funde.where((f) => !(fundstuecke[f.text('was')]?.spur ?? true)).map(bild).firstOrNull;
    }
    return ding ?? erster ?? (was: 'schluessel', farbe: null);
  }

  /// Sucht der Tisch an dieser Stelle gründlich (mehr Nachtminuten eingesetzt)?
  bool get gruendlich => _partie.gruendlich;

  /// Die Stelle ist selbst abgesucht: [stufe] gilt wie ein Wurf.
  void vonHand(Stufe stufe) {
    _partie.vonHand(stufe);
    _merke('hand', {'stufe': stufe.name});
    _zugGeaendert();
  }

  /// Tischruf nach Pech; [karte] (Nochmal bzw. Umweg passend zum Ruf) macht ihn kostenfrei.
  void tischruf(Tischruf ruf, {String? karte}) {
    _partie.tischruf(ruf, karte: karte);
    _merke('ruf', {'ruf': ruf.name, 'karte': karte});
    _zugGeaendert();
  }

  void _zugGeaendert() {
    final z = zug;
    if (z != null && z.phase == RundenZugPhase.fund && z.option != null) {
      final ziel = karte.ziele[z.option]!;
      _funde[z.id] = z.funde;
      _letzterFund = (entscheidung: z.id, ziel: ziel, funde: z.funde);
    }
    _melde();
    notifyListeners();
  }

  /// Entwickler-Hook: Der Kartenbildschirm stellt den Detektiv neben dieses
  /// Ziel (Skript für E2E-Läufe). Im Spiel bleibt er leer.
  final ValueNotifier<KartenZiel?> detektivSetzen = ValueNotifier(null);

  /// Entwickler-Hook: Der Kartenbildschirm stellt den Detektiv an diese Stelle.
  final ValueNotifier<(double, double)?> detektivAn = ValueNotifier(null);

  final Map<String, List<Aufdeckung>> _funde = {};

  /// Alle bisherigen Funde je Entscheidung (Notizbuch des Detektivs). Mit „Dein
  /// Moment“ kommen verzögerte Funde (Umweg, „mauert“) ab dem Zwischenresümee
  /// ihrer Runde dazu, wie online ([nachgereicht]).
  Map<String, List<Aufdeckung>> get funde => Map.unmodifiable({..._funde, ...nachgereicht});

  ({String entscheidung, KartenZiel ziel, List<Aufdeckung> funde})? _letzterFund;

  /// Fund der zuletzt bestätigten Entscheidung, bis er gelesen ist.
  ({String entscheidung, KartenZiel ziel, List<Aufdeckung> funde})? get letzterFund => _letzterFund;

  void fundGelesen() {
    // Stockt das Bild, trifft ein zweiter Tipp noch die alte Karte: Dann ist der Fund schon gelesen.
    if (mitWuerfel && zug?.phase != RundenZugPhase.fund) return;
    if (mitWuerfel) _partie.fundGelesen();
    _letzterFund = null;
    _merke('fund');
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Ermittlungsbogen: die Tabelle aus der Druckfassung am Bildschirm. Er zählt
  // für keine Wertung und verrät nie, ob ein Kreuz oder ein Strich stimmt.

  bool _kombinieren = false;

  /// Zieht der Tisch die Schlüsse selbst? Dann nennt das Resümee niemanden, und
  /// die Kreuze auf dem Bogen setzt der Detektiv von Hand.
  bool get kombinieren => _kombinieren;

  /// Arten von Funden mit eigener Zeile, in der Reihenfolge des gedruckten Bogens.
  late final List<String> bogenArten = () {
    const reihe = ['alibi', 'nebendelikt', 'spaetankunft', 'motiv', 'zusatzindiz', 'fundort', 'schluesselbeweis'];
    final da = {for (final f in spiel.ermittlung.fakten.values) f.typ};
    return [for (final t in reihe) if (da.contains(t)) t];
  }();

  final Set<(String, String)> _handkreuze = {};
  final Set<String> _gestrichen = {};

  /// Kreuze je Kernperson: aus den sichtbaren Funden, sonst von Hand gesetzt.
  Map<String, Set<String>> get bogenKreuze => kombinieren
      ? {for (final p in kernverdaechtige) p: {for (final (wer, art) in _handkreuze) if (wer == p) art}}
      : bogenFunde;

  /// Die Kreuze, die aus den sichtbaren Funden folgen.
  @protected
  Map<String, Set<String>> get bogenFunde => spiel.ermittlung.stand(spiel.sichtbareFakten());

  /// Personen, die der Tisch durchgestrichen hat.
  Set<String> get bogenGestrichen => Set.unmodifiable(_gestrichen);

  /// Setzt ein Kreuz von Hand oder nimmt es weg (nur mit [kombinieren]).
  void bogenKreuz(String person, String art) {
    if (!kombinieren) throw StateError('Die Kreuze kommen aus den Funden');
    if (!kernverdaechtige.contains(person) || !bogenArten.contains(art)) throw ArgumentError('kein Feld $person, $art');
    if (!_handkreuze.remove((person, art))) _handkreuze.add((person, art));
    _merke('kreuz', {'person': person, 'art': art});
    bogenGeaendert();
    notifyListeners();
  }

  /// Streicht eine Person durch oder nimmt sie wieder auf.
  void bogenStreichen(String person) {
    if (!kernverdaechtige.contains(person)) throw ArgumentError('$person steht nicht auf dem Bogen');
    if (!_gestrichen.remove(person)) _gestrichen.add(person);
    _merke('strich', {'person': person});
    bogenGeaendert();
    notifyListeners();
  }

  /// Für Sitzungen ohne Abendstand (online): nach jedem Eintrag von Hand.
  @protected
  void bogenGeaendert() {}

  /// Was von Hand auf dem Bogen steht, für die Ablage eines Online-Geräts.
  Map<String, Object?> get bogenStand => {
        'kreuze': [for (final (p, a) in _handkreuze) [p, a]],
        'striche': [..._gestrichen],
      };

  /// Liest [bogenStand] zurück; Unbekanntes fällt weg.
  void bogenStandUebernehmen(Object? stand) {
    if (stand is! Map) return;
    final kern = {...kernverdaechtige};
    for (final k in stand['kreuze'] is List ? stand['kreuze'] as List : const []) {
      if (k case [final String p, final String a] when kern.contains(p) && bogenArten.contains(a)) _handkreuze.add((p, a));
    }
    for (final p in stand['striche'] is List ? stand['striche'] as List : const []) {
      if (p is String && kern.contains(p)) _gestrichen.add(p);
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Gruppenwahl (reihum verdeckt; nie eine Stimmenzahl)

  final Map<String, bool> _stimmen = {};

  /// Rollen, die in dieser Runde noch wählen müssen.
  List<String> get offeneWaehler => [for (final r in besetzt) if (!_stimmen.containsKey(r)) r];
  bool get alleGestimmt => phase == PartyPhase.gruppenwahl && offeneWaehler.isEmpty;

  /// Stimme der Rolle (nur in ihrer verdeckten Ansicht): A kooperativ, B nicht.
  void stimme(String rolle, {required bool kooperativ}) {
    if (phase != PartyPhase.gruppenwahl) throw StateError('keine Gruppenwahl');
    _nurVerdeckt(rolle);
    _stimmen[rolle] = kooperativ;
    _verdeckt = null;
    if (offeneWaehler.isEmpty) _auswerten();
    _merke('stimme', {'rolle': rolle, 'kooperativ': kooperativ});
    notifyListeners();
  }

  void _auswerten() {
    final pfad = spiel.pfad;
    final abstimmen = mitWuerfel ? _partie.abstimmen : spiel.abstimmen;
    abstimmen(
      kooperativ: [for (final e in _stimmen.entries) if (e.key != pfad && e.value) e].length,
      taeterSabotiert: _stimmen[pfad] == false,
    );
    _melde();
  }

  // ---------------------------------------------------------------------------
  // „Dein Moment“ (Finale §3): Jede besetzte Rolle zieht in den Gesprächen
  // geheim einen Zug. Reihum in der verdeckten Einzelansicht ([momentZeigen]),
  // im Solo ziehen die Bots. Aus den Gesprächen geht es erst, wenn alle Menschen
  // gezogen haben; zu Beginn der Ermittlung liest der Vorleser die Folgen. Was
  // die Schicht zeigt, kommt aus denselben Ansichten wie online ([EinflussRaum]).

  /// Raumseite der Schicht an diesem Gerät: baut die Ansichten aus der Partie,
  /// merkt die Bots je Runde und ihre Reaktionsblasen. Online liest der Gastgeber
  /// die Ansichten des Raums.
  EinflussRaum? _einflussRaum;

  /// Raumseite für die Ansichten (an einem Gerät die eigene, sonst eine leere).
  EinflussRaum get _raumSeite => _einflussRaum ??= EinflussRaum(_partie.einfluss!.regeln);

  /// Spielt der Abend „Dein Moment“?
  bool get einfluss => mitWuerfel && _partie.einfluss != null;

  /// Die Schicht der Partie (Züge, Folgen, Ziele), sonst `null`.
  EinflussAbend? get einflussAbend => mitWuerfel ? _partie.einfluss : null;

  void _einflussPruefen({required bool einfluss, required bool druck}) {
    if (!einfluss) return;
    if (druck) throw ArgumentError('Das Druckspiel bleibt ohne Dein Moment');
    if (daten.einfluss == null) throw ArgumentError('Diese Akte hat kein Dein Moment');
  }

  /// Baut die Partie mit den Regeln der Akte neu (vor ihrer Einrichtung); Deck und
  /// Erkundungsorte bleiben. Bots und Ertappt ziehen aus dem Salz des Abends.
  void _einflussPartie() {
    final r = daten.einfluss!;
    _partie = RundenPartie(daten.kanon,
        quelle: _quelle, ermittlung: daten.karte.ermittlung, vorrat: _partie.vorrat, abstecher: _partie.abstecherOrte, einfluss: r, salz: _salz);
    _einflussRaum = EinflussRaum(r);
  }

  /// Vor dem Wechsel aus den Gesprächen: Wer fehlt, zieht als Bot (an einem
  /// Gerät nur im Solo). Liefert die Runde der Folgen, sonst `null`.
  int? _einflussVorFolgen() {
    if (!einfluss || phase != PartyPhase.gespraeche) return null;
    _raumSeite.vorFolgen(_partie, (_) => !solo);
    return runde;
  }

  void _einflussNachFolgen(int? runde) {
    if (runde == null) return;
    _raumSeite.nachFolgen(_partie, runde);
  }

  /// Öffentlich `einfluss` (wie im Raum); `null` ohne Schicht.
  @protected
  Map<String, Object?>? get einflussOeffentlich => einfluss ? _raumSeite.oeffentlich(_partie, mensch: (_) => !solo) : null;

  /// Öffentliche Lage der Schicht: Leisten, Folgen, Tischwerte, Funde, Nachfragen.
  EinflussLage? get einflussLage {
    final j = einflussOeffentlich;
    return j == null ? null : EinflussLage.ausJson(j);
  }

  /// Rollen mit Menschen, die ihren Moment in dieser Runde noch nicht gezogen
  /// haben (reihum alle besetzten, im Solo keine).
  List<String> get momentOffen {
    final e = einflussAbend;
    if (e == null || solo || phase != PartyPhase.gespraeche) return const [];
    return [for (final r in besetzt) if (e.stand.zug(runde, r) == null) r];
  }

  /// Hat [rolle] in dieser Runde schon gezogen?
  bool momentGezogen(String rolle) => einflussAbend?.stand.zug(runde, rolle) != null;

  /// Dürfen die Gespräche enden? Ohne Schicht immer; sonst, wenn alle Menschen gezogen haben.
  bool get momentFertig => !einfluss || phase != PartyPhase.gespraeche || momentOffen.isEmpty;

  String? _momentRolle;

  /// Rolle, deren Moment gerade verdeckt offen ist, sonst `null`.
  String? get momentAnsicht => _verdeckt != null && _verdeckt == _momentRolle && phase == PartyPhase.gespraeche ? _verdeckt : null;

  /// „Ich bin `Name`, zeig her“ für den Moment: die verdeckte Ansicht von [rolle].
  void momentZeigen(String rolle) {
    if (!einfluss || phase != PartyPhase.gespraeche) throw StateError('Kein Moment in diesem Abschnitt');
    _momentRolle = rolle;
    zeigeVerdeckt(rolle);
  }

  /// Privat `moment` von [rolle] (nur verdeckt oder nach dem Finale).
  MomentSicht momentSicht(String rolle) {
    _nurVerdeckt(rolle);
    if (!einfluss) throw StateError('Ohne Dein Moment gibt es keinen Moment');
    return MomentSicht.ausJson(_raumSeite.moment(_partie, rolle));
  }

  /// Der geheime Zug von [rolle] in dieser Runde (nur verdeckt). Danach ist der
  /// Bildschirm zugedeckt; bis zu den Folgen lässt er sich ändern.
  void momentZug(String rolle, ZugArt art, {String? ziel, String? tipp}) {
    if (phase != PartyPhase.gespraeche) throw StateError('Ein Zug geht nur in den Gesprächen.');
    _nurVerdeckt(rolle);
    _partie.zugSetzen(rolle, art, ziel: ziel, tipp: tipp);
    _verdeckt = null;
    _momentRolle = null;
    _merke('moment', {'rolle': rolle, 'art': art.name, 'ziel': ziel, 'tipp': tipp});
    notifyListeners();
  }

  /// Zwei Sterne von [rolle] mit Live-Stand (nur verdeckt oder nach dem Finale).
  List<SternSicht> zielStaende(String rolle) {
    _nurVerdeckt(rolle);
    final e = einflussAbend;
    if (e == null) return const [];
    return [for (final z in e.zielStaende(rolle)) SternSicht(nr: z.ziel.nr, schluessel: z.ziel.schluessel, stand: z.stand)];
  }

  /// Runde, deren Folgen an diesem Gerät gelesen sind (nicht im Journal: nach dem Fortsetzen liegen sie wieder offen).
  int _folgenGelesen = 0;

  /// Liegen die Folgen der Runde noch offen (zu Beginn der Ermittlung, bis der Vorleser sie gelesen hat)?
  bool get folgenOffen => einfluss && phase == PartyPhase.entscheidungen && _folgenGelesen != runde && einflussAbend?.stand.folgenVon(runde) != null;

  /// Die Folgen sind vorgelesen; die Ermittlung beginnt. Das Gerät geht an den
  /// Detektiv: Das Pult mit der Zug-Tafel ist zu (Finale §3.12).
  void folgenGelesen() {
    if (_folgenGelesen == runde) return;
    _folgenGelesen = runde;
    _pult = false;
    notifyListeners();
  }

  /// Tischwert der Option [optionId] in dieser Runde (Abzeichen), `null` ohne Schicht.
  int? tischwert(String optionId) => einfluss ? _partie.tisch(optionId) : null;

  /// Zeile „Tisch“ der Chancenvorschau beim Wurf einer Pflichtsuche, sonst `null`.
  ({int tisch, int umweg})? get tischVorschau {
    final z = zug;
    if (!einfluss || z == null || z.phase != RundenZugPhase.wurf) return null;
    return _partie.tischVorschau();
  }

  /// Wortlaut einer Randnotiz (Beobachtung) und wer sie gemacht hat.
  ({String? wer, String text})? randnotiz(String id) {
    final b = spiel.ermittlung.beobachtungJson(id);
    final t = b?['text'];
    return t is String ? (wer: b?['wer'] as String?, text: t) : null;
  }

  /// Nachfragen nach Runde 3, vor der Anklage (§3.5); ohne Schicht 0.
  int get nachfragenOffen => einfluss ? _partie.nachfragenOffen : 0;

  /// Gewählte Optionen mit noch verborgener Randnotiz.
  List<String> get nachfrageOptionen => einfluss ? _partie.nachfrageOptionen : const [];

  /// Eine Nachfrage zu [optionId]: zeigt deren nächste Randnotiz (öffentlich in [einflussLage]).
  void nachfrage(String optionId) {
    _partie.nachfrage(optionId);
    _merke('nachfrage', {'option': optionId});
    notifyListeners();
  }

  /// Funde, die bis zum Zwischenresümee warteten (Umweg, „mauert“), sobald es sie zeigt.
  Map<String, List<Aufdeckung>> get nachgereicht {
    final e = einflussAbend;
    if (e == null) return const {};
    return {for (var r = 1; r <= runde; r++) ...e.nachgereicht(r)};
  }

  /// Zug-Tafel der laufenden Runde für den Erzähler (privat), sonst `null`.
  @protected
  Map<String, Object?>? get einflussTafelRoh => einfluss ? _raumSeite.tafel(_partie) : null;

  /// Zug-Tafel am offenen Erzählerpult, online beim Erzähler-Sitz.
  TafelSicht? get einflussTafel => pultOffen ? TafelSicht.ausJson(einflussTafelRoh) : null;

  /// Zug-Tafel für das Erzähler-Handy reihum (Begleiter): dieselbe wie am
  /// offenen Pult, nur an dieses eine Handy; ohne Erzähler am Tisch `null`.
  Map<String, Object?>? get einflussTafelBegleiter => erzaehlerAmPult ? einflussTafelRoh : null;

  /// `aufloesung.einfluss` (erst nach dem Finale), sonst `null`.
  @protected
  Map<String, Object?>? get einflussAufloesungRoh => einfluss && nachFinale ? _raumSeite.aufloesung(_partie) : null;

  /// Protokoll der Nacht, Sterne, Tipps und Auszeichnungen (erst nach dem Finale).
  AufloesungSicht? get einflussAufloesung => AufloesungSicht.ausJson(einflussAufloesungRoh);

  /// Online: Abendzeit des letzten Aufrufs im Moment, sonst `null`. An einem Gerät gibt es keinen.
  int? get momentAufruf => null;

  /// Online: den letzten Aufruf geben (wer leitet). An einem Gerät nichts.
  void letzterAufruf() {}

  // ---------------------------------------------------------------------------
  // Anklage, Finale, Auflösung

  List<String> get kernverdaechtige => kanon.kernverdaechtige;

  void anklagen(String person) {
    if (mitWuerfel) {
      _partie.anklagen(person);
    } else {
      spiel.anklagen(person);
    }
    _merke('anklage', {'person': person});
    _melde();
    notifyListeners();
  }

  String? get angeklagt => spiel.angeklagt;

  bool get nachFinale => phase.index >= PartyPhase.finale.index;

  void _nurNachFinale() {
    if (!nachFinale) throw StateError('erst nach dem Finale');
  }

  /// Täter-Pfad (erst nach dem Finale).
  String get pfad {
    _nurNachFinale();
    return spiel.pfad;
  }

  // ---------------------------------------------------------------------------
  // Abendstand (M8): jeder Schritt als Befehl, damit ein Abend nach dem Neuladen
  // weitergeht. Würfel und Bots hängen am Salz; dieselben Befehle mit demselben
  // Salz ergeben denselben Abend.

  final List<Map<String, Object?>> _befehle = [];

  void _merke(String befehl, [Map<String, Object?> werte = const {}]) => _befehle.add({'b': befehl, ...werte});

  /// Formatversion des Abendstands. Version 2 (A-051): Befragungen als Befehle
  /// `befragt` und `befragtFertig`; ein Stand der Version 1 einer Akte mit dem
  /// Modell befragung stammt aus der alten Fassung und wird verworfen. Version 3
  /// (Finale §3.14): „Dein Moment“ mit `einrichten {einfluss: true}` und den
  /// Befehlen `moment` und `nachfrage`; Stände ohne den Eintrag laufen ohne Schicht.
  /// Ebenfalls in Version 3: die Einstimmung (A-063) mit `einrichten {einstimmung:
  /// true}` und dem Befehl `einstimmung`; Stände ohne den Eintrag spielen ohne sie.
  /// Und der Ermittlungsbogen mit `einrichten {kombinieren: true}`, `kreuz` und `strich`.
  static const abendstandFormat = 'abendstand/3';

  /// Formate, die [fortsetzen] noch liest.
  static const abendstandFormate = {'abendstand/1', 'abendstand/2', abendstandFormat};

  /// Der Abend zum Ablegen (JSON): Akte, Salz und alle Befehle seit dem Anlegen.
  Map<String, Object?> get abendstand => {
        'format': abendstandFormat,
        'fall': daten.fall,
        'salz': _salz,
        'titel': kanon.fall['titel'],
        'phase': phase.name,
        'runde': runde,
        'befehle': [for (final b in _befehle) {...b}],
      };

  /// Baut einen abgelegten Abend wieder auf: neue Sitzung mit demselben Salz,
  /// alle Befehle der Reihe nach. Das Deck kommt aus [katalog], die
  /// Erkundungsorte aus [abstecher] (beides wie beim Anlegen). Eine offene
  /// verdeckte Ansicht wird geschlossen: Das Gerät liegt danach vielleicht in
  /// anderen Händen. Wirft [FormatException], wenn der Stand nicht passt.
  static PartySitzung fortsetzen(
    PartyDaten daten,
    Map<String, Object?> stand, {
    KartenKatalog? katalog,
    List<AbstecherOrt> abstecher = const [],
  }) {
    if (!abendstandFormate.contains(stand['format']) || stand['fall'] != daten.fall || stand['salz'] is! String) {
      throw const FormatException('Abendstand passt nicht zur Akte');
    }
    // Vor dem Modell befragung kannte der Schlosskeller drei Pflichtgespräche je Rolle.
    if (stand['format'] == 'abendstand/1' && daten.texte.besetzung.befragungsmodell) throw const AbendstandVeraltet();
    final s = PartySitzung(daten, salz: stand['salz'] as String);
    try {
      for (final b in stand['befehle'] as List) {
        s._spiele((b as Map).cast<String, Object?>(), katalog: katalog, abstecher: abstecher);
      }
    } catch (e) {
      s.dispose();
      throw FormatException('Abendstand nicht abspielbar: $e');
    }
    if (s.verdeckt != null) s.verdecken();
    return s;
  }

  void _spiele(Map<String, Object?> b, {KartenKatalog? katalog, List<AbstecherOrt> abstecher = const []}) {
    String? text(String k) => b[k] as String?;
    switch (b['b']) {
      case 'karten':
        final vorrat = [for (final id in b['vorrat'] as List) id as String];
        final orte = [for (final id in b['abstecher'] as List) id as String];
        kartenAnlegen(
          vorrat: katalog == null || vorrat.isEmpty ? null : TischVorrat.aus(vorrat, katalog),
          abstecher: [for (final id in orte) abstecher.firstWhere((a) => a.id == id)],
        );
      case 'karte':
        karteSpielen(text('id')!);
      case 'abstecher':
        starteAbstecher(text('id')!, karte: text('karte'));
      case 'stimmeAn':
        stimmeAn = b['wert'] == true;
      case 'titel':
        zurEinrichtung();
      case 'einrichten':
        einrichten(
          rollen: b['rollen'] as int,
          detektiv: text('detektiv')!,
          code: text('code'),
          druck: b['druck'] == true,
          solo: b['solo'] == true,
          rundendauerMinuten: b['minuten'] as int? ?? 30,
          namen: ((b['namen'] as Map?) ?? const {}).cast<String, String>(),
          // Abende vor M3 legten den Detektivnamen unter `geburtstagskind` ab.
          detektivName: text('detektivName') ?? text('geburtstagskind') ?? '',
          erzaehlerName: text('erzaehler') ?? '',
          // Abende ohne den Schlüssel (kurz, vor M7b) bleiben kurz.
          fassung: Abendfassung.lesen(b['fassung']),
          // Abende ohne den Schlüssel spielen ohne Einstimmung (A-063).
          einstimmung: b['einstimmung'] == true,
          // Stände ohne den Schlüssel (vor abendstand/3 oder ohne Schicht) bleiben ohne „Dein Moment“.
          einfluss: b['einfluss'] == true,
          kombinieren: b['kombinieren'] == true,
        );
      case 'zeigen':
        zeigeVerdeckt(text('rolle')!);
      case 'verdecken':
        verdecken();
      case 'gelesen':
        soloGespraechGelesen(text('id')!);
      case 'zweifel':
        zweifeln(text('id')!, an: b['an'] == true);
      case 'befragt':
        befragen(text('id')!, b['frage'] as int);
      case 'befragtFertig':
        befragungErledigt(text('id')!);
      case 'erkundet':
        erkunden(text('ort')!);
      case 'weiter':
        weiter();
      case 'an':
        if (!schlageVorAn(text('kennung')!)) throw StateError('Vorschlag an ${b['kennung']} nicht möglich');
      case 'vor':
        schlageVor(text('option')!);
      case 'verwerfen':
        verwerfen();
      case 'bestaetigen':
        bestaetigen(gruendlich: b['gruendlich'] == true, karte: text('karte'));
      case 'aktion':
        if (!aktionFertig(b['nummer'] as int)) throw StateError('Aktion ${b['nummer']} nicht möglich');
      case 'wurf':
        wuerfeln(marke: b['marke'] == true, karte: text('karte'));
      case 'hand':
        vonHand(Stufe.values.byName(text('stufe')!));
      case 'gefragt':
        gespraechGefuehrt(gut: b['gut'] == true);
      case 'ruf':
        tischruf(Tischruf.values.byName(text('ruf')!), karte: text('karte'));
      case 'fund':
        fundGelesen();
      case 'kreuz':
        bogenKreuz(text('person')!, text('art')!);
      case 'strich':
        bogenStreichen(text('person')!);
      case 'stimme':
        stimme(text('rolle')!, kooperativ: b['kooperativ'] == true);
      case 'moment':
        momentZug(text('rolle')!, ZugArt.lesen(b['art']) ?? (throw FormatException('unbekannte Zugart ${b['art']}')),
            ziel: text('ziel'), tipp: text('tipp'));
      case 'nachfrage':
        nachfrage(text('option')!);
      case 'anklage':
        anklagen(text('person')!);
      case 'tiefe':
        erzaehltiefe = Erzaehltiefe.values.byName(text('wert')!);
      case 'gespraech':
        if (!randgespraechBeginnen(text('figur')!)) throw StateError('Gespräch mit ${b['figur']} nicht möglich');
      case 'wahl':
        final g = _gespraech ?? (throw StateError('kein Gespräch'));
        randgespraechWaehlen(g.wahlen[b['nr'] as int]);
      case 'gespraechEnde':
        randgespraechBeenden();
      case 'einstimmung':
        if (b['ueberspringen'] == true) {
          einstimmungUeberspringen();
        } else {
          if (b['schritt'] != einstimmungNr) throw StateError('Einstimmung an Schritt ${b['schritt']} nicht möglich');
          einstimmungWeiter();
        }
      case 'rundgang':
        if (b['ueberspringen'] == true) {
          rundgangUeberspringen();
        } else {
          if (b['station'] != rundgangStation) throw StateError('Rundgang an Station ${b['station']} nicht möglich');
          rundgangWeiter();
        }
      default:
        throw FormatException('unbekannter Befehl ${b['b']}');
    }
  }

  // ---------------------------------------------------------------------------
  // Gespräche mit Wahl (M6): Randgespräche mit unbesetzten Zeugen auf der Karte.
  // Sie kosten keine Zeit, würfeln nicht und schreiben nie in die Wertung; ihre
  // Flags gelten nur für diesen Abend und färben das Nachspiel (R1–R12).

  /// Erzähltiefe des Abends; `aus` heißt: wie bisher, ohne Randgespräche.
  Erzaehltiefe get erzaehltiefe => _erzaehltiefe;
  set erzaehltiefe(Erzaehltiefe wert) {
    _erzaehltiefe = wert;
    _merke('tiefe', {'wert': wert.name});
  }

  Erzaehltiefe _erzaehltiefe = Erzaehltiefe.voll;

  final Set<String> _erzaehlFlags = {};
  final Set<String> _gefuehrteGespraeche = {};
  GespraechsLauf? _gespraech;

  /// Laufendes Randgespräch oder `null`.
  GespraechsLauf? get gespraech => _gespraech;

  /// Flags aus den geführten Gesprächen dieses Abends.
  Set<String> get erzaehlFlags => Set.unmodifiable(_erzaehlFlags);

  ErzaehlUmwelt get _erzaehlUmwelt => ErzaehlUmwelt(
        runde: runde.clamp(1, 3),
        flags: _erzaehlFlags,
        hatFund: _funde.values.any((f) => f.isNotEmpty),
        tiefe: erzaehltiefe,
      );

  /// Kann der Detektiv jetzt mit [figur] (Kanon-Kennung) ein Randgespräch führen?
  /// Zwischen zwei Zügen auf der Karte, nie mit Kernverdächtigen. Eine Rolle,
  /// die ein Mensch spielt, spricht nicht durch die App; im Solo-Spiel spielen
  /// Bots die Rollen, dort sind alle Zeugen ansprechbar.
  bool randgespraechMoeglich(String figur) =>
      phase == PartyPhase.entscheidungen &&
      _gespraech == null &&
      zug == null &&
      _vorschlag == null &&
      _letzterFund == null &&
      !kernverdaechtige.contains(figur) &&
      (solo || !besetzt.contains(figur)) &&
      daten.erzaehlung?.offenFuer(figur, _erzaehlUmwelt, gefuehrt: _gefuehrteGespraeche) != null;

  /// Beginnt das nächste offene Randgespräch mit [figur].
  bool randgespraechBeginnen(String figur) {
    if (!randgespraechMoeglich(figur)) return false;
    final g = daten.erzaehlung!.offenFuer(figur, _erzaehlUmwelt, gefuehrt: _gefuehrteGespraeche)!;
    _gespraech = GespraechsLauf(g, _erzaehlUmwelt);
    _merke('gespraech', {'figur': figur});
    notifyListeners();
    return true;
  }

  /// Antwortet im laufenden Randgespräch.
  void randgespraechWaehlen(Wahl w) {
    final g = _gespraech;
    if (g == null || !g.wahlen.contains(w)) return;
    final nr = g.wahlen.indexOf(w);
    g.waehle(w);
    _merke('wahl', {'nr': nr});
    notifyListeners();
  }

  /// Beendet das Randgespräch; seine Flags gelten ab jetzt für den Abend.
  void randgespraechBeenden() {
    final g = _gespraech;
    if (g == null) return;
    _erzaehlFlags.addAll(g.neueFlags);
    _gefuehrteGespraeche.add(g.gespraech.id);
    _gespraech = null;
    _merke('gespraechEnde');
    randgespraechGefuehrt();
    notifyListeners();
  }

  /// Nach jedem beendeten Randgespräch. Der Online-Gastgeber legt hier den
  /// [erzaehlstand] ab; sein Abend steht im Raum, nicht im Befehlsprotokoll.
  @protected
  void randgespraechGefuehrt() {}

  /// Flags und geführte Gespräche dieses Abends (JSON).
  @protected
  Map<String, Object?> get erzaehlstand => {
        'flags': _erzaehlFlags.toList()..sort(),
        'gefuehrt': _gefuehrteGespraeche.toList()..sort(),
      };

  /// Übernimmt einen abgelegten [erzaehlstand] (Rückkehr des Online-Gastgebers).
  @protected
  void erzaehlstandUebernehmen(Map<String, Object?> stand) {
    _erzaehlFlags.addAll([for (final f in stand['flags'] as List? ?? const []) f as String]);
    _gefuehrteGespraeche.addAll([for (final g in stand['gefuehrt'] as List? ?? const []) g as String]);
    notifyListeners();
  }

  /// Nachspiel nach dem Finale: je Zeuge höchstens ein Satz (R10).
  List<Epilog> get nachspiel {
    _nurNachFinale();
    return daten.erzaehlung?.nachspiel(_erzaehlFlags, richtig: spiel.ende.richtig) ?? const [];
  }

  /// Ende des Abends (erst nach dem Finale).
  EndeRegel get ende {
    _nurNachFinale();
    return spiel.ende;
  }

  /// Gibt es zu dieser Akte eine Rückblende als Zeitraffer? Akten ohne
  /// Simulation erzählen sie nur: Text `rueckblende.<pfad>`, keine Bildszene.
  bool get hatRueckblende => kanon.hatSimulation;

  /// Rückblende des Pfads (erst nach dem Finale); nur für Akten mit [hatRueckblende].
  Rueckblende get rueckblende {
    _nurNachFinale();
    return _rueckblende ??= karte.rueckblende(spiel.pfad);
  }

  Rueckblende? _rueckblende;

  /// Uhrzeit, die die laufende Rückblende gerade zeigt (gesetzt von der Ansicht).
  /// Nur der Entwickler-Einstieg liest sie, um eine Fotostelle im Stromausfall zu treffen.
  Uhrzeit? rueckblendeZeit;
}

/// Ein Abendstand aus der Fassung vor dem Modell befragung (A-051): Er lässt sich
/// nicht mehr abspielen und wird mit einem Hinweis verworfen.
class AbendstandVeraltet extends FormatException {
  // Technische Meldung (nur Protokoll); den Hinweis zeigt die Detektei aus dem ARB.
  const AbendstandVeraltet() : super('abendstand_veraltet');
}
