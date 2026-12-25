part of 'werkstatt.dart';

/// Ein Hinweis: ob er auf einen Fall zutrifft, was auf dem Zettel steht und wie viel er verrät (null bis eins).
class _Hinweis<F> {
  const _Hinweis(this.text, this.gilt, [this.verraet = 0.5]);
  final String text;
  final bool Function(F fall) gilt;
  final double verraet;
}

/// Nimmt aus lauter wahren Hinweisen so wenige, dass nur [loesung] übrig bleibt. In den unteren
/// Stufen kommen die deutlichen zuerst dran, in den oberen die, über die man nachdenken muss.
List<String> _waehle<F>(Rng r, int s, List<F> faelle, List<_Hinweis<F>> alle) {
  final gewicht = const [-1.2, -0.6, 0.0, 0.5, 1.1][s];
  final reihe = [for (final h in alle) (h, r.nextDouble() + h.verraet * gewicht)]..sort((a, b) => a.$2.compareTo(b.$2));
  final genommen = <_Hinweis<F>>[];
  var rest = faelle;
  for (final (h, _) in reihe) {
    if (rest.length == 1) break;
    final neu = [for (final f in rest) if (h.gilt(f)) f];
    if (neu.length == rest.length) continue;
    genommen.add(h);
    rest = neu;
  }
  // Was sich aus den anderen ergibt, steht nicht auch noch da.
  // Je Fall steht in einer Zahl, welche Hinweise ihn ausschließen: ein Bit für jeden.
  final gegen = Uint32List(faelle.length);
  for (final (i, h) in genommen.indexed) {
    for (var f = 0; f < gegen.length; f++) {
      if (!h.gilt(faelle[f])) gegen[f] |= 1 << i;
    }
  }
  var da = (1 << genommen.length) - 1;
  for (var i = 0; i < genommen.length; i++) {
    final ohne = da & ~(1 << i);
    var offen = 0;
    for (var f = 0; f < gegen.length && offen < 2; f++) {
      if (gegen[f] & ohne == 0) offen++;
    }
    if (offen == 1) da = ohne;
  }
  return [for (final (i, h) in genommen.indexed) if (da & (1 << i) != 0) h.text]..shuffleMit(r);
}

/// Alle Reihenfolgen von 0 bis [n] − 1, bei acht Gästen über vierzigtausend: einmal aufgeschrieben, danach nur noch gelesen.
List<List<int>> _folgen(int n) => _folgenJe[n] ??= _schreibeFolgen(n);
final _folgenJe = <int, List<List<int>>>{};

List<List<int>> _schreibeFolgen(int n) {
  final aus = <List<int>>[], jetzt = <int>[];
  void weiter() {
    if (jetzt.length == n) return aus.add([...jetzt]);
    for (var i = 0; i < n; i++) {
      if (jetzt.contains(i)) continue;
      jetzt.add(i);
      weiter();
      jetzt.removeLast();
    }
  }

  weiter();
  return aus;
}

