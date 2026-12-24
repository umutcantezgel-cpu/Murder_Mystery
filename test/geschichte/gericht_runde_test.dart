import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/zugfolge.dart';
import 'package:mordakte/geschichte/gericht_lage.dart';
import 'package:mordakte/geschichte/verhandlung.dart';
import 'package:mordakte/meta/meta_store.dart';

/// Ein Gerät in der Runde: die Liste der Züge und was daraus geworden ist.
class _Geraet {
  _Geraet(this.id, this.v, void Function(String text) sende, String Function() leiter) {
    lage = Gerichtslage(v, lauf: 'lauf');
    folge = Zugfolge(
      ich: id,
      sende: (m) => sende(jsonEncode(m)),
      leitet: () => leiter() == id,
      darf: (z) {
        hole();
        return lage.darf(z);
      },
    )..addListener(hole);
  }

  final String id;
  final Verhandlung v;
  late Gerichtslage lage;
  late final Zugfolge folge;
  int _da = 0, _fassung = 0;

  void hole() {
    if (_fassung != folge.fassung) {
      _fassung = folge.fassung;
      lage = Gerichtslage(v, lauf: 'lauf');
      _da = 0;
    }
    folge.zuege.skip(_da).forEach(lage.wende);
    _da = folge.laenge;
  }

