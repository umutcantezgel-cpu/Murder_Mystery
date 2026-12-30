// Die Stammrunde ohne Oberfläche: wohin der Pokal geht, welche Vorhaben gelten und was im Buch steht.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stammrunde/stand.dart';
import 'package:mordakte/stammrunde/vorrat.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import 'stamm_hilfe.dart';

void main() {
  const namen = ['Mia', 'Ben', 'Ole', 'Kim', 'Jo', 'Pia', 'Uli', 'Ida', 'Tom'];
  List<({String name, LookDef look})> leute(Iterable<String> wer) => [for (final n in wer) (name: n, look: const LookDef())];

  void spiel(MetaStore meta, List<String> wer, {List<int> sieger = const [0], String tag = '2026-03-04', int stunde = 20, String spiel = 'alibi', bool? geschafft, bool jeder = false, Map<Glanz, List<int>> glanz = const {}, String? kennung}) =>
      meta.stammrunde.trageEin(tag: tag, stunde: stunde, spiel: spiel, leute: leute(wer), sieger: sieger, geschafft: geschafft, jeder: jeder, glanz: glanz, kennung: kennung);

  test('Der Pokal bleibt bei der Person, die ihn hat und wieder gewinnt, sonst bekommt ihn, wer am längsten wartet', () {
    final meta = MetaStore.memory();
    String halter() => meta.stammrunde.nameVon(meta.stammrunde.lauf.halter!);
    spiel(meta, ['Mia', 'Ben', 'Ole']);
    expect((halter(), meta.stammrunde.lauf.serie, meta.stammrunde.lauf.dinge), ('Mia', 1, 1));
    spiel(meta, ['Ben', 'Mia', 'Ole'], sieger: [0, 1]);
    expect((halter(), meta.stammrunde.lauf.serie, meta.stammrunde.lauf.dinge), ('Mia', 2, 1), reason: 'verteidigt, auch wenn Ben mitgewinnt');
    spiel(meta, ['Ben', 'Mia', 'Ole']);
    spiel(meta, ['Mia', 'Ole', 'Ben'], sieger: [0, 1]);
    expect((halter(), meta.stammrunde.lauf.dinge), ('Ole', 3), reason: 'Ole hatte ihn noch nie');
    spiel(meta, ['Ole', 'Ben'], sieger: const [], geschafft: true, spiel: 'unruh');
    spiel(meta, ['Ole', 'Ben'], sieger: const []);
    expect((halter(), meta.stammrunde.lauf.gaenge.length, meta.stammrunde.runden.length), ('Ole', 4, 6), reason: 'wo niemand gewinnt, wandert nichts');
  });

  test('Wer mitspielt, wird am Namen erkannt, und dasselbe Spiel zählt nur einmal', () {
    final meta = MetaStore.memory();
    spiel(meta, ['Mia', 'Ben'], kennung: 'a-7');
    spiel(meta, ['Mia', 'Ben'], kennung: 'a-7');
    spiel(meta, ['mia ', 'Ben'], kennung: 'a-31');
    final s = meta.stammrunde;
    expect((s.runden.length, s.mitglieder.length, s.lauf.serie), (2, 2, 2));
    s.aendere(s.mitglieder.first.mit(ruht: true));
    expect(meta.stammrunde.aktive.length, 1);
    spiel(meta, ['Mia', 'Mia', 'Ole']);
    expect((meta.stammrunde.aktive.length, meta.stammrunde.runden.last.leute.toSet().length), (4, 3), reason: 'zwei mit demselben Namen sind zwei Leute');
    spiel(meta, ['Ben']);
    expect(meta.stammrunde.runden.length, 3, reason: 'allein ist man keine Runde');
  });

  test('Wer heute da ist, gilt bis zum Schluss oder bis morgen', () {
    final meta = MetaStore.memory();
    meta.stammrunde.merkeHeute('2026-03-04', leute(['Mia', 'Ben']));
    spiel(meta, ['Ben', 'Ole']);
    expect([for (final m in meta.stammrunde.heute('2026-03-04')) m.name], containsAll(['Mia', 'Ben', 'Ole']));
    expect(meta.stammrunde.heute('2026-03-05'), isEmpty);
    meta.stammrunde.schlussFuerHeute();
    expect(meta.stammrunde.heute('2026-03-04'), isEmpty);
    expect((spieltag(DateTime(2026, 3, 5, 3)).day, spieltag(DateTime(2026, 3, 5, 9)).day), (4, 5));
  });

  test('Das Buch wird nicht endlos dick', () {
    final j = <String, Object?>{
      'leute': [for (final n in ['Mia', 'Ben']) {'id': n.toLowerCase(), 'name': n, 'look': const LookDef().toJson()}],
      'runden': [for (var i = 0; i < Stammrundenstand.seiten; i++) {'t': '2026-03-04', 'h': 20, 's': 'alibi', 'l': ['mia', 'ben'], 'w': ['mia']}],
      'gefeiert': Stammrundenstand.seiten,
    };
    late Map<String, Object?> neu;
    Stammrundenstand(j, (x) => neu = x).trageEin(tag: '2026-03-05', stunde: 20, spiel: 'gesucht', leute: leute(['Mia', 'Ben']));
    final s = Stammrundenstand(neu);
    expect((s.runden.length, s.runden.last.spiel, s.gefeiert), (Stammrundenstand.seiten, 'gesucht', Stammrundenstand.seiten - 1));
  });

  /// Eine lange Saison mit allem, was vorkommen kann.
  MetaStore saison() {
    final meta = MetaStore.memory(), w = math.Random(4);
    const arten = ['alibi', 'geruecht', 'augenzeuge', 'bunterabend', 'gesucht', 'maulwurf', 'kabinett', 'unruh', 'hotel', 'krimi', 'fremd'];
    for (var i = 0; i < 70; i++) {
      final tag = DateTime.utc(2026, 1, 4).add(Duration(days: (i ~/ 3) * 4)), wer = ([...namen.take(i < 12 ? 4 : 9)]..shuffle(w)).take(2 + w.nextInt(8)).toList(), art = arten[i % arten.length], zusammen = const {'unruh', 'hotel', 'krimi'}.contains(art);
      spiel(
        meta,
        wer,
        tag: tag.toIso8601String().substring(0, 10),
        stunde: 18 + i % 6,
        spiel: art,
        sieger: zusammen || i % 13 == 0 ? const [] : [if (wer.contains('Mia') && i > 30 && i < 40) wer.indexOf('Mia') else 0, if (i % 7 == 0) 1],
        geschafft: zusammen ? i.isEven : null,
        jeder: i % 4 == 0,
        glanz: {for (final g in Glanz.values) if (w.nextInt(3) == 0) g: [w.nextInt(wer.length)]},
      );
      if (i % 9 == 0) meta.stammrunde.merkeBeifall(meta.stammrunde.runden.length - 1, i ~/ 9 % 4);
    }
    return meta;
  }

  test('Alle Vorhaben lassen sich schaffen, der letzte Stuhl kommt zum Schluss', () {
    final s = saison().stammrunde, geschafft = s.lauf.geschafft;
    expect({for (final v in Vorhaben.values) if (!geschafft.containsKey(v)) v}, isEmpty);
    expect(geschafft[Vorhaben.stuhl], geschafft.values.reduce(math.max));
    expect(s.sterne, Vorhaben.values.length * 2);
    expect(s.lauf.schilder.length, Tuerschild.values.length);
  });

  for (final sprache in ['de', 'en']) {
    test('Im Protokoll fehlt kein Wort ($sprache)', () {
      final v = stammvorrat(sprache), s = saison().stammrunde, buch = Protokollbuch(v, s.lauf, s.nameVon, (r) => r.spiel);
      final saetze = [
        for (final seite in buch.seiten) ...[seite.auftakt, seite.schluss, for (final e in seite.eintraege) ...[...e.saetze, ?e.notiz]],
      ];
      expect([for (final e in buch.seiten) ...e.eintraege].length, s.runden.length);
      for (final x in saetze) {
        expect(RegExp(r'[{}|–—]|  |\d|\s[.,!?]').hasMatch(x), isFalse, reason: x);
        expect(RegExp(r'^[\p{Lu}„“"]', unicode: true).hasMatch(x), isTrue, reason: x);
        expect(RegExp(r'[.!?“"]$').hasMatch(x), isTrue, reason: x);
      }
      final rand = [for (final e in buch.seiten) for (final x in e.eintraege) ?x.notiz].join(' ');
      for (final n in v.notizen) {
        expect(n.text.allMatches(rand).length, 1, reason: 'einmal am Rand: ${n.text}');
      }
      for (final g in Tuerschild.values) {
        expect(v.schild(g).titel, isNotEmpty);
      }
      expect({for (final x in Vorhaben.values) v.vorhaben(x).titel}.length, Vorhaben.values.length);
      expect(v.dinge.length, greaterThanOrEqualTo(20));
      expect(v.dinge.where((d) => d.startsWith('einen ')), isEmpty, reason: 'die Dinge stehen im ersten Fall');
    });
  }

  test('Dieselbe Runde ergibt immer dasselbe Buch', () {
    List<String> buch() {
      final s = saison().stammrunde;
      return [for (final x in Protokollbuch(stammvorrat(), s.lauf, s.nameVon, (r) => r.spiel).seiten) for (final e in x.eintraege) e.saetze.join(' ')];
    }

    expect(buch(), buch());
  });
}