extension _Denkaufgaben on Werkstatt {
  /// Drei bis sechs Bilder im Dunkeln. Mit der Stufe wird mehr geschlichen, gezögert und nach dem Lichtschalter gesucht.
  Json _blitz(Rng r, int s, Json v) {
    final n = const [3, 4, 4, 5, 6][s], wer = leute.keys.toList()..shuffleMit(r), texte = v['texte']! as Map;
    final arten = const [
      ['gerade', 'gerade', 'zurueck', 'klemmt'],
      ['gerade', 'zurueck', 'klemmt', 'schleicht'],
      ['gerade', 'zurueck', 'klemmt', 'zoegert', 'schleicht'],
      ['zurueck', 'klemmt', 'zoegert', 'schleicht'],
      ['klemmt', 'zoegert', 'schleicht', 'zoegert', 'zurueck'],
    ][s];
    final folge = [for (var i = 0; i < n; i++) i == 0 && s < 2 ? 'gerade' : r.pick(arten)];
    // Dazwischen tastet jemand an der Wand entlang, der gar nicht aufs Bild gehört.
    for (var i = 0; i < const [0, 0, 1, 1, 2][s]; i++) {
      folge.insert(1 + r.nextInt(folge.length - 1), 'sucht');
    }
    var minute = 5 + r.nextInt(20);
    final stunde = 20 + r.nextInt(4), schuhe = {for (final w in wer) w: r.pick(const ['leder', 'gummi', 'absatz', 'schlappen', 'stiefel'])};
    return {
      'anfang': _t(r.pick(v['anfang']! as List)),
      'gaenge': [
        for (final (i, art) in folge.indexed)
          {
            'wer': wer[i % wer.length],
            'name': leute[wer[i % wer.length]]!.name,
            'art': art == 'zurueck' ? 'gerade' : art,
            if (art == 'zurueck') 'zurueck': true,
            'uhr': [stunde, minute += art == 'sucht' ? 0 : 1 + r.nextInt(5)],
            'gang': art == 'schleicht' || art == 'sucht' ? 'socke' : schuhe[wer[i % wer.length]],
            if (art == 'klemmt') 'traegt': 'tasche',
            if (art == 'zoegert') 'traegt': r.pick(const ['handy', '']),
            if (art == 'schleicht') 'traegt': r.pick(s < 3 ? const ['licht'] : const ['licht', '']),
            if (art == 'gerade' && r.nextInt(3) == 0) 'traegt': 'laterne',
            'text': _satz(r.pick(texte[art]! as List), {'A': leute[wer[i % wer.length]]!.name}),
          },
      ],
      'suppe': _t(r.pick(v['suppe']! as List)),
      'falsch': [for (final f in v['falsch']! as List) _t(f)],
    };
  }

  /// Ein Brief aus drei bis fünf zerknüllten Anläufen. Mit der Stufe stehen auf jedem Blatt mehr Sätze, und einmal hat jemand nur
  /// gezeichnet.
  Json _knuell(Rng r, int s, Json v) {
    final wer = leute.keys.toList()..shuffleMit(r), namen = {'A': leute[wer[0]]!.name, 'B': leute[wer[1]]!.name}, frueh = v['frueh']! as List;
    final teile = [r.pick(v['gruss']! as List), ...r.pick(v['briefe']! as List) as List].cast<Map<String, Object?>>(), n = const [3, 4, 4, 5, 5][s];
    final papier = ['karo', 'linie', 'serviette', 'skizze', 'quittung']..shuffleMit(r);
    // Die Frage am Schluss bleibt immer, der Rest bricht nie mitten in der Geschichte ab.
    final wahl = [for (var i = 0; i < n - 1; i++) i, teile.length - 1];
    // Hinter einem Komma geht der Brief klein weiter.
    final klein = _t(teile.first['satz']).endsWith(',');
    String zeile(Object? paar, int i) => i == 1 && klein ? _t(paar) : _satz(paar, namen);
    return {
      'ende': _satz(r.pick(v['ende']! as List), namen),
      'anfang': _satz(r.pick(v['anfang']! as List), namen),
      'reisst': _satz(r.pick(v['reisst']! as List), namen),
      'unterschrift': namen['A'],
      'blaetter': [
        for (final (k, i) in wahl.indexed)
          {
            'id': 'blatt$i',
            'papier': papier[k],
            'text': zeile(teile[i]['satz'], i),
            'gut': _satz(teile[i]['gut'], namen),
            if (i > 0) 'frueh': _satz(frueh[i - 1], namen),
            'falsch': [
              for (final f in ([...teile[i]['falsch']! as List]..shuffleMit(r)).take(s < 2 ? 1 : 2)) {'text': zeile((f as List)[0], i), 'sagt': _satz(f[1], namen)},
            ],
          },
      ],
      if (s > 1) 'fremde': [
        {'id': 'drache', 'papier': 'tuete', 'text': _satz(r.pick(v['fremd']! as List), namen)},
      ],
    };
  }

