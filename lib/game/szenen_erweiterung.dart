import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import 'scene/menge.dart';
import 'scene/regungen.dart';
import 'schleichen.dart';

/// Optionale Erweiterung einer `GameSession` für Szenen ohne Mordakte-Engine
/// (Partymodus, E-030). [MordakteGame] prüft `session is SzenenErweiterung`;
/// ohne sie bleibt alles wie bisher (Bestandsschutz).
abstract interface class SzenenErweiterung {
  /// Beschriftung der Aktion an einer Figur; `null` heißt: gerade nicht
  /// ansprechbar (die Figur bleibt sichtbar).
  String? npcAktion(String npcId);

  /// Wird eine Figur untersucht statt befragt? Dann zeigt der Aktionsknopf die
  /// Lupe statt der Sprechblase (E-038).
  bool npcUntersuchen(String npcId);

  /// Beschriftung der Aktion an einem Hotspot; `null` heißt: Vorgabe nach Art.
  String? hotspotAktion(String hotspotId);

  /// Licht der Szene; `null` heißt: Licht nach Spielphase wie bisher.
  SzenenLicht? get licht;

  /// Räume im Sichtfeld, wenn der eigene Detektiv bei ([x], [y]) steht.
  /// `null` heißt: kein Nebel des Krieges.
  Set<String>? sichtbareRaeume(double x, double y);

  /// Hervorhebung einer Figur in einer Rückblende: `null` normal, `0` nur
  /// Umriss im Dunkeln, `1` hervorgehoben.
  double? hervorhebung(String npcId);

  /// Ruhe-Animation einer stehenden Figur (Atmen, leichtes Wiegen).
  bool get ruheAnimation;

  /// Kleine Effekte (Master 7.13): Seifenblasen aus der Pfeife des eigenen
  /// Detektivs im Stand, Gags an Rüstung (`party_ruestung`) und Kamin
  /// (`party_kamin`), wenn der Detektiv vorbeikommt.
  bool get kleineEffekte;

  /// Aussehen des eigenen Detektivs aus dem Kanon; `null` heißt: Vorgabe.
  LookDef? get detektivAussehen;

  /// Fester Kamerapunkt in Kachelkoordinaten (Rückblende); dann wird die
  /// eigene Figur nicht gezeichnet. `null` heißt: Kamera folgt der Figur.
  Offset? get kamera;

  /// Die Szene meldet die Figuren jedes Frame genau auf ihren Wegen
  /// (Rückblende). Der Renderer übernimmt die Stellen dann direkt: kein
  /// 120-ms-Puffer, keine Sehnen zwischen Proben, kein Teleport-Sprung.
  bool get exakteFiguren;
}

/// Optional: Aussehen der anderen Detektive auf der Karte (gemeinsam ermitteln).
abstract interface class SzenenMitspieler {
  /// `null` heißt: Vorgabe aus Mantel und Hut.
  LookDef? aussehenVon(String detektiv);
}

/// Optional: Die Kamera zeigt statt des Detektivs das ganze Bild, etwa das
/// Schloss bei der Ankunft. Der Detektiv bleibt klein im Vordergrund.
abstract interface class SzenenWeitblick {
  /// Mitte des Ausschnitts (Welt-Bildkoordinaten) und was hineinpassen soll;
  /// `null`: Die Kamera folgt wie sonst dem Detektiv.
  Rect? get weitblick;
}

/// Optional: eine Bühne, der man nur zusieht. Es gibt keine eigene Figur im
/// Bild und keinen Rundflug am Anfang, der Ausschnitt steht sofort.
abstract interface class SzenenBuehne implements SzenenWeitblick {}

/// Optional: ein Gruppenfoto. Alle schauen in die Kamera, der Detektiv steht
/// mit im Bild, und der Ausschnitt passt sich der Gruppe an.
abstract interface class SzenenFoto {
  /// So viel der Szene soll ins Bild passen (Pixel bei Zoom 1).
  Size get ausschnitt;

  /// Reißen gerade alle die Arme hoch? Sonst stehen sie da und lachen.
  bool get jubel;

  /// Wer es war (Figur der Szene): Überführt steht diese Person mit verschränkten Armen daneben,
  /// sonst freut sie sich als Einzige.
  String? get taeter;
}

