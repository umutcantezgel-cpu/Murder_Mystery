/// Ein langes Ermittlungskapitel (`content/ermittlung/<akte>/<nr>.json`, Format
/// `ermittlung/1`). Alles darin hängt an **Merkmalen**: Fakten (`f_…`), freie
/// Merker (`m_…`), Merker über alle Akten (`g_…`) und Fakten, die aus früheren
/// Kapiteln mitkommen. `wenn` nennt, was gelten muss (`!x` nicht,
/// `a|b` eins von beiden), `gibt`, was danach gilt. Dazu kommen die Merkmale,
/// die das Spiel selbst setzt: `stelle:<id>`, `thema:<id>`, `verhoer:<id>`,
/// `raetsel:<id>`, `ereignis:<id>`, `wahl:<id>=<option>`, `bericht`.
library;

typedef Json = Map<String, Object?>;

List<T> _liste<T>(Object? v, T Function(Json) f) => [for (final e in (v as List?) ?? const []) f((e as Map).cast<String, Object?>())];
List<String> _worte(Object? v) => switch (v) { null => const [], final String s => [s], final List<Object?> l => l.cast<String>(), _ => throw FormatException('Text erwartet: $v') };

/// Gilt jede Bedingung in [wenn]?
bool gilt(List<String> wenn, bool Function(String merkmal) da) => wenn.every((w) => w.split('|').any((t) => t.startsWith('!') ? !da(t.substring(1)) : da(t)));

/// Eine Zeile einer Szene oder eines Gesprächs. Ohne [wer] erzählt das Spiel,
/// `ich` ist der Detektiv, sonst die Kennung einer Person.
class Zeile {
  const Zeile(this.text, {this.wer});
  final String text;
  final String? wer;

  static List<Zeile> liste(Object? v) => switch (v) {
        null => const [],
        final String s => [Zeile(s)],
        final List<Object?> l => [
            for (final e in l)
              if (e is String) Zeile(e) else if (e is Map) Zeile(e['text'] as String, wer: e['wer'] as String?),
          ],
        _ => throw FormatException('Zeilen erwartet: $v'),
      };
}

/// Wo etwas liegt oder jemand steht: ein Ort des Raumplans oder eine Kachel.
class Platz {
  const Platz.ort(this.ort) : x = 0, y = 0;
  const Platz.kachel(this.x, this.y) : ort = null;
  final String? ort;
  final double x, y;

  factory Platz.aus(Object? v) => switch (v) {
        final String s => Platz.ort(s),
        [final num x, final num y] => Platz.kachel(x.toDouble(), y.toDouble()),
        _ => throw FormatException('Platz erwartet: $v'),
      };
}

/// Jemand, den die Akte noch nicht kennt.
class NeuePerson {
  NeuePerson(Json j) : id = j['id'] as String, name = j['name'] as String, titel = j['titel'] as String, look = (j['look'] as Map).cast<String, Object?>();
  final String id, name, titel;
  final Json look;
}

/// Jemand sieht im Lauf des Kapitels anders aus: nass, in Decken gewickelt, ohne Mantel. Gelten
/// mehrere, zählt der letzte. [look] nennt nur, was sich ändert.
class Umgezogen {
  Umgezogen(Json j) : wer = j['wer'] as String, wenn = _worte(j['wenn']), look = (j['look'] as Map).cast<String, Object?>(), titel = j['titel'] as String?;
  final String wer;
  final List<String> wenn;
  final Json look;

  /// Was unter dem Namen steht, wenn auch das anders ist.
  final String? titel;
}

enum FaktArt { ding, aussage, schrift, gedanke }

/// Was im Notizbuch steht. Ein Schriftstück hat [zeilen]; mit [pruefung] lässt
/// sich darin eine Stelle anstreichen.
class Fakt {
  Fakt(Json j, {this.akte = ''})
      : id = j['id'] as String,
        titel = j['titel'] as String,
        text = j['text'] as String? ?? '',
        art = FaktArt.values.byName(j['art'] as String? ?? 'ding'),
        zeilen = _worte(j['zeilen']),
        pruefung = j['pruefung'] == null ? null : Pruefung((j['pruefung'] as Map).cast<String, Object?>()),
        bleibt = j['bleibt'] == true,
        amRand = j['amRand'] == true;
  final String id, titel, text;