  /// Vier bis sieben Leute an einem Kabel. Jeder hat einen Wunsch, und zusammen lassen sie genau eine Reihe zu. Mit der Stufe
  /// sagt immer seltener jemand geradeheraus, wo er stehen will.
  Json _kette(Rng r, int s, Json v) {
    final n = const [4, 5, 6, 6, 7][s], wer = (leute.keys.toList()..shuffleMit(r)).take(n).toList(), wuensche = v['wuensche']! as Map;
    // Was an diesem Platz stimmt und auf dieser Stufe gesagt werden darf. Zahlen sind Plätze, von null an.
    List<(String, List<int>)> moeglich(int i) => [
      if (i == 0 && s < 4) ('vorn', []),
      if (i == n - 1 && s < 3) ('hinten', []),
      if (i > 0 && s < 4) ('hinter', [i - 1]),
      if (i < n - 1 && s < 4) ('vor', [i + 1]),
      if (i > 1 && i < n - 1 && s > 0) ('davor', []),
      if (s > 1) for (final k in [i - 1, i + 1]) if (k >= 0 && k < n) ('neben', [k]),
      if (s > 1 && i > 0 && i < n - 1) ('zwischen', r.nextDouble() < 0.5 ? [i - 1, i + 1] : [i + 1, i - 1]),
      if (s > 2) for (var k = 0; k < i - 1; k++) ('spaeter', [k]),
      if (s > 2) for (var k = i + 2; k < n; k++) ('frueher', [k]),
      if (s > 2 && i > 0) ('nichtvorn', []),
    ];
    late List<(String, List<int>)> wahl;
    for (var mal = 0; ; mal++) {
      wahl = [for (var i = 0; i < n; i++) r.pick(moeglich(i))];
      // Kommt lange nichts Eindeutiges heraus, sagt einer nach dem anderen klar, hinter wem er steht.
      for (var i = 0; i < n && i < mal ~/ 40; i++) {
        wahl[i] = i == 0 ? ('vorn', []) : ('hinter', [i - 1]);
      }
      if (kettenReihen(n, wahl) == 1) break;
    }
    final falsch = [...v['falsch']! as List]..shuffleMit(r);
    return {
      'bild': 'kabel',
      'anfang': _t(r.pick(v['anfang']! as List)),
      'leute': [
        for (final (i, (art, mit)) in wahl.indexed)
          {
            'id': wer[i],
            'name': leute[wer[i]]!.name,
            'regel': [art, ...mit],
            'wunsch': _satz(r.pick(wuensche[art]! as List), {'A': leute[wer[i]]!.name, 'Z': _zahl(i), if (mit.isNotEmpty) 'B': leute[wer[mit.first]]!.name, if (mit.length > 1) 'C': leute[wer[mit[1]]]!.name}),
            'falsch': _satz(falsch[i % falsch.length], {'A': leute[wer[i]]!.name}),
          },
      ],
    };
  }