/// Optionale, vom Spielablauf geführte Figur. Klassische Sessions implementieren
/// dies nicht und behalten ihre Vorhersage, Tastatur und Joystick-Steuerung.
abstract interface class GefuehrteSzene {
  bool get eingabeGesperrt;
  bool get bewegungReduziert;
  SzenenPose? get figurenPose;
  double get posenFortschritt;

  /// Ziel der laufenden Handlung (befragte Person oder untersuchter Ort) in
  /// Kachelkoordinaten. Die Kamera stellt dann Detektiv und Ziel als
  /// Zweier-Einstellung ins Bild (Szenenregie). `null`: keine Handlung.
  Offset? get handlungsZiel;

  /// Nur der tatsächlich laufende Renderer treibt Wege und Posen voran.
  /// Hintergrund-Timer dürfen keine Kartenaktion als gesehen quittieren.
  void szenenSchritt(double sekunden);
}

/// Optional: freiwillige, glitzernde Markierungen in der Szene (offene
/// Abstecher). Sie sind keine Hotspots der Entscheidung: nur ein Funkeln, das
/// den Ort zeigt; gewählt wird über die Aktionsliste des Bildschirms.
abstract interface class SzenenGlanz {
  /// Aktuelle Markierungen in Kachelkoordinaten (leer, wenn nichts offen ist).
  List<SzenenGlanzPunkt> get glanzpunkte;
}

/// Ein Funkeln an einem Ort ([x], [y] in Kachelkoordinaten).
class SzenenGlanzPunkt {
  final String id;
  final double x, y;
  const SzenenGlanzPunkt(this.id, this.x, this.y);
}

enum SzenenPose { gehen, suchen, befragen }

/// Optional: was gerade zur Wahl steht und wie die letzte Wahl ausging, nur zum
/// Zeigen. Der Renderer steckt über jede Person und jeden Ort der laufenden
/// Entscheidung ein Zeichen und feiert den Fund, sobald seine Karte gelesen ist.
/// Über Täter, richtige Wahl oder Würfel sagt beides nichts.
abstract interface class SzenenWahl {
  /// Kennung im Renderer (Figur oder Hotspot) → Art der Handlung; leer, wenn
  /// gerade nichts zu wählen ist.
  Map<String, ZielArt> get wahl;

  /// Kennung aus [wahl], die vorgeschlagen, aber noch nicht bestätigt ist.
  String? get vorgemerkt;

  /// Was davon gerade zählt; `null`: Alles steht gleich zur Wahl (Abend).
  WahlZiele? get wahlZiele;

  /// Ausgang der letzten Handlung, `null` ohne einen.
  SzenenAusgang? get ausgang;
}

/// Was in [SzenenWahl.wahl] golden leuchtet; alles andere trägt nur ein kleines Zeichen.
/// [genannt]: Das Ziel nennt es beim Namen, dann weisen auch die Pfeile am Bildrand nur
/// dorthin. Sonst zeigen sie auf die nächsten drei Zeichen, gleich welche.
typedef WahlZiele = ({Set<String> gold, bool genannt});

/// Optional: Nennt das Ziel nichts beim Namen, darf die Aktionsleiste trotzdem zum nächsten Zeichen führen. Es verrät
/// nichts, was die Zeichen nicht zeigen, und wer nur E drückt, kommt weiter.
abstract interface class SzenenSpurensuche {}

/// Ausgang einer Handlung am [ort] (Kachelkoordinaten): ein Fund oder, bei
/// Pech, nur Spuk. [nummer] steigt mit jedem Ausgang. [fotos] malen, was gefunden wurde;
/// ohne sie steigt eine schlichte Karte auf.
typedef SzenenAusgang = ({int nummer, Offset ort, bool person, bool gelungen, List<void Function(Canvas c, Rect feld)> fotos});

/// Haltung einer Figur in einer Vorführung.
enum Koerperhaltung { steht, geduckt, liegt }

/// Optional: Personen, die nicht mehr aufstehen, je Kennung im Renderer. Ein Fall
/// zeigt sein Opfer dort, wo es gefunden wurde; ansprechen kann man es nicht.
abstract interface class SzenenFundort {
  Map<String, Ruhestatt> get ruhende;
}

