import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte/handgriffe/augen_spiel.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/handgriffe/bild/zauberwand.dart';
import 'package:mordakte/handgriffe/doppellupe_spiel.dart';
import 'package:mordakte/handgriffe/faehrte_spiel.dart';
import 'package:mordakte/handgriffe/krapfen_spiel.dart';
import 'package:mordakte/handgriffe/steckdosen_spiel.dart';
import 'package:mordakte/handgriffe/blinken_spiel.dart';
import 'package:mordakte/handgriffe/gebote_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/klavier_spiel.dart';
import 'package:mordakte/handgriffe/drahtmotive.dart';
import 'package:mordakte/handgriffe/klopfen_spiel.dart';
import 'package:mordakte/handgriffe/lampen_spiel.dart';
import 'package:mordakte/handgriffe/landkarte_spiel.dart';
import 'package:mordakte/handgriffe/locken_spiel.dart';
import 'package:mordakte/handgriffe/magnet_spiel.dart';
import 'package:mordakte/handgriffe/rohrpost_spiel.dart';
import 'package:mordakte/handgriffe/schritte_spiel.dart';
import 'package:mordakte/handgriffe/buecherwand_spiel.dart';
import 'package:mordakte/handgriffe/kantenprobe_spiel.dart';
import 'package:mordakte/handgriffe/kurve_spiel.dart';
import 'package:mordakte/handgriffe/handyfoto_spiel.dart';
import 'package:mordakte/handgriffe/hausordnung_spiel.dart';
import 'package:mordakte/handgriffe/mitschrift_spiel.dart';
import 'package:mordakte/handgriffe/schreibprobe_spiel.dart';
import 'package:mordakte/handgriffe/verteilen_spiel.dart';
import 'package:mordakte/handgriffe/nachtragen_spiel.dart';
import 'package:mordakte/handgriffe/bild/raeume.dart' show raumbilder;
import 'package:mordakte/handgriffe/querschnitt_spiel.dart';
import 'package:mordakte/handgriffe/zeichensprache_spiel.dart';
import 'package:mordakte/handgriffe/hausstrom_spiel.dart';
import 'package:mordakte/handgriffe/kopfhoerer_spiel.dart';
import 'package:mordakte/handgriffe/radiobau_spiel.dart';
import 'package:mordakte/handgriffe/bild/klappkostueme.dart';
import 'package:mordakte/handgriffe/entlasten_spiel.dart';
import 'package:mordakte/handgriffe/klappbuch_spiel.dart';
import 'package:mordakte/handgriffe/bild/planbilder.dart';
import 'package:mordakte/handgriffe/fleckenprobe_spiel.dart';
import 'package:mordakte/handgriffe/gegenton_spiel.dart';
import 'package:mordakte/handgriffe/anschrauben_spiel.dart';
import 'package:mordakte/handgriffe/tischrunde_spiel.dart';
import 'package:mordakte/handgriffe/ausprobieren_spiel.dart';
import 'package:mordakte/handgriffe/doppelsinn_spiel.dart';
import 'package:mordakte/handgriffe/stricken_spiel.dart';
import 'package:mordakte/handgriffe/kerzen_spiel.dart';
import 'package:mordakte/handgriffe/chorlieder.dart';
import 'package:mordakte/handgriffe/bild/fensterbild.dart';
import 'package:mordakte/handgriffe/dirigieren_spiel.dart';
import 'package:mordakte/handgriffe/bild/befundbild.dart';
import 'package:mordakte/handgriffe/herauslocken_spiel.dart';
import 'package:mordakte/handgriffe/schlupfloch_spiel.dart';
import 'package:mordakte/handgriffe/sprechstunde_spiel.dart';
import 'package:mordakte/handgriffe/zauberwand_spiel.dart';
import 'package:mordakte/handgriffe/bild/profile.dart' show risszeichen;
import 'package:mordakte/handgriffe/waescheleine_spiel.dart';
import 'package:mordakte/handgriffe/nachstellen_spiel.dart';
import 'package:mordakte/handgriffe/zustellen_spiel.dart';
import 'package:mordakte/handgriffe/regiebuch_spiel.dart';
import 'package:mordakte/handgriffe/zuzweit_spiel.dart';
import 'package:mordakte/handgriffe/bild/doppelsinn.dart' show Funkmaler;
import 'package:mordakte/handgriffe/pantomime_spiel.dart' as mimik show Geste;
import 'package:mordakte/handgriffe/treppenhaus_spiel.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen;
import 'package:mordakte/handgriffe/papagei_spiel.dart';
import 'package:mordakte/handgriffe/tanz_spiel.dart';
import 'package:mordakte/handgriffe/statuen_spiel.dart';
import 'package:mordakte/handgriffe/zuruf_spiel.dart';
import 'package:mordakte/handgriffe/planrolle_spiel.dart';
import 'package:mordakte/handgriffe/schluesselbund_spiel.dart';
import 'package:mordakte/handgriffe/tastenplan_spiel.dart';
import 'package:mordakte/handgriffe/wochenplan_spiel.dart';
import 'package:mordakte/handgriffe/zwilling_spiel.dart';
import 'package:mordakte/handgriffe/laufweg_spiel.dart';
import 'package:mordakte/handgriffe/kastanien_spiel.dart';
import 'package:mordakte/handgriffe/kleiderstange_spiel.dart';
import 'package:mordakte/handgriffe/tuchprobe_spiel.dart';
import 'package:mordakte/handgriffe/laermstreifen_spiel.dart';
import 'package:mordakte/handgriffe/packen_spiel.dart';
import 'package:mordakte/handgriffe/stofflupe_spiel.dart';
import 'package:mordakte/handgriffe/haelften_spiel.dart';
import 'package:mordakte/handgriffe/kerbzettel_spiel.dart';
import 'package:mordakte/handgriffe/kurbelrechner_spiel.dart';
import 'package:mordakte/handgriffe/scherenmotive.dart';
import 'package:mordakte/handgriffe/sterne_spiel.dart';
import 'package:mordakte/handgriffe/stoppuhr_spiel.dart';
import 'package:mordakte/handgriffe/tischordnung_spiel.dart';
import 'package:mordakte/kabinett/werkstatt.dart';

Werkstatt werkstatt([String sprache = 'de']) => Werkstatt(jsonDecode(File('content/kabinett/vorrat.json').readAsStringSync()) as Json, sprache);

Iterable<String> _texte(Object? x) sync* {
  if (x is String) yield x;
  if (x is List) yield* x.expand(_texte);
  if (x is Map) yield* x.values.expand(_texte);
}