  /// Eine Schlange, ein Rennen, eine Ankunft: `fall[i]` ist der Platz des i-ten Namens.
  Json _reihe(Rng r, int s, Json v) {
    final spiel = r.pick(v['spiele']! as List) as Json, n = const [4, 5, 5, 6, 6][s];
    final namen = (spiel['wer'] == 'leute' ? [for (final p in leute.values) p.name] : [for (final w in spiel['wer']! as List) _t(w)])..shuffleMit(r);
    String satz(String was, int a, [int b = 0]) => _satz(spiel[was], {'A': namen[a], 'B': namen[b], 'an': _an(a)});
    final hinweise = <_Hinweis<List<int>>>[
      for (var a = 0; a < n; a++) ...[
        if (a > 0 && a < n - 1) _Hinweis(satz('rand', a), (f) => f[a] > 0 && f[a] < n - 1, 0.3),
        _Hinweis(satz('stelle', a), (f) => f[a] == a, 1),
        for (var b = 0; b < n; b++) ...[
          if (a == b + 1) _Hinweis(satz('direkt', a, b), (f) => f[a] == f[b] + 1, 0.7),
          if (a < b) _Hinweis(satz('vor', a, b), (f) => f[a] < f[b], 0.2),
          if ((a - b).abs() == 1) _Hinweis(satz('neben', a, b), (f) => (f[a] - f[b]).abs() == 1, 0.4),
          if ((a - b).abs() == 2) _Hinweis(satz('eins', a, b), (f) => (f[a] - f[b]).abs() == 2, 0.4),
          if ((a - b).abs() == 3) _Hinweis(satz('zwei', a, b), (f) => (f[a] - f[b]).abs() == 3, 0.5),
        ],
      ],
    ];
    return {
      'text': [_t(spiel['text'])],
      'teile': [for (var i = 0; i < n; i++) namen[i]],
      'hinweise': _waehle(r, s, _folgen(n), hinweise),
    };
  }

  /// Wem gehört was: `fall[i]` ist die Sache der i-ten Person.
  Json _gitter(Rng r, int s, Json v) {
    final d = r.pick(v['dinge']! as List) as Json, n = const [4, 4, 5, 6, 6][s];
    final farben = d['farben']! as List, arten = d['arten']! as List;
    final sachen = ([for (var f = 0; f < farben.length; f++) for (var a = 0; a < arten.length; a++) (f, a)]..shuffleMit(r)).take(n).toList();
    final namen = [for (final p in leute.values) p.name]..shuffleMit(r);
    Object? farbe(int i, int feld) => (farben[sachen[i].$1] as List)[feld];
    Object? art(int i, int feld) => (arten[sachen[i].$2] as List)[feld];
    String satz(Object? muster, int a, [int b = 0, Map<String, String> mehr = const {}]) => _satz(muster, {'A': namen[a], 'B': namen[b], ...mehr});
    String ding(int i) => '${_t(farbe(i, 1))} ${_t(art(i, 1))}';
    final hinweise = <_Hinweis<List<int>>>[
      for (var a = 0; a < n; a++) ...[
        _Hinweis(satz(d['ist'], a, 0, {'f': _t(farbe(a, 2))}), (f) => sachen[f[a]].$1 == sachen[a].$1, 0.9),
        _Hinweis(satz(d['hat'], a, 0, {'a': _t(art(a, 2))}), (f) => sachen[f[a]].$2 == sachen[a].$2, 0.7),
        for (var x = 0; x < farben.length; x++)
          if (x != sachen[a].$1) _Hinweis(satz(d['nicht'], a, 0, {'f': _t((farben[x] as List)[2])}), (f) => sachen[f[a]].$1 != x, 0.4),
        for (var b = 0; b < n; b++) ...[
          if (a < b && sachen[a].$1 == sachen[b].$1) _Hinweis(satz(d['farbgleich'], a, b), (f) => sachen[f[a]].$1 == sachen[f[b]].$1, 0.3),
          if (a < b && sachen[a].$2 == sachen[b].$2) _Hinweis(satz(d['artgleich'], a, b), (f) => sachen[f[a]].$2 == sachen[f[b]].$2, 0.2),
          if (a < b)
            for (var c = 0; c < n; c++) _Hinweis(satz(v[c == a || c == b ? 'oder' : 'weder'], a, b, {'ding': ding(c)}), c == a || c == b ? (f) => f[a] == c || f[b] == c : (f) => f[a] != c && f[b] != c, 0.4),
        ],
      ],
    ];
    // Die Namen stehen in ihrer gewohnten Folge auf der Wand, sonst sähe man, wer zuletzt gezogen wurde.
    final ordnung = [for (var i = 0; i < n; i++) i]..sort((a, b) => namen[a].compareTo(namen[b]));
    return {
      'text': [_t(d['text'])],
      'links': [for (final i in ordnung) namen[i]],
      'rechts': [for (final i in ordnung) '${_t(farbe(i, 0))}, ${_t(art(i, 0))}'],
      'hinweise': _waehle(r, s, _folgen(n), hinweise),
    };
  }

