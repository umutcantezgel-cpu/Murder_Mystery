import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../beschattung/auftrag.dart' show Zeile;
import '../game/scene/figure_painter.dart' show fnv32;
import '../klang/stadtklang.dart';
import 'boule.dart';
import 'faelle.dart';
import 'kanal.dart';
import 'schach.dart';
import 'stadt.dart';
import 'stand.dart';

/// Ein Gespräch: Zeilen, danach Antworten oder einfach das Ende.
class Gespraech {
  Gespraech(this.zeilen, {this.antworten = const [], this.danach, this.schatten}) : schach = null, boule = null;

  /// Statt zu reden, setzt man sich mit [wer] ans Schachbrett.
  Gespraech.amBrett(String wer) : zeilen = const [], antworten = const [], danach = null, schatten = null, schach = wer, boule = null;

  /// Statt zu reden, geht man mit [wer] auf den Bouleplatz.
  Gespraech.aufDemKies(String wer) : zeilen = const [], antworten = const [], danach = null, schatten = null, schach = null, boule = wer;
  final List<Zeile> zeilen;
  final String? schach, boule;

  /// Zur letzten Zeile gibt es einen Schattenriss zu sehen: `hut`, `muetze`, …
  final String? schatten;
  final List<Antwort> antworten;

  /// Ohne Antworten: was nach der letzten Zeile geschieht. Gibt es ein weiteres
  /// Gespräch zurück, geht es damit weiter.
  final Gespraech? Function()? danach;
}

class Antwort {
  Antwort(this.text, this.wahl, {this.leise = false, this.sache});
  final String text;
  final Gespraech? Function() wahl;
  final bool leise;

  /// Fundstück, das neben dem Knopf zu sehen ist.
  final ({String was, String? farbe})? sache;
}

/// Etwas Schönes, das kurz im Bild stehen soll.
typedef Neuigkeit = ({NeuigkeitArt art, String titel, String text});

enum NeuigkeitArt { motiv, gefallen, sache, kleid, bekannt, klient, fall, ruf }

/// Der Verstand hinter der freien Altstadt: wer wann wo ist, was jemand sagt,
/// wie ein Gefallen weitergeht. Kennt keine Oberfläche und keine Karte.
class Stadtleben extends ChangeNotifier {
  Stadtleben(this.stadt, this.stand, {required this.auftragsMerker, required this.auftraege, required this.sprueche, this.sichern, this.kanal}) {
    if (kanal case final k?) stadt.kleider[k.kleid.id] = k.kleid;
    _warte();
  }

  final Stadt stadt;
  final Stadtstand stand;

  /// Was im Kanal liegt.
  final Kanal? kanal;

  /// Etwas in der Tasche, das jemandem gehört.
  Fundsache? fundsache(String id) => stadt.fundsachen[id] ?? kanal?.funde[id]?.sache;

  /// Entscheidungen aus den Beschattungen, und welche Aufträge erledigt sind.
  final Set<String> auftragsMerker, auftraege;

  /// Texte der Oberfläche, die in Gesprächen vorkommen.
  final Stadtsprueche sprueche;
  final void Function(Stadtstand stand)? sichern;

  /// Was seit dem letzten Mal geschah; die Seite zeigt es und leert die Liste.
  final List<Neuigkeit> neuigkeiten = [];

  static const zeiten = ['tag', 'daemmerung', 'abend'];

  Kalendertag tagIn(int tage) => stadt.kalender[(stand.tag + tage) % stadt.kalender.length];
  Kalendertag get heute => tagIn(0);
  String get zeit => zeiten[stand.zeit];
  String get wetter => heute.wetter[stand.zeit];

  /// Wie die Stadt gerade klingt: Tageszeit, Wetter und das Lichterfest.
  String get lage => Stadtklang.lage(zeit: zeit, wetter: wetter, fest: zeit == 'abend' && gilt('offen:fest_abend'), danach: gilt('lichterfest'));

  void _sichere() {
    sichern?.call(stand);
    notifyListeners();
  }

  /// Der Spielstand hat sich geändert (für das Fallbuch).
  void gesichert() => _sichere();