void main() {
  final w = werkstatt(), en = werkstatt('en');

  Iterable<(int, int, Json)> alle(String art, [int saaten = 12]) sync* {
    for (var stufe = 1; stufe <= Werkstatt.stufen; stufe++) {
      for (var saat = 0; saat < saaten; saat++) {
        yield (stufe, saat, w.baue(art, saat, stufe));
      }
    }
  }

  test('Jede Art baut in jeder Stufe, zweimal dasselbe und nie mit einer Lücke im Text', () {
    for (final art in w.frische) {
      final uhr = Stopwatch()..start();
      for (final (stufe, saat, szene) in alle(art)) {
        final name = '$art $stufe $saat';
        expect(HandgriffArt.von(szene['handgriff'])?.name, szene['handgriff'], reason: name);
        expect(jsonEncode(w.baue(art, saat, stufe)), jsonEncode(szene), reason: name);
        final englisch = en.baue(art, saat, stufe);
        for (final t in [..._texte(szene), ..._texte(englisch)]) {
          expect(t, isNot(contains('{')), reason: name);
        }
        expect(englisch['titel'], isNot(szene['titel']), reason: name);
      }
      expect(uhr.elapsedMilliseconds ~/ 180, lessThan(120), reason: '$art baut zu lange, das ruckelt im Browser');
    }
  });

  test('Alles, was in den Laden liegt, ist auch gezeichnet', () {
    for (final f in w.faecher) {
      expect(fundstuecke.keys, contains(f.was), reason: f.art);
    }
    for (final (stufe, saat, szene) in [...alle('nahaufnahme'), ...alle('tresor'), ...alle('magnet')]) {
      for (final d in [...szene.liste('funde'), ...szene.liste('dinge'), ...szene.liste('inhalt')]) {
        expect(fundstuecke.keys, contains(d['was']), reason: '$stufe $saat');
      }
      final orte = [for (final d in [...szene.liste('funde'), ...szene.liste('dinge')]) (d['x'], d['y'])];
      expect(orte.toSet(), hasLength(orte.length));
    }
  });

  test('Stollen, Rohrpost und Schritte haben genau eine Lösung', () {
    for (final (stufe, saat, szene) in alle('lampen')) {
      final s = LampenSpiel(szene);
      expect(s.loesungen(), hasLength(1), reason: 'lampen $stufe $saat');
      expect(s.weg, isNotEmpty);
    }
    for (final (stufe, saat, szene) in alle('rohrpost')) {
      final s = RohrpostSpiel(szene);
      expect(s.loesungen, hasLength(1), reason: 'rohrpost $stufe $saat');
      expect(s.stimmt, isFalse, reason: 'rohrpost $stufe $saat ist schon gelöst');
    }
    for (final (stufe, saat, szene) in alle('schritte')) {
      expect(SchritteSpiel(szene).gleiche(), hasLength(1), reason: 'schritte $stufe $saat');
    }
  });

  test('Jede Wiese geht auf, und die Wege werden von Stufe zu Stufe länger', () {
    final laengen = <int, List<int>>{};
    for (final (stufe, saat, szene) in alle('locken')) {
      final s = LockenSpiel(szene), weg = s.weg();
      expect(weg, isNotNull, reason: '$stufe $saat');
      expect(s.genug, greaterThanOrEqualTo(weg!.length + 2), reason: '$stufe $saat');
      expect({for (final z in s.zeilen) z.length}, hasLength(1));
      (laengen[stufe] ??= []).add(weg.length);
    }
    double schnitt(int stufe) => laengen[stufe]!.reduce((a, b) => a + b) / laengen[stufe]!.length;
    for (var stufe = 2; stufe <= Werkstatt.stufen; stufe++) {
      expect(schnitt(stufe - 1), lessThan(schnitt(stufe)), reason: '$laengen');
    }
  });

  test('Blinken, Angeln, Bieten und Stillhalten lassen sich zu Ende spielen', () {
    for (final (stufe, saat, szene) in [...alle('blinken'), for (var i = 0; i < 20; i++) (5, i, en.baue('blinken', i, 5))]) {
      final s = BlinkenSpiel(szene);
      expect(s.schritte, hasLength(const [2, 2, 4, 4, 6][stufe - 1]), reason: '$saat');
      for (final x in s.schritte) {
        expect(x.wort, matches(RegExp(r'^[A-Z]{2,6}$')));
        expect(x.text, isNotEmpty);
      }
    }
    for (final (stufe, saat, szene) in alle('magnet')) {
      final s = MagnetSpiel(szene);
      expect(s.noetig, const [1, 2, 2, 3, 3][stufe - 1], reason: '$saat');
      expect((szene['auftrag']! as String).length, lessThan(60));
    }
    for (final (stufe, saat, szene) in alle('gebote')) {
      final s = GeboteSpiel(szene);
      expect(s.leute, hasLength(8));
      for (final g in s.gebote) {
        expect(s.ziele, contains(g.wer), reason: '$stufe $saat');
        expect({...g.nebenbei.keys, ...g.schauen}, isNot(contains(g.wer)));
        expect(g.nebenbei.keys.toSet().intersection(g.schauen), isEmpty);
        expect(s.tippe(g.wer), isTrue);
      }
      expect(s.fertig, isTrue);
    }
    for (final (stufe, _, szene) in alle('stille')) {
      expect(szene.liste('momente'), hasLength(2 + stufe));
    }
  });

  test('Am Tisch stimmt mit der Lösung jeder Wunsch, und es gibt keine zweite', () {
    for (final (stufe, saat, szene) in alle('tischordnung', 6)) {
      final s = TischordnungSpiel(szene), loesung = szene['loesung']! as Map<String, int>;
      for (final (i, g) in s.gaeste.indexed) {
        s.sitz[i] = loesung[g];
      }
      expect(s.geloest, isTrue, reason: '$stufe $saat');
      var n = 0;
      void setze(int i) {
        if (i == s.gaeste.length) {
          n++;
          return;
        }
        for (var stuhl = 0; stuhl < s.stuehle; stuhl++) {
          if (s.gastAuf(stuhl) != null) continue;
          s.sitz[i] = stuhl;
          if (s.regeln.every((r) => s.stimmt(r) ?? true)) setze(i + 1);
          s.sitz[i] = null;
        }
      }

      s.sitz.fillRange(0, s.sitz.length, null);
      setze(0);
      expect(n, 1, reason: '$stufe $saat');
    }
  });

  test('Ein zerknüllter Brief fängt mit dem Gruß an, hört mit einer Frage auf und nennt beide beim Namen', () {
    for (final (stufe, saat, szene) in alle('knuell', 12)) {
      final blaetter = (szene['blaetter']! as List).cast<Map<String, Object?>>(), texte = [for (final b in blaetter) b['text']! as String];
      expect(blaetter.length, const [3, 4, 4, 5, 5][stufe - 1]);
      expect(texte.last, endsWith('?'), reason: '$stufe $saat');
      expect({for (final b in blaetter) b['papier']}, hasLength(blaetter.length));
      expect(texte.first.endsWith(','), texte[1][0] == texte[1][0].toLowerCase(), reason: texte.join(' '));
      for (final (i, b) in blaetter.indexed) {
        expect(b.containsKey('frueh'), i > 0);
        expect((b['falsch']! as List).length, stufe < 3 ? 1 : 2);
      }
      expect('$szene', isNot(contains('{A}')));
      expect(texte.first, isNot(contains(szene['unterschrift']! as String)));
    }
  });

  test('In der Kette passt genau eine Reihe, und wer erwähnt wird, wird beim Namen genannt', () {
    for (final (stufe, saat, szene) in alle('kette', 12)) {
      final leute = (szene['leute']! as List).cast<Map<String, Object?>>(), n = leute.length;
      final regeln = [for (final g in leute) ((g['regel']! as List).first as String, (g['regel']! as List).skip(1).cast<int>().toList())];
      expect({for (final g in leute) g['id']}, hasLength(n));
      expect(kettenReihen(n, regeln), 1, reason: '$stufe $saat');
      for (final (i, (_, mit)) in regeln.indexed) {
        for (final k in mit) {
          expect(leute[i]['wunsch'], contains(leute[k]['name']), reason: '$stufe $saat');
        }
      }
    }
    expect(kettenReihen(3, [('vorn', []), ('hinter', [0]), ('neben', [1])]), 1);
    expect(kettenReihen(3, [('nichtvorn', []), ('nichtvorn', []), ('nichtvorn', [])]), 0);
    expect(kettenReihen(3, [('vorn', []), ('neben', [2]), ('neben', [1])]), 2);
  });

  test('Wer die Wahrheit sagt, lässt sich ausrechnen', () {
    // Liest die Sätze noch einmal, ohne die Werkstatt zu fragen.
    for (final (stufe, saat, szene) in alle('auswahl')) {
      final optionen = szene.worte('optionen'), namen = [for (final o in optionen) o.split(':').first], n = namen.length;
      const zahlen = ['null', 'eins', 'zwei', 'drei', 'vier', 'fünf', 'sechs'];
      bool wahr(String satz, List<bool> f) {
        final wer = [for (final m in RegExp(namen.join('|')).allMatches(satz)) f[namen.indexOf(m[0]!)]], luegner = f.where((x) => !x).length;
        if (satz.startsWith('Genau eine Person')) return luegner == 1;
        if (satz.startsWith('Genau')) return luegner == zahlen.indexOf(satz.split(' ')[1]);
        if (satz.startsWith('Von')) return wer[0] != wer[1];
        if (satz.startsWith('Weder')) return !wer[0] && !wer[1];
        if (satz.contains('beide')) return wer[0] && wer[1];
        return satz.contains('lügt') ? !wer[0] : wer[0];
      }

      final passt = [
        for (var z = 0; z < 1 << n; z++)
          if ([for (var i = 0; i < n; i++) z >> i & 1 == 1] case final f)
            if ([for (var i = 0; i < n; i++) wahr(optionen[i].substring(namen[i].length + 2).replaceAll(RegExp('[„“]'), ''), f) == f[i]].every((x) => x)) f,
      ];
      expect(passt, hasLength(1), reason: '$stufe $saat\n${optionen.join('\n')}');
      expect([for (var i = 0; i < n; i++) if (passt.single[i]) i], szene['loesung'], reason: '$stufe $saat');
    }
  });

  test('Klopfen, Sterne, Melodien und Zettel sind spielbar', () {
    for (final (_, _, szene) in alle('klopfen')) {
      for (final s in KlopfenSpiel(szene).schritte) {
        expect(s.worte.isEmpty || s.worte.where((x) => x.gut).length == 1, isTrue);
        for (final b in [...s.hoer.split(''), for (final x in s.worte) ...x.wort.split('')]) {
          expect(KlopfenSpiel.zeichen(b), isNotNull);
        }
      }
    }
    for (final (_, _, szene) in alle('sterne')) {
      for (final s in SterneSpiel(szene).schritte) {
        expect(s.pol || s.richtung.isNotEmpty || SterneSpiel.bilder.containsKey(s.bild), isTrue);
      }
    }
    for (final (stufe, _, szene) in alle('klavier')) {
      final s = KlavierSpiel(szene);
      expect(s.melodie, hasLength(const [5, 7, 8, 10, 12][stufe - 1]));
      expect(s.melodie.every((t) => t.midi >= 57 && t.midi <= 96), isTrue, reason: '${szene['melodie']}');
    }
    for (final (_, _, szene) in alle('doppellupe')) {
      final s = DoppellupeSpiel(szene);
      for (var i = 0; i < 40 && !s.geschafft; i++) {
        if (s.tipp() case ((final seite, final n), _)) s.lege(seite, n);
      }
      expect(s.geschafft, isTrue, reason: '${szene['blaetter']} ${szene['paare']}');
    }
    for (final (_, _, szene) in alle('augen')) {
      final s = AugenSpiel(szene);
      expect({for (final d in s.dinge) d.platz}, hasLength(s.dinge.length));
      expect(s.dinge.every((d) => fundstuecke.containsKey(d.was) && d.platz < szene.zahl('felder')), isTrue);
      expect(s.gesucht, isNotEmpty);
    }
    for (final (_, _, szene) in alle('steckdosen')) {
      final s = SteckdosenSpiel(szene), frei = [for (var i = 0; i < s.geraete.length; i++) if (!s.geraete[i].fest) i], fest = s.last;
      final zuviel = [for (final a in frei) for (final b in frei) if (a < b && fest + s.geraete[a].watt + s.geraete[b].watt > s.grenze) {a, b}];
      expect(zuviel, [s.loesung], reason: '${szene['grenze']} ${szene['geraete']}');
      expect(s.geraete.every((g) => g.watt > 0 && (g.fest || g.text.isNotEmpty) && fest + (g.fest ? 0 : g.watt) <= s.grenze), isTrue, reason: '${szene['geraete']}');
    }
    for (final (_, _, szene) in alle('krapfen')) {
      final s = KrapfenSpiel(szene), n = s.reihe.length, saetze = szene.text('anfang').split(RegExp(r'(?<=[.:“]) (?=[A-Z])')).map((x) => x.toLowerCase());
      int wo(String satz) => s.reihe.indexWhere((k) => satz.contains(const {'zucker': 'mit zucker', 'glasur': 'der weiße', 'schoko': 'mit schokolade', 'streusel': 'der bunte', 'ohne': 'ohne alles', 'kirsche': 'der kirsche', 'kokos': 'mit kokos'}[k.id]!));
      bool passt(int i) => saetze.every((x) {
        final j = wo(x), rand = i == 0 || i == n - 1;
        if (x.startsWith('er liegt am rand')) return rand;
        if (x.startsWith('er liegt nicht am rand')) return !rand;
        if (j < 0) return true;
        if (x.startsWith('neben ihm')) return (i - j).abs() == 1;
        if (x.contains('nicht neben ihm')) return i != j && (i - j).abs() != 1;
        if (x.endsWith('ist es nicht.')) return i != j;
        if (x.contains('weiter links als')) return i < j;
        if (x.contains('weiter rechts als')) return i > j;
        return true;
      });
      expect([for (var i = 0; i < n; i++) if (passt(i)) i], [s.senf], reason: '${szene['anfang']} ${[for (final k in s.reihe) k.id]}');
      expect([for (final (i, k) in s.reihe.indexed) k.text.isEmpty == (i == s.senf)], everyElement(isTrue));
    }
    for (final (_, _, szene) in alle('faehrte')) {
      final s = FaehrteSpiel(szene), mit = [for (final x in s.spuren) if (x.luecke) x];
      expect(mit.length, 1);
      expect((mit.single.drucke.last.ort - FaehrteSpiel.tueren[s.wo]!).distance, lessThan(7), reason: '${szene['spuren']}');
      expect((mit.single.drucke.first.ort - FaehrteSpiel.tueren[s.wo]!).distance, greaterThan(12), reason: 'Vorn und hinten sind verschiedene Türen.');
      for (final x in s.spuren) {
        expect(x.drucke.every((a) => FaehrteSpiel.hof.contains(a.ort)), isTrue, reason: '${x.id} ${szene['spuren']}');
      }
    }
    for (final (_, _, szene) in alle('landkarte')) {
      final s = LandkarteSpiel(szene);
      expect([for (final z in s.zeichen) if (z.fehlt) z.id].length, 1);
      for (final z in s.zeichen) {
        for (final o in [...z.orte, if (z.weg.isNotEmpty) ...[z.weg.first, z.weg.last]]) {
          expect(o.dx > 3 && o.dx < 61 && o.dy > 17 && o.dy < 55, isTrue, reason: '${z.id} $o');
          // An jedem Ort ist eindeutig, was dort eingezeichnet ist.
          for (final x in s.zeichen) {
            if (x != z && !x.fehlt) expect(x.abstand(o), greaterThan(4), reason: '${z.id} und ${x.id}: ${szene['zeichen']}');
          }
        }
        if (z.weg.isNotEmpty) expect(z.lang, greaterThan(40));
      }
    }
    expect({for (final (_, _, szene) in alle('scherenschnitt')) szene['motiv']}, {...Scherenmotiv.alle.keys}..remove('hedda'));
    for (final (stufe, _, szene) in alle('buecherwand')) {
      final s = WandSpiel(szene);
      expect(s.ziele.length, const [1, 2, 2, 3, 3][stufe - 1]);
      expect((szene['fragen']! as List).length, s.ziele.length);
      expect(s.baende.where((b) => b.titel.isNotEmpty).length, 6 * const [3, 4, 5, 5, 6][stufe - 1]);
      expect({for (final z in s.ziele) z.feld}.length, s.ziele.length);
    }
    for (final (stufe, saat, szene) in alle('laufweg')) {
      final s = LaufwegSpiel(szene), grund = '$stufe $saat';
      expect(s.tueren, hasLength(const [2, 3, 3, 4, 5][stufe - 1]), reason: grund);
      expect([for (final x in s.tueren) for (final y in s.tueren) if (s.suche(x, y) != null) (x.nr, y.nr)], hasLength(1), reason: 'Es klingt nur von einer Tür zu einer anderen so. $grund');
      final (a, _, hin, heim) = s.loesung!;
      s.beginne(a);
      for (final f in [...hin.skip(1), ...heim.skip(1)]) {
        expect(s.geh(f), isNotNull, reason: grund);
      }
      expect(s.geschafft && s.fehler == 0, isTrue, reason: grund);
      final t = LaufwegSpiel(szene);
      for (var i = 0; i < 3; i++) {
        t.tipp();
      }
      for (var i = 0; i < 900 && !t.fertig; i++) {
        t.schritt(0.05, (_) {});
      }
      expect(t.fertig, isTrue, reason: 'Nach drei Tipps geht der Schuh von selbst. $grund');
    }
    for (final (stufe, saat, szene) in alle('waescheleine')) {
      final s = LeinenSpiel(szene), grund = '$stufe $saat', n = const [4, 6, 4, 6, 8][stufe - 1];
      expect((s.leute.length, s.bilder.length, s.umdrehen), (n, n, stufe > 2), reason: grund);
      expect({for (final b in s.bilder) b.wer}, {for (final p in s.leute) p.id}, reason: grund);
      // Von der Seite sieht jeder anders aus, und was hinten steht, steht nur einmal da.
      expect({for (final p in (szene['leute']! as List).cast<Map<String, Object?>>()) risszeichen(LookDef.fromJson((p['aussehen']! as Map).cast<String, dynamic>()))}.length, n, reason: grund);
      if (s.umdrehen) expect({for (final b in s.bilder) b.text}.length, n, reason: grund);
      for (final b in s.bilder) {
        s.wende(b, (_) {});
      }
      for (var i = 0; i < 90 && s.phase != Leinenphase.haengen; i++) {
        s.schritt(0.1, (_) {});
      }
      for (final b in s.bilder) {
        s.haenge(b, s.gast(b), (_) {});
      }
      expect((s.geschafft, s.ergebnis.guete), (true, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('zauberwand')) {
      final s = ZauberSpiel(szene), grund = '$stufe $saat';
      expect(s.zeilen.length, const [2, 3, 3, 4, 5][stufe - 1], reason: grund);
      expect(s.zeichen.length, inInclusiveRange(4, 20), reason: grund);
      expect({for (final x in s.zeichen) x.id}.length, s.zeichen.length, reason: grund);
      expect(s.zeichen.every((x) => Zauberbild.glyphen.containsKey(x.bild)), isTrue, reason: grund);
      expect(s.regeln.every((x) => Zauberbild.kennt(x.wird)), isTrue, reason: grund);
      for (var i = 0; i < 60 && !s.fertig; i++) {
        final (_, von, nach) = s.naechstes!;
        von == null ? s.tippe(nach, (_) {}) : s.ziehe(von, nach, (_) {});
      }
      expect((s.fertig, s.ergebnis.guete), (true, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('schlupfloch')) {
      final s = SchlupfSpiel(szene), grund = '$stufe $saat';
      expect(s.sachen.length, const [3, 3, 4, 5, 6][stufe - 1], reason: grund);
      expect(s.seiten.length, inInclusiveRange(3, 6), reason: grund);
      expect(s.seiten.every((x) => x.saetze.length >= 2 && x.saetze.length <= 3), isTrue, reason: grund);
      for (final x in s.sachen) {
        expect(fundstuecke.containsKey(x.bild), isTrue, reason: grund);
        expect([for (final y in s.seiten) for (final z in y.saetze) if (z.fuer == x.id) z.loch.isNotEmpty], [true], reason: grund);
        expect([for (final y in s.seiten) for (final z in y.saetze) if (z.gegen == x.id) z], hasLength(1), reason: grund);
      }
      for (var i = 0; i < 200 && !s.fertig; i++) {
        final w = s.wo(s.sache.id)!;
        s
          ..blaettere(w.$1, (_) {})
          ..wirf(w.$2, (_) {})
          ..schritt(4, (_) {});
      }
      expect((s.fertig, s.ergebnis.guete), (true, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('sprechstunde')) {
      final s = SprechSpiel(szene), grund = '$stufe $saat';
      expect(s.gaeste.length, const [3, 4, 5, 4, 6][stufe - 1], reason: grund);
      expect({for (final g in s.gaeste) g.name}, hasLength(s.gaeste.length), reason: grund);
      // Niemand gleicht einem anderen, sonst passte eine Karte zweimal.
      String fehlt(Sprechgast g) => ([for (final b in g.befunde) if (b.art != 'ok' && b.art != 'rund') '${b.ort.name}${b.art}']..sort()).join(' ');
      expect({for (final g in s.gaeste) fehlt(g)}, hasLength(s.gaeste.length), reason: grund);
      for (final g in s.gaeste) {
        expect(g.befunde, hasLength(3), reason: grund);
        expect({for (final b in g.befunde) b.ort}, hasLength(3), reason: grund);
        expect(g.befunde.every((b) => befundarten[b.ort]!.contains(b.art) && b.text.isNotEmpty), isTrue, reason: grund);
      }
      for (var i = 0; i < 400 && !s.fertig; i++) {
        s
          ..setze(s.gaeste.indexWhere((g) => g.wer == s.karten[s.karte].wem), (_) {})
          ..hefte((_) {})
          ..schritt(0.5, (_) {});
      }
      expect((s.fertig, s.ergebnis.guete), (true, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('herauslocken')) {
      final s = HerauslockSpiel(szene), grund = '$stufe $saat';
      expect(s.mittel.length, inInclusiveRange(s.tueren.length, 6), reason: grund);
      expect({for (final t in s.tueren) t.name}, hasLength(s.tueren.length), reason: grund);
      for (final (j, t) in s.tueren.indexed) {
        expect(s.fuer(j), greaterThanOrEqualTo(0), reason: grund);
        expect(fensterbilder, contains(t.tut), reason: grund);
        expect([t.lausch, t.kommt, t.nein].every((x) => x.isNotEmpty), isTrue, reason: grund);
      }
      expect(s.mittel.where((m) => m.art == Lockart.duft).every((m) => fundstuecke.containsKey(m.was)), isTrue, reason: grund);
      for (var i = 0; i < 20000 && !s.fertig; i++) {
        final j = s.tueren.indexWhere((t) => !t.offen);
        if (s.lage == Locklage.strasse) {
          s
            ..nimm(s.fuer(j), (_) {})
            ..geh(j, (_) {});
        }
        if (s.lage == Locklage.davor) {
          s.halte((_) {});
          if (s.lage == Locklage.davor && s.zahl < s.nimmt!.zahl) s.tippe((_) {});
          if (s.lage == Locklage.davor) s.wedle(3, (_) {});
        }
        s.schritt(0.05, (_) {});
      }
      expect((s.fertig, s.ergebnis.guete, s.zuSpaet), (true, 3, false), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('dirigieren')) {
      final s = DirigierSpiel(szene), grund = '$stufe $saat', da = {for (final b in s.blaetter) b.lied};
      expect(chorlieder.keys, containsAll(da), reason: grund);
      expect(da, hasLength(s.blaetter.length), reason: grund);
      expect(da, containsAll({for (final f in s.fragen) f.lied}), reason: grund);
      expect(s.fragen.every((f) => f.text.isNotEmpty && f.gut.isNotEmpty), isTrue, reason: grund);
      for (var i = 0; i < 20000 && !s.fertig; i++) {
        if (s.lage == Chorlage.waehlen) s.waehle(s.richtiges, (_) {});
        if (s.lage == Chorlage.dirigieren && !s.leuchtet && s.seitSchlag > 0.5) s.schlage((_) {});
        s.schritt(0.05, (_) {});
      }
      expect((s.fertig, s.ergebnis.guete), (true, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('nachstellen')) {
      final s = NachstellSpiel(szene), grund = '$stufe $saat';
      expect(s.leute.where((g) => g.art.geht), hasLength(1), reason: grund);
      expect({for (final g in s.leute) g.art}, hasLength(s.leute.length), reason: grund);
      expect({for (final g in s.leute) g.name}, hasLength(s.leute.length), reason: grund);
      for (final g in s.leute) {
        expect([g.sagt, g.grund, g.ende, if (!g.art.dauert) g.leise, if (g.art.weckt < 1 && !g.art.dauert) g.laut].every((x) => x.isNotEmpty && !x.contains('{')), isTrue, reason: '$grund ${g.art}');
      }
      for (var i = 0; i < 8000 && !s.fertig; i++) {
        final a = s.dran.art;
        if (s.lage == Nachstellage.bereit) s.halte((_) {});
        if (s.lage == Nachstellage.haelt && !a.dauert && s.kraft >= (a.geht ? (a.wirft + (a.weckt < 1 ? a.weckt : 1)) / 2 : (s.dran.sahLeise || !a.leise ? 0.9 : 0.2))) s.lasse((_) {});
        s.schritt(0.05, (_) {});
      }
      expect((s.fertig, s.ergebnis.guete, s.leute.where((g) => g.wahr).length), (true, 3, 1), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('zustellen')) {
      final s = ZustellSpiel(szene), grund = '$stufe $saat';
      expect(s.tueren.length, 2 + stufe, reason: grund);
      expect({for (final t in s.tueren) t.was}, hasLength(s.tueren.length), reason: grund);
      expect({for (final t in s.tueren) t.name}, hasLength(s.tueren.length), reason: grund);
      expect({for (final x in s.stempel) x.was}, hasLength(s.stempel.length), reason: grund);
      expect({for (final x in s.stempel) x.was}.containsAll({for (final t in s.tueren) t.was}), isTrue, reason: grund);
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        s.klingle((_) {});
        if (s.lage == Zustelllage.tuer && s.tuer.geklingelt) s.stemple(s.passend, (_) {});
        if (s.lage == Zustelllage.frage) s.waehle(s.tueren.indexWhere((t) => t.was == s.gefragt), (_) {});
        s.schritt(0.05, (_) {});
      }
      expect((s.fertig, s.irrtum, s.ergebnis.guete), (true, 0, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('kerzen')) {
      final s = KerzenSpiel(szene), grund = '$stufe $saat';
      expect(s.kerzen.length, const [2, 3, 4, 4, 5][stufe - 1], reason: grund);
      expect({for (final k in s.kerzen) k.zeit}, hasLength(s.kerzen.length), reason: grund);
      expect(s.kerzen.every((k) => k.brennt >= s.kerbe / 3 && k.brennt <= s.kerbe * 5), isTrue, reason: grund);
      for (var i = 0; i < 2000 && !s.fertig; i++) {
        if (s.lage == Kerzenlage.dreht && !s.geschafft) {
          s
            ..drehe(s.naechste!.brennt - s.zurueck, (_, _) {})
            ..loesche(s.naechste!.nr, (_, _) {});
        }
        s.schritt(0.05, (_, _) {});
      }
      expect((s.fertig, s.irrtum, s.ergebnis.guete), (true, 0, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('stricken')) {
      final s = StrickenSpiel(szene), grund = '$stufe $saat';
      expect((s.stuecke.length, s.garne.length), (const [3, 4, 4, 5, 6][stufe - 1], const [2, 2, 3, 3, 3][stufe - 1]), reason: grund);
      expect({for (final x in s.stuecke) '${x.garn} ${x.art}'}, hasLength(s.stuecke.length), reason: grund);
      expect({for (final x in s.stuecke) x.stunde}, hasLength(s.stuecke.length), reason: grund);
      expect(s.stuecke.take(s.stuecke.length - 1).any((x) => x.art == Machart.halb), isFalse, reason: grund);
      for (var i = 0; i < 6000 && !s.fertig; i++) {
        final n = s.probe?.maschen.length ?? 0, a = s.geschafft ? null : s.jetzt.art;
        s.zug = a == Machart.locker ? 0.1 : 0.7;
        if (s.lage == Stricklage.still && a != null) s.greif(s.jetzt.garn, (_, _) {});
        if (s.lage == Stricklage.strickt && a == Machart.gefallen && n == 12) {
          s
            ..los((_, _) {})
            ..greif(null, (_, _) {});
        }
        if (s.lage == Stricklage.strickt && n >= (a == Machart.halb ? 5 : (a == Machart.gleich ? 999 : 24))) s.los((_, _) {});
        s.schritt(0.05, (_, _) {});
      }
      expect((s.fertig, s.irrtum, s.ergebnis.guete), (true, 0, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('doppelsinn')) {
      final s = DoppelsinnSpiel(szene), grund = '$stufe $saat';
      expect((s.botschaften.length, s.saetze.length), (const [2, 3, 4, 4, 5][stufe - 1], const [3, 5, 6, 8, 8][stufe - 1]), reason: grund);
      expect({for (final b in s.botschaften) b.id}, hasLength(s.botschaften.length), reason: grund);
      expect(s.saetze.every((x) => [x.freund, x.fremd].every((b) => Funkmaler.imKopf.contains(b) || fundstuecke.containsKey(b))), isTrue, reason: grund);
      for (var i = 0; i < 2000 && !s.fertig; i++) {
        if (s.lage == Funklage.still && !s.geschafft) {
          final passend = [for (final x in s.saetze) if (s.passt(x.nr)) x.nr];
          expect(passend, hasLength(1), reason: grund);
          s.sende(passend.single, (_, _) {});
        }
        s.schritt(0.05, (_, _) {});
      }
      expect((s.fertig, s.irrtum, s.ergebnis.guete), (true, 0, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('zuzweit')) {
      final s = ZuzweitSpiel(szene), grund = '$stufe $saat';
      expect(s.gaeste, hasLength(2 * stufe + 2), reason: grund);
      expect({for (final g in s.gaeste) g.name}, hasLength(s.gaeste.length), reason: grund);
      expect(s.gaeste.every((g) => g.partner >= 0 && g.gut.isNotEmpty && g.aussehen != null && g.platz ^ 1 != s.gaeste[g.partner].platz), isTrue, reason: grund);
      for (final j in (szene['gaeste']! as List).cast<Map<String, Object?>>()) {
        expect(mimik.Geste.values.asNameMap().keys, contains(j['geste']), reason: grund);
      }
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        if (s.lage == Festlage.frei && !s.geschafft) {
          final g = s.gaeste.firstWhere((g) => !g.zuZweit);
          expect(s.fuehre(g.nr, g.partner, (_, {required gast, required mit}) {}), isTrue, reason: grund);
        }
        s.schritt(0.05, (_, {required gast, required mit}) {});
      }
      expect((s.fertig, s.irrtum, s.ergebnis.guete), (true, 0, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('ausprobieren')) {
      final s = AusprobierenSpiel(szene), grund = '$stufe $saat';
      expect((s.faelle.length, s.dinge.length), (const [3, 4, 5, 5, 6][stufe - 1], const [4, 5, 6, 7, 8][stufe - 1]), reason: grund);
      expect({for (final f in s.faelle) f.art}, hasLength(s.faelle.length), reason: grund);
      expect({for (final d in s.dinge) d.id}, hasLength(s.dinge.length), reason: grund);
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        if (s.lage == Probelage.sucht && !s.geschafft) expect(s.nimm(s.dinge.indexWhere((d) => d.id == s.jetzt.art.ding), (_, {ding}) {}), isTrue, reason: grund);
        s
          ..halte(true)
          ..zieh(1)
          ..schritt(0.05, (_, {ding}) {});
      }
      expect((s.fertig, s.irrtum, s.ergebnis.guete), (true, 0, 3), reason: grund);
      expect(s.dinge.where((d) => d.benannt), hasLength(s.faelle.length), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('treppenhaus')) {
      final s = TreppenhausSpiel(szene), grund = '$stufe $saat';
      expect((s.tueren.length, s.dinge.length), (const [4, 4, 5, 6, 6][stufe - 1], const [3, 4, 5, 5, 6][stufe - 1]), reason: grund);
      expect({for (final d in s.dinge) d.wem}, hasLength(s.dinge.length), reason: grund);
      expect({for (final t in s.tueren) t.name}, hasLength(s.tueren.length), reason: grund);
      for (final t in s.tueren) {
        expect(t.klang.isNotEmpty || t.drin != 'mantel', isTrue, reason: '$grund: etwas verrät jede Tür');
        expect(t.klang.every((k) => k == '_' || int.tryParse(k) != null || geraeuschNamen.containsKey(k)), isTrue, reason: '$grund ${t.klang}');
        expect(fundstuecke.keys, contains(t.drin), reason: grund);
      }
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        final d = s.dinge.where((d) => d.haengt == null).firstOrNull;
        if (d != null) s.bring(d.nr, s.zuHause(d).nr, (_, {required tuer}) {});
        s.schritt(0.05, (_, {required tuer}) {});
      }
      expect((s.fertig, s.irrtum, s.ergebnis.guete), (true, 0, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('regiebuch')) {
      final s = RegiebuchSpiel(szene), grund = '$stufe $saat', arten = stufe > 2 ? 5 : 2 + stufe;
      expect((s.zeichen.length, {for (final z in s.zeichen) z.tat}.length, {for (final z in s.zeichen) z.form}.length), (arten, arten, arten), reason: grund);
      expect({for (final z in s.zeilen) z.zeichen}, hasLength(arten), reason: grund);
      expect(s.zeilen.length, greaterThan(arten), reason: grund);
      expect(s.zeilen.every((z) => z.text.isNotEmpty), isTrue, reason: grund);
      for (var i = 0; i < 9000 && !s.fertig; i++) {
        s.eile();
        if (s.wartet) s.tu(s.dran.tat, (_, {tat}) {});
        s.schritt(0.05, (_, {tat}) {});
      }
      expect((s.fertig, s.irrtum, s.ergebnis.guete), (true, 0, 3), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('tischrunde')) {
      final s = TischrundeSpiel(szene), grund = '$stufe $saat';
      expect((s.blaetter.length, s.saetze, s.stapel.length), (3 + stufe, 3 + stufe, 2 + stufe), reason: grund);
      expect({for (final b in s.blaetter) b.oben}, hasLength(3 + stufe), reason: grund);
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        if (i % 10 == 0) s.tipp(1, (_, {blatt}) {});
        s.schritt(0.05, (_, {blatt}) {});
      }
      expect((s.fertig, s.irrtum, s.ganz), (true, 0, 3 + stufe), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('anschrauben')) {
      final s = SchraubSpiel(szene), grund = '$stufe $saat';
      expect((s.orte.length, s.schilder.length, s.noetig.length), const [(3, 3, 3), (4, 4, 4), (5, 5, 5), (6, 5, 5), (6, 6, 5)][stufe - 1], reason: grund);
      expect({for (final v in s.noetig) v.ort}, hasLength(s.noetig.length), reason: grund);
      expect(s.orte.where((o) => o.spur == 'neu'), hasLength(stufe > 3 ? 1 : 0), reason: grund);
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        if (i % 10 == 0) s.tipp((_, {ort, schild, schraube}) {});
        s.schritt(0.05, (_, {ort, schild, schraube}) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('papagei')) {
      final s = PapageiSpiel(szene), grund = '$stufe $saat';
      expect(s.stimmen.length, const [3, 4, 5, 6, 6][stufe - 1], reason: grund);
      expect({for (final v in s.stimmen) v.ding}, hasLength(s.stimmen.length), reason: grund);
      expect(s.plaetze, lessThanOrEqualTo(15), reason: '$grund: so viele Federn passen nicht auf die Theke');
      for (final r in s.runden) {
        expect({for (final v in r.stimmen) v % 5}, hasLength(r.stimmen.length), reason: '$grund: zwei Stimmen mit demselben Muster');
        expect(r.stimmen.every((v) => v >= 0 && s.stimmen[v].worte.length >= 2), true, reason: grund);
      }
      for (var i = 0; i < 6000 && !s.fertig; i++) {
        if (i % 30 == 0) s.tipp((_, {feder, stimme, ding}) {});
        s.schritt(0.05, (_, {feder, stimme, ding}) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('fleckenprobe')) {
      final s = FleckenSpiel(szene), grund = '$stufe $saat';
      expect((s.flecken.length, s.zeug.length), const [(2, 2), (2, 3), (3, 4), (3, 5), (3, 6)][stufe - 1], reason: grund);
      expect({for (final z in s.zeug) z.id}, hasLength(s.zeug.length), reason: grund);
      expect({for (final f in s.flecken) f.grund}, hasLength(s.flecken.length), reason: grund);
      final teile = [for (final f in s.flecken) ...f.teile];
      expect({for (final t in teile) (t.zeug, t.art)}, hasLength(teile.length), reason: '$grund: zweimal derselbe Fleck');
      expect((teile.every((t) => t.zeug >= 0), s.flecken.where((f) => f.teile.length > 1).length <= math.max(0, stufe - 3)), (true, true), reason: grund);
      for (var i = 0; i < 3000 && !s.fertig; i++) {
        if (i % 60 == 0) s.tipp();
        s.schritt(0.05, (_, {fund, zeug}) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('tanz')) {
      final s = TanzSpiel(szene), grund = '$stufe $saat';
      expect((s.figuren.length, s.sekunden < 0.75), (const [2, 2, 3, 3, 4][stufe - 1], true), reason: grund);
      expect({for (final f in s.figuren) f.bahn}, hasLength(s.figuren.length), reason: grund);
      expect(s.figuren.any((f) => f.schritte.contains(Tanzschritt.huepfer)), stufe > 1, reason: grund);
      expect(s.figuren.last.schritte.last, Tanzschritt.verbeugung, reason: grund);
      for (final f in s.figuren) {
        final fuesse = [for (final x in f.schritte) if (x.geht) x];
        expect((f.schritte.length % 3, [for (var i = 1; i < fuesse.length; i++) if (fuesse[i] == fuesse[i - 1]) i].length), (0, 0), reason: '$grund ${f.id}');
      }
      for (var i = 0; i < 20000 && !s.fertig; i++) {
        if (s.ziel case final z? when s.uhr >= z) s.tritt();
        s.schritt(0.02);
      }
      expect((s.fertig, s.fehler), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('statuen')) {
      final s = StatuenSpiel(szene), grund = '$stufe $saat';
      expect((s.statuen.length, s.karten.length), const [(5, 2), (6, 3), (7, 3), (8, 4), (8, 5)][stufe - 1], reason: grund);
      expect({for (final i in s.karten) s.statuen[i].art}, hasLength(s.karten.length), reason: grund);
      expect({for (final x in s.statuen) x.name}, hasLength(s.statuen.length), reason: grund);
      final wer = <int>{};
      for (var i = 0; i < 2000; i++) {
        wer.addAll([for (final (w, i) in s.schritt(0.02, (_) => 2)) if (w == Statuenereignis.regung) i]);
      }
      expect(wer, s.karten.toSet(), reason: grund);
      for (final (k, i) in s.karten.indexed) {
        s
          ..waehleFigur(i)
          ..waehleKarte(k);
      }
      expect((s.geschafft, s.fehler), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('zuruf')) {
      final s = ZurufSpiel(szene), grund = '$stufe $saat';
      expect((s.rufe.length, s.rufe.first.worte.length), (const [2, 3, 3, 4, 5][stufe - 1], const [2, 3, 3, 4, 4][stufe - 1]), reason: grund);
      for (final x in s.rufe) {
        expect([for (final w in x.worte) if (w.verliert == 0) w.richtig], [true], reason: '$grund ${x.frage}');
        expect(x.worte.every((w) => w.text == w.text.toUpperCase() && w.echo.isEmpty == w.richtig), isTrue, reason: '$grund ${x.frage}');
      }
      for (var i = 0; i < 20000 && !s.fertig; i++) {
        s
          ..waehle(s.ruf.worte.indexWhere((w) => w.richtig))
          ..schritt(0.02);
        if (s.phase == Zurufphase.waehlen) s.atme();
        if (s.luft >= 1 && !s.stuermt) s.rufeHinueber();
        if (s.phase == Zurufphase.echo) s.weiter();
      }
      expect((s.fertig, s.fehler), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('gegenton')) {
      final s = GegentonSpiel(szene), grund = '$stufe $saat';
      expect((s.echte.length, s.vomBand.length), const [(2, 2), (2, 3), (3, 3), (3, 4), (4, 4)][stufe - 1], reason: grund);
      expect({for (final x in s.toene) x.id}, hasLength(s.toene.length), reason: grund);
      expect({for (final x in s.echte) x.kurz}, hasLength(s.echte.length), reason: '$grund: zweimal dasselbe echt');
      expect(s.echte.where((e) => s.vomBand.any((b) => b.kurz == e.kurz)).length, stufe > 3 ? 1 : 0, reason: grund);
      expect(s.echte.where((e) => s.vomBand.any((b) => b.id != 'grund' && b.um < e.um && b.um + b.lang > e.um + e.lang)).length, stufe > 2 ? 1 : 0, reason: '$grund: versteckt');
      for (final x in s.toene) {
        expect((tonhuellen.containsKey(x.form), x.um >= 0, x.um + x.lang <= 100, x.lang > 4, x.kurz.length < 14), (true, true, true, true, true), reason: '$grund ${x.id}');
      }
      final e = s.echte.toList()..sort((a, b) => a.um.compareTo(b.um));
      for (var i = 1; i < e.length; i++) {
        expect(e[i].um - e[i - 1].um - e[i - 1].lang, greaterThan(1.5), reason: '$grund: zwei echte kleben aneinander');
      }
      expect((s.laut - s.lautZiel).abs() > 0.3, stufe > 1, reason: grund);
      expect((s.laut >= GegentonSpiel.leise, s.laut <= GegentonSpiel.voll, s.magnet >= 1), (true, true, true), reason: grund);
      for (var i = 0; i < 2000 && !s.fertig; i++) {
        if (i % 60 == 0) s.tipp();
        s.schritt(0.05, (_, {ton}) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('planrolle')) {
      final s = PlanrolleSpiel(szene), grund = '$stufe $saat';
      expect((s.plaene.length, s.rohre.length), const [(3, 3), (4, 4), (4, 5), (5, 7), (6, 8)][stufe - 1], reason: grund);
      expect({for (final r in s.rohre) r.id}, hasLength(s.rohre.length), reason: grund);
      expect({for (final r in s.rohre) r.name}, hasLength(s.rohre.length), reason: grund);
      for (final p in s.plaene) {
        expect((planbilder.containsKey(p.bild), planBlau(p.bild), p.text.isEmpty), (true, true, stufe == 5), reason: '$grund ${p.id}');
      }
      expect({for (final g in s.gewichte) g.was}, hasLength(2), reason: grund);
      expect(s.gewichte.every((g) => fundstuecke.containsKey(g.was)), isTrue, reason: grund);
      for (var i = 0; i < 6000 && !s.fertig; i++) {
        if (i % 60 == 0) s.tipp();
        s.schritt(0.05, (_, {plan, rohr, zahl = 0}) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('klappbuch')) {
      final s = KlappbuchSpiel(szene), grund = '$stufe $saat';
      expect(s.figuren, hasLength(const [3, 4, 4, 5, 6][stufe - 1]), reason: grund);
      expect({for (final f in s.figuren) f.id}, hasLength(s.figuren.length), reason: grund);
      for (final f in s.figuren) {
        expect((klappkleider.containsKey(f.kleid), klappbeine.containsKey(f.beine), f.look != null), (true, true, true), reason: '$grund ${f.id}');
        expect(f.texte.every((t) => t.$1.isNotEmpty && t.$2.isNotEmpty && t.$2.length <= 48), isTrue, reason: '$grund ${f.texte}');
      }
      expect(s.offen.toSet(), hasLength(3), reason: '$grund: am Anfang passt nichts');
      for (var i = 0; i < 6000 && !s.fertig; i++) {
        if (i % 60 == 0) s.tipp();
        s.schritt(0.05, (_, {figur}) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('entlasten')) {
      final s = EntlastenSpiel(szene), grund = '$stufe $saat';
      expect(s.lasten, hasLength(const [2, 3, 4, 5, 5][stufe - 1]), reason: grund);
      expect(s.gegen.where((g) => g.nett), hasLength(const [0, 1, 1, 2, 3][stufe - 1]), reason: grund);
      expect((s.name.isNotEmpty, s.rest.length), (true, 2), reason: grund);
      expect({for (final x in s.lasten) x.was, for (final g in s.gegen) g.was}, hasLength(s.lasten.length + s.gegen.length), reason: '$grund: jedes Bild nur einmal');
      expect([for (final x in s.lasten) x.was, for (final g in s.gegen) g.was].every(fundstuecke.containsKey), isTrue, reason: grund);
      for (final x in s.lasten) {
        expect(s.gegen.where((g) => g.gegen == x.id), hasLength(1), reason: grund);
      }
      for (var i = 0; i < 6000 && !s.fertig; i++) {
        if (i % 40 == 0) s.tipp((_, {last, mit}) {});
        s.schritt(0.05, (_, {last, mit}) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('tastenplan')) {
      final s = TastenplanSpiel(szene), grund = '$stufe $saat';
      expect(s.raeume, hasLength(const [4, 5, 6, 7, 8][stufe - 1]), reason: grund);
      expect((s.hoert.length, s.runde.length), (const [3, 3, 4, 4, 5][stufe - 1], const [2, 3, 4, 5, 6][stufe - 1]), reason: grund);
      if (stufe < 3) expect((s.schwarzIstBerg, s.spiegel, s.eile), (false, false, 0), reason: grund);
      if (stufe > 2) expect((s.schwarzIstBerg || s.spiegel, s.eile > 5), (true, true), reason: grund);
      expect(s.raeume.where((r) => r.bild == 'klavier'), hasLength(1), reason: grund);
      for (final r in s.raeume) {
        expect(s.tastenFuer(r), isNotEmpty, reason: '$grund ${r.id}');
        expect(s.raumVon(s.tasteFuer(r)), r, reason: '$grund ${r.id}');
      }
      for (var i = 0; i < 6000 && !s.fertig; i++) {
        if (i % 40 == 0) s.tipp((_, {raum, taste, text = ''}) {});
        s.schritt(0.05, (_, {raum, taste, text = ''}) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('radiobau')) {
      final s = RadiobauSpiel(szene)..brett = Radiobrett(const Rect.fromLTWH(1, 22, 54, 45), RadiobauSpiel(szene).folge), grund = '$stufe $saat';
      expect(s.teile, hasLength(4 + stufe - 1), reason: grund);
      expect({for (final t in s.teile) ?t.platz}, Radioplatz.values.toSet(), reason: grund);
      expect({for (final t in s.teile) t.was}, hasLength(s.teile.length), reason: grund);
      expect(s.teile.every((t) => fundstuecke.containsKey(t.was) && t.name.isNotEmpty && (t.platz == null ? t.falsch : t.text).isNotEmpty), isTrue, reason: grund);
      expect((s.flecken.length, s.zittern), (const [2, 2, 3, 4, 5][stufe - 1], const [0, 1, 1, 2, 3][stufe - 1]), reason: grund);
      expect(s.flecken.where((f) => f.richtig), hasLength(1), reason: grund);
      // Keine zwei Stellen liegen so nah beieinander, dass man beide zugleich hört.
      for (final a in s.flecken) {
        for (final b in s.flecken) {
          if (a != b) expect((a.ort - b.ort).distance, greaterThan(5), reason: '$grund ${a.nr} ${b.nr}');
        }
      }
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        if (i % 60 == 0) s.tipp((_, {teil, fleck}) {});
        s.schritt(0.05, (_, {teil, fleck}) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('kopfhoerer')) {
      final s = KopfhoererSpiel(szene), grund = '$stufe $saat', leer = const [0, 0, 0, 1, 2][stufe - 1];
      expect(s.kanaele, hasLength(const [3, 4, 5, 5, 6][stufe - 1]), reason: grund);
      expect(s.bilder, hasLength(s.kanaele.length + leer), reason: grund);
      expect({for (final b in s.bilder) b.ort}, hasLength(s.bilder.length), reason: grund);
      expect({for (final k in s.kanaele) k.zahl}, hasLength(s.kanaele.length), reason: grund);
      expect(s.kanaele.every((k) => k.text.isNotEmpty && s.bild(k).name.isNotEmpty), isTrue, reason: grund);
      expect(s.kanaele.where((k) => k.wackelt).length + s.kanaele.where((k) => k.leise).length, stufe == 1 ? 0 : greaterThan(0), reason: grund);
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        s
          ..tipp()
          ..schritt(0.05, (_, _) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('schluesselbund')) {
      final s = SchluesselbundSpiel(szene), grund = '$stufe $saat';
      expect(s.schloesser, hasLength(const [1, 2, 3, 3, 4][stufe - 1]), reason: grund);
      expect(s.schluessel, hasLength(const [4, 5, 6, 8, 9][stufe - 1]), reason: grund);
      for (final x in s.schloesser) {
        expect(s.schluessel.where((k) => SchluesselbundSpiel.probe(k, x) == Bunddings.passt), hasLength(1), reason: 'Genau einer passt. $grund');
        expect(x.name.isNotEmpty && x.auf.isNotEmpty, isTrue, reason: grund);
      }
      expect(s.schluessel.every((k) => s.schloesser.where((x) => SchluesselbundSpiel.probe(k, x) == Bunddings.passt).length <= 1 && k.text.isNotEmpty), isTrue, reason: grund);
      expect({for (final k in s.schluessel) (k.stiel, k.bart)}, hasLength(s.schluessel.length), reason: 'Keiner doppelt. $grund');
      expect({for (final x in s.schloesser) x.ort}, hasLength(s.schloesser.length), reason: grund);
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        s
          ..tipp()
          ..schritt(0.05, (_, _) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('hausstrom')) {
      final s = HausstromSpiel(szene), grund = '$stufe $saat', n = const [3, 4, 5, 5, 6][stufe - 1];
      expect({for (final l in s.leitungen) l.geraet}, hasLength(n), reason: grund);
      expect(s.leitungen.every((l) => l.name.isNotEmpty && l.zettel.isNotEmpty && l.aus.isNotEmpty), isTrue, reason: grund);
      expect([for (final i in s.zimmer) s.leitungen[i].geraet.name].join(','), szene['haus'], reason: grund);
      expect('${szene['frage']}', allOf(contains(s.ziel!.name), isNot(contains('{'))), reason: grund);
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        s
          ..tipp()
          ..schritt(0.05, i * 0.05, (_, _) {});
      }
      expect((s.fertig, s.irrtum), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('zeichensprache')) {
      final s = ZeichenspracheSpiel(szene), grund = '$stufe $saat';
      expect(s.worte, hasLength(stufe + 1), reason: grund);
      expect(s.worte.every((x) => zeichenschatz.containsKey(x.id) && x.name.isNotEmpty && x.text.isNotEmpty), isTrue, reason: grund);
      expect(s.satz.length, const [2, 3, 4, 6, 7][stufe - 1], reason: grund);
      expect(s.satz.toSet(), hasLength(s.worte.length), reason: 'Jedes Wort kommt vor. $grund');
      expect(s.formen.length, inInclusiveRange(6, 8), reason: grund);
      expect([for (final k in ['anfang', 'danach', 'ende']) '${szene[k]}'].any((x) => x.contains('{')), isFalse, reason: grund);
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        s
          ..tipp()
          ..schritt(0.05, (_) {});
      }
      expect((s.fertig, s.fehler), (true, 0), reason: grund);
    }
    var horchen = 0;
    for (final (stufe, saat, szene) in alle('querschnitt')) {
      final s = QuerschnittSpiel(szene), grund = '$stufe $saat', leute = const [3, 4, 5, 6, 7][stufe - 1];
      if (s.dunkel) horchen++;
      expect(s.puppen, hasLength(leute), reason: grund);
      expect(s.plaetze, hasLength(leute + (s.dunkel || stufe.isEven ? 0 : 1)), reason: grund);
      expect({for (final p in s.plaetze) p.raum}, hasLength(s.plaetze.length), reason: grund);
      expect(s.plaetze.every((p) => raumbilder.containsKey(p.raum) && p.text.length > 4), isTrue, reason: grund);
      expect(s.puppen.every((p) => p.name.isNotEmpty && p.sagt.length > 4), isTrue, reason: grund);
      expect({for (final p in s.puppen) p.sagt}, hasLength(leute), reason: grund);
      if (s.dunkel) expect(s.plaetze.every((p) => p.klang.isNotEmpty && p.hoert.length > 4), isTrue, reason: grund);
      expect('${szene['ende']}'.contains('{'), isFalse, reason: grund);
      for (var i = 0; i < 400 && !s.fertig; i++) {
        s
          ..tipp()
          ..schritt(0.05, (_, _) {});
      }
      expect((s.fertig, s.fehler), (true, 0), reason: grund);
    }
    expect(horchen, greaterThan(5), reason: 'Manchmal ist es stockdunkel.');
    for (final (stufe, saat, szene) in alle('kurve')) {
      final s = KurvenSpiel(szene), grund = '$stufe $saat';
      expect(s.gesucht, hasLength(const [3, 4, 4, 5, 6][stufe - 1] + (s.laerm && stufe > 1 ? 1 : 0)), reason: grund);
      expect({for (final m in s.gesucht) m.name}, hasLength(s.gesucht.length), reason: grund);
      final reihe = [...s.merkmale]..sort((a, b) => a.um.compareTo(b.um));
      for (final (i, m) in reihe.indexed) {
        expect(m.um, greaterThanOrEqualTo(s.von), reason: grund);
        expect(m.um + m.lang, lessThanOrEqualTo(s.bis), reason: grund);
        if (i > 0) expect(m.um, greaterThan(reihe[i - 1].um + reihe[i - 1].lang + 0.1), reason: 'Nichts liegt übereinander. $grund');
        // Was gesucht wird, sieht man auch. Und wo es still war, sieht man nichts.
        final werte = [for (var h = m.um; h < m.um + m.lang; h += 0.002) s.wert(h)], hub = werte.reduce(math.max) - werte.reduce(math.min);
        expect(hub, m.art == Kurvenart.glatt ? lessThan(0.01) : greaterThan(0.1), reason: '${m.name} $grund');
        expect(werte.every((w) => w > 0.04 && w < 0.96), isTrue, reason: '${m.name} $grund');
      }
      for (final m in s.gesucht) {
        expect(s.stecke(m.mitte), Kurvenereignis.gefunden, reason: '${m.name} $grund');
      }
      expect(s.geschafft, isTrue);
    }
    for (final (stufe, saat, szene) in alle('nachtragen')) {
      final s = NachtragenSpiel(szene), grund = '$stufe $saat';
      expect(s.saetze, hasLength(const [3, 4, 4, 5, 6][stufe - 1]), reason: grund);
      expect(s.belege, hasLength(const [3, 5, 6, 7, 8][stufe - 1]), reason: grund);
      expect({for (final b in s.belege) b.bild}, hasLength(s.belege.length), reason: 'Keine zwei Funde sehen gleich aus. $grund');
      expect([for (final x in s.saetze) ...[x.halb, x.rest], szene['ende']].every((t) => '$t'.length > 4 && !'$t'.contains('{')), isTrue, reason: grund);
      expect(s.saetze.every((x) => x.halb.endsWith('…“') || x.halb.endsWith('…”')), isTrue, reason: grund);
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        if (i % 40 == 0) s.tipp();
        s.schritt(0.05, (_, _) {});
      }
      expect((s.fertig, s.fehler), (true, 0), reason: grund);
    }
    for (final (stufe, saat, szene) in alle('verteilen')) {
      final s = VerteilenSpiel(szene), grund = '$stufe $saat';
      expect(s.leute, hasLength(const [3, 4, 5, 5, 6][stufe - 1]), reason: grund);
      expect(s.dinge, hasLength(s.leute.length - (stufe > 2 ? 1 : 0)), reason: grund);
      expect({for (final d in s.dinge) d.bild}, hasLength(s.dinge.length), reason: 'Keine zwei Taschen sehen gleich aus. $grund');
      expect(s.leer == null, stufe < 3, reason: grund);
      for (final d in s.dinge) {
        expect(s.gib(d, s.leute.firstWhere((p) => p.wer != d.wem)), Verteilding.nein, reason: grund);
        expect(s.gib(d, s.wem(d)), Verteilding.passt, reason: grund);
      }
      if (s.leer case final p?) expect(s.zeige(p), Verteilding.geschafft, reason: grund);
      expect(s.geschafft, isTrue, reason: grund);
    }
    for (final (stufe, saat, szene) in alle('mitschrift')) {
      final s = MitschriftSpiel(szene), grund = '$stufe $saat';
      expect(s.blaetter, hasLength(const [3, 3, 3, 4, 4][stufe - 1]), reason: grund);
      expect(s.vorlage.laenge, inInclusiveRange(3, 22), reason: grund);
      expect(s.vorlage.stuecke.every((x) => x.dauer >= 0.79), isTrue, reason: grund);
      expect([for (final b in s.blaetter) if ('${b.stuecke.map((x) => x.dauer.toStringAsFixed(1))}' == '${s.vorlage.stuecke.map((x) => x.dauer.toStringAsFixed(1))}') b.nr], [s.ziele.single.blatt], reason: 'Genau einer klingt gleich. $grund');
      expect([szene['anfang'], szene['ende'], s.ziele.single.text].every((t) => '$t'.isNotEmpty && !'$t'.contains('{')), isTrue, reason: grund);
      expect(s.tipp(), Mitding.los);
      for (var i = 0; i < 600 && s.phase != Mitphase.sucht; i++) {
        s.schritt(0.05, (_) {});
      }
      expect((s.phase, s.versuche), (Mitphase.sucht, 1), reason: grund);
      s
        ..tipp()
        ..tipp();
      expect(s.geschafft && s.fehler == 0, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, saat, szene) in alle('zwilling')) {
      final s = ZwillingSpiel(szene), grund = '$stufe $saat';
      expect(s.regler, hasLength(const [1, 1, 2, 3, 3][stufe - 1]), reason: grund);
      expect(s.farbziel.distance, lessThanOrEqualTo(0.95), reason: grund);
      expect((s.farbe - s.farbziel).distance, greaterThan(s.farbraum * 1.5), reason: 'Die Farbe stimmt nicht schon am Anfang. $grund');
      for (final x in s.regler) {
        expect((x.wert - x.ziel).abs(), greaterThan(14), reason: '$grund ${x.was}');
        expect(x.wert, inInclusiveRange(0, 100), reason: grund);
      }
      expect([szene['anfang'], szene['ende'], szene['farbtext']].every((t) => '$t'.isNotEmpty && !'$t'.contains('{')), isTrue, reason: grund);
      for (var i = 0; i < 2000 && !s.fertig; i++) {
        s.tipp();
        s.schritt(0.05, (_) {});
      }
      expect(s.fertig && s.fehler == 0, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, saat, szene) in alle('wochenplan')) {
      final s = WochenplanSpiel(szene), grund = '$stufe $saat';
      expect(s.funde, hasLength(stufe > 3 ? 3 : 2), reason: grund);
      expect(s.wochen, lessThanOrEqualTo(5), reason: grund);
      expect(s.tage.where((t) => t.wer != null && (s.wer.isEmpty || t.wer == s.wer) && !t.stern && !s.vorbei(t, wahr: true)), hasLength(1), reason: grund);
      expect(s.funde.every((f) => f.text.length < 100 && !f.text.contains('{')), isTrue, reason: '$grund ${[for (final f in s.funde) f.text]}');
      for (var i = 0; i < 40 && !s.geschafft; i++) {
        if (s.tipp() == Planding.reibt) {
          for (final t in s.offen.toList()) {
            final z = WochenplanSpiel.zacken(t);
            for (var k = 1; k < z.length; k++) {
              s.reibe(z[k - 1], z[k]);
            }
          }
        }
      }
      expect(s.geschafft && s.fehler == 0, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, saat, szene) in alle('schreibprobe')) {
      final s = SchreibprobeSpiel(szene), grund = '$stufe $saat';
      expect(s.zettel, hasLength(const [3, 4, 4, 5, 6][stufe - 1]), reason: grund);
      expect([for (var i = 0; i < s.zettel.length; i++) if (s.gesucht(i)) i], hasLength(1), reason: grund);
      for (final z in s.zettel) {
        expect(z.zeilen, lessThanOrEqualTo(3), reason: '$grund ${z.text}');
        expect(z.zeichen.every((k) => k.x < SchreibprobeSpiel.spalten), isTrue, reason: '$grund ${z.text}');
        expect(s.maschine.keys.every(z.text.contains), isTrue, reason: 'Jede Macke der Maschine sieht man auf jedem Zettel. $grund ${z.text}');
      }
      for (var i = 0; i < 12 && !s.geschafft; i++) {
        s.tipp();
        for (var j = 0; j < 80; j++) {
          s.schritt(0.05, (_, _) {});
        }
      }
      expect(s.geschafft && s.fehler == 0, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, saat, szene) in alle('hausordnung')) {
      final s = HausordnungSpiel(szene), grund = '$stufe $saat';
      expect(s.gesucht, hasLength(const [1, 2, 2, 3, 4][stufe - 1]), reason: grund);
      expect(s.gewuenscht, hasLength(s.gesucht.length), reason: 'Zu jedem Ding gilt genau eine Regel. $grund');
      expect({for (final r in s.regeln) r.nr}, hasLength(s.regeln.length), reason: grund);
      for (final r in s.regeln) {
        expect(r.fragen, hasLength(r.beweise.length), reason: grund);
        expect(r.beweise.every((b) => s.zimmer.da.contains(Zimmer.zeichen[b.$1])), isTrue, reason: 'Alles ist im Zimmer zu sehen. $grund ${r.nr}');
        expect(r.ding == null || s.sehen.containsKey(r.ding), isTrue, reason: grund);
      }
      for (final r in [...s.gesucht]) {
        s.lege(r, r.ding);
        while (s.offen == r) {
          s.zeige(Zimmer.zeichen[s.frage]!);
        }
        expect(r.erlaubt, isTrue, reason: grund);
      }
      expect(s.geschafft && s.fehler == 0, isTrue, reason: grund);
      final t = HausordnungSpiel(szene);
      for (var i = 0; i < 60 && !t.geschafft; i++) {
        t.tipp();
      }
      expect(t.geschafft, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, saat, szene) in alle('handyfoto')) {
      final s = HandyfotoSpiel(szene), grund = '$stufe $saat';
      expect(s.gesucht, hasLength(const [1, 2, 3, 3, 4][stufe - 1]), reason: grund);
      expect(s.dinge.length, greaterThanOrEqualTo(s.gesucht.length + 5), reason: grund);
      for (final d in [...s.gesucht]) {
        expect(d.von >= 0.05 && d.bis <= 1 && d.bis - d.von > 0.1, isTrue, reason: '$grund ${d.art}');
        final vorher = s.gefunden;
        s.spule(d.bis > 0.99 ? 0.8 : (d.von + d.bis) / 2, null);
        final (o, g) = HandyfotoSpiel.ort(d.art, s.zeit);
        final (_, was) = s.kreise(HandyfotoSpiel.ring(o, g * 1.2));
        expect(was, d, reason: 'Ein Kreis darum trifft auch das Richtige. $grund ${d.art}');
        expect(s.gefunden, vorher + 1);
      }
      expect(s.geschafft && s.fehler == 0, isTrue, reason: grund);
      final t = HandyfotoSpiel(szene);
      for (var i = 0; i < 40 && !t.geschafft; i++) {
        t.tipp();
      }
      expect(t.geschafft, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, saat, szene) in alle('kleiderstange')) {
      final s = StangenSpiel(szene), grund = '$stufe $saat';
      expect(s.zeilen, hasLength(const [3, 4, 5, 5, 6][stufe - 1]));
      expect(s.schilder, hasLength(s.gesamt + 1), reason: grund);
      expect(s.gesamt, const [3, 4, 6, 7, 8][stufe - 1]);
      for (final z in s.zeilen) {
        expect(s.schilder.where((x) => x.zu == z.nr), hasLength(z.zahl), reason: grund);
        expect(z.text.length, lessThanOrEqualTo(22), reason: z.text);
      }
      for (final x in s.schilder) {
        expect(x.text.length, lessThanOrEqualTo(80), reason: x.text);
      }
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
      }
      expect(s.geschafft, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, saat, szene) in alle('tuchprobe')) {
      final s = TuchSpiel(szene), grund = '$stufe $saat';
      expect(s.tuecher, hasLength(const [3, 4, 5, 6, 6][stufe - 1]));
      expect(s.saetze, hasLength(const [2, 2, 3, 3, 4][stufe - 1]));
      expect(s.tuecher.where((t) => s.saetze.every(t.passt)), hasLength(1), reason: grund);
      for (final x in s.saetze) {
        expect(x.text.length, lessThanOrEqualTo(52), reason: x.text);
      }
      for (var i = 0; i < 12 && !s.geschafft; i++) {
        s.tipp(s.hand - const Offset(17, 0));
        for (var j = 0; j < 120; j++) {
          s.schritt(0.05, (_) {});
        }
      }
      expect(s.geschafft, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, saat, szene) in alle('kastanien')) {
      final s = KastanienSpiel(szene), grund = '$stufe $saat';
      expect(s.figuren, hasLength(const [3, 4, 5, 6, 6][stufe - 1]));
      expect(s.saetze, hasLength(const [2, 3, 3, 4, 4][stufe - 1]));
      expect(s.figuren.where((f) => s.saetze.every(f.passt)), hasLength(1), reason: grund);
      for (final x in s.saetze) {
        expect(x.text.length, lessThanOrEqualTo(52), reason: x.text);
      }
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
        for (var j = 0; j < 150; j++) {
          s.schritt(0.05, (_) {});
        }
      }
      expect(s.geschafft, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, saat, szene) in alle('kantenprobe')) {
      final s = KantenSpiel(szene), grund = '$stufe $saat';
      expect(s.kanten, hasLength(const [2, 2, 3, 4, 5][stufe - 1]));
      expect(s.werkzeuge.toSet(), hasLength(const [3, 4, 5, 6, 6][stufe - 1]));
      expect({for (final k in s.kanten) k.art}, hasLength(s.kanten.length), reason: grund);
      for (final k in s.kanten) {
        expect(s.werkzeuge, contains(k.art));
        expect(k.zeile.length, lessThanOrEqualTo(24), reason: k.zeile);
      }
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
        for (var j = 0; j < 40; j++) {
          s.schritt(0.05, (_) {});
        }
      }
      expect(s.geschafft, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, saat, szene) in alle('laermstreifen')) {
      final s = LaermSpiel(szene), grund = '$stufe $saat';
      expect(s.laute, hasLength(const [3, 4, 4, 5, 6][stufe - 1]));
      expect(s.laute.where((l) => !l.da), hasLength(const [1, 2, 2, 3, 3][stufe - 1]));
      expect({for (final l in s.laute) l.form}, hasLength(s.laute.length), reason: 'Jede Form nur einmal. $grund');
      expect({for (final l in s.laute) l.minute, for (final e in szene['echos']! as List) (e as Map)['minute'], for (final e in szene['andere']! as List) (e as Map)['minute']}, hasLength(s.laute.length + (szene['echos']! as List).length + (szene['andere']! as List).length), reason: 'Zu jeder Minute nur eines. $grund');
      for (final l in s.laute) {
        expect(s.istTaub(l.minute - 0.4), !l.da, reason: grund);
        final hoch = [for (var x = -0.5; x < 0.5; x += 0.01) s.wert(l.minute + x).abs()].reduce(math.max);
        expect(hoch, l.da ? greaterThan(0.14) : 0, reason: '${l.form} $grund');
      }
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
        for (var j = 0; j < 60; j++) {
          s.schritt(0.05, (_) {});
        }
      }
      expect(s.geschafft, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, saat, szene) in alle('packen')) {
      final s = PackSpiel(szene), grund = '$stufe $saat';
      expect(s.breite * s.hoehe, const [20, 25, 30, 35, 42][stufe - 1]);
      expect(s.noetig.fold(0, (n, d) => n + d.form.groesse), s.breite * s.hoehe, reason: 'Der Koffer wird genau voll. $grund');
      expect(s.dinge.where((d) => d.nein), hasLength(const [0, 1, 1, 2, 2][stufe - 1]));
      expect(s.noetig.where((d) => d.klein).length, lessThanOrEqualTo(7), reason: grund);
      for (var i = 0; i < 80 && !s.geschafft; i++) {
        s.tipp();
      }
      expect(s.geschafft, isTrue, reason: 'Nur mit Tipps geht es auch. $grund');
    }
    for (final (stufe, _, szene) in alle('stofflupe')) {
      final s = StofflupeSpiel(szene), z = s.ziele.first;
      expect(s.ziele.length, const [1, 2, 2, 3, 3][stufe - 1]);
      expect(s.leute.length, const [8, 10, 12, 15, 18][stufe - 1]);
      expect({for (final m in s.leute) m.name}.length, s.leute.length);
      // Niemand sonst passt, und der gesuchte Stoff ist auf der Karte.
      expect(s.leute.where((m) => m.stoff == z.stoff && m.farbe == z.farbe), hasLength(s.ziele.length));
      expect(s.proben.map((p) => p.stoff), contains(z.stoff));
      expect((szene['auftrag']! as String).length, lessThanOrEqualTo(60), reason: '${szene['auftrag']}');
    }
    for (final (stufe, _, szene) in alle('kurbelrechner')) {
      final s = RechenSpiel(szene), f = s.zettel.singleWhere((z) => z.falsch);
      expect(s.zettel.length, const [3, 4, 4, 5, 6][stufe - 1]);
      expect(f.bezahlt, inExclusiveRange(0, f.summe));
      for (final z in s.zettel) {
        expect(z.summe, lessThanOrEqualTo(99999));
        expect(z.stueck, inInclusiveRange(2, 125));
      }
    }
    for (final (stufe, _, szene) in alle('haelften')) {
      final s = HaelftenSpiel(szene);
      expect(s.paare.length, const [3, 4, 5, 6, 6][stufe - 1]);
      expect({for (final p in s.paare) p.rechts}.length, s.paare.length);
    }
    for (final (stufe, _, szene) in alle('kerbzettel')) {
      final s = KerbSpiel(szene);
      expect(s.mitJahren, stufe > 2);
      expect(s.stuecke.every((x) => stufe < 3 || s.jahre.contains(x.jahr)), isTrue);
      if (stufe > 2) expect(s.stationen.length, 3);
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
      }
      expect(s.geschafft, isTrue);
    }
    for (final (_, _, szene) in alle('stoppuhr')) {
      final s = StoppuhrSpiel(szene), abstand = s.werk(s.wem).nach - s.werk(s.von).nach;
      expect(s.werke.map((w) => w.nach).toSet().length, s.werke.length, reason: 'Jede geht verschieden spät.');
      expect([for (final a in s.werke) if (a.nach - s.werk(s.von).nach == abstand) a.id], [s.wem]);
      expect(abstand, inInclusiveRange(1, 7));
    }
    for (final (_, _, szene) in alle('drahtschatten')) {
      expect([for (final f in szene.liste('figuren')) Drahtmotive.alle.containsKey(f['motiv'])], everyElement(isTrue));
    }
    for (final art in const ['reihe', 'gitter', 'schloss']) {
      final laengen = [for (final (_, _, szene) in alle(art)) szene.worte('hinweise').length];
      expect(laengen.every((n) => n >= 2 && n <= 9), isTrue, reason: '$art $laengen');
    }
  });
}
