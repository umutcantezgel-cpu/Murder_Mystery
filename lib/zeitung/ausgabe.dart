import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../puppenhaus/tage.dart';
import 'faelschung.dart';
import 'kreuzwort.dart';

typedef _Json = Map<String, Object?>;

/// Eine Meldung mit Überschrift; [ding] ist das Fundstück auf dem Foto daneben.
typedef Artikel = ({String titel, String text, String? ding});

/// Eine Kleinanzeige und ihr fester Platz im Vorrat; unter der Nummer kommt sie in die Schnipselmappe.
typedef Anzeige = ({int nr, String text});

/// Alles, was je im Laternenboten stehen kann (`content/zeitung/blatt.json`, geschrieben in `tool/zeitung/`).
class Blattvorrat {
  Blattvorrat(this._j, this.sprache);

  static Future<Blattvorrat> laden(String sprache, [AssetBundle? bundle]) async =>
      Blattvorrat(jsonDecode(await (bundle ?? rootBundle).loadString('content/zeitung/blatt.json')) as _Json, sprache);

  final _Json _j;
  final String sprache;

  List<_Json> _teil(String name) => (_j[name]! as List).cast<_Json>();
  String _text(_Json e) => e[sprache]! as String;
  List<String> _paar(_Json e) => (e[sprache]! as List).cast();

  late final List<Wortkarte> woerter = [
    for (final w in ((_j['woerter']! as Map)[sprache]! as List).cast<List<Object?>>()) (gitter: Kreuzwort.gitterform(w[0]! as String), wort: w[0]! as String, hinweis: w[1]! as String),
  ];

  /// Alle Kleinanzeigen. Neue kommen hinten an, damit die Schnipsel in der Mappe dieselben bleiben.
  late final List<Anzeige> anzeigen = [for (final (i, e) in _teil('anzeige').indexed) (nr: i, text: _text(e))];

  late final List<Loesungswort> loesungen = [
    for (final e in _teil('loesung'))
      if (_paar(e) case [final wort, final satz]) (gitter: Kreuzwort.gitterform(wort), wort: wort, satz: satz),
  ];
}

/// Die Zeitung eines Tages. Für alle dieselbe, nur der Bericht über die Detektei hängt davon ab, wie weit man ist.
class Ausgabe {
  Ausgabe._(this.tag, this.nummer, this.aufmacher, this.zweite, this.kurz, this.anzeigen, this.wetter, this.rat, this.detektei, this.kreuzwort, this.bild, this.bildtext);

  final DateTime tag;
  final int nummer;
  final Artikel aufmacher, zweite;
  final List<String> kurz;
  final List<Anzeige> anzeigen;
  final String wetter, detektei, bildtext;
  final ({String frage, String antwort}) rat;
  final Kreuzwort kreuzwort;
  final Faelschung bild;

  /// Tage seit dem ersten, an dem es den Laternenboten gab.
  static int _zahl(DateTime tag) => DateTime.utc(tag.year, tag.month, tag.day).difference(DateTime.utc(2026, 12)).inDays;

  /// So viele Tage bleiben Ausgaben liegen.
  static const rueckblick = 6;

  /// Jeden Tag [n] andere aus einer gemischten Liste. Erst wenn alle dran waren, wird neu gemischt, und zwar so, dass
  /// morgen nicht noch einmal das von heute kommt.
  static List<T> _reihum<T>(List<T> alle, int tag, int n, int samen) {
    final tage = math.max(1, alle.length ~/ n), runde = tag ~/ tage;
    List<T> gemischt(int runde) => Rng(samen + runde * 977).gemischt(alle);
    final l = gemischt(runde);
    if (runde > 0 && tage > 2) {
      final letzte = (tage - 1) * n, davor = gemischt(runde - 1).sublist(letzte, letzte + n).toSet();
      for (var i = 0; i < n; i++) {
        if (!davor.contains(l[i])) continue;
        final j = [for (var j = n; j < letzte; j++) j].firstWhere((j) => !davor.contains(l[j]));
        final weg = l[i];
        l[i] = l[j];
        l[j] = weg;
      }
    }
    return l.skip(tag % tage * n).take(n).toList();
  }

  /// Das Lösungswort, das heute dran ist, dahinter Ersatz, falls sein Buchstabe im Gitter fehlt.
  static List<Loesungswort> _schluesse(List<Loesungswort> alle, int tag) {
    final l = Rng(17 + tag ~/ alle.length * 977).gemischt(alle);
    return [for (var i = 0; i < l.length; i++) l[(tag + i * 17) % l.length]];
  }