/// Wo und wie jemand ruht: in Kachelkoordinaten, liegend oder auf dem Möbel an dieser
/// Stelle sitzend. [hoehe] hebt eine liegende Person auf ein Möbel (in Kachelhöhen).
class Ruhestatt {
  const Ruhestatt(this.x, this.y, {this.hoehe = 0, this.sitzt = false, this.decke, this.blumen = false, this.hut});

  /// Aus `opfer` in `content/welt/<akte>/welt.json`.
  factory Ruhestatt.ausJson(Map<String, Object?> j) {
    Color? farbe(Object? hex) => hex == null ? null : Color(0xFF000000 | int.parse((hex as String).substring(1), radix: 16));
    return Ruhestatt(
      (j['x'] as num).toDouble(),
      (j['y'] as num).toDouble(),
      hoehe: (j['hoehe'] as num?)?.toDouble() ?? 0,
      sitzt: j['lage'] == 'sitzt',
      decke: farbe(j['decke']),
      blumen: j['muster'] == 'gaensebluemchen',
      hut: farbe(j['hut']),
    );
  }

  final double x, y, hoehe;
  final bool sitzt;

  /// Tuch über der liegenden Person oder Decke über den Knien; mit [blumen] gemustert.
  final Color? decke;
  final bool blumen;

  /// Hut auf dem Knie.
  final Color? hut;
}

/// Optional: Regie einer Vorführung (Rückblende im Finale). Die Kamera rückt
/// nach [naehe] heran, Figuren ducken sich oder liegen, wer spricht, trägt
/// eine Sprechblase, und Knall oder Schlag sind zu sehen. Nur Darstellung.
abstract interface class SzenenRegie {
  /// 0 Übersicht, 1 ganz nah.
  double get naehe;

  Koerperhaltung haltungVon(String npcId);

  /// Figuren (Kennung im Renderer), die gerade etwas sagen.
  Set<String> get sprechende;

  /// Knall ([funken]) oder Schlag, der gerade zu sehen ist: Kachelkoordinaten
  /// und Alter in Sekunden.
  ({Offset ort, double alter, bool funken})? get wucht;
}

/// Optional: kleine Spielszenen mit Regie für einzelne Figuren (Bilder der Rückblende). `null` heißt
/// immer: wie sonst.
abstract interface class SzenenSpiel {
  /// Wohin die Figur im Stehen schaut (Bogenmaß in Kacheln).
  double? blickVon(String npcId);

  /// Was sie gerade tut (Name aus `Taetigkeit`), leer für nichts.
  String? spieltGerade(String npcId);

  /// Was sie in der Hand hat (Name aus `Last`).
  String? haelt(String npcId);

  /// Bückt sie sich gerade?
  bool buecktSich(String npcId);

  /// Worauf sie sitzt, wenn an ihrem Platz kein Stuhl steht (Name aus `Sitzgelegenheit`), und wohin die Knie zeigen:
  /// ein Vielfaches des rechten Winkels.
  ({String auf, double blick})? sitzt(String npcId);
}

/// Bildzeichen einer Handlung in der Szene: ansprechen, untersuchen, sich
/// umsehen, die Ebene wechseln oder hinterhergehen.
enum Handlungsbild { sprechen, suchen, umsehen, treppe, folgen, haende }

/// Zeichen an einer freien Stelle der Szene. Mit [wichtig] ein goldener Anstecker
/// mit Wegweiser am Bildrand; sonst ein kleines Zeichen ohne Schein. Ist [id] eine
/// Figur, steht es über ihrem Kopf und geht mit.
class Wegzeichen {
  const Wegzeichen(this.id, this.x, this.y, this.bild, {this.wichtig = true, this.laufen = false});

  final String id;
  final double x, y;
  final Handlungsbild bild;
  final bool wichtig;

  /// Antippen führt einfach hin; sonst entscheidet [SzenenWegzeichen.wegzeichenGewaehlt].
  final bool laufen;
}

/// Optional: Die Szene führt den Detektiv selbst zu ihren Zielen (Streifzug).
/// Der Renderer zeigt die Zeichen und die Wegspur und meldet das Antippen.
abstract interface class SzenenWegzeichen {
  List<Wegzeichen> get wegzeichen;

