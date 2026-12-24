import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../l10n/sprache.dart';

/// Ein gesprochener Satz. [wer] ist `du` für die Spielfigur und `null` für das, was man sieht.
typedef Satz = ({String? wer, String text});

/// Jemand, der ins Büro kommt: aus dem Haus oder zu Besuch.
class Bekannter {
  const Bekannter({required this.id, required this.name, required this.look, this.plaetze = const [], this.alltag = const [], this.wenn = const []});
  final String id, name;
  final LookDef look;

  /// Möbel, an denen man sie meistens trifft. Leer: kommt nur zu Besuch.
  final List<String> plaetze;

  /// Was sie zwischendurch sagen, mit Bedingungen.
  final List<({List<String> wenn, List<Satz> saetze})> alltag;

  /// Nur im Haus, wenn das alles gilt.
  final List<String> wenn;
}

/// Eine Antwort und was darauf folgt.
typedef Antwortweg = ({String text, List<Satz> saetze});

/// Besuch nach einem gelösten Kapitel: einmal, mit einer Entscheidung am Ende.
class Besuch {
  const Besuch({required this.id, required this.wer, required this.wenn, required this.titel, required this.saetze, required this.antworten, required this.eintrag, this.platz});
  final String id, titel;

  /// Der Erste klopft, die anderen kommen mit.
  final List<String> wer;
  final List<String> wenn;
  final List<Satz> saetze;
  final List<Antwortweg> antworten;

  /// Was danach im Gästebuch steht, je Antwort eine Zeile (oder eine für alle).
  final List<String> eintrag;

  /// Möbel, an dem sie warten; sonst im Vorzimmer.
  final String? platz;
}

/// Worum jemand beim Einrichten bittet: [ding] soll höchstens [weit] Kacheln von [bei] stehen,
/// oder es gibt mindestens [zahl] davon (im Raum [raum]).
class Wunsch {
  const Wunsch({required this.id, required this.wer, required this.wenn, required this.bitte, required this.dank, required this.dinge, this.bei = const [], this.weit = 2, this.zahl = 1, this.raum});
  final String id, wer, bitte, dank;
  final List<String> wenn, dinge, bei;
  final int weit, zahl;
  final String? raum;
}

/// Wer kommt, was sie sagen und was sie sich wünschen (`content/buero/besuche.json`).
class Besuchsbuch {
  const Besuchsbuch({required this.leute, required this.besuche, required this.wuensche});
  final Map<String, Bekannter> leute;
  final List<Besuch> besuche;
  final List<Wunsch> wuensche;

  static Future<Besuchsbuch> laden() async => lies(jsonDecode(await rootBundle.loadString('content/buero/besuche.json')) as Map<String, Object?>);

  static Besuchsbuch lies(Map<String, Object?> j) {
    String wort(Object? paar) => (paar as List)[sprache.value == 'de' ? 0 : 1] as String;
    List<Map<String, Object?>> liste(Object? l) => [for (final x in l as List? ?? const []) (x as Map).cast()];
    List<String> worte(Object? l) => (l as List? ?? const []).cast();
    List<Satz> saetze(Object? l) => [for (final s in l as List? ?? const []) (wer: (s as List)[0] as String?, text: wort(s.sublist(1)))];
    return Besuchsbuch(
      leute: {
        for (final MapEntry(:key, value: p) in (j['leute'] as Map).cast<String, Map<String, Object?>>().entries)
          key: Bekannter(
            id: key,
            name: wort(p['name']),
            look: LookDef.fromJson((p['look'] as Map).cast()),
            plaetze: worte(p['plaetze']),
            wenn: worte(p['wenn']),
            alltag: [for (final a in liste(p['alltag'])) (wenn: worte(a['wenn']), saetze: saetze(a['saetze']))],
          ),
      },
      besuche: [
        for (final b in liste(j['besuche']))
          Besuch(
            id: b['id'] as String,
            wer: worte(b['wer']),
            wenn: worte(b['wenn']),
            titel: wort(b['titel']),
            platz: b['platz'] as String?,
            saetze: saetze(b['saetze']),
            antworten: [for (final a in liste(b['antworten'])) (text: wort(a['text']), saetze: saetze(a['saetze']))],
            eintrag: [for (final e in b['eintrag'] as List) wort(e)],
          ),
      ],
      wuensche: [
        for (final w in liste(j['wuensche']))
          Wunsch(
            id: w['id'] as String,
            wer: w['wer'] as String,
            wenn: worte(w['wenn']),
            bitte: wort(w['bitte']),
            dank: wort(w['dank']),
            dinge: worte(w['dinge']),
            bei: worte(w['bei']),
            weit: w['weit'] as int? ?? 2,
            zahl: w['zahl'] as int? ?? 1,
            raum: w['raum'] as String?,
          ),
      ],
    );
  }
}
