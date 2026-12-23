import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/faelle.dart';
import 'package:mordakte/altstadt/leben.dart';
import 'package:mordakte/altstadt/stadt.dart';
import 'package:mordakte/altstadt/stand.dart';
import 'package:mordakte/game/scene/figure_painter.dart';
import 'package:mordakte/game/scene/palette.dart' show parseHex;

import 'hilfe.dart';

/// Rechnet nach, was ein Mensch mit dem Notizbuch täte: Auf wen passt alles?
/// Kennt nur Gesagtes, Steckbriefe und erfragte Alibis, nicht die Lösung.
List<String> uebrig(Stadt stadt, KleinerFall f) {
  int daneben(String wer) {
    final zuege = stadt.steckbriefe[wer]!.zuege, wo = f.alibis[wer]!;
    var n = 0;
    for (final h in f.hinweise) {
      final passt = switch (h.art) {
        'zug' => zuege.contains(h.wert),
        'kein' => !zuege.contains(h.wert),
        'ort' => wo == h.wert,
        'entlastet' => !h.leute.contains(wer),
        'gelogen' => wo == h.wert && !h.leute.contains(wer),
        _ => throw StateError(h.art),
      };
      if (!passt) n++;
    }
    return n;
  }

  return [for (final w in f.verdaechtige) if (daneben(w) == (f.einerIrrt ? 1 : 0)) w];
}

/// Spielt einen kleinen Fall ganz durch, wie er auf der Straße läuft.
class Spuernase {
  Spuernase(this.leben);
  final Stadtleben leben;
  Fallbuch get buch => leben.faelle;
  final List<String> gehoert = [];
  final List<KleinerFall> faelle = [];

  Gespraech? _bis(Gespraech? g, String antwort) {
    while (g != null && g.antworten.isEmpty) {
      gehoert.addAll([for (final z in g.zeilen) z.text]);
      g = g.danach?.call();
    }
    if (g == null) return null;
    gehoert.addAll([for (final z in g.zeilen) z.text]);
    return g.antworten.firstWhere((a) => a.text.startsWith(antwort)).wahl();
  }

  void _zuEnde(Gespraech? g, int wahl) {
    while (g != null) {
      gehoert.addAll([for (final z in g.zeilen) z.text]);
      g = g.antworten.isEmpty ? g.danach?.call() : g.antworten[wahl % g.antworten.length].wahl();
    }
  }

  bool _da(String wer) => leben.planVon(wer) != null;

  /// Wie viele Lichtwechsel es gedauert hat.
  int loese({int wahl = 0, bool erstFalsch = false}) {
    while (!buch.wartetJemand) {
      leben.bleibSitzen();
    }
    final beginn = leben.jetzt;
    _zuEnde(_bis(buch.hoereAn(), 'annehmen'), 0);
    final f = buch.fall!;
    faelle.add(f);
    var falsch = erstFalsch;
    while (buch.fall != null) {
      if (buch.spur != null) {
        final s = buch.spurSzene();
        expect((s['funde']! as List).single, containsPair('id', 'spur'));
        buch.spurGefunden();
      }
      for (final h in [for (final (_, h) in buch.fehlende) h]) {
        if (h.von != null && _da(h.von!)) {
          expect(leben.wartet(h.von!), isTrue);
          _zuEnde(_bis(leben.sprich(h.von!), 'gesehen'), 0);
        }
      }
      final braucht = f.hinweise.any((h) => h.art == 'ort' || h.art == 'gelogen');
      for (final w in f.verdaechtige) {
        if (braucht && !f.gefragt.contains(w) && _da(w)) _bis(leben.sprich(w), 'wo');
      }
      if (falsch) {
        for (final w in f.verdaechtige.where((w) => w != f.taeter && _da(w)).take(1)) {
          _zuEnde(_bis(_bis(leben.sprich(w), 'beschuldigen'), 'ja'), 0);
          expect(f.gestrichen, contains(w));
          falsch = false;
        }
      }
      if (f.allesGehoert && !falsch && (!braucht || f.gefragt.length == f.verdaechtige.length)) {
        final [wer] = uebrig(leben.stadt, f);
        if (_da(wer)) {
          final g = _bis(_bis(leben.sprich(wer), 'beschuldigen'), 'ja');
          expect(buch.fall, same(f), reason: 'Erst der Ausgang schließt den Fall');
          _zuEnde(g, wahl);
          expect(buch.fall, isNull);
          break;
        }
      }
      expect(Stadtstand.ausJson(leben.stand.toJson()).toJson(), leben.stand.toJson());
      leben.bleibSitzen();
      expect(leben.jetzt - beginn, lessThan(45), reason: 'Fall ${f.toJson()} zieht sich');
    }
    return leben.jetzt - beginn;
  }
}