  Json _zuordnen(Rng r, int s, Json v) {
    final satz = r.pick(v['saetze']! as List) as Json, paare = [...satz['paare']! as List]..shuffleMit(r);
    final wahl = [for (final p in paare.take(4 + s)) ((p as List)[sprache == 'de' ? 0 : 1] as List).cast<String>()];
    return {
      'text': [_t(satz['text'])],
      'links': [for (final p in wahl) p[0]],
      'rechts': [for (final p in wahl) p[1]],
    };
  }

  /// Wer sagt die Wahrheit? Ein Fall ist je Person wahr oder nicht.
  Json _auswahl(Rng r, int s, Json v) {
    final n = const [3, 4, 4, 5, 6][s], namen = [for (final p in leute.values) p.name]..shuffleMit(r);
    final faelle = [for (var z = 0; z < 1 << n; z++) [for (var i = 0; i < n; i++) z >> i & 1 == 1]];
    int luegner(List<bool> f) => f.where((x) => !x).length;
    for (;;) {
      final sagt = <(String, bool Function(List<bool>))>[];
      for (var i = 0; i < n; i++) {
        final andere = [for (var k = 0; k < n; k++) if (k != i) k]..shuffleMit(r), a = andere[0], b = andere[1];
        final zwei = {'A': namen[a], 'B': namen[b]}, zahl = 1 + r.nextInt(n - 1);
        // Nur mit „lügt“ und „ist ehrlich“ ginge es immer auch genau andersherum auf.
        sagt.add(switch (r.nextInt(s < 2 ? 7 : 9)) {
          0 || 1 => (_satz(v['luegt'], zwei), (f) => !f[a]),
          2 || 3 => (_satz(v['ehrlich'], zwei), (f) => f[a]),
          7 => (zahl == 1 ? _t(v['einer']) : _satz(v['zahl'], {'n': _zahl(zahl)}), (f) => luegner(f) == zahl),
          4 => (_satz(v['beide'], zwei), (f) => f[a] && f[b]),
          5 || 6 => (_satz(v['keiner'], zwei), (f) => !f[a] && !f[b]),
          _ => (_satz(v['entweder'], zwei), (f) => f[a] != f[b]),
        });
      }
      final passt = faelle.where((f) => [for (var i = 0; i < n; i++) sagt[i].$2(f) == f[i]].every((x) => x)).take(2).toList();
      if (passt.length != 1 || luegner(passt.single) == 0 || luegner(passt.single) == n || {for (final x in sagt) x.$1}.length < n) continue;
      return {
        'text': [_t(r.pick(v['text']! as List))],
        'optionen': [for (var i = 0; i < n; i++) _satz(v['sagt'], {'A': namen[i], 'x': sagt[i].$1})],
        'loesung': [for (var i = 0; i < n; i++) if (passt.single[i]) i],
      };
    }
  }

