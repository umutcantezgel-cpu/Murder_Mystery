import 'kapitel.dart';
import 'stand.dart';

/// Welche Stellen und Personen das Ziel, das gerade oben steht, selbst beim Namen nennt.
///
/// Nur sie tragen in der Welt das goldene Zeichen mit Pfeil am Bildrand. Verraten wird dabei
/// nichts: Eine Stelle zählt erst, wenn der Zieltext oder eine schon gelesene Hilfe sie nennt,
/// und nur, wenn man dort auch wirklich weiterkommt.
({Set<String> stellen, Set<String> personen}) wohin(ErmittlungsStand stand, String Function(String person) name) {
  final ziel = stand.ziele.where((z) => !stand.erreicht(z)).firstOrNull;
  if (ziel == null) return (stellen: const {}, personen: const {});
  final gesagt = _worte([ziel.text, ...stand.hilfen(ziel)].join(' '));
  final fehlt = ziel.fertig.where((m) => !stand.weiss(m)).toSet();
  final k = stand.kapitel;
  return (
    stellen: {
      for (final s in stand.stellen)
        if (stand.offen(s) && _worte(s.titel).any(gesagt.contains) && _bringt(k, s).any(fehlt.contains)) s.id,
    },
    personen: {
      for (final p in stand.personen.keys)
        if (_worte(name(p)).any(gesagt.contains) && _sagt(stand, p).any(fehlt.contains)) p,
    },
  );
}

/// Was man an einer Stelle erfahren kann.
Iterable<String> _bringt(Kapitel k, Stelle s) sync* {
  yield 'stelle:${s.id}';
  yield* s.gibt;
  for (final h in s.handgriffe) {
    yield 'griff:${s.id}.${h.id}';
    yield* h.gibt;
    if (k.raetselVon[h.raetsel] case final r?) {
      yield 'raetsel:${r.id}';
      yield* r.gibt;
      yield* r.funde.values.expand((f) => f);
    }
  }
}

/// Was man von einer Person gerade erfahren kann.
Iterable<String> _sagt(ErmittlungsStand stand, String person) sync* {
  for (final t in stand.themen(person)) {
    yield 'thema:${t.id}';
    yield* t.gibt;
  }
  for (final r in stand.gespraechMit(person)?.reaktionen ?? const <Reaktion>[]) {
    yield* r.gibt;
  }
  if (stand.verhoerMit(person) case final v?) {
    yield 'verhoer:${v.id}';
    yield* v.gibt;
  }
}

/// Wörter, die in jedem Satz vorkommen und deshalb keinen Ort nennen.
const _allerwelt = {
  'der', 'die', 'das', 'den', 'dem', 'des', 'dein', 'deine', 'deinem', 'deinen', 'deiner', 'ein', 'eine', 'einen', 'einem', 'einer', 'eines', 'und', 'mit', 'aus', 'von', 'vor', //
  'bei', 'auf', 'zum', 'zur', 'für', 'was', 'wer', 'wie', 'ist', 'hat', 'sie', 'ihr', 'ihm', 'ihn', 'unter', 'über', 'neben', 'hinter', 'zwischen', 'herr', 'herrn', 'frau', 'doktor', 'alte', 'alten', //
  'the', 'and', 'your', 'you', 'with', 'from', 'for', 'that', 'this', 'under', 'behind', 'over', 'next', 'who', 'what', 'has', 'his', 'her', 'their', 'miss', 'mrs', 'lady', 'lord', 'old',
};

Set<String> _worte(String s) => {
  for (final m in RegExp(r"[a-zà-öø-ÿß]+").allMatches(s.toLowerCase()))
    if (m[0]!.length > 2 && !_allerwelt.contains(m[0])) m[0]!,
};