  /// Das Zeichen [id] ist angetippt; `false`, wenn dabei nichts geschieht.
  bool wegzeichenGewaehlt(String id);

  /// Restlicher geführter Weg auf der gezeigten Ebene, leer ohne einen.
  List<Offset> get laufWeg;
}

/// Jemand, dem man mit [abstand] Kacheln hinterhergehen kann, und das Tempo, mit
/// dem er selbst läuft (Kacheln je Sekunde).
typedef Verfolgung = ({String id, double x, double y, double abstand, double tempo});

/// Optional: Ein Klick auf diese Figur heißt nicht hingehen, sondern dranbleiben.
/// Der Detektiv folgt ihr von selbst, bis man etwas anderes tut.
abstract interface class SzenenVerfolgung {
  /// `null`, solange es niemanden zu verfolgen gibt.
  Verfolgung? get verfolgung;

  /// Der Detektiv heftet sich gerade an sie.
  void verfolge();
}

/// Zustand eines Möbels, einer Lampe oder einer Zimmertür, wenn er vom
/// Üblichen abweicht.
enum DingStand {
  /// Möbel: Türen, Laden und Deckel stehen offen (`DingOeffnung`). Zimmertür:
  /// Sie steht weit offen, auch wenn der Plan sie als verschlossen kennt.
  offen,

  /// Lampe, Kamin oder Gerät ist aus.
  aus,

  /// Zimmertür: abgeschlossen, niemand kommt durch oder sieht hindurch. Möbel:
  /// zu wie sonst. Wer daran geht, rüttelt nur ([SzenenDinge.benutzeDing] wird
  /// trotzdem gemeldet).
  verschlossen,
}

/// Optional: Möbel und Zimmertüren, die sich in der Szene öffnen, und Lichter,
/// die sich schalten lassen. Der Renderer zeichnet den Zustand und den
/// Übergang; was er bedeutet und ob er bleibt, weiß allein die Szene.
abstract interface class SzenenDinge {
  /// Kachel des Möbels oder der Tür → Zustand. Was fehlt, ist wie immer: das
  /// Möbel zu, die Lampe an, die Tür angelehnt.
  Map<(int, int), DingStand> get dinge;

  /// Name und Aktion (etwa „Öffnen“) am freien Möbel oder an der Tür auf
  /// ([x], [y]), `null`: keine. Orte mit eigenem Hotspot und Personen gehen
  /// immer vor.
  ({String name, String aktion})? dingAktion(int x, int y);

  /// Der Detektiv steht davor und benutzt das Ding auf ([x], [y]).
  void benutzeDing(int x, int y);
}

/// Optional: Orte liegen oft auf dem freien Boden vor einem Möbel. Wer das Möbel antippt, meint den Ort.
abstract interface class SzenenMoebelorte {
  /// Kennung des Orts, um den es am Möbel auf ([x], [y]) geht und der noch etwas zeigt.
  String? ortAmMoebel(int x, int y);
}

/// Optional: Der Detektiv belauscht ein Gespräch oder folgt jemandem. Der
/// Renderer führt den Gang ([Schleichen.schritt]), stellt die Beteiligten hin
/// und zeigt Blickfelder und Verdacht. Wie es ausging, erfährt die Szene über
/// `onEnde` des Gangs; danach nimmt sie ihn weg.
abstract interface class SzenenSchleichen {
  Schleichen? get schleichen;

  /// Was die Figur [id] dabei gerade sagt. Es steht in einer Blase über ihr,
  /// blasser, wenn man sie nur durch die Wand hört.
  String? satzVon(String id);
}

/// Optional: Wer in der Nähe redet, ist im Vorbeigehen in Fetzen zu hören. Hingehen lohnt sich, versteckt ist nichts.
abstract interface class SzenenGetuschel {
  /// Was von der Figur [id] gerade zu verstehen ist, `null` für nichts.
  String? getuschelVon(String id);
}

/// Optional: Jemand hat sich im Lauf der Szene umgezogen, die Welt muss dafür nicht neu gebaut werden.
abstract interface class SzenenGarderobe {
  /// Wie die Figur jetzt aussieht, `null`: wie immer.
  LookDef? traegtJetzt(String npcId);
}