void main() {
  final stadt = stadtInhalt();

  test('Jeder Steckbrief stimmt mit dem überein, was man sieht', () {
    final falsch = <String>[];
    for (final MapEntry(key: wer, value: s) in stadt.steckbriefe.entries) {
      final look = stadt.leute[wer]!.look, a = aussehenAus(FigureLook.fromLook(look));
      void soll(String zug, bool ist) {
        if (!s.unklar.contains(zug) && s.zuege.contains(zug) != ist) falsch.add('$wer: $zug ${ist ? 'fehlt' : 'ist nicht zu sehen'}');
      }

      soll('hut', const {'fedora', 'cloche'}.contains(look.hat));
      soll('muetze', look.hat == 'cap');
      soll('baske', look.hat == 'beret');
      soll('tuch', look.hat == 'kopftuch');
      soll('barhaupt', const {'none', 'bun'}.contains(look.hat));
      soll('gross', look.build == 'tall');
      soll('kind', look.build == 'child');
      soll('brille', a.brille);
      soll('bart', a.bart > 0);
      soll('schal', a.schal);
      final haar = parseHex(look.hair)!.computeLuminance();
      soll('haar:hell', haar > 0.17);
      if (haar < 0.1 && !s.zuege.contains('haar:rot')) soll('haar:dunkel', true);
      final farbe = [for (final z in s.zuege) if (z.startsWith('farbe:')) z.substring(6)], hsv = HSVColor.fromColor(parseHex(look.coat)!);
      expect(farbe, hasLength(1), reason: wer);
      if (!s.unklar.contains('farbe:${farbe.single}')) {
        final h = hsv.hue, gut = switch (farbe.single) {
          'rot' => (h > 325 || h < 20) && hsv.saturation > 0.3,
          'orange' => h >= 15 && h < 35 && hsv.saturation > 0.6,
          'gelb' => h >= 38 && h < 55 && hsv.saturation > 0.6,
          'gruen' => h >= 90 && h < 180,
          'blau' => h >= 195 && h < 240,
          'braun' => h >= 20 && h < 45 && hsv.saturation < 0.6 && hsv.value < 0.6,
          'schwarz' => hsv.value < 0.2,
          'grau' => hsv.saturation < 0.3 && hsv.value > 0.3 && hsv.value < 0.7,
          'hell' => hsv.saturation < 0.2 && hsv.value > 0.75,
          'lila' => h >= 280 && h < 330,
          _ => false,
        };
        if (!gut) falsch.add('$wer: Farbe ${farbe.single} ist $hsv');
      }
    }
    expect(falsch, isEmpty);
  });

  test('Tausende Fälle haben genau eine Lösung, und höchstens ein Hinweis bestätigt nur', () {
    final werk = Fallwerk(stadt), arten = <String, int>{}, stufen = <String, int>{}, taeter = <String, int>{}, vorfaelle = <String>{};
    final erste = [for (final m in stadt.leute.values) if (m.ab == null) m.id];
    final gegenden = [...stadt.gegenden.keys, ''];
    final uhr = Stopwatch()..start();
    var langsam = 0, ueberzaehlig = 0;
    for (var nr = 0; nr < 2000; nr++) {
      final stufe = nr % 5 + 1, r = math.Random(nr);
      final bekannt = nr % 3 == 0 && stufe < 4 ? erste : stadt.leute.keys;
      final wo = {for (final w in stadt.leute.keys) w: [for (var z = 0; z < 3; z++) gegenden[r.nextInt(gegenden.length)]]};
      final t0 = uhr.elapsedMicroseconds;
      final f = werk.baue(nr, stufe: stufe, tag: 3, bekannt: bekannt, warWo: (w, z) => wo[w]![z]);
      langsam = math.max(langsam, uhr.elapsedMicroseconds - t0);
      expect(uebrig(stadt, f), [f.taeter], reason: '${f.toJson()}');
      if (!f.einerIrrt) {
        final unnoetig = [
          for (final h in f.hinweise)
            if (uebrig(stadt, KleinerFall.ausJson({...f.toJson(), 'hinweise': [for (final x in f.hinweise) if (x != h) x.toJson()]})).length == 1) h,
        ];
        if (unnoetig.isNotEmpty) ueberzaehlig++;
        expect(unnoetig.length, lessThan(2), reason: '${f.toJson()}');
      }
      final zeugen = [for (final h in f.hinweise) ?h.von];
      expect(zeugen.toSet().length, zeugen.length, reason: 'Jeder sagt nur einmal etwas');
      expect(zeugen.toSet().intersection({...f.verdaechtige, f.klient}), isEmpty);
      expect(f.verdaechtige.toSet().intersection(stadt.vorfaelle[f.vorfall]!.nicht), isEmpty);
      for (final h in f.hinweise) {
        final a = '${h.quelle.name}/${h.art}/${h.wert.split(':').first}';
        arten[a] = (arten[a] ?? 0) + 1;
        expect([for (final w in f.verdaechtige) if (stadt.steckbriefe[w]!.unklar.contains(h.wert)) w], isEmpty);
      }
      stufen['$stufe→${f.stufe}'] = (stufen['$stufe→${f.stufe}'] ?? 0) + 1;
      taeter[f.taeter] = (taeter[f.taeter] ?? 0) + 1;
      vorfaelle.add(f.vorfall);
    }
    if (Platform.environment['ZEIG'] != null) stdout.writeln('${uhr.elapsedMilliseconds} ms, längster ${langsam ~/ 1000} ms, $ueberzaehlig mit einem überzähligen Hinweis\n$stufen\n$arten\n$taeter');
    expect(vorfaelle, stadt.vorfaelle.keys.toSet());
    expect(taeter.keys.toSet(), stadt.steckbriefe.keys.toSet(), reason: 'Jeder kann es einmal gewesen sein');
  });

  for (final auftraege in [true, false]) {
    test('Eine Spürnase löst vierzig Fälle hintereinander (${auftraege ? 'alle Leute' : 'nur die ersten zehn'})', () {
      final leben = neuesLeben(stadt, auftraege: auftraege)..stand.erledigt.addAll(['zahn', 'nuesse']);
      final nase = Spuernase(leben), dauer = <int>[];
      expect(leben.faelle.wartetJemand, isTrue);
      for (var i = 0; i < 40; i++) {
        dauer.add(nase.loese(wahl: i, erstFalsch: i == 7));
        expect(leben.stand.geloest.last.sterne, i == 7 ? 2 : 3);
        expect(leben.faelle.wartetJemand, isFalse, reason: 'Bis zum nächsten Licht ist Ruhe');
        if (auftraege) expect([for (final g in leben.stand.geloest.reversed.skip(1).take(4)) g.taeter], isNot(contains(leben.stand.geloest.last.taeter)));
      }
      expect(leben.stand.geloest, hasLength(40));
      expect(leben.faelle.sterne, 119);
      expect(leben.stand.kleider, {'taschen', 'melone', 'stroh', 'weiss'}, reason: 'Vier Kleider gibt es für den guten Ruf');
      final letzte = [for (final g in leben.stand.geloest) g.vorfall];
      for (var i = 1; i < 40; i++) {
        expect(letzte.sublist(math.max(0, i - (auftraege ? 12 : 4)), i), isNot(contains(letzte[i])), reason: 'Derselbe Vorfall kommt nicht so bald wieder');
      }
      expect(nase.gehoert.where((t) => t.contains('{')), isEmpty);
      if (Platform.environment['ZEIG'] != null) stdout.writeln('Lichtwechsel je Fall: $dauer\nStufen: ${[for (final f in nase.faelle) '${Fallwerk.stufeNach(f.nr)}→${f.stufe}']}\n${[for (final f in nase.faelle.skip(28)) [for (final h in f.hinweise) leben.stadt.falltexte.fassungen('notiz', h.art == 'zug' ? h.wert : h.art == 'kein' ? 'kein:${h.wert}' : h.art).first + (h.quelle == Quelle.zeuge ? '' : '*')]].join('\n')}\n${nase.gehoert.skip(math.max(0, nase.gehoert.length - 3)).join('\n')}');
    });
  }

  test('Marlies streicht nur Unschuldige und nimmt dafür einen Stern', () {
    final leben = neuesLeben(stadt)..stand.erledigt.addAll(['zahn', 'nuesse']), b = leben.faelle;
    b.hoereAn().antworten.first.wahl();
    final f = b.fall!, vorher = f.verdaechtige.length;
    b.hilf();
    expect((f.gestrichen.length, f.sterne), (2, 2));
    expect(f.gestrichen, isNot(contains(f.taeter)));
    b
      ..hilf()
      ..hilf();
    expect(f.sterne, 1, reason: 'Zweimal hilft sie, öfter nicht');
    expect(f.gestrichen.length, lessThan(vorher));
    expect(f.gestrichen, isNot(contains(f.taeter)));
    b.streiche(f.gestrichen.first);
    expect(f.gestrichen.length, 3);
  });
}
