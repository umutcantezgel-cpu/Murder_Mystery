part of 'werkstatt.dart';

/// Aufgaben unter freiem Himmel und in Gesellschaft: locken, blinken, angeln, versteigern, stillhalten.
extension _Draussen on Werkstatt {
  /// Eine Wiese mit so vielen Löwenzahnblättern, wie man mit etwas Überlegung braucht.
  Json _locken(Rng r, int s, Json v) {
    final (breite, hoehe) = const [(6, 7), (7, 8), (8, 9), (9, 10), (9, 11)][s];
    final beeren = const [0, 1, 2, 4, 6][s];
    final (kurz, lang) = const [(3, 4), (4, 5), (5, 7), (7, 9), (9, 13)][s];
    List<int>? weg(List<List<String>> feld) => LockenSpiel({'feld': [for (final z in feld) z.join()]}).weg();
    var beste = const <List<String>>[];
    var laengste = 0;
    for (var versuch = 0; versuch < 40 || beste.isEmpty; versuch++) {
      final feld = List.generate(hoehe, (_) => List.filled(breite, '.'));
      // Was im Weg steht, wächst in kleinen Büscheln.
      final hindernisse = (breite * hoehe * (0.2 + r.nextDouble() * 0.08)).round();
      for (var i = 0; i < hindernisse;) {
        final was = r.pick(const ['n', 'n', 's', 's', 'b', 'w']);
        var x = r.nextInt(breite), y = r.nextInt(hoehe);
        for (var k = 1 + r.nextInt(3); k > 0; k--, i++) {
          feld[y][x] = was;
          r.nextInt(2) == 0 ? x = (x + 1).clamp(0, breite - 1) : y = (y + 1).clamp(0, hoehe - 1);
        }
      }
      feld[r.nextInt(2)][r.nextInt(breite)] = 'A';
      feld[hoehe - 1][r.nextInt(breite)] = 'Z';
      var jetzt = weg(feld)?.length ?? 0;
      if (jetzt == 0 || jetzt > lang) continue;
      // Jede Erdbeere kommt dorthin, wo sie den längsten Umweg macht.
      for (var i = 0; i < beeren; i++) {
        (int, int)? hin;
        var umweg = 0;
        for (var k = 0; k < 14; k++) {
          final x = r.nextInt(breite), y = r.nextInt(hoehe);
          if (feld[y][x] != '.') continue;
          feld[y][x] = 'e';
          final n = weg(feld)?.length ?? 0;
          feld[y][x] = '.';
          if (n >= jetzt && n <= lang && n > umweg) (hin, umweg) = ((x, y), n);
        }
        if (hin == null) continue;
        feld[hin.$2][hin.$1] = 'e';
        jetzt = umweg;
      }
      if (jetzt > laengste) (beste, laengste) = (feld, jetzt);
      if (laengste >= kurz) break;
    }
    return {'feld': [for (final z in beste) z.join()], 'blaetter': laengste + const [4, 3, 3, 2, 2][s], 'name': _t(r.pick(v['namen']! as List))};
  }

  Json _blinken(Rng r, int s, Json v) {
    final laenge = const [3, 4, 4, 5, 6][s], kurz = const [0, 2, 3, 4, 5][s];
    int gross(Json g, String was) => _t(g[was]).length;
    final alle = [...(v['gespraeche']! as List).cast<Json>()]..shuffleMit(r);
    final passend = [for (final g in alle) if (gross(g, 'sende') <= laenge && gross(g, 'sende') >= kurz) g];
    return {
      'schritte': [
        for (final g in passend.take(const [1, 1, 2, 2, 3][s])) ...[
          {'sende': _t(g['sende']), 'text': _t(g['dann'])},
          {'lies': _t(g['lies']), 'text': _t(g['antwort'])},
        ],
      ],
    };
  }