  /// Kleine Fälle, die immer wieder neu entstehen.
  late final Fallbuch faelle = Fallbuch(this);

  /// Tag mal drei plus Zeit.
  int get jetzt => stand.tag * 3 + stand.zeit;

  /// Sagt einmal Bescheid, wenn in der Detektei jemand wartet.
  void _meldeKlient() {
    if (!faelle.wartetJemand || stand.fallGemeldet == faelle.geloest) return;
    stand.fallGemeldet = faelle.geloest;
    neuigkeiten.add((art: NeuigkeitArt.klient, titel: sprueche.fallWartet, text: ''));
  }

  // --- Bedingungen -----------------------------------------------------------------

  bool alle(Iterable<String> wenn, {int tage = 0, int? zeitNr}) => wenn.every((b) => gilt(b, tage: tage, zeitNr: zeitNr));

  /// Gilt [b]? Etwa `zeit:abend`, `wetter:snow`, `tag:mi`, `auftrag:rosen`,
  /// `gefallen:brille`, `offen:brille`, `gefallen>=10`, `kennt:martha` oder ein
  /// Merker. `!` verneint, `|` heißt oder. Mit [tage] und [zeitNr] in der Zukunft.
  bool gilt(String b, {int tage = 0, int? zeitNr}) {
    if (b.contains('|')) return b.split('|').any((x) => gilt(x, tage: tage, zeitNr: zeitNr));
    if (b.startsWith('!')) return !gilt(b.substring(1), tage: tage, zeitNr: zeitNr);
    if (b.contains('>=')) {
      final [was, zahl] = b.split('>=');
      return switch (was) { 'gefallen' => stand.erledigt.length, 'motive' => stand.motive.length, 'zurueck' => stand.zurueck.length, _ => 0 } >= int.parse(zahl);
    }
    final i = b.indexOf(':');
    if (i < 0) return stand.merker.contains(b) || auftragsMerker.contains(b);
    final was = b.substring(0, i), wert = b.substring(i + 1), nr = zeitNr ?? stand.zeit;
    return switch (was) {
      'zeit' => zeiten[nr] == wert,
      'wetter' => tagIn(tage).wetter[nr] == wert,
      'tag' => tagIn(tage).tag == wert,
      'auftrag' => auftraege.contains(wert),
      'gefallen' => stand.erledigt.contains(wert),
      'offen' => stand.offen.containsKey(wert),
      'kennt' => kennt(wert),
      'sache' => stand.tasche.contains(wert),
      _ => throw FormatException('Bedingung $b'),
    };
  }

  bool kennt(String wer) => switch (stadt.leute[wer]) { null => false, final m => m.ab == null || gilt(m.ab!) };

  // --- Wer ist wo -------------------------------------------------------------------

  Tagesplan? planVon(String wer, {int tage = 0, int? zeitNr}) => stadt.leute[wer]?.plaene.where((p) => alle(p.wenn, tage: tage, zeitNr: zeitNr)).firstOrNull;

  /// Wann [wer] das nächste Mal unterwegs ist, in höchstens vierzehn Tagen.
  /// Mit [auch] müssen dann auch diese Bedingungen gelten.
  ({int tage, int zeit})? naechstesMal(String wer, {List<String> auch = const []}) {
    for (var t = 0; t <= stadt.kalender.length; t++) {
      for (var z = t == 0 ? stand.zeit : 0; z < 3; z++) {
        if (alle(auch, tage: t, zeitNr: z) && planVon(wer, tage: t, zeitNr: z) != null) return (tage: t, zeit: z);
      }
    }
    return null;
  }

  /// Die Zeit vergeht bis zum nächsten Licht, am Abend bis zum nächsten Morgen.
  void bleibSitzen() {
    if (stand.zeit < 2) {
      stand.zeit++;
    } else {
      stand
        ..tag += 1
        ..zeit = 0;
    }
    _warte();
    _meldeKlient();
    _sichere();
  }

  void schlafe() {
    stand
      ..tag += 1
      ..zeit = 0;
    _warte();
    _meldeKlient();
    _sichere();
  }