/// Leben auf der Straße: was die Leute tun und tragen, und wie der Detektiv
/// sich tarnt. Dazu der Rückweg von der Karte ins Bild, damit die Szene weiß,
/// was gerade wo zu sehen ist (Sucher der Kamera).
abstract interface class SzenenStrasse {
  /// Tätigkeit der Figur (Name aus `Taetigkeit`), `null`: keine besondere.
  String? tutGerade(String npcId);

  /// Was sie in der Hand hat (Name aus `Last`), `null`: nichts Besonderes.
  String? traegt(String npcId);

  /// Wie deutlich die Figur zu sehen ist (0 bis 1).
  double sichtbarkeit(String npcId);

  /// Tätigkeit des Detektivs, solange er steht.
  String? get detektivTut;

  /// Nur das Bild, wie es auf einem Foto wäre: ohne Zeichen, Namen und
  /// Blickfelder und ohne den Detektiv, der es macht.
  bool get nurBild;

  /// Der Renderer legt hier ab, wo eine Stelle der Karte im Bild liegt.
  set zumBild(Offset Function(double x, double y, [double z])? umrechnung);
}

/// Ein Tier oder ein kleines Ding auf der Straße. [art] ist eine aus
/// `Kleintiere.arten` oder `ding:<Fundstück>`. Mit [aktion] kann man es ansprechen
/// oder nehmen; die Szene erfährt es als `Interact` mit der [id]. `stelle` malt
/// nichts: eine Stelle, an der man etwas tun kann.
class Kleines {
  const Kleines(this.id, this.art, this.x, this.y, {this.z = 0, this.blick = 0, this.schritt = 0, this.grad = 1, this.tut = 'sitzt', this.farbe, this.name = '', this.aktion, this.funkelt = false, this.bis, this.gross, this.stuetze});
  final String id, art, tut, name;
  final double x, y, z, blick;

  /// Weite des Schritts (läuft mit jedem Schritt um 1 weiter), und wie heftig.
  final double schritt, grad;
  final Color? farbe;
  final String? aktion;

  /// Ein leises Funkeln macht darauf aufmerksam.
  final bool funkelt;

  /// Das andere Ende, für alles, was zwischen zwei Haken hängt.
  final (double x, double y, double z)? bis;

  /// Aufgestellte Dinge: Länge der längeren Seite in Bildpunkten. Sie stehen aufrecht oder
  /// ([tut] `liegt`) flach auf dem Boden, um [blick] gedreht.
  final double? gross;

  /// Kachel des Möbels, auf dem es steht: Es wird gleich nach ihm gemalt.
  final (int x, int y)? stuetze;
}

/// Optional: viele Leute auf einmal. Es ist immer dieselbe Liste, bis andere kommen.
abstract interface class SzenenMenge {
  List<Mensch> get menge;
}

/// Optional: Tiere und kleine Dinge auf der Karte.
abstract interface class SzenenKleines {
  List<Kleines> get kleines;
}

/// Etwas wurde angefasst, und die Welt antwortet: Blätter fallen, Noten steigen auf.
/// [nr] zählt hoch, jede wird einmal gezeigt. Mit [ruck] wackelt das Ding dabei.
typedef Regung = ({int nr, Regungsart art, int x, int y, bool ruck, Zugriff zugriff, Aufsehen? aufsehen});

/// Was der Detektiv dabei mit den Händen macht, oder mit den Füßen.
enum Zugriff { greifen, ruetteln, musizieren, springen }

/// Was jemand tut, der in der Nähe steht, wenn sich etwas regt.
enum Aufsehen {
  hinsehen(null, 2.4),
  zuhoeren('zuhoeren', 2.4),
  jubeln('hurra', 4);

  const Aufsehen(this.tut, this.dauer);

  /// Name einer Tätigkeit.
  final String? tut;

  /// Sekunden, bis alles wieder ist wie vorher.
  final double dauer;

  /// So weit ist es zu hören, in Kacheln.
  static const weite = 6.5;
}

