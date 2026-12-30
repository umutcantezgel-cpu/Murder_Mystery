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

  final zeigen = zuZeigen(stand);
  return (
    stellen: {
      for (final s in stand.stellen)
        if (stand.offen(s) && gemeint(s.titel, _bringt(stand.kapitel, s), () => true)) s.id,
    },
    personen: {
      for (final p in stand.personen.keys)
        if (gemeint(name(p), _sagt(stand, p), () => stand.hatNeues(p) || _sagt(stand, p).any(dafuer.contains)) || zeigen.allen && sollSehen(stand, p) != null) p,
    },
    dinge: {
      for (final d in stand.kapitel.dinge.values)
        if (d.gibt.any((m) => dafuer.contains(m) && !stand.weiss(m)) && !stand.verschlossen(d.id)) d.id,
    },
  );
}

/// „Zeig die Quittungen herum.“ Sagt das Ziel, dass man etwas zeigen soll, dann [was] davon schon im Notizbuch steht, und
/// ob es alle sehen sollen. Das verrät nichts: Wer etwas dazu weiß, zeigt sich erst, wenn man es ihm hinlegt.
({List<Fakt> was, bool allen}) zuZeigen(ErmittlungsStand stand) {
  final text = stand.ziele.where((z) => !stand.erreicht(z)).firstOrNull?.text ?? '', de = sprache.value == 'de';
  final zeig = RegExp(de ? r'\b[Zz]eig\b' : r'(^|[.!?,] |\band )[Ss]how\b(?! you\b)').firstMatch(text);
  if (zeig == null) return (was: const [], allen: false);
  List<Fakt> genannt(String s) => [for (final f in stand.notizbuch) if (_worte(f.titel).any(_worte(s).contains)) f];
  // „Lies die letzte Seite, und zeig das Heft den anderen“: Herumgezeigt wird das Heft. „Zeig ihn ihr“ meint, was davor steht.
  final danach = genannt(text.substring(zeig.end));
  return (
    was: danach.isEmpty ? genannt(text) : danach,
    allen: RegExp(de ? r'\bherum\b|\bden anderen\b|\ballen\b' : r'\baround\b|\bthe others\b|\beveryone\b|\beverybody\b').hasMatch(text),
  );
}

/// Was man dieser Person nach dem Ziel noch zeigen sollte; `null`, wenn sie es kennt.
Fakt? sollSehen(ErmittlungsStand stand, String person) {
  if (stand.gespraechMit(person) == null) return null;
  final offen = [for (final f in zuZeigen(stand).was) if (!stand.gezeigt(person, f.id)) f];
  return offen.where((f) => stand.antwortet(person, f.id)).lastOrNull ?? offen.lastOrNull;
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