  /// Wann ein Schritt das nächste Mal geht: Bedingungen erfüllt und, wenn man
  /// jemanden sprechen muss, die Person unterwegs.
  ({int tage, int zeit})? wannGeht(Schritt s) {
    for (var t = 0; t <= stadt.kalender.length; t++) {
      for (var z = t == 0 ? stand.zeit : 0; z < 3; z++) {
        if (!alle(s.wenn, tage: t, zeitNr: z)) continue;
        final da = s.art != SchrittArt.sprich || s.buehne.any((p) => p.id == s.wer) || planVon(s.wer!, tage: t, zeitNr: z) != null;
        if (da) return (tage: t, zeit: z);
      }
    }
    return null;
  }

  // --- Gefallen ----------------------------------------------------------------------

  Gefallen? gefallen(String id) => stadt.gefallen.where((g) => g.id == id).firstOrNull;
  List<Gefallen> get offene => [for (final g in stadt.gefallen) if (stand.offen.containsKey(g.id)) g];
  Schritt? schrittVon(Gefallen g) => switch (stand.offen[g.id]) { null => null, final i when i < g.schritte.length => g.schritte[i], _ => null };

  /// Offene Gefallen, deren laufender Schritt jetzt gehen würde.
  Iterable<(Gefallen, Schritt)> get laufend sync* {
    for (final g in offene) {
      if (schrittVon(g) case final s? when alle(s.wenn)) yield (g, s);
    }
  }

  /// Wen der Detektiv gerade besuchen will, im Notizbuch ausgesucht. Geht jedem Gefallen vor, bis man miteinander
  /// gesprochen hat oder die Person nicht mehr unterwegs ist.
  String? get besuch => _besuch != null && planVon(_besuch!) == null ? null : _besuch;
  String? _besuch;
  void besuche(String? wer) {
    if (_besuch == wer) return;
    _besuch = wer;
    notifyListeners();
  }

  Gefallen? get verfolgt => stand.verfolgt == null ? offene.firstOrNull : offene.where((g) => g.id == stand.verfolgt).firstOrNull ?? offene.firstOrNull;

  void verfolge(String id) {
    _besuch = null;
    stand.verfolgt = id;
    _sichere();
  }

  /// Mehr neue Bitten gibt es an einem Tag nicht: Morgen ist auch noch einer.
  static const bittenAmTag = 3;

  /// Worum [wer] gerade bitten möchte.
  Gefallen? bitteVon(String wer) => !kennt(wer) || stand.bittenTag == stand.tag && stand.bitten >= bittenAmTag ? null : stadt.gefallen.where((g) => g.von == wer && !stand.offen.containsKey(g.id) && !stand.erledigt.contains(g.id) && alle(g.wenn)).firstOrNull;

  void nimmAn(Gefallen g) {
    _besuch = null;
    stand
      ..bitten = stand.bittenTag == stand.tag ? stand.bitten + 1 : 1
      ..bittenTag = stand.tag
      ..verfolgt = g.id;
    stand.offen[g.id] = 0;
    if (g.gibt case final x? when !stand.tasche.contains(x)) stand.tasche.add(x);
    _warte();
    _sichere();
  }

  /// Der laufende Schritt ist getan. Gibt zurück, was danach zu sagen ist.
  Gespraech? weiter(Gefallen g, {List<Zeile>? zeilen}) {
    final s = schrittVon(g)!;
    if (s.nimmt case final x?) stand.tasche.remove(x);
    if (s.gibt case final x? when !stand.tasche.contains(x)) stand.tasche.add(x);
    final nr = stand.offen[g.id]! + 1;
    final gesagt = zeilen ?? gueltig(s.zeilen);
    Gespraech? danach;
    if (nr < g.schritte.length) {
      stand.offen[g.id] = nr;
      stand.verfolgt = g.id;
      _warte();
    } else {
      stand.offen.remove(g.id);
      stand.erledigt.add(g.id);
      if (g.merker case final m?) stand.merker.add(m);
      if (stand.verfolgt == g.id) stand.verfolgt = null;
      neuigkeiten.add((art: NeuigkeitArt.gefallen, titel: g.titel, text: ''));
      if (g.lohn case final k?) schenkeKleid(k);
      _meldeKlient();
      final ende = gueltig(g.ende);
      if (ende.isNotEmpty) danach = Gespraech(ende);
    }
    _sichere();
    return gesagt.isEmpty ? danach : Gespraech(gesagt, danach: danach == null ? null : () => danach);
  }