  /// Aus welcher Akte er stammt (`siegel`). Zwei Akten dürfen dieselbe Kennung benutzen.
  final String akte;
  final FaktArt art;
  final List<String> zeilen;
  final Pruefung? pruefung;

  /// Kommt in spätere Kapitel mit.
  final bool bleibt;

  /// Nicht nötig für das Kapitel, zählt aber zur Gründlichkeit.
  final bool amRand;
}

/// Frage an ein Schriftstück: Welche Zeilen passen nicht?
class Pruefung {
  Pruefung(Json j)
      : frage = j['frage'] as String,
        loesung = {...(j['loesung'] as List).cast<int>()},
        text = j['text'] as String,
        gibt = _worte(j['gibt']),
        wenn = _worte(j['wenn']);
  final String frage, text;
  final Set<int> loesung;
  final List<String> gibt, wenn;
}

/// Ein Handgriff an einer Stelle: „Schublade öffnen“.
class Handgriff {
  Handgriff(Json j)
      : id = j['id'] as String,
        text = j['text'] as String,
        zeilen = Zeile.liste(j['zeilen']),
        gibt = _worte(j['gibt']),
        wenn = _worte(j['wenn']),
        braucht = j['braucht'] as String?,
        fehlt = j['fehlt'] as String?,
        raetsel = j['raetsel'] as String?;
  final String id, text;
  final List<Zeile> zeilen;
  final List<String> gibt, wenn;

  /// Merkmal, ohne das der Handgriff nur [fehlt] zeigt.
  final String? braucht, fehlt;

  /// Öffnet dieses Rätsel.
  final String? raetsel;
}

/// Eine Stelle auf der Karte, die man untersuchen kann.
class Stelle {
  Stelle(Json j)
      : id = j['id'] as String,
        platz = Platz.aus(j['ort']),
        titel = j['titel'] as String,
        text = Zeile.liste(j['text']),
        gibt = _worte(j['gibt']),
        wenn = _worte(j['wenn']),
        handgriffe = _liste(j['handgriffe'], Handgriff.new);
  final String id, titel;
  final Platz platz;
  final List<Zeile> text;
  final List<String> gibt, wenn;
  final List<Handgriff> handgriffe;
}

/// Eine Frage, die man einer Person stellen kann.
class Thema {
  Thema(Json j)
      : id = j['id'] as String,
        frage = j['frage'] as String,
        zeilen = Zeile.liste(j['zeilen']),
        gibt = _worte(j['gibt']),
        wenn = _worte(j['wenn']);
  final String id, frage;
  final List<Zeile> zeilen;
  final List<String> gibt, wenn;
}

/// Antwort auf einen vorgelegten Fakt.
class Reaktion {
  Reaktion(Json j)
      : fakten = {..._worte(j['fakt'])},
        zeilen = Zeile.liste(j['zeilen']),
        gibt = _worte(j['gibt']),
        wenn = _worte(j['wenn']);
  final Set<String> fakten;
  final List<Zeile> zeilen;
  final List<String> gibt, wenn;
}

/// Mit wem man reden kann und worüber.
class Gespraech {
  Gespraech(Json j)
      : person = j['person'] as String,
        id = (j['id'] ?? j['person']) as String,
        wenn = _worte(j['wenn']),
        gruss = Zeile.liste(j['gruss']),
        themen = _liste(j['themen'], Thema.new),
        reaktionen = _liste(j['reaktionen'], Reaktion.new),
        nichts = Zeile.liste(j['nichts']);
  final String person;

  /// Wie [person]; jedes weitere Gespräch mit ihr hat eine eigene Kennung.
  final String id;
  final List<String> wenn;
  final List<Zeile> gruss;
  final List<Thema> themen;
  final List<Reaktion> reaktionen;

  /// Reihum, wenn jemand zu einem Fakt nichts zu sagen hat.
  final List<Zeile> nichts;
}

