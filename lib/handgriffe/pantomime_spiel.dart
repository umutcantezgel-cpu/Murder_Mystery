import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was ohne Worte gezeigt werden kann. Bewegt wird es in `bild/mime.dart`.
enum Geste {
  ohr,
  schuetteln,
  karpfen,
  trinken,
  ruehren,
  heiss,
  gross,
  laut,
  reiten,
  kurbeln,
  schneiden,
  schreiben,
  schlafen,
  klopfen,
  drehen,
  schnuppern,
  piksen,
  pusten,
  frieren,
  blick,
  kaemmen,
  lesen,
  telefon,
  giessen,
  schminken,
  wickeln,
  angeln,
  graben,
  schwitzen,
  essen,
  loeffeln,
  zaehlen,
  uhr,
  singen,
  dunkel,
  verliebt,
  anstecken,
  naehen,
  denken,
  ziehen,
  malen,
  saegen,
  knipsen,
  tippen,
  anreissen,
  klavier,
  daumen,
  mischen,
  heben;

  /// Liest `ohr,schuetteln`; Unbekanntes fällt weg.
  static List<Geste> liste(Object? was) => [
    for (final w in was is List ? was : '${was ?? ''}'.split(',')) ?values.asNameMap()['$w'.trim()],
  ];
}

/// Welche Gesten zu welchem Gegenstand (`fundstuecke`) passen. Für jeden gilt: Kein anderer passt zu allen seinen Gesten.
const Map<String, List<Geste>> pantomimenKartei = {
  'teetasse': [Geste.trinken, Geste.ruehren, Geste.heiss],
  'glocke': [Geste.ohr, Geste.schuetteln, Geste.klopfen],
  'schere': [Geste.schneiden, Geste.naehen, Geste.piksen],
  'spiegel': [Geste.schminken, Geste.kaemmen, Geste.verliebt],
  'lippenstift': [Geste.schminken, Geste.drehen, Geste.malen],
  'schluesselbund': [Geste.drehen, Geste.schuetteln, Geste.ohr],
  'armbanduhr': [Geste.uhr, Geste.ohr, Geste.drehen],
  'rose': [Geste.schnuppern, Geste.piksen, Geste.verliebt],
  'ring': [Geste.anstecken, Geste.verliebt, Geste.zaehlen],
  'kissen': [Geste.schlafen, Geste.schuetteln, Geste.klopfen],
  'kerze': [Geste.pusten, Geste.dunkel, Geste.heiss],
  'gluehbirne': [Geste.dunkel, Geste.drehen, Geste.heiss],
  'streichholz': [Geste.anreissen, Geste.pusten, Geste.heiss],
  'eisbecher': [Geste.loeffeln, Geste.frieren, Geste.zaehlen],
  'kokosnuss': [Geste.reiten, Geste.klopfen, Geste.trinken],
  'schal': [Geste.frieren, Geste.wickeln, Geste.naehen],
  'angelfliege': [Geste.angeln, Geste.piksen, Geste.karpfen],
  'giesskanne': [Geste.giessen, Geste.schnuppern, Geste.graben],
  'spaten': [Geste.graben, Geste.schwitzen, Geste.giessen],
  'buch': [Geste.lesen, Geste.denken, Geste.schlafen],
  'brief': [Geste.schreiben, Geste.lesen, Geste.verliebt],
  'fuellfeder': [Geste.schreiben, Geste.denken, Geste.schuetteln],
  'handy': [Geste.telefon, Geste.tippen, Geste.knipsen],
  'saege': [Geste.saegen, Geste.schwitzen, Geste.ohr],
  'pinsel': [Geste.malen, Geste.ruehren, Geste.denken],
  'nadel': [Geste.naehen, Geste.piksen, Geste.blick],
  'brille': [Geste.blick, Geste.lesen, Geste.dunkel],
  'filmkamera': [Geste.kurbeln, Geste.blick, Geste.knipsen],
  'schachfigur': [Geste.ziehen, Geste.denken, Geste.reiten],
  'mikrofon': [Geste.singen, Geste.klopfen, Geste.verliebt],
  'geldschein': [Geste.zaehlen, Geste.blick, Geste.essen],
  'donnerblech': [Geste.laut, Geste.gross, Geste.ohr],
  'windmaschine': [Geste.kurbeln, Geste.frieren, Geste.gross],
  'stulle': [Geste.essen, Geste.schneiden, Geste.schnuppern],
};