  /// Alles, was dieses Gerät jetzt tun darf.
  List<List<Object?>> get zuege => [
        for (final z in <List<Object?>>[
          if (!lage.p.hilfe) const ['hilfe'],
          for (final f in lage.handVon(id)) ['lege', f.id],
          for (final z in v.zeugen) ['rufe', z.person],
          for (final f in lage.aufgerufen?.fragen ?? const <Zeugenfrage>[]) ['frage', f.id],
          for (var i = 0; i < v.saetze.length; i++) ['sage', i],
        ])
          if (lage.darf((von: id, was: z))) z,
      ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Verhandlung> alle;

  setUpAll(() async {
    alle = [for (final g in await Verhandlung.vorladungen()) await Verhandlung.laden(MetaStore.memory(), g.akte)];
  });

  test('Jeder bekommt gleich viele Beweise, und wer bleibt, behält das meiste', () {
    for (final v in alle) {
      final lage = Gerichtslage(v, lauf: 'abc', sitze: const ['a', 'b', 'c', 'd']);
      Map<String, Set<String>> haende() => {for (final s in lage.sitze) s: {for (final f in lage.handVon(s)) f.id}};
      final vier = haende();
      expect(vier.values.expand((h) => h).toSet().length, v.mappe.length);
      for (final h in vier.values) {
        expect(h.length, inInclusiveRange(v.mappe.length ~/ 4 - 3, (v.mappe.length / 4).ceil()), reason: v.akte);
      }
      lage.wende((von: 'a', was: const ['sitz', 'a', 'b', 'c']));
      final drei = haende();
      expect(drei.values.expand((h) => h).toSet().length, v.mappe.length);
      for (final s in lage.sitze) {
        expect(vier[s]!.difference(drei[s]!).length, lessThanOrEqualTo(vier[s]!.length ~/ 2), reason: '${v.akte}: $s muss fast alles behalten');
      }
      // Ein neuer Durchgang mischt neu.
      expect(Gerichtslage(v, lauf: 'abd', sitze: const ['a', 'b']).handVon('a').map((f) => f.id).toSet(), isNot(Gerichtslage(v, lauf: 'abc', sitze: const ['a', 'b']).handVon('a').map((f) => f.id).toSet()));
    }
  });

  test('Nur wer dran ist, ruft auf und spricht, und jeder legt nur, was er hat', () {
    final v = alle.first, lage = Gerichtslage(v, lauf: 'x', sitze: const ['a', 'b']);
    final beiB = lage.handVon('b').first.id;
    expect(lage.darf((von: 'a', was: ['lege', beiB])), isFalse);
    expect(lage.wende((von: 'a', was: ['lege', beiB])), isNull);
    expect(lage.darf((von: 'b', was: ['lege', beiB])), isTrue);
    expect(lage.dran, isNull);
    for (final unsinn in <List<Object?>>[const [], const ['lege'], const ['lege', 3], const ['sage', 99], const ['sitz'], const ['sitz', 4], const ['tanze']]) {
      expect(lage.darf((von: 'a', was: unsinn)), isFalse, reason: '$unsinn');
    }
    while (lage.p.teil == Prozessteil.halbe) {
      final f = lage.p.hand.first.id;
      lage.wende((von: lage.bei(f)!, was: ['lege', f]));
    }
    final wer = <String>[];
    while (lage.p.teil == Prozessteil.zeugen) {
      final dran = lage.dran!, z = v.zeugen.firstWhere((z) => !lage.p.gerufen.contains(z.person));
      final anderer = dran == 'a' ? 'b' : 'a';
      expect(lage.darf((von: anderer, was: ['rufe', z.person])), isFalse);
      lage.wende((von: dran, was: ['rufe', z.person]));
      if (lage.aufgerufen case final x?) {
        expect(lage.dran, dran, reason: 'wer aufruft, fragt auch');
        lage.wende((von: dran, was: ['frage', x.fragen.first.id]));
      }
      wer.add(dran);
    }
    expect(wer[0] != wer[1] && wer[0] == wer[2], isTrue);
  });

  testWidgets('Drei Geräte erleben jede Verhandlung gleich, auch wenn Nachrichten fehlen und jemand geht', (t) async {
    // Nur wegen der Uhr ein Seitentest: Die Nachfragen laufen über Sekunden.
    for (final (nr, v) in alle.indexed) {
      final zufall = Random(nr);
      final namen = ['a', 'b', 'c'], da = {...namen};
      final geraete = <String, _Geraet>{};
      final post = <(String, String, String)>[];
      for (final n in namen) {
        geraete[n] = _Geraet(n, v, (text) {
          for (final an in da.where((x) => x != n)) {
            if (zufall.nextInt(6) != 0) post.add((n, an, text));
          }
        }, () => (da.toList()..sort()).first);
      }
      void liefere() {
        while (post.isNotEmpty) {
          final (von, an, text) = post.removeAt(0);
          if (da.contains(an)) geraete[an]!.folge.empfange(von, (jsonDecode(text) as Map).cast<String, Object?>());
        }
      }

      void puls() {
        for (final von in da) {
          for (final an in da.where((x) => x != von)) {
            geraete[an]!.folge.empfange(von, {'hier': geraete[von]!.folge.stand});
          }
        }
        liefere();
      }

      void platziere() {
        final leiter = (da.toList()..sort()).first;
        geraete[leiter]!.folge.ziehe(['sitz', ...da.toList()..sort()]);
      }

      platziere();
      for (var i = 0; i < 3; i++) {
        puls();
      }
      var schritte = 0;
      bool fertig() => da.every((n) => geraete[n]!.lage.p.teil == Prozessteil.urteil);
      while (!fertig() && schritte++ < 4000) {
        // Mittendrin geht ausgerechnet, wer die Liste führt.
        if (schritte == 12) {
          da.remove('a');
          platziere();
        }
        // Zwei wollen im selben Augenblick etwas tun.
        for (final n in (da.toList()..shuffle(zufall)).take(2)) {
          final z = geraete[n]!.zuege;
          if (z.isNotEmpty) geraete[n]!.folge.ziehe(z[zufall.nextInt(z.length)]);
        }
        liefere();
        await t.pump(const Duration(seconds: 1));
        liefere();
        if (schritte % 10 == 0) puls();
      }
      for (var i = 0; i < 4; i++) {
        puls();
        await t.pump(const Duration(seconds: 9));
      }
      expect(fertig(), isTrue, reason: '${v.akte} hängt nach $schritte Schritten');
      final (b, c) = (geraete['b']!, geraete['c']!);
      expect(b.folge.abdruck, c.folge.abdruck, reason: v.akte);
      expect(b.lage.p.gewonnen, c.lage.p.gewonnen, reason: v.akte);
      expect(b.lage.p.gerufen.length, v.aufrufe);
      expect(b.lage.p.gesagt.length, Verhandlung.schluss);
      // Wer später noch einmal hereinkommt, spielt aus der gespeicherten Liste nach.
      final wieder = Gerichtslage(v, lauf: 'lauf');
      Zugfolge.ausJson(jsonDecode(jsonEncode(b.folge.alsJson()))).forEach(wieder.wende);
      expect(wieder.p.gewonnen, b.lage.p.gewonnen);
      for (final g in geraete.values) {
        g.folge.dispose();
      }
    }
  });

  test('Führen zwei zugleich, gilt am Ende eine Liste', () {
    final v = alle.first;
    var leiter = '';
    final post = <(String, String)>[];
    final a = _Geraet('a', v, (t) => post.add(('a', t)), () => leiter == '' ? 'a' : leiter);
    final b = _Geraet('b', v, (t) => post.add(('b', t)), () => leiter == '' ? 'b' : leiter);
    a.folge.ziehe(const ['sitz', 'a']);
    b.folge.ziehe(const ['sitz', 'b']);
    leiter = 'a';
    for (var i = 0; i < 3; i++) {
      a.folge.empfange('b', {'hier': b.folge.stand});
      b.folge.empfange('a', {'hier': a.folge.stand});
      while (post.isNotEmpty) {
        final (von, t) = post.removeAt(0);
        (von == 'a' ? b : a).folge.empfange(von, (jsonDecode(t) as Map).cast<String, Object?>());
      }
    }
    expect(b.lage.sitze, const ['a']);
    expect(b.folge.abdruck, a.folge.abdruck);
    expect(b.folge.fassung, 1);
  });
}