/// Optional: kleine Antworten der Welt auf eine Berührung.
abstract interface class SzenenRegungen {
  /// Die letzten paar, die älteste zuerst.
  List<Regung> get regungen;
}

/// Auf einer Stadtkarte: Wer auch hinter Häusern zu sehen sein soll, außer dem
/// Detektiv selbst. Vor diesen Stellen öffnen sich die Häuser.
abstract interface class SzenenHausblick {
  List<Offset> get hinterHaeusern;
}

/// Optional (M1.5, noch ohne Nutzer): Die Szene übernimmt das Tippen zum
/// Gehen, etwa ein Gast, dessen Weg der Gastgeber plant. Ohne sie plant der
/// Renderer den Weg selbst wie bisher.
abstract interface class SzenenLaufziel {
  /// Lauf zum Punkt [ziel] (Kachelkoordinaten), auf Wunsch zu der Person oder
  /// dem Ort [zielId]. `false`, wenn kein Weg dorthin führt.
  bool laufeZu(Offset ziel, {String? zielId});
}

/// Optional (M1.5, noch ohne Nutzer): Aussehen und Namensschild der Figuren
/// kommen aus der Szene statt aus dem Szenario. Ohne sie gilt die Vorgabe.
abstract interface class SzenenFiguren {
  /// Aussehen der Figur [id]; `null` heißt: Vorgabe des Szenarios.
  LookDef? aussehenVon(String id);

  /// Text des Namensschilds der Figur [id]; `null` heißt: Vorgabe.
  String? schild(String id);
}

/// Optional: Wirkung der Detektivklasse auf die Szene (A-055, M6), nur
/// Darstellung und Tempo, nie Fakten, Punkte oder Würfel. Ohne sie oder mit
/// den neutralen Werten (Radius 0, Tempo 1, sonst nichts) bleibt alles wie
/// bisher: kein Leuchten im Umkreis, Grundtempo, keine Türhinweise, keine
/// Marken und keine Gerüchte.
abstract interface class SzenenKlasse {
  /// Radius um den eigenen Detektiv, in dem offene Hotspots und Glanzpunkte
  /// zusätzlich leuchten (Kacheln); 0 heißt: kein Leuchten.
  double get glanzRadius;

  /// Faktor auf das Lauftempo des eigenen Detektivs (1 = Grundtempo).
  double get tempoFaktor;

  /// Türen, verschlossene Türen und Treppen werden umrandet.
  bool get tuerenZeigen;

  /// Gerücht der Figur [npcId] beim Vorbeigehen; `null` heißt: keines.
  String? geruechtFuer(String npcId);

  /// Sprechblasen-Marker über der Figur [npcId]: Mit ihr ist gerade ein
  /// Randgespräch möglich.
  bool gespraechsMarker(String npcId);

  /// Die Geste der laufenden Gesprächszeile steht als Zeichen über der Figur.
  bool get stimmungZeigen;
}

/// Optional: Geste der befragten Figur in einem Gespräch mit Wahl. Die Figur
/// unterbricht ihre Tätigkeit und spielt die aktuelle Zeile: Arme verschränkt
/// bei Abwehr, der Blick wandert beim Nachdenken.
abstract interface class SzenenGespraech {
  /// Renderer-Kennung der Figur und Geste der aktuellen Zeile, sonst `null`.
  ({String npc, SzenenGeste geste})? get gespraechsGeste;

  /// Nummer der aktuellen Zeile und wie viele Sekunden die Figur daran
  /// spricht; `null` ohne Gespräch. Mit jeder neuen Zeile redet sie wieder.
  ({int zeile, double dauer})? get gespraechsRede;
}

enum SzenenGeste { zuhoeren, abwehr, nachdenken }

/// Ein Lichtpunkt der Szene in Kachelkoordinaten.
class SzenenLichtpunkt {
  final double x, y, z;
  final double radius;
  final Color farbe;

  /// Stärke des Sinus-Flackerns (0 = ruhig).
  final double flackern;
  const SzenenLichtpunkt(this.x, this.y, {this.z = 0.6, required this.radius, required this.farbe, this.flackern = 0});
}