  /// Aufmacher und zweite Meldung, ohne gleich die Rätsel zu bauen.
  static (Artikel, Artikel) titelseite(DateTime tag, Blattvorrat v) {
    final z = _zahl(tag);
    Artikel artikel(_Json e) => (titel: v._paar(e)[0], text: v._paar(e)[1], ding: e['ding'] as String?);

    // Festtage haben ihren eigenen Aufmacher. Sonst kommen Meldungen, die nur jetzt passen, auf die Titelseite, sooft es geht.
    final alle = v._teil('aufmacher'), immer = [for (final e in alle) if (e['monate'] == null) e];
    final jetzt = [for (final e in alle) if ((e['monate'] as List?)?.contains(tag.month) ?? false) e];
    final fest = v._teil('festtag').where((e) => switch (e['tag']) { [final int t, final int m] => t == tag.day && m == tag.month, _ => false }).firstOrNull;
    final erst = switch (fest) {
      final e? => e,
      _ when jetzt.isNotEmpty && z % 4 == 1 => _reihum(jetzt, z ~/ 4, 1, 11).first,
      _ => _reihum(immer, z, 2, 13).first,
    };
    return (artikel(erst), artikel(_reihum(immer, z, 2, 13).last));
  }

  static int nummerVon(DateTime tag) => _zahl(tag) + 1;

  static Ausgabe vom(DateTime tag, Blattvorrat v, {Set<String> geloest = const {}}) {
    final z = _zahl(tag), sonntag = tag.weekday == DateTime.sunday, montag = tag.weekday == DateTime.monday;
    List<_Json> passend(String teil) => [
      for (final e in v._teil(teil))
        if ((e['monate'] as List?)?.contains(tag.month) ?? true) if ((e['woche'] as List?)?.contains(tag.weekday) ?? true) e,
    ];
    final (aufmacher, zweite) = titelseite(tag, v);

    final berichte = [
      for (final e in v._teil('detektei'))
        if (geloest.length >= ((e['ab'] as int?) ?? 0) && ((e['nach'] as List?)?.every(geloest.contains) ?? true)) e,
    ];
    // An geraden Tagen das Neueste vom Weg, an ungeraden eine der geschlossenen Akten.
    final weg = [for (final e in berichte) if (e['nach'] == null) e], akten = [for (final e in berichte) if (e['nach'] != null) e];
    final bericht = akten.isNotEmpty && z.isOdd ? akten[z ~/ 2 % akten.length] : weg.last;

    // Jeder Tag nimmt ein Stück vom Kreis aller Wörter. Vier Tage hintereinander überschneiden sich die Stücke nicht, und
    // nach einer Runde liegen sie etwas anders.
    final kreis = Rng(5).gemischt(v.woerter), n = kreis.length, stueck = (n * 0.23).floor(), ab = z * (stueck + (n - 4 * stueck) ~/ 5);
    final kreuzwort = Kreuzwort.baue(
      [for (var i = 0; i < stueck; i++) kreis[(ab + i) % n]],
      _schluesse(v.loesungen, z),
      Rng.hashString('kreuzwort.${Nachtkalender.schreibe(tag)}'),
      breite: sonntag ? 11 : 9,
      hoehe: sonntag ? 12 : 11,
    );
    final bild = Faelschung.baue(Rng.hashString('bild.${Nachtkalender.schreibe(tag)}'), anzahl: montag ? 5 : (sonntag ? 9 : 7));
    final rat = v._paar(_reihum(passend('rat'), z, 1, 19).first);
    return Ausgabe._(
      tag,
      z + 1,
      aufmacher,
      zweite,
      [for (final e in _reihum(passend('kurz'), z, 4, 23)) v._text(e)],
      _reihum([for (final (i, e) in v._teil('anzeige').indexed) if ((e['monate'] as List?)?.contains(tag.month) ?? true) v.anzeigen[i]], z, 5, 29),
      v._text(_reihum(passend('wetter'), z, 1, 31).first),
      (frage: rat[0], antwort: rat[1]),
      v._text(bericht),
      kreuzwort,
      bild,
      v._text(_reihum([for (final e in v._teil('bild')) if (e['motiv'] == bild.motiv) e], z, 1, 37).first),
    );
  }

  /// Von gestern: das Lösungswort, wie es sich für eine Zeitung gehört, einen Tag später.
  static Loesungswort gestern(DateTime tag, Blattvorrat v) => vom(DateTime(tag.year, tag.month, tag.day - 1), v).kreuzwort.schluss;
}