  /// Der Zahlencode aus Sätzen über seine Zahlen.
  Json _schloss(Rng r, int s, Json v) {
    final n = s < 2 ? 3 : 4;
    final faelle = [
      for (var z = 0; z < (n == 3 ? 1000 : 10000); z++) [for (var i = n - 1, q = z; i >= 0; i--, q ~/= 10) q % 10].reversed.toList(),
    ];
    for (;;) {
      final code = faelle[r.nextInt(faelle.length)];
      if (code.toSet().length < n - 1 || code.every((z) => z == 0)) continue;
      int summe(List<int> f) => f.fold(0, (a, b) => a + b);
      bool steht(List<int> f, int i, bool Function(int a, int b) besser) => [for (var k = 0; k < n; k++) if (k != i) besser(f[i], f[k])].every((x) => x);
      String satz(String was, [int a = 0, int b = 0, int zahl = 0]) => _satz(v[was], {'a': _stelle(a), 'b': _stelle(b), 'an': _an(a), 'n': _zahl(zahl)});
      final gesamt = summe(code);
      final hinweise = <_Hinweis<List<int>>>[
        if (gesamt < 13) _Hinweis(satz('summe', 0, 0, gesamt), (f) => summe(f) == gesamt, 0.4),
        if (code.toSet().length == n) _Hinweis(satz('verschieden'), (f) => f.toSet().length == n, 0.1),
        for (var a = 0; a < n; a++) ...[
          _Hinweis(satz(code[a].isEven ? 'gerade' : 'ungerade', a), (f) => f[a].isEven == code[a].isEven, 0.3),
          if (steht(code, a, (x, y) => x > y)) _Hinweis(satz('groesste', a), (f) => steht(f, a, (x, y) => x > y), 0.3),
          if (steht(code, a, (x, y) => x < y)) _Hinweis(satz('kleinste', a), (f) => steht(f, a, (x, y) => x < y), 0.3),
          if (code[a] < 4) _Hinweis(satz('unter', a, 0, code[a] + 1), (f) => f[a] <= code[a], 0.8),
          if (code[a] > 5) _Hinweis(satz('ueber', a, 0, code[a] - 1), (f) => f[a] > code[a] - 1, 0.8),
          for (var b = 0; b < n; b++)
            if (a != b) ...[
              if (code[b] > 0 && code[a] == 2 * code[b]) _Hinweis(satz('doppelt', a, b), (f) => f[a] == 2 * f[b], 0.5),
              if (code[a] > code[b]) _Hinweis(satz('groesser', a, b, code[a] - code[b]), (f) => f[a] - f[b] == code[a] - code[b], 0.5),
              if (a < b && code[a] == code[b]) _Hinweis(satz('gleich', a, b), (f) => f[a] == f[b], 0.4),
              if (a < b && code[a] + code[b] < 13) _Hinweis(satz('paar', a, b, code[a] + code[b]), (f) => f[a] + f[b] == code[a] + code[b], 0.4),
            ],
        ],
      ];
      if (faelle.where((f) => hinweise.every((h) => h.gilt(f))).length != 1) continue;
      final zettel = _waehle(r, s, faelle, hinweise);
      if (zettel.length > 6) continue;
      return {
        'text': [_t(r.pick(v['text']! as List))],
        'hinweise': zettel,
        'loesung': code.join(),
        'grund': r.pick(const ['dielen', 'metall', 'leinen', 'parkett']),
      };
    }
  }