/// Eine Karte, die man hochhalten kann.
class Pantomimenkarte {
  Pantomimenkarte(Map<String, Object?> m)
    : id = m.text('id'),
      was = m.text('was', m.text('id')),
      name = m.text('name'),
      falsch = m.text('falsch'),
      passt = m['passt'] == null ? {...?pantomimenKartei[m.text('was', m.text('id'))]} : {...Geste.liste(m['passt'])};

  final String id, was, name, falsch;
  final Set<Geste> passt;
}

/// Einmal raten: was gezeigt wird und was danach zu hören ist.
class Pantomimenrunde {
  Pantomimenrunde(Map<String, Object?> m) : id = m.text('id'), klang = m.text('klang'), text = m.text('text'), gut = m.text('gut'), gesten = Geste.liste(m['gesten'] ?? pantomimenKartei[m.text('id')]?.map((g) => g.name).toList());

  /// Kennung der richtigen Karte.
  final String id;
  final String klang, text, gut;
  final List<Geste> gesten;
}

/// Jemand darf nicht reden und zeigt, was fehlt. Man hält Karten hoch, bis die richtige dabei ist.
class PantomimenSpiel extends ChangeNotifier {
  PantomimenSpiel(this.szene) : karten = [for (final k in szene.liste('karten')) Pantomimenkarte(k)], runden = [for (final r in szene.liste('runden')) Pantomimenrunde(r)];

  final Map<String, Object?> szene;
  final List<Pantomimenkarte> karten;
  final List<Pantomimenrunde> runden;

  int nummer = 0, patzer = 0, tipps = 0;

  /// Karten, die weg sind, weil sie schon gebraucht wurden, und solche, die in dieser Runde nicht gemeint sind.
  final gebraucht = <String>{}, durchgestrichen = <String>{};

  /// Auf welche Karte und auf welche Geste ein Tipp zeigt.
  String? gezeigt;
  int? achte;

  bool get geschafft => nummer >= runden.length;
  Pantomimenrunde get runde => runden[math.min(nummer, runden.length - 1)];
  Pantomimenkarte get gesucht => karten.firstWhere((k) => k.id == runde.id);
  List<Pantomimenkarte> get offen => [for (final k in karten) if (!gebraucht.contains(k.id)) k];

  /// Die erste Geste, zu der [k] nicht passt.
  int? hakt(Pantomimenkarte k) {
    final i = runde.gesten.indexWhere((g) => !k.passt.contains(g));
    return i < 0 ? null : i;
  }

  /// Hält [k] hoch. Wahr, wenn sie gemeint war; [weiter] eröffnet danach die nächste Runde.
  bool zeige(Pantomimenkarte k) {
    if (geschafft || gebraucht.contains(k.id)) return false;
    final richtig = k.id == runde.id;
    if (richtig) {
      gebraucht.add(k.id);
      gezeigt = achte = null;
    } else {
      if (durchgestrichen.add(k.id)) patzer++;
      achte = hakt(k);
    }
    notifyListeners();
    return richtig;
  }

  void weiter() {
    if (geschafft) return;
    nummer++;
    durchgestrichen.clear();
    gezeigt = achte = null;
    notifyListeners();
  }

  /// Erst lenkt ein Tipp den Blick auf eine Geste, dann fliegen Karten hinaus, zuletzt leuchtet die richtige.
  String tipp() {
    tipps++;
    final uebrig = [for (final k in offen) if (k.id != runde.id && !durchgestrichen.contains(k.id)) k];
    String was;
    if (achte == null && uebrig.length > 1) {
      // Die Geste, zu der am wenigsten andere Karten passen.
      var beste = 0, wenig = 99;
      for (final (i, g) in runde.gesten.indexed) {
        final n = uebrig.where((k) => k.passt.contains(g)).length;
        if (n < wenig) (beste, wenig) = (i, n);
      }
      achte = beste;
      was = 'geste';
    } else if (uebrig.length > 1) {
      // Was am schlechtesten passt, geht zuerst.
      uebrig.sort((a, b) => _treffer(a).compareTo(_treffer(b)));
      durchgestrichen.addAll([for (final k in uebrig.take((uebrig.length + 1) ~/ 2)) k.id]);
      was = 'weniger';
    } else {
      gezeigt = runde.id;
      was = 'karte';
    }
    notifyListeners();
    return was;
  }

  int _treffer(Pantomimenkarte k) => runde.gesten.where(k.passt.contains).length;

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: tipps == 0 && patzer <= runden.length ? 3 : (tipps <= 1 && patzer <= 2 * runden.length ? 2 : 1),
    gefunden: gebraucht,
  );
}
