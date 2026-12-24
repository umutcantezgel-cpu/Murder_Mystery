import '../l10n/gen/app_localizations.dart';
import 'kapitel.dart';
import 'stand.dart';
import 'zuege.dart';

/// Der nächste Schritt, der wirklich weiterführt: bis zum Ziel, das oben steht, oder, wenn gerade keines dasteht, bis zum nächsten.
///
/// Dafür spielt sich das Kapitel an einem Doppel des Standes von selbst weiter. Ein Schritt führt weiter, wenn man ohne ihn nicht
/// ankommt. So nennt es nie etwas, das nur am Rand liegt, solange noch Nötiges fehlt. `null`, wenn erzählt wird oder alles getan ist.
Zug? weiter(ErmittlungsStand stand) {
  final marke = stand.abdruck;
  if (_letzter[stand] case final x? when x.marke == marke) return x.zug;
  final zug = _suche(stand);
  _letzter[stand] = (marke: marke, zug: zug);
  return zug;
}

final _letzter = Expando<({int marke, Zug? zug})>();

Zug? _suche(ErmittlungsStand stand) {
  final jetzt = zuege(stand, {}).where((z) => z.art != ZugArt.erzaehlen).toList()..sort((a, b) => a.art.index - b.art.index);
  if (jetzt.length < 2) return jetzt.firstOrNull;
  final ziel = stand.ziele.where((z) => !stand.erreicht(z)).firstOrNull;
  bool da(ErmittlungsStand s) => s.zuEnde || (ziel == null ? s.berichtOffen || s.ziele.any((z) => !s.erreicht(z)) : s.erreicht(ziel));

  /// Kommt man auch ohne [ohne] an?
  bool gehtOhne(Set<String> ohne) {
    final s = stand.doppel(), gezeigt = <String>{}, getan = <String>{};
    while (!da(s)) {
      final z = zuege(s, gezeigt).where((z) => !ohne.contains(z.id) && !getan.contains(z.id)).firstOrNull;
      if (z == null) break;
      getan.add(z.id);
      z.tu();
    }
    final an = da(s);
    s.dispose();
    return an;
  }

  if (!gehtOhne(const {})) return jetzt.first;
  // Immer die hintere Hälfte weglassen, solange es ohne sie geht; sonst steckt darin etwas Nötiges.
  final weg = <String>{};
  var rest = jetzt;
  while (rest.length > 1) {
    final halb = rest.length ~/ 2, hinten = {for (final z in rest.skip(halb)) z.id};
    if (gehtOhne({...weg, ...hinten})) {
      weg.addAll(hinten);
      rest = rest.sublist(0, halb);
    } else {
      rest = rest.sublist(halb);
    }
  }
  return rest.first;
}

/// Der Schritt als Notiz auf dem Block. [name] kennt Personen und, unter `ding:…`, Möbel, Lampen und Türen.
String schrittSatz(L l, Zug z, String Function(String id) name) => switch (z.art) {
  ZugArt.verbinden => l.ermittlung_weiter_verbinden,
  ZugArt.pruefen => l.ermittlung_weiter_pruefen(z.fakt!.titel),
  ZugArt.fragen => l.ermittlung_weiter_fragen(name(z.person!)),
  ZugArt.verhoeren => l.ermittlung_weiter_verhoeren(name(z.person!)),
  ZugArt.zeigen => l.ermittlung_weiter_zeigen(name(z.person!), z.fakt!.titel),
  ZugArt.ansehen => l.ermittlung_weiter_ansehen(z.stelle!.titel),
  ZugArt.berichten => l.ermittlung_bericht_schreiben,
  ZugArt.ausprobieren => l.ermittlung_weiter_ausprobieren(name(z.id)),
  ZugArt.erzaehlen => l.ermittlung_weiter_umsehen,
};

/// Derselbe Schritt als Ziel für den Zettel oben, wenn sonst keines dasteht.
Ziel? schrittZiel(L l, ErmittlungsStand stand, String Function(String id) name) =>
    switch (weiter(stand)) { null => null, final z => Ziel({'id': 'schritt:${z.id}', 'text': schrittSatz(l, z, name)}) };
