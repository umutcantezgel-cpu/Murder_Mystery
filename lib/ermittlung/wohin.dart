import '../l10n/sprache.dart';
import 'kapitel.dart';
import 'stand.dart';
import 'weiter.dart';
import 'zuege.dart';

/// Welche Stellen und Personen das Ziel, das gerade oben steht, selbst beim Namen nennt.
///
/// Nur sie tragen in der Welt das goldene Zeichen mit Pfeil am Bildrand. Verraten wird dabei
/// nichts: Was der Zieltext nennt, zählt nur, wenn man dort auch weiterkommt. Was erst eine
/// Hilfe nennt, zählt, sobald man sie gelesen hat. Möbel und Lampen sehen aus wie jedes andere:
/// Braucht das Ziel eines, ist es immer dabei.
({Set<String> stellen, Set<String> personen, Set<String> dinge}) wohin(ErmittlungsStand stand, String Function(String person) name) {
  final ziel = stand.ziele.where((z) => !stand.erreicht(z)).firstOrNull;
  // Steht gerade kein Ziel da oder will man geführt werden, zeigt das Zeichen auf den nächsten Schritt.
  if (ziel == null || stand.gefuehrt(ziel)) {
    final schritt = stand.berichtOffen || stand.zuEnde ? null : weiter(stand);
    return (stellen: {?schritt?.stelle?.id}, personen: {?schritt?.person}, dinge: {if (schritt?.art == ZugArt.ausprobieren) schritt!.id.substring('ding:'.length)});
  }
  final gesagt = _worte(ziel.text), geholfen = _worte(stand.hilfen(ziel).join(' '));
  final fehlt = ziel.fertig.where((m) => !stand.weiss(m)).toSet();
  // Manche Ziele warten auf ein Ereignis; dann zählt, was dem noch fehlt.
  final dafuer = {...fehlt, for (final e in stand.kapitel.ereignisse) if (fehlt.contains('ereignis:${e.id}')) ...e.wenn};
  bool gemeint(String titel, Iterable<String> bringt, bool Function() lohnt) {
    final w = _worte(titel);
    return w.any(gesagt.contains) && bringt.any(dafuer.contains) || w.any(geholfen.contains) && lohnt();
  }

  return (
    stellen: {
      for (final s in stand.stellen)
        if (stand.offen(s) && gemeint(s.titel, _bringt(stand.kapitel, s), () => true)) s.id,
    },
    personen: {
      for (final p in stand.personen.keys)
        if (gemeint(name(p), _sagt(stand, p), () => stand.hatNeues(p) || _sagt(stand, p).any(dafuer.contains))) p,
    },
    dinge: {
      for (final d in stand.kapitel.dinge.values)
        if (d.gibt.any((m) => dafuer.contains(m) && !stand.weiss(m)) && !stand.verschlossen(d.id)) d.id,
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
  'der', 'die', 'das', 'den', 'dem', 'des', 'dein', 'deine', 'ein', 'eine', 'unter', 'über', 'neben', 'hinter', 'zwischen', 'auf', 'was', 'wer', 'wie', 'herr', 'herrn', 'frau', 'doktor', //
  'the', 'and', 'your', 'you', 'with', 'from', 'for', 'that', 'this', 'there', 'here', 'under', 'behind', 'over', 'next', 'who', 'what', 'has', 'his', 'her', 'their', 'its', 'one', 'two', //
  'three', 'four', 'five', 'six', 'seven', 'half', 'can', 'are', 'not', 'but', 'out', 'look', 'see', 'some', 'something', 'where', 'when', 'miss', 'mrs', 'lady', 'lord', 'doctor', 'old', //
  'small', 'little', 'big', 'large', 'place', 'stands', 'stand', 'made', 'time',
};

/// Die Wörter eines Satzes, die eine Sache oder Person nennen: im Deutschen die großgeschriebenen.
Set<String> _worte(String s) => {
  for (final m in RegExp(sprache.value == 'de' ? '[A-ZÄÖÜ][a-zà-öø-ÿß]+' : '[A-Za-zÀ-ÖØ-öø-ÿ]+').allMatches(s))
    if (m[0]!.toLowerCase() case final w when w.length > 2 && !_allerwelt.contains(w)) w,
};