/// Ein Satz im Verhör. Nachhaken bringt [mehr]; ein Fakt aus [bricht] widerlegt ihn.
class Behauptung {
  Behauptung(Json j)
      : text = j['text'] as String,
        mehr = Zeile.liste(j['mehr']),
        gibt = _worte(j['gibt']),
        bricht = {..._worte(j['bricht'])},
        bruch = Zeile.liste(j['bruch']);
  final String text;
  final List<Zeile> mehr, bruch;
  final List<String> gibt;
  final Set<String> bricht;
}

class VerhoerRunde {
  VerhoerRunde(Json j)
      : auftakt = Zeile.liste(j['auftakt']),
        behauptungen = _liste(j['behauptungen'], Behauptung.new),
        hilfe = j['hilfe'] as String;
  final List<Zeile> auftakt;
  final List<Behauptung> behauptungen;
  final String hilfe;
}

/// Ein Verhör: Runde für Runde den Widerspruch finden und belegen.
class Verhoer {
  Verhoer(Json j)
      : id = j['id'] as String,
        person = j['person'] as String,
        titel = j['titel'] as String,
        wenn = _worte(j['wenn']),
        geduld = (j['geduld'] as num?)?.toInt() ?? 5,
        runden = _liste(j['runden'], VerhoerRunde.new),
        falsch = Zeile.liste(j['falsch']),
        abbruch = Zeile.liste(j['abbruch']),
        ende = Zeile.liste(j['ende']),
        gibt = _worte(j['gibt']);
  final String id, person, titel;
  final List<String> wenn, gibt;
  final int geduld;
  final List<VerhoerRunde> runden;
  final List<Zeile> falsch, abbruch, ende;
}

enum RaetselArt { schloss, reihe, zuordnen, scheibe, gitter, auswahl, handgriff, schleichen }

/// Ein Rätsel; die Felder je Art übersetzt `raetselSzene` (lib/handgriffe/raetsel_szene.dart) aus [daten].
class Raetsel {
  Raetsel(this.daten)
      : id = daten['id'] as String,
        art = RaetselArt.values.byName(daten['art'] as String),
        titel = daten['titel'] as String,
        text = Zeile.liste(daten['text']),
        geloest = Zeile.liste(daten['geloest']),
        hilfen = _worte(daten['hilfen']),
        gibt = _worte(daten['gibt']),
        funde = {for (final e in ((daten['funde'] as Map?) ?? const {}).entries) e.key as String: _worte(e.value)};
  final String id, titel;

  /// Bei einem Handgriff: Fund → Fakten, die er bringt.
  final Map<String, List<String>> funde;
  final RaetselArt art;
  final Json daten;
  final List<Zeile> text, geloest;
  final List<String> hilfen, gibt;
}

/// Zwei (oder drei) Fakten ergeben einen Gedanken.
class Schluss {
  Schluss(Json j) : aus = {..._worte(j['aus'])}, zeilen = Zeile.liste(j['zeilen']), gibt = _worte(j['gibt']);
  final Set<String> aus;
  final List<Zeile> zeilen;
  final List<String> gibt;
}

/// Was gerade zu tun ist, mit Hilfen von vage bis deutlich.
class Ziel {
  Ziel(Json j)
      : id = j['id'] as String,
        text = j['text'] as String,
        wenn = _worte(j['wenn']),
        fertig = _worte(j['fertig']),
        hilfen = _worte(j['hilfen']);
  final String id, text;
  final List<String> wenn, fertig, hilfen;
}

/// Licht und Wetter der Karte.
enum Tageszeit { nacht, abend, tag }

/// Etwas geschieht, sobald [wenn] gilt: Text, neue Plätze, anderes Licht.
class Ereignis {
  Ereignis(Json j)
      : id = j['id'] as String,
        wenn = _worte(j['wenn']),
        titel = j['titel'] as String?,
        zeilen = Zeile.liste(j['zeilen']),
        gibt = _worte(j['gibt']),
        personen = plaetze(j['personen']),
        zeit = j['zeit'] == null ? null : Tageszeit.values.byName(j['zeit'] as String),
        wetter = j['wetter'] as bool?,
        zu = j['zu'] == null ? null : Platz.aus(j['zu']),
        ab = (j['ab'] as num?)?.toInt() ?? 0,
        wahl = j['wahl'] == null ? null : Wahl((j['wahl'] as Map).cast<String, Object?>());
  final String id;
  final String? titel;
  final List<String> wenn, gibt;
  final List<Zeile> zeilen;