  Json _magnet(Rng r, int s, Json v) {
    final alle = [...(v['dinge']! as List).cast<List<Object?>>()]..shuffleMit(r);
    final zahl = const [3, 4, 5, 6, 7][s], gesucht = const [1, 2, 2, 3, 3][s], schwer = const [1, 2, 3, 3, 3][s];
    // Unter dem Gesuchten ist immer etwas so Schweres, wie die Stufe es zulässt.
    final muss = [alle.firstWhere((d) => d[1] == schwer)];
    muss.addAll([for (final d in alle) if (d != muss.first && (d[1]! as num) <= schwer) d].take(gesucht - 1));
    final rest = [for (final d in alle) if (!muss.contains(d)) d].take(zahl - gesucht);
    final funde = [...muss, ...rest]..shuffleMit(r);
    final namen = [for (final d in muss) _t(d[2])];
    return {
      'auftrag': _satz(v['gesucht'], {'dinge': namen.length == 1 ? namen.single : '${namen.take(namen.length - 1).join(', ')} ${sprache == 'de' ? 'und' : 'and'} ${namen.last}'}),
      'funde': [
        for (final (i, d) in funde.indexed)
          {
            'id': d[0],
            'was': d[0],
            'schwer': d[1],
            'text': _t(d[3]),
            'x': (8 + 84 * (i + 0.5 + (r.nextDouble() - 0.5) * 0.4) / zahl).round(),
            // Manches hängt im Kraut, statt auf dem Grund zu liegen.
            'tief': s > 0 && r.nextInt(4) == 0 ? 58 + r.nextInt(24) : 95,
            if (muss.contains(d)) 'muss': true,
          },
      ],
    };
  }

  /// Ein Saal voller Stammgäste, die alle etwas mit den Händen machen.
  Json _gebote(Rng r, int s, Json v) {
    const gesten = ['karte', 'nase', 'winken', 'faecher', 'buch', 'strecken', 'niesen'];
    final wer = leute.keys.toList()..shuffleMit(r);
    final sprueche = (v['sprueche']! as Map).cast<String, List<Object?>>(), proteste = v['proteste']! as Json;
    final start = 50 * (1 + r.nextInt(8));
    var preis = start;
    String? zuletzt;
    final gebote = <Json>[];
    while (gebote.length < const [3, 4, 5, 6, 7][s]) {
      final bieter = s > 1 && r.nextInt(4) == 0 ? 'bild' : r.pick(wer);
      // Niemand überbietet sich selbst.
      if (bieter == zuletzt) continue;
      zuletzt = bieter;
      final geste = bieter == 'bild' ? 'finger' : r.pick(gesten);
      final andere = [for (final w in wer) if (w != bieter) w]..shuffleMit(r);
      final zappeln = const [1, 2, 3, 4, 5][s], schauen = const [0, 0, 1, 1, 2][s];
      gebote.add({
        'wer': bieter,
        'geste': geste,
        'preis': preis += 50 * (1 + r.nextInt(3)),
        'nebenbei': [for (final w in andere.take(zappeln)) {'wer': w, 'geste': r.pick(gesten)}],
        'schauen': andere.skip(zappeln).take(schauen).toList(),
        'text': _satz(r.pick(sprueche[geste]!), {'A': leute[bieter]?.name ?? ''}),
      });
    }
    return {
      'start': start,
      'leute': wer,
      'gebote': gebote,
      'proteste': [for (final p in proteste.entries) {'wer': p.key, 'text': _t(p.value)}],
    };
  }

  Json _stille(Rng r, int s, Json v) {
    final momente = [...v['momente']! as List]..shuffleMit(r);
    return {
      'weile': const [3.5, 4.0, 4.5, 5.0, 5.5][s],
      'momente': [
        for (final m in [...momente.take(2 + s), r.pick(v['zuletzt']! as List)].cast<Json>()) {'text': _t(m['text']), 'knopf': _t(m['knopf'])},
      ],
    };
  }
}