/// Licht einer Szene (Master 7.13): Grundlicht, Lichtpunkte, Taschenlampe.
class SzenenLicht {
  /// Anteil der Dunkelheit (0,77 heißt 23 % Grundlicht). Bei [tag] nur noch
  /// ein leichter Schleier.
  final double dunkel;

  /// Lichtpunkte (warme Kerzen, Notausgangsschild, getragene Lampen).
  final List<SzenenLichtpunkt> punkte;

  /// Lichtkegel des eigenen Detektivs.
  final bool taschenlampe;

  /// Räume mit Raumlicht (werden aufgehellt).
  final Set<String> helleRaeume;

  /// Tageslicht (Langer Abend M7b, Morgen ab sieben draußen, auf Hof und im
  /// Garten): Der Renderer zeichnet den Tag-Modus ohne Dunkelheitsebene und
  /// Mondlicht, mit schwächerer Vignette und ohne Taschenlampe. Vorgabe ist die
  /// Nacht; sie bleibt, wie sie war.
  final bool tag;

  /// Wandlampen und Lichterketten brennen; bei Stromausfall aus.
  final bool wandlampen;

  /// Das Wetter der Akte ruht: kein Regen, kein Schnee, kein Donner.
  final bool windstill;

  const SzenenLicht({required this.dunkel, this.punkte = const [], this.taschenlampe = true, this.helleRaeume = const {}, this.tag = false, this.wandlampen = true, this.windstill = false});

  /// Dasselbe Licht ohne das Wetter der Akte.
  SzenenLicht still() => SzenenLicht(dunkel: dunkel, punkte: punkte, taschenlampe: taschenlampe, helleRaeume: helleRaeume, tag: tag, wandlampen: wandlampen, windstill: true);
}

/// Szene mit mehreren Ebenen (langer Abend, M7a): Ihre Szenarien sind die
/// Ebenen einer Welt. Der Renderer behält deren gebackene Szenen, blendet beim
/// Wechsel 0,3 s aus dem Dunkel auf und setzt die Kamera ohne Schwenk auf den
/// Ankunftspunkt.
abstract interface class SzenenEbenen {
  /// Szenario-Kennungen aller Ebenen.
  Set<String> get ebenenSzenarien;
}

/// Optional: Punkte der Szene, die im Bild bleiben sollen (Ziele der laufenden
/// Entscheidung, Ziel des Laufs). Mit `GameView.kameraPassend` passt die Kamera
/// Zoom und Ausschnitt an diese Punkte und an den eigenen Detektiv an.
abstract interface class SzenenKamera {
  /// Ziele in Kachelkoordinaten; leer, wenn nichts Besonderes im Bild sein muss.
  List<Offset> get kameraZiele;

  /// Eine Stelle, die statt des Detektivs im Bild steht (etwa der Ort, den man eben
  /// aus der Liste gewählt hat); `null`: Der Detektiv bleibt im Bild.
  Offset? get kameraBlick;
}

/// Teil des Bildes, den ein Bedienfeld über der Szene verdeckt (Pixel). Die
/// Kamera legt den Ausschnitt in den freien Rest.
class SzenenRand {
  final double oben, unten, links, rechts;
  const SzenenRand({this.oben = 0, this.unten = 0, this.links = 0, this.rechts = 0});

  static const keiner = SzenenRand();

  @override
  bool operator ==(Object other) =>
      other is SzenenRand && other.oben == oben && other.unten == unten && other.links == links && other.rechts == rechts;

  @override
  int get hashCode => Object.hash(oben, unten, links, rechts);
}

/// Hintergrund hinter und neben der Karte (Palette der Akte): ein weicher
/// Verlauf von [mitte] nach [rand] statt reinem Schwarz.
class SzenenUmgebung {
  final Color mitte, rand;
  const SzenenUmgebung({required this.mitte, required this.rand});

  /// Dunkler Grund für Szenen, die in einem schwarzen Bildkasten laufen
  /// (Diashow, Rückblende): Das Gelände läuft weich in den Kasten aus.
  static const nacht = SzenenUmgebung(mitte: Color(0xFF17141C), rand: Color(0xFF0B0A0E));

  @override
  bool operator ==(Object other) => other is SzenenUmgebung && other.mitte == mitte && other.rand == rand;

  @override
  int get hashCode => Object.hash(mitte, rand);
}