  /// Wer sitzt wo: `fall[i]` ist der Stuhl des i-ten Gasts. Gezählt wird im Uhrzeigersinn, oben links ist null.
  Json _tischordnung(Rng r, int s, Json v) {
    final (oben, rechts) = const [(2, 1), (3, 0), (3, 0), (3, 1), (4, 0)][s];
    final n = 2 * oben + rechts;
    final gaeste = ([...leute.keys]..shuffleMit(r)).take(n).toList();
    bool neben(int a, int b) {
      final (k, g) = a < b ? (a, b) : (b, a);
      return g == k + 1 && (rechts == 1 || k != oben - 1);
    }

    int? gegenueber(int x) => rechts == 1 && x == oben ? null : n - 1 - x;
    final marken = ([...v['marken']! as List]..shuffleMit(r)).take(2).cast<List<Object?>>().toList();
    // Beide Schilder stehen oben: Unten liegen auf dem Handy die Gäste davor.
    final bei = [
      [0],
      [oben - 1],
    ];
    final plan = [for (var i = 0; i < n; i++) i]..shuffleMit(r);
    final regeln = <String, Json>{};
    _Hinweis<List<int>> regel(String art, List<int> wer, bool Function(List<int>) gilt, double verraet, [int marke = 0]) {
      final namen = [for (final w in wer) leute[gaeste[w]]!.name];
      final mitMarke = art == 'bei' || art == 'nichtbei';
      final text = _satz(v[art], {'A': namen[0], if (namen.length > 1) 'B': namen[1], if (namen.length > 2) 'C': namen[2], 'wo': _t(marken[marke][2])});
      regeln[text] = {'art': art, 'wer': [for (final w in wer) gaeste[w], if (mitMarke) marken[marke][0]], 'text': text};
      return _Hinweis(text, gilt, verraet);
    }

    final hinweise = <_Hinweis<List<int>>>[
      for (var a = 0; a < n; a++) ...[
        for (var m = 0; m < 2; m++)
          if (bei[m].contains(plan[a])) regel('bei', [a], (f) => bei[m].contains(f[a]), 0.9, m) else regel('nichtbei', [a], (f) => !bei[m].contains(f[a]), 0.3, m),
        for (var b = 0; b < n; b++) ...[
          if (a < b && neben(plan[a], plan[b])) regel('neben', [a, b], (f) => neben(f[a], f[b]), 0.5),
          if (a < b && !neben(plan[a], plan[b])) regel('nicht', [a, b], (f) => !neben(f[a], f[b]), 0.1),
          if (a < b && gegenueber(plan[a]) == plan[b]) regel('gegenueber', [a, b], (f) => gegenueber(f[a]) == f[b], 0.6),
          for (var c = b + 1; c < n; c++)
            if (a != b && a != c && neben(plan[a], plan[b]) && neben(plan[a], plan[c])) regel('zwischen', [a, b, c], (f) => neben(f[a], f[b]) && neben(f[a], f[c]), 0.7),
        ],
      ],
    ];
    return {
      'oben': oben,
      'unten': oben,
      'rechts': rechts,
      'gaeste': [for (final g in gaeste) {'id': g}],
      'marken': [for (var m = 0; m < 2; m++) {'id': marken[m][0], 'name': _t(marken[m][1]), 'bei': bei[m]}],
      'regeln': [for (final t in _waehle(r, s, _folgen(n), hinweise)) regeln[t]],
      'loesung': {for (var i = 0; i < n; i++) gaeste[i]: plan[i]},
    };
  }
}

/// Wie viele Reihen aus [n] Leuten alle [wuensche] erfüllen. Mehr als zwei zählt niemand.
int kettenReihen(int n, List<(String, List<int>)> wuensche) {
  final platz = List.filled(n, -1);
  bool passt(int i) {
    final (art, mit) = wuensche[i];
    final p = platz[i], b = mit.isEmpty ? 0 : platz[mit.first], c = mit.length < 2 ? 0 : platz[mit[1]];
    // Fehlt noch jemand, wird später gefragt.
    if (p < 0 || b < 0 || c < 0) return true;
    return switch (art) {
      'vorn' => p == 0,
      'hinten' => p == n - 1,
      'hinter' => p == b + 1,
      'vor' => p == b - 1,
      'davor' => p == i,
      'neben' => (p - b).abs() == 1,
      'zwischen' => (p - b).abs() == 1 && (p - c).abs() == 1,
      'spaeter' => p > b,
      'frueher' => p < b,
      'nichtvorn' => p > 0,
      _ => throw ArgumentError(art),
    };
  }

  var zahl = 0;
  void setze(int p) {
    if (zahl > 1) return;
    if (p == n) {
      zahl++;
      return;
    }
    for (var i = 0; i < n; i++) {
      if (platz[i] >= 0) continue;
      platz[i] = p;
      if ([for (var k = 0; k < n; k++) k].every(passt)) setze(p + 1);
      platz[i] = -1;
    }
  }

  setze(0);
  return zahl;
}
