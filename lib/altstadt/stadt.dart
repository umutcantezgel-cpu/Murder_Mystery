import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../beschattung/auftrag.dart' show Felder, Strassenperson, Zeile;
import '../l10n/sprache.dart';

List<T> _liste<T>(Object? o, T Function(Felder j) lies) => [for (final x in o as List? ?? const []) lies((x as Map).cast())];
List<String> _worte(Object? o) => o is List ? [for (final z in o) z as String] : [if (o != null) o as String];
List<Zeile> _gespraech(Object? o) => [for (final z in (o as List? ?? const []).cast<List>()) (wer: z[0] as String, text: z[1] as String, wenn: z.length > 2 ? z[2] as String? : null)];

/// Ein Tag im Kalender der Altstadt. Nach vierzehn Tagen beginnt er von vorn.
class Kalendertag {
  Kalendertag(Felder j)
    : tag = j['tag'] as String,
      name = j['name'] as String,
      wetter = _worte(j['wetter']),
      satz = j['satz'] as String;

  /// `mo` bis `so`.
  final String tag, name;

  /// Je eins für Tag, Dämmerung und Abend.
  final List<String> wetter;

  /// Ein Satz zum Morgen.
  final String satz;
}

/// Wo jemand wann unterwegs ist. Von allen gilt der erste, dessen Bedingungen passen.
class Tagesplan {
  Tagesplan(Felder j, String id, String name, Map<String, Object?> look)
    : wenn = _worte(j['wenn']),
      gang = Strassenperson({...j, 'id': id, 'name': name, 'look': look});
  final List<String> wenn;
  final Strassenperson gang;
}

/// Etwas, das jemand erzählt. Mit [immer] auch öfter als einmal.
class Plausch {
  Plausch(this.id, Felder j)
    : wenn = _worte(j['wenn']),
      immer = j['immer'] == true,
      zeilen = _gespraech(j['zeilen']);
  final String id;
  final List<String> wenn;
  final bool immer;
  final List<Zeile> zeilen;
}

/// Jemand, der in der Altstadt wohnt oder arbeitet.
class Stadtmensch {
  Stadtmensch(Felder j)
    : id = j['id'] as String,
      name = j['name'] as String,
      look = LookDef.fromJson((j['look'] as Map).cast()),
      beruf = j['beruf'] as String,
      ab = j['ab'] as String?,
      fremd = [for (final x in j['fremd'] as List? ?? const []) _gespraech(x)],
      plaene = _liste(j['plaene'], (p) => Tagesplan(p, j['id'] as String, j['name'] as String, (j['look'] as Map).cast())),
      plausch = [for (final (i, p) in (j['plausch'] as List? ?? const []).indexed) Plausch('${j['id']}_$i', (p as Map).cast())];

  final String id, name, beruf;
  final LookDef look;

  /// Bedingung, ab der man sich kennt; `null`: von Anfang an.
  final String? ab;

  /// Was die Person sagt, solange man sich nicht kennt.
  final List<List<Zeile>> fremd;
  final List<Tagesplan> plaene;
  final List<Plausch> plausch;

  /// Was man über sie erfahren kann (ohne das, was sie immer wieder sagt).
  Iterable<Plausch> get geschichten => plausch.where((p) => !p.immer);
}

/// Etwas auf der Straße, das man ansehen kann.
class Sehenswertes {
  Sehenswertes(Felder j)
    : id = j['id'] as String,
      dinge = _worte(j['ding']),
      ort = j['ort'],
      name = j['name'] as String,
      aktion = j['aktion'] as String?,
      sitz = j['sitz'] == true,
      texte = _liste(j['texte'], (t) => (wenn: _worte(t['wenn']), text: t['text'] as String));

  final String id, name;

  /// Kennungen der Möbel aus `raeume.json`, oder ihr Anfang mit `*`.
  final List<String> dinge;

  /// Oder eine freie Stelle, etwa ein Schaufenster.
  final Object? ort;
  final String? aktion;

  /// Hier kann man sitzen bleiben, bis das Licht sich ändert.
  final bool sitz;
  final List<({List<String> wenn, String text})> texte;
}

/// Ein Tier oder etwas Kleines, das sich bewegt.
class Stadttier {
  Stadttier(Felder j)
    : id = j['id'] as String,
      art = j['art'] as String,
      name = j['name'] as String,
      orte = j['orte'] as List,
      benimmt = j['benimmt'] as String? ?? 'sitzt',
      tut = j['tut'] as String?,
      wer = j['wer'] as String?,
      wenn = _worte(j['wenn']),
      farbe = j['farbe'] as String?,
      hoch = (j['hoch'] as num? ?? 0).toDouble(),
      bis = switch (j['bis']) { [final num x, final num y, final num z] => (x.toDouble(), y.toDouble(), z.toDouble()), _ => null },
      texte = _worte(j['texte']);
  final String id, art, name;