  /// Schritte, die nur auf eine Zeit warten, erledigen sich von selbst.
  void _warte() {
    for (final g in offene) {
      while (schrittVon(g)?.art == SchrittArt.warte && alle(schrittVon(g)!.wenn)) {
        final nr = stand.offen[g.id]! + 1;
        if (nr >= g.schritte.length) throw StateError('${g.id} endet mit Warten');
        stand.offen[g.id] = nr;
      }
    }
  }

  // --- Gespräche ----------------------------------------------------------------------

  List<Zeile> gueltig(List<Zeile> alle) => [for (final z in alle) if (z.wenn == null || gilt(z.wenn!)) z];

  /// Wartet ein Schritt darauf, dass man [wer] anspricht?
  (Gefallen, Schritt)? schrittMit(String wer) => laufend.where((x) => x.$2.wer == wer && (x.$2.art == SchrittArt.sprich || x.$2.art == SchrittArt.begleite)).firstOrNull;

  /// Hat [wer] etwas Neues zu sagen? Dann steht ein Zeichen über der Person.
  bool wartet(String wer) => laufend.any((x) => x.$2.art == SchrittArt.sprich && x.$2.wer == wer) || bitteVon(wer) != null || faelle.weissEtwas(wer);

  /// Der Detektiv spricht [wer] an.
  Gespraech? sprich(String wer) {
    final schritt = laufend.where((x) => x.$2.art == SchrittArt.sprich && x.$2.wer == wer).firstOrNull;
    if (schritt case (final g, final s)) return _schritt(g, s);
    final m = stadt.leute[wer];
    if (m == null) return Gespraech([(wer: wer, text: sprueche.keineZeit, wenn: null)]);
    if (!kennt(wer)) {
      if (m.fremd.isEmpty) return Gespraech([(wer: wer, text: sprueche.keineZeit, wenn: null)]);
      return Gespraech(gueltig(m.fremd[(stand.tag * 3 + stand.zeit) % m.fremd.length]), antworten: _uebliches(wer, nurZeigen: true));
    }
    return Gespraech(_plaudere(m), antworten: _uebliches(wer));
  }

  /// Etwas Neues erzählt jeder nur einmal, solange dasselbe Licht ist.
  List<Zeile> _plaudere(Stadtmensch m) {
    final jetzt = stand.tag * 3 + stand.zeit;
    final neu = stand.erzaehlt[m.id] == jetzt ? null : m.geschichten.where((p) => !stand.gehoert.contains(p.id) && alle(p.wenn)).firstOrNull;
    if (neu != null) {
      stand.erzaehlt[m.id] = jetzt;
      stand.gehoert.add(neu.id);
      if (m.geschichten.every((p) => stand.gehoert.contains(p.id))) neuigkeiten.add((art: NeuigkeitArt.bekannt, titel: m.name, text: ''));
      _sichere();
      return gueltig(neu.zeilen);
    }
    final oft = [for (final p in m.plausch) if (p.immer && alle(p.wenn)) p];
    if (oft.isEmpty) return [(wer: m.id, text: sprueche.keineZeit, wenn: null)];
    // Was zum Wetter und zur Zeit passt, geht vor, dann der Reihe nach.
    final n = _zaehler[m.id] = (_zaehler[m.id] ?? fnv32('${m.id}${stand.tag}') % oft.length) + 1;
    return gueltig(oft[n % oft.length].zeilen);
  }

  final Map<String, int> _zaehler = {};

  /// Was man am Ende eines Gesprächs immer sagen kann.
  List<Antwort> uebliches(String wer) => _uebliches(wer);