  /// Neue Plätze; `null` heißt, die Person ist nicht mehr da.
  final Map<String, Platz?> personen;
  final Tageszeit? zeit;

  /// `true`: Regen, Schnee oder Staub setzen ein; `false`: Sie hören auf.
  final bool? wetter;

  /// Hier spielt die Szene, und hier steht der Detektiv auch danach: von Anfang an oder ab der Zeile [ab], wenn man
  /// erst mittendrin losgeht.
  final Platz? zu;
  final int ab;
  final Wahl? wahl;

  /// Wer auf die Antwort der [wahl] wartet: Meldet sich nach jeder Antwort dieselbe Person, dann sie,
  /// sonst, wer davor zuletzt gesprochen hat.
  String? get gefragtVon {
    String? person(Iterable<Zeile> l) => l.map((z) => z.wer).where((w) => w != null && w != 'ich').firstOrNull;
    final antwort = {for (final o in wahl?.optionen ?? const <WahlOption>[]) person(o.zeilen)};
    return (antwort.length == 1 ? antwort.first : null) ?? person(zeilen.reversed);
  }
}

Map<String, Platz?> plaetze(Object? v) => {for (final e in ((v as Map?) ?? const {}).entries) e.key as String: e.value == null ? null : Platz.aus(e.value)};

/// Eine Entscheidung mit Folgen.
class Wahl {
  Wahl(Json j) : frage = j['frage'] as String, optionen = _liste(j['optionen'], WahlOption.new);
  final String frage;
  final List<WahlOption> optionen;
}

class WahlOption {
  WahlOption(Json j) : id = j['id'] as String, text = j['text'] as String, zeilen = Zeile.liste(j['zeilen']), gibt = _worte(j['gibt']);
  final String id, text;
  final List<Zeile> zeilen;
  final List<String> gibt;
}

/// Ein Wort für den Bericht, verfügbar, sobald [wenn] gilt.
class Wort {
  Wort(Json j) : text = j['text'] as String, wenn = _worte(j['wenn']);
  final String text;
  final List<String> wenn;
}

/// Lückentext am Ende: Was ist geschehen? In den [saetze]n stehen Lücken als
/// `{name}`; [luecken] nennt je Lücke die Wortliste und das richtige Wort.
class Bericht {
  Bericht(Json j)
      : titel = j['titel'] as String,
        wenn = _worte(j['wenn']),
        saetze = _worte(j['saetze']),
        luecken = {
          for (final e in ((j['luecken'] as Map)).entries) e.key as String: (liste: (e.value as Map)['liste'] as String, wort: (e.value as Map)['wort'] as int),
        },
        listen = {for (final e in ((j['listen'] as Map)).entries) e.key as String: _liste(e.value, Wort.new)},
        hilfen = _worte(j['hilfen']),
        gibt = _worte(j['gibt']);
  final String titel;
  final List<String> wenn, saetze, hilfen, gibt;

  /// Lücke → Liste und Nummer des richtigen Worts darin.
  final Map<String, ({String liste, int wort})> luecken;
  final Map<String, List<Wort>> listen;
}

/// Ein Möbel, eine Lampe oder eine Tür mit eigener Bedeutung. Alles andere, was
/// aufgeht oder leuchtet, lässt sich auch ohne Eintrag benutzen.
class Ding {
  Ding(Json j)
      : id = j['id'] as String,
        stand = j['stand'] as String?,
        schluessel = _worte(j['zu']),
        zeilen = Zeile.liste(j['zeilen']),
        fehlt = Zeile.liste(j['fehlt']),
        gibt = _worte(j['gibt']);

  /// Kennung aus `einrichtung` oder `tueren` des Raumplans.
  final String id;

  /// Zustand zu Beginn: `offen`, `aus` oder `null` (wie immer).
  final String? stand;

  /// Verschlossen, bis das alles gilt.
  final List<String> schluessel;

  /// Was man beim ersten Benutzen liest, und was, solange es verschlossen ist.
  final List<Zeile> zeilen, fehlt;
  final List<String> gibt;
}