  /// Wo es sitzt oder zwischen welchen Stellen es umherläuft.
  final List<Object?> orte;

  /// `sitzt`, `streift` (läuft umher), `schwimmt`, `scheu` (läuft oder fliegt
  /// davon, wenn man ihm zu nah kommt), `bei` (geht neben [wer] her).
  final String benimmt;
  final String? wer;
  final List<String> wenn;

  /// Was es tut, solange es bleibt: `schlaeft`, `frisst`.
  final String? tut, farbe;
  final double hoch;

  /// Das andere Ende einer Lichterkette.
  final (double, double, double)? bis;

  /// Was man merkt, wenn man es ansieht.
  final List<String> texte;
}

/// Ein Bild, das im Stadtalbum noch fehlt.
class Motiv {
  Motiv(Felder j)
    : id = j['id'] as String,
      name = j['name'] as String,
      hinweis = j['hinweis'] as String,
      text = j['text'] as String,
      was = _worte(j['was']),
      punkt = j['punkt'] as List?,
      wenn = _worte(j['wenn']),
      gruppe = j['gruppe'] as String;
  final String id, name, hinweis, text, gruppe;

  /// Was darauf sein muss: `wer:<id>`, `moment:<id>`, `tier:<id>`; alles zugleich.
  final List<String> was;

  /// Oder eine Stelle der Stadt: Ort oder `[x, y]`, dazu die Höhe.
  final List<Object?>? punkt;
  final List<String> wenn;
}

/// Etwas, das jemand verloren hat.
class Fundsache {
  Fundsache(Felder j)
    : id = j['id'] as String,
      was = j['was'] as String,
      farbe = j['farbe'] as String?,
      name = j['name'] as String,
      text = j['text'] as String,
      besitzer = j['besitzer'] as String,
      orte = j['orte'] as List,
      dank = _gespraech(j['dank']),
      falsch = ((j['falsch'] as Map?) ?? const {}).cast<String, String>();
  final String id, was, name, text, besitzer;
  final String? farbe;
  final List<Object?> orte;
  final List<Zeile> dank;

  /// Was andere dazu sagen, wenn man sie fragt.
  final Map<String, String> falsch;
}

/// Mantel und Hut aus der Garderobe.
class Kleid {
  Kleid(Felder j) : id = j['id'] as String, name = j['name'] as String, text = j['text'] as String, look = LookDef.fromJson((j['look'] as Map).cast());
  final String id, name, text;
  final LookDef look;
}

enum SchrittArt { sprich, suche, foto, begleite, warte, handgriff, fange, bringe }

typedef Stadtantwort = ({String text, List<Zeile> folge, String? merker, bool falsch});

/// Ein Schritt eines Gefallens.
class Schritt {
  Schritt(Felder j)
    : art = SchrittArt.values.byName(j['art'] as String),
      text = j['text'] as String,
      wer = j['wer'] as String?,
      hin = j['hin'],
      zeilen = _gespraech(j['zeilen']),
      frage = j['frage'] as String?,
      antworten = _liste(j['antworten'], (a) => (text: a['text'] as String, folge: _gespraech(a['folge']), merker: a['merker'] as String?, falsch: a['falsch'] == true)),
      gibt = j['gibt'] as String?,
      nimmt = j['nimmt'] as String?,
      orte = ((j['orte'] as Map?) ?? const {}).cast<String, String>(),
      richtig = j['richtig'] as String?,
      was = _worte(j['was']),
      wenn = _worte(j['wenn']),
      szene = (j['szene'] as Map?)?.cast(),
      tier = (j['tier'] as Map?)?.cast(),
      stellen = j['stellen'] as List? ?? const [],
      buehne = _liste(j['buehne'], Strassenperson.new),
      aktion = j['aktion'] as String?,
      ohneZeichen = j['ohneZeichen'] == true;

  final SchrittArt art;

  /// Was im Notizbuch steht.
  final String text;

  /// Mit wem man spricht, wen man begleitet.
  final String? wer;

  /// Wohin man jemanden begleitet oder etwas bringt, und wo ein Handgriff wartet.
  final Object? hin;
  final List<Zeile> zeilen;