  List<Antwort> _uebliches(String wer, {bool nurZeigen = false}) => [
    if (!nurZeigen) ...[
      ...faelle.antworten(wer),
      if (bitteVon(wer) case final g?) Antwort(sprueche.helfen, () => _bitte(g)),
      if (Schachheft.spieler.contains(wer)) Antwort(stand.schach.partie?.gegner == wer ? sprueche.schachWeiter : sprueche.schach, () => Gespraech.amBrett(wer)),
      if (Bouleheft.spieler.contains(wer)) Antwort(stand.boule.partie?.gegner == wer ? sprueche.bouleWeiter : sprueche.boule, () => Gespraech.aufDemKies(wer)),
      if (wer == Schachheft.kiosk) Antwort(sprueche.schachheft, () => Gespraech.amBrett(wer)),
    ],
    if (stand.tasche.any((id) => fundsache(id) != null)) Antwort(sprueche.zeigen, () => _zeige(wer), leise: true),
    Antwort(sprueche.gehen, () => null, leise: true),
  ];

  Gespraech _bitte(Gefallen g) => Gespraech(
    gueltig(g.anfang),
    antworten: [
      Antwort(sprueche.annehmen, () {
        nimmAn(g);
        return null;
      }),
      Antwort(sprueche.spaeter, () => null, leise: true),
    ],
  );

  Gespraech? _schritt(Gefallen g, Schritt s) {
    if (s.antworten.isEmpty) return _dann(gueltig(s.zeilen), () => weiter(g, zeilen: const []));
    Gespraech fragen(List<Zeile> vorher) => Gespraech(
      [...vorher, if (s.frage case final f?) (wer: '', text: f, wenn: null)],
      antworten: [
        for (final a in s.antworten)
          Antwort(a.text, () {
            if (a.falsch) return fragen(gueltig(a.folge));
            if (a.merker case final m?) {
              stand.merker
                ..removeAll([for (final x in s.antworten) ?x.merker])
                ..add(m);
            }
            return _dann(gueltig(a.folge), () => weiter(g, zeilen: const []));
          }),
      ],
    );
    return fragen(gueltig(s.zeilen));
  }

  /// Erst die Zeilen, dann [was]; ohne Zeilen gleich.
  Gespraech? _dann(List<Zeile> zeilen, Gespraech? Function() was) => zeilen.isEmpty ? was() : Gespraech(zeilen, danach: was);

  /// Beim Suchen an einer Stelle nachsehen.
  Gespraech sieheNach(Gefallen g, Schritt s, String ort) {
    stand.nachgesehen.add('${g.id}:${stand.offen[g.id]}:$ort');
    _sichere();
    return Gespraech([(wer: '', text: s.orte[ort]!, wenn: null)], danach: ort == s.richtig ? () => weiter(g) : null);
  }

  /// Was an [s] heute zu sehen ist; beim nächsten Mal etwas anderes.
  String ansehen(Sehenswertes s) {
    final passt = [for (final t in s.texte) if (t.wenn.isNotEmpty && alle(t.wenn)) t.text, for (final t in s.texte) if (t.wenn.isEmpty) t.text];
    final n = _zaehler[s.id] ?? 0;
    _zaehler[s.id] = n + 1;
    return passt.isEmpty ? '' : passt[n % passt.length];
  }

  // --- Fundsachen -----------------------------------------------------------------------

  /// Was heute irgendwo herumliegt: Fundsache → Ort.
  Map<String, Object?> get liegtHerum {
    final uebrig = [for (final f in stadt.fundsachen.values) if (!stand.zurueck.contains(f.id) && !stand.tasche.contains(f.id)) f];
    if (uebrig.isEmpty) return const {};
    final heute = _aufgehoben.$1 == stand.tag ? _aufgehoben.$2 : 0;
    final r = math.Random(stand.tag * 7919 + 17);
    uebrig.shuffle(r);
    return {for (final f in uebrig.take(math.max(0, 2 - heute))) f.id: f.orte[stand.tag % f.orte.length]};
  }

  (int, int) _aufgehoben = (-1, 0);

  Fundsache hebAuf(String id) {
    stand.tasche.add(id);
    _aufgehoben = (stand.tag, (_aufgehoben.$1 == stand.tag ? _aufgehoben.$2 : 0) + 1);
    _sichere();
    return stadt.fundsachen[id]!;
  }