class Kapitel {
  Kapitel(Json j)
      : id = j['id'] as String,
        akte = j['akte'] as String,
        nr = (j['nr'] as num).toInt(),
        titel = j['titel'] as String,
        untertitel = j['untertitel'] as String,
        minuten = (j['minuten'] as num).toInt(),
        braucht = _worte(j['braucht']),
        nimmt = _worte(j['nimmt']),
        vorspann = Zeile.liste(j['vorspann']),
        abspann = Zeile.liste(j['abspann']),
        start = Platz.aus(j['start']),
        zeit = Tageszeit.values.byName(j['zeit'] as String? ?? 'nacht'),
        wetter = j['wetter'] != false,
        neue = _liste(j['neue'], NeuePerson.new),
        umgezogen = _liste(j['umgezogen'], Umgezogen.new),
        personen = plaetze(j['personen']),
        tot = _worte(j['tot']),
        fakten = _liste(j['fakten'], (x) => Fakt(x, akte: (j['id'] as String).replaceFirst(RegExp(r'_[^_]*$'), ''))),
        stellen = _liste(j['stellen'], Stelle.new),
        gespraeche = _liste(j['gespraeche'], Gespraech.new),
        verhoere = _liste(j['verhoere'], Verhoer.new),
        raetsel = _liste(j['raetsel'], Raetsel.new),
        schluesse = _liste(j['schluesse'], Schluss.new),
        ziele = _liste(j['ziele'], Ziel.new),
        ereignisse = _liste(j['ereignisse'], Ereignis.new),
        bericht = j['bericht'] == null ? null : Bericht((j['bericht'] as Map).cast<String, Object?>()),
        dinge = {for (final d in _liste(j['dinge'], Ding.new)) d.id: d},
        verborgen = {for (final MapEntry(:key, :value) in (j['verborgen'] as Map? ?? const {}).entries) key as String: _worte(value)},
        ende = _worte(j['ende']) {
    if (j['format'] != 'ermittlung/1') throw FormatException('Kapitel $id: unbekanntes Format ${j['format']}');
  }

  final String id, akte, titel, untertitel;
  final int nr, minuten;

  /// Fakten aus früheren Kapiteln, die hier im Notizbuch liegen: [braucht] immer
  /// (die Handlung setzt sie voraus), [nimmt] nur, wenn man sie gefunden hat.
  final List<String> braucht, nimmt;
  final List<Zeile> vorspann, abspann;
  final Platz start;
  final Tageszeit zeit;

  /// Regen, Schnee oder Staub der Akte zu Beginn; `false`: trocken und klar.
  final bool wetter;
  final List<NeuePerson> neue;
  final List<Umgezogen> umgezogen;
  final Map<String, Platz?> personen;

  /// Wer in diesem Kapitel nicht mehr aufsteht.
  final List<String> tot;
  final List<Fakt> fakten;
  final List<Stelle> stellen;
  final List<Gespraech> gespraeche;
  final List<Verhoer> verhoere;
  final List<Raetsel> raetsel;
  final List<Schluss> schluesse;
  final List<Ziel> ziele;
  final List<Ereignis> ereignisse;
  final Bericht? bericht;
  final Map<String, Ding> dinge;

  /// Räume, die auf der Karte fehlen, bis ihre Bedingung gilt.
  final Map<String, List<String>> verborgen;

  /// Das Kapitel ist zu Ende, sobald das gilt (Vorgabe: der Bericht stimmt).
  final List<String> ende;

  /// Ereignisse, an denen man sich entscheiden muss.
  late final List<Ereignis> wahlen = [for (final e in ereignisse) if (e.wahl != null) e];

  /// Merker über alle Akten, die nur an einer Entscheidung hängen.
  late final Set<String> wahlMerker = {for (final e in wahlen) for (final o in e.wahl!.optionen) for (final g in o.gibt) if (g.startsWith('g_')) g};

  late final Map<String, Fakt> faktVon = {for (final f in fakten) f.id: f};
  late final Map<String, Raetsel> raetselVon = {for (final r in raetsel) r.id: r};
  late final Map<String, List<Gespraech>> gespraecheMit = {
    for (final g in gespraeche) g.person: [for (final x in gespraeche) if (x.person == g.person) x],
  };
}
