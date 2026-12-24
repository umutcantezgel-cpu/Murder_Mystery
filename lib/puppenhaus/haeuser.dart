import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import 'code.dart';
import 'nacht.dart';
import 'tage.dart';

/// Ein Zimmer: wie es eingerichtet ist und wie es in Sätzen heißt.
typedef Zimmer = ({String art, String name, String wo, String woher});

/// Etwas, das verschwinden kann. [was] ist seine Zeichnung aus `lib/handgriffe/bild/fundstuecke.dart`.
typedef Ding = ({String was, String name});
typedef Puppe = ({String name, LookDef look});

/// Ein Haus mit seinen Nächten, von leicht nach schwer.
class Puppenhaus {
  const Puppenhaus({required this.nr, required this.id, required this.name, required this.text, required this.tueren, required this.zimmer, required this.dinge, required this.naechte});
  final int nr, tueren;
  final String id, name, text;
  final List<Zimmer> zimmer;
  final List<Ding> dinge;

  /// Codes ([Nachtcode]); gelesen wird eine Nacht erst, wenn man sie öffnet.
  final List<String> naechte;

  List<String> get arten => [for (final z in zimmer) z.art];

  /// Unter diesem Namen liegen die Sterne im Spielstand.
  String kennung(int nacht) => '$id.$nacht';
}

/// Alles aus `content/puppenhaus/`. Zweisprachige Texte stehen als Paar in der Datei: deutsch, englisch.
class Puppenwelt {
  const Puppenwelt._(this.puppen, this.haeuser, this.tage);
  final List<Puppe> puppen;
  final List<Puppenhaus> haeuser;

  /// Die Nächte der Tage als Codes, siehe [Nachtkalender].
  final List<String> tage;
  Nacht? nachtVom(DateTime tag) => tage.isEmpty ? null : nacht(tage[Nachtkalender.stelle(tag, tage.length)]);

  /// So viele Nächte im Haus davor öffnen das nächste.
  static const oeffnetNach = 6;

  static Future<Puppenwelt> laden() async {
    final [h, n, t] = await Future.wait([for (final d in const ['haeuser', 'naechte', 'tage']) rootBundle.loadString('content/puppenhaus/$d.json')]);
    return lies(jsonDecode(h) as Map<String, Object?>, jsonDecode(n) as Map<String, Object?>, tage: jsonDecode(t) as List);
  }

  static Puppenwelt lies(Map<String, Object?> j, Map<String, Object?> naechte, {List<Object?> tage = const []}) {
    String wort(Object? paar) => (paar as List)[sprache.value == 'de' ? 0 : 1] as String;
    List<Map<String, Object?>> liste(Object? l) => (l as List).cast<Map<String, Object?>>();
    return Puppenwelt._(
      [for (final p in liste(j['puppen'])) (name: p['name'] as String, look: LookDef.fromJson((p['look'] as Map).cast()))],
      [
        for (final (i, h) in liste(j['haeuser']).indexed)
          Puppenhaus(
            nr: i,
            id: h['id'] as String,
            name: wort(h['name']),
            text: wort(h['text']),
            tueren: h['tueren'] as int,
            zimmer: [for (final z in liste(h['zimmer'])) (art: z['art'] as String, name: wort(z['name']), wo: wort(z['wo']), woher: wort(z['woher']))],
            dinge: [for (final d in liste(h['dinge'])) (was: d['was'] as String, name: wort(d['name']))],
            naechte: ((naechte[h['id']] ?? const []) as List).cast(),
          ),
      ],
      tage.cast(),
    );
  }

  /// Eine Nacht aus ihrem Code; `null`, wenn er nicht stimmt.
  Nacht? nacht(String code) => Nachtcode.lies(code, tueren: [for (final h in haeuser) h.tueren], dinge: [for (final h in haeuser) h.dinge.length], puppen: puppen.length);
}

/// Macht aus Regeln Sprache.
class Erzaehler {
  Erzaehler(this.l, this.welt, this.haus) : stunden = l.phaus_stunden.split(',');
  final L l;
  final Puppenwelt welt;
  final Puppenhaus haus;

  /// „acht“, „neun“, „zehn“, „elf“.
  final List<String> stunden;

  String name(int puppe) => welt.puppen[puppe].name;

  String tat(Nacht n) {
    final ding = haus.dinge[n.ding].name, woher = haus.zimmer[n.ort].woher;
    return n.wann.length == 1 ? l.phaus_tat(stunden[n.wann.single], ding, woher) : l.phaus_tat_zwei(stunden[n.wann[0]], stunden[n.wann[1]], ding, woher);
  }

  String satz(Satz s) {
    String wo(int r) => haus.zimmer[r].wo;
    String heisst(int r) => sprache.value == 'de' ? haus.zimmer[r].name : haus.zimmer[r].name.toLowerCase();
    final zeit = stunden[s.t];
    return switch (s.art) {
      Art.war => l.phaus_war(zeit, wo(s.a)),
      Art.mit => l.phaus_mit(zeit, name(s.a)),
      Art.allein => l.phaus_allein(zeit),
      Art.zahl => l.phaus_zahl(zeit, '${s.a}'),
      Art.nie => l.phaus_nie(wo(s.a)),
      Art.blieb => l.phaus_blieb(zeit, stunden[s.t + 1]),
      Art.sah => l.phaus_sah(zeit, name(s.a), wo(s.b)),
      Art.leer => l.phaus_leer(zeit, wo(s.a)),
      Art.tassen => l.phaus_tassen(zeit, '${s.b}', wo(s.a)),
      Art.kamAus => l.phaus_kam(haus.zimmer[s.a].woher),
      Art.gingNach => l.phaus_ging(wo(s.a)),
      Art.zu => () {
          final (a, b) = Haus.tueren[s.a];
          return b - a == 1 ? l.phaus_zu_tuer(heisst(a), heisst(b)) : l.phaus_zu_leiter(heisst(a), heisst(b));
        }(),
    };
  }
}