  Gespraech _zeige(String wer) => Gespraech(
    [(wer: 'ich', text: sprueche.gehoertIhnen, wenn: null)],
    antworten: [
      for (final id in stand.tasche)
        if (fundsache(id) case final f?) Antwort(f.name, () => _gibZurueck(f, wer), sache: (was: f.was, farbe: f.farbe)),
      Antwort(sprueche.gehen, () => null, leise: true),
    ],
  );

  Gespraech _gibZurueck(Fundsache f, String wer) {
    if (f.besitzer != wer) {
      final text = f.falsch[wer] ?? sprueche.abwinken[fnv32('$wer${f.id}') % sprueche.abwinken.length];
      return Gespraech([(wer: wer, text: text, wenn: null)], antworten: _uebliches(wer, nurZeigen: true));
    }
    stand.tasche.remove(f.id);
    stand.zurueck.add(f.id);
    neuigkeiten.add((art: NeuigkeitArt.sache, titel: f.name, text: ''));
    _sichere();
    return Gespraech(gueltig(f.dank));
  }

  // --- Bilder -----------------------------------------------------------------------------

  /// Was auf einem neuen Bild ist: Motive fürs Album und Schritte, die damit
  /// erledigt sind. [drauf] kennt `wer:`, `moment:` und `tier:`, [stellen] die
  /// Motive, deren Stelle im Ausschnitt liegt (in `was` heißen sie `motiv:<id>`).
  ({List<Motiv> motive, List<Gefallen> gefallen}) werteBild(Set<String> drauf, Set<String> stellen) {
    final alles = {...drauf, for (final s in stellen) 'motiv:$s'};
    bool zeigt(List<String> was) => was.isNotEmpty && was.every(alles.contains);
    final neu = [
      for (final m in stadt.motive)
        if (!stand.motive.contains(m.id) && (m.punkt == null ? zeigt(m.was) : stellen.contains(m.id) && m.was.every(alles.contains)) && alle(m.wenn)) m,
    ];
    for (final m in neu) {
      stand.motive.add(m.id);
      neuigkeiten.add((art: NeuigkeitArt.motiv, titel: m.name, text: m.text));
    }
    if (neu.isNotEmpty) _sichere();
    return (motive: neu, gefallen: [for (final (g, s) in laufend) if (s.art == SchrittArt.foto && zeigt(s.was)) g]);
  }

  // --- Garderobe ----------------------------------------------------------------------------

  void schenkeKleid(String id) {
    if (stand.kleider.add(id)) neuigkeiten.add((art: NeuigkeitArt.kleid, titel: stadt.kleider[id]!.name, text: stadt.kleider[id]!.text));
  }

  void zieheAn(String? id) {
    stand.kleid = id;
    _sichere();
  }

  Kleid? get kleid => stadt.kleider[stand.kleid];
}

/// Die wenigen Sätze der Oberfläche, die in Gesprächen gebraucht werden.
class Stadtsprueche {
  const Stadtsprueche({
    required this.fallAnnehmen, required this.fallFangAn, required this.fallGesehen, required this.fallWoWaren, required this.fallSieWaren, required this.fallSicher, required this.fallJa, required this.fallNochNicht,
    required this.fallSpurAuftrag, required this.fallZuHause, required this.fallWartet, required this.und,
    required this.helfen, required this.zeigen, required this.gehen, required this.annehmen, required this.spaeter, required this.gehoertIhnen, required this.keineZeit, required this.abwinken,
    required this.schach, required this.schachWeiter, required this.schachheft, required this.boule, required this.bouleWeiter});
  final String schach, schachWeiter, schachheft, boule, bouleWeiter;
  final String helfen, zeigen, gehen, annehmen, spaeter, gehoertIhnen, keineZeit;
  final List<String> abwinken;

  /// Für die kleinen Fälle. Kinder werden geduzt (`du`).
  final String fallAnnehmen, fallNochNicht, fallSpurAuftrag, fallZuHause, fallWartet, und;
  final String Function(String namen) fallFangAn;
  final String Function(bool du) fallGesehen, fallWoWaren, fallSieWaren, fallJa;
  final String Function(bool alleHinweise) fallSicher;
}