  /// Eine Entscheidung oder ein kleines Rätsel am Ende des Gesprächs.
  final String? frage;
  final List<Stadtantwort> antworten;

  /// Sache, die in die Tasche kommt oder aus ihr verschwindet.
  final String? gibt, nimmt;

  /// Beim Suchen: Ort → was man dort findet. [richtig]: wo es wirklich ist.
  final Map<String, String> orte;
  final String? richtig;

  /// Beim Fotografieren: was auf dem Bild sein muss, wie bei [Motiv.was].
  final List<String> was;

  /// Beim Warten: worauf. Sonst: wann der Schritt überhaupt geht.
  final List<String> wenn;

  /// Ein Handgriff (`docs/HANDGRIFFE.md`).
  final Felder? szene;

  /// Beim Fangen: was davonläuft, und wohin es flüchtet.
  final Felder? tier;
  final List<Object?> stellen;

  /// Wer für diesen Schritt auf die Straße kommt.
  final List<Strassenperson> buehne;

  /// Was auf dem Knopf steht, wenn man etwas bringt oder in die Hand nimmt.
  final String? aktion;

  /// Hier zeigt kein Wegweiser hin: Man soll selbst suchen.
  final bool ohneZeichen;
}

/// Eine kleine Bitte und was daraus wird.
class Gefallen {
  Gefallen(Felder j)
    : id = j['id'] as String,
      von = j['von'] as String,
      titel = j['titel'] as String,
      wenn = _worte(j['wenn']),
      anfang = _gespraech(j['anfang']),
      schritte = _liste(j['schritte'], Schritt.new),
      ende = _gespraech(j['ende']),
      gibt = j['gibt'] as String?,
      lohn = j['lohn'] as String?,
      merker = j['merker'] as String?;
  final String id, von, titel;

  /// Wann man darum gebeten wird.
  final List<String> wenn;
  final List<Zeile> anfang;
  final List<Schritt> schritte;

  /// Was danach geschah.
  final List<Zeile> ende;

  /// Sache, die man gleich mitbekommt.
  final String? gibt;

  /// Kleid, das es dafür gibt.
  final String? lohn;

  /// Merker für später.
  final String? merker;
}

/// Alles, was in der freien Altstadt geschieht, in der Sprache der App.
class Stadt {
  Stadt(Felder j)
    : gegenden = (j['gegenden'] as Map).cast(),
      kalender = _liste(j['kalender'], Kalendertag.new),
      leute = {for (final m in _liste(j['leute'], Stadtmensch.new)) m.id: m},
      passanten = _worte(j['passanten']),
      sehenswertes = _liste(j['dinge'], Sehenswertes.new),
      tiere = _liste(j['tiere'], Stadttier.new),
      motive = _liste(j['motive'], Motiv.new),
      gruppen = (j['gruppen'] as Map).cast(),
      fundsachen = {for (final f in _liste(j['fundsachen'], Fundsache.new)) f.id: f},
      sachen = ((j['sachen'] as Map?) ?? const {}).map((k, v) => MapEntry(k as String, (name: (v as Map)['name'] as String, was: v['was'] as String, farbe: v['farbe'] as String?))),
      kleider = {for (final k in _liste(j['kleider'], Kleid.new)) k.id: k},
      gefallen = _liste(j['gefallen'], Gefallen.new);

  final Map<String, String> gegenden;
  final List<Kalendertag> kalender;
  final Map<String, Stadtmensch> leute;

  /// Was Leute ohne Namen im Vorbeigehen sagen.
  final List<String> passanten;
  final List<Sehenswertes> sehenswertes;
  final List<Stadttier> tiere;
  final List<Motiv> motive;

  /// Gruppe der Motive → Überschrift im Album.
  final Map<String, String> gruppen;
  final Map<String, Fundsache> fundsachen;

  /// Was man für jemanden trägt.
  final Map<String, ({String name, String was, String? farbe})> sachen;
  final Map<String, Kleid> kleider;
  final List<Gefallen> gefallen;

  static final Map<String, Future<Stadt>> _geladen = {};

  static Future<Stadt> laden([AssetBundle? bundle]) {
    final pfad = sprache.value == 'de' ? 'content/altstadt/stadt.json' : 'content/altstadt/${sprache.value}/stadt.json';
    Future<Stadt> lies() async => Stadt(jsonDecode(await (bundle ?? rootBundle).loadString(pfad)) as Felder);
    return bundle != null ? lies() : _geladen[pfad] ??= lies();
  }

  @visibleForTesting
  static void vergiss() => _geladen.clear();
}
