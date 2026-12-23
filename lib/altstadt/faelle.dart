import 'dart:math' as math;

import '../beschattung/auftrag.dart' show Felder, Zeile;
import 'leben.dart';
import 'stadt.dart';

/// Kleine Fälle: Mini-Krimis, die der Rechner immer wieder neu zusammensetzt.
///
/// Etwas ist verschwunden oder geheimnisvoll aufgetaucht. Zeugen haben etwas
/// gesehen, am Ort liegt eine Spur, und auf genau eine Person passt alles. Was
/// auf wen passt, steht nirgends: Man sieht es den Leuten an, oder man kennt sie.

/// Woher ein Hinweis kommt.
enum Quelle { zeuge, spur, schatten }

/// Eine Aussage oder Spur und was sie über die gesuchte Person sagt.
///
/// `art`: `zug` (hat [wert]), `kein` (hat ihn nicht), `ort` (war zu der Zeit in
/// der Gegend [wert]), `entlastet` (war es nicht: [leute]), `gelogen` (will in
/// der Gegend [wert] gewesen sein, und das stimmt nicht; [leute] waren wirklich dort).
class Hinweis {
  const Hinweis({required this.quelle, required this.art, this.wert = '', this.leute = const [], this.von, this.fassung = 0});
  factory Hinweis.ausJson(Map<String, Object?> j) => Hinweis(
    quelle: Quelle.values.byName(j['quelle']! as String),
    art: j['art']! as String,
    wert: j['wert'] as String? ?? '',
    leute: ((j['leute'] as List?) ?? const []).cast(),
    von: j['von'] as String?,
    fassung: j['fassung'] as int? ?? 0,
  );
  final Quelle quelle;
  final String art, wert;
  final List<String> leute;

  /// Wer es erzählt.
  final String? von;

  /// Welche Wortwahl.
  final int fassung;

  Hinweis erzaehltVon(String? wer) => Hinweis(quelle: quelle, art: art, wert: wert, leute: leute, von: wer, fassung: fassung);

  Map<String, Object?> toJson() => {
    'quelle': quelle.name,
    'art': art,
    if (wert.isNotEmpty) 'wert': wert,
    if (leute.isNotEmpty) 'leute': leute,
    'von': ?von,
    'fassung': fassung,
  };

  /// Passt [wer] zu dem Hinweis?
  bool passt(String wer, Steckbrief s, String? alibi) => switch (art) {
    'zug' => s.zuege.contains(wert),
    'kein' => !s.zuege.contains(wert),
    'ort' => alibi == wert,
    'entlastet' => !leute.contains(wer),
    'gelogen' => alibi == wert && !leute.contains(wer),
    _ => throw FormatException('Hinweis $art'),
  };
}

/// Ein Fall, der zu den Akten gelegt ist.
typedef GeloesterFall = ({String vorfall, String taeter, int sterne});

/// Ein Fall, wie er auf dem Tisch liegt, und wie weit man ist.
class KleinerFall {
  KleinerFall({
    required this.nr,
    required this.stufe,
    required this.vorfall,
    required this.klient,
    required this.taeter,
    required this.verdaechtige,
    required this.alibis,
    required this.hinweise,
    required this.zeitNr,
    required this.tag,
    this.einerIrrt = false,
    this.grund = 0,
  });

  factory KleinerFall.ausJson(Map<String, Object?> j) => KleinerFall(
      nr: j['nr']! as int,
      stufe: j['stufe']! as int,
      vorfall: j['vorfall']! as String,
      klient: j['klient']! as String,
      taeter: j['taeter']! as String,
      verdaechtige: (j['verdaechtige']! as List).cast(),
      alibis: (j['alibis']! as Map).cast(),
      hinweise: [for (final h in j['hinweise']! as List) Hinweis.ausJson((h as Map).cast())],
      zeitNr: j['zeitNr']! as int,
      tag: j['tag']! as int,
      einerIrrt: j['einerIrrt'] == true,
      grund: j['grund'] as int? ?? 0,
    )
    ..gehoert.addAll(((j['gehoert'] as List?) ?? const []).cast())
    ..gefragt.addAll(((j['gefragt'] as List?) ?? const []).cast())
    ..gestrichen.addAll(((j['gestrichen'] as List?) ?? const []).cast())
    ..falsch = j['falsch'] as int? ?? 0
    ..hilfen = j['hilfen'] as int? ?? 0;

  final int nr, stufe;
  final String vorfall, klient, taeter;
  final List<String> verdaechtige;

  /// Wo die Verdächtigen gewesen sein wollen: Person → Gegend, `''` zu Hause.
  final Map<String, String> alibis;
  final List<Hinweis> hinweise;

  /// Wann es geschah: 0 Tag, 1 Dämmerung, 2 Abend, jeweils am Tag vor [tag].
  final int zeitNr, tag;

  /// Genau eine Aussage stimmt nicht.
  final bool einerIrrt;
  final int grund;

  /// Nummern der Hinweise, die man kennt; wen man nach dem Alibi gefragt hat;
  /// wen man gestrichen hat.
  final Set<int> gehoert = {};
  final Set<String> gefragt = {}, gestrichen = {};
  int falsch = 0, hilfen = 0;

  int get sterne => math.max(1, 3 - falsch - hilfen);
  bool get allesGehoert => gehoert.length == hinweise.length;

  Map<String, Object?> toJson() => {
    'nr': nr,
    'stufe': stufe,
    'vorfall': vorfall,
    'klient': klient,
    'taeter': taeter,
    'verdaechtige': verdaechtige,
    'alibis': alibis,
    'hinweise': [for (final h in hinweise) h.toJson()],
    'zeitNr': zeitNr,
    'tag': tag,
    'einerIrrt': einerIrrt,
    'grund': grund,
    'gehoert': [...gehoert],
    'gefragt': [...gefragt],
    'gestrichen': [...gestrichen],
    'falsch': falsch,
    'hilfen': hilfen,
  };
}

/// Setzt kleine Fälle zusammen. Jeder ist lösbar: Auf genau eine Person passt
/// alles, und höchstens ein Hinweis bestätigt nur, was man schon weiß.
class Fallwerk {
  Fallwerk(this.stadt);
  final Stadt stadt;

  static const _koepfe = ['hut', 'muetze', 'baske', 'tuch', 'barhaupt'];

  /// Wie schwer der nächste Fall ist, von 1 bis 5.
  static int stufeNach(int geloest) => switch (geloest) {
    < 2 => 1,
    < 5 => 2,
    < 9 => 3,
    < 14 => 4,
    // Danach wechselt es, damit auch leichte Tage kommen.
    _ => const [5, 3, 4, 5, 2, 4][geloest % 6],
  };

  static const _verdaechtige = {1: 5, 2: 6, 3: 7, 4: 8, 5: 9}, _hinweise = {1: 3, 2: 3, 3: 4, 4: 4, 5: 5};

  /// Fall Nummer [nr] aus den Leuten, die man kennt. [warWo] sagt, in welcher
  /// Gegend jemand gestern zu einer Zeit war, `''` heißt zu Hause. [zuletzt]:
  /// was gerade erst dran war, das Jüngste zuerst.
  KleinerFall baue(int nr, {required int stufe, required int tag, required Iterable<String> bekannt, required String Function(String wer, int zeitNr) warWo, List<GeloesterFall> zuletzt = const []}) {
    final r = math.Random(nr * 7919 + 101), leute = [for (final w in bekannt) if (stadt.steckbriefe.containsKey(w)) w];
    // Wer lange nicht dran war, kommt zuerst infrage.
    final neulich = [for (final g in zuletzt.take(leute.length ~/ 2)) g.taeter];
    final reihe = [...leute]..shuffle(r);
    reihe.sort((a, b) => (neulich.contains(a) ? 1 : 0) - (neulich.contains(b) ? 1 : 0));
    final vorfaelle = _frische(leute, [for (final g in zuletzt) g.vorfall]);
    // Geht es mit niemandem auf, wird es leichter.
    for (var s = stufe; s >= 1; s--) {
      for (final taeter in reihe) {
        for (var i = 0; i < 24; i++) {
          // Notfalls darf ein Hinweis nur bestätigen, was man schon weiß.
          final f = _versuche(nr, s, tag, taeter, r, leute, warWo, vorfaelle, blass: 1 + i ~/ 9, ueberzaehlig: i < 15 ? 0 : 1);
          if (f != null) return f;
        }
      }
    }
    throw StateError('Kein Fall aus ${leute.length} Leuten');
  }

  /// Vorfälle, mit denen jemand kommen kann, den man kennt. Was gerade erst dran
  /// war, bleibt weg, solange noch vier andere übrig sind.
  List<Vorfall> _frische(List<String> leute, List<String> zuletzt) {
    final moeglich = [for (final v in stadt.vorfaelle.values) if (v.klient.any(leute.contains)) v], weg = {...zuletzt.take(math.max(0, moeglich.length - 4))};
    return [for (final v in moeglich) if (!weg.contains(v.id)) v];
  }

  KleinerFall? _versuche(int nr, int stufe, int tag, String taeter, math.Random r, List<String> leute, String Function(String, int) warWo, List<Vorfall> moeglich, {required int blass, required int ueberzaehlig}) {
    final v = moeglich[r.nextInt(moeglich.length)];
    if (v.nicht.contains(taeter)) return null;
    final klienten = [for (final k in v.klient) if (k != taeter && leute.contains(k)) k];
    if (klienten.isEmpty) return null;
    final klient = klienten[r.nextInt(klienten.length)];
    final pool = [for (final w in leute) if (w != klient && w != taeter && !v.nicht.contains(w)) w];
    final anzahl = _hinweise[stufe]!, k = math.min(_verdaechtige[stufe]!, pool.length - anzahl + 2);
    if (k < 4) return null;
    final zeitNr = r.nextInt(3), wo = {for (final w in [taeter, ...pool]) w: warWo(w, zeitNr)};
    // Ab Stufe 4 sagt die gesuchte Person nicht, wo sie wirklich war. Sie nennt
    // einen Ort, an dem viele waren, damit es nicht auffällt.
    String? gelogen;
    if (stufe >= 4) {
      final viele = <String, int>{};
      for (final w in pool) {
        if (wo[w]!.isNotEmpty) viele[wo[w]!] = (viele[wo[w]!] ?? 0) + 1;
      }
      final orte = [for (final MapEntry(:key, :value) in viele.entries) if (value >= 3) key];
      if (orte.isEmpty) return null;
      gelogen = wo[taeter] = orte[r.nextInt(orte.length)];
    }
    // Verdächtig ist, wer der gesuchten Person ähnlich sieht oder am selben Ort
    // war. Sonst wäre nach dem ersten Hinweis alles klar.
    final naehe = {for (final w in pool) w: _aehnlich(taeter, w) + r.nextDouble() * 2.5};
    if (gelogen != null || stufe >= 2 && wo[taeter]!.isNotEmpty && r.nextBool()) {
      for (final w in ([for (final w in pool) if (wo[w] == wo[taeter]) w]..shuffle(r)).take(3)) {
        naehe[w] = naehe[w]! + 4;
      }
    }
    pool.sort((a, b) => naehe[b]!.compareTo(naehe[a]!));
    final verdaechtige = [taeter, ...pool.take(k - 1)]..shuffle(r), zeugen = pool.skip(k - 1).toList();
    final alibis = {for (final w in verdaechtige) w: wo[w]!};

    final alle = _moegliche(taeter, verdaechtige, alibis, stufe, gelogen, r);
    final irrt = stufe == 5;
    // Von allen Mischungen, die aufgehen, die mit den spannendsten Hinweisen.
    List<Hinweis>? beste;
    var wert = double.negativeInfinity;
    for (var i = 0; i < 30; i++) {
      final wahl = _ziehe(alle, anzahl, stufe, gelogen, blass, r);
      if (wahl == null) return null;
      final hinweise = irrt ? [...wahl.take(anzahl - 1), ?_irrtum(taeter, verdaechtige, alibis, wahl, r)] : wahl;
      if (hinweise.length < anzahl || hinweise.where((h) => h.quelle != Quelle.spur).length > zeugen.length) continue;
      final w = hinweise.fold(r.nextDouble() * 2, (n, h) => n + _reiz(h));
      if (w > wert && _eindeutig(hinweise, taeter, verdaechtige, alibis, irrt: irrt, ueberzaehlig: ueberzaehlig)) {
        beste = hinweise;
        wert = w;
      }
    }
    if (beste == null) return null;
    // Spuren liegen einfach da, alles andere hat jemand gesehen.
    final offen = [...zeugen]..shuffle(r);
    return KleinerFall(
      nr: nr,
      stufe: stufe,
      vorfall: v.id,
      klient: klient,
      taeter: taeter,
      verdaechtige: verdaechtige..sort((a, b) => _reihe(a).compareTo(_reihe(b))),
      alibis: alibis,
      hinweise: [for (final h in beste) h.quelle == Quelle.spur ? h : h.erzaehltVon(offen.removeLast())]..shuffle(r),
      zeitNr: zeitNr,
      tag: tag,
      einerIrrt: irrt,
      grund: r.nextInt(v.gruende.length),
    );
  }

  /// Wie viel ein Hinweis hergibt: Wissen über die Leute und Alibis mehr als
  /// das, was jemand nicht anhatte.
  static double _reiz(Hinweis h) => switch (h) {
    Hinweis(art: 'ort' || 'gelogen') => 3,
    Hinweis(quelle: Quelle.schatten) => 2.2,
    Hinweis(art: 'zug', :final wert) when wert.startsWith('umgang:') => 3,
    Hinweis(art: 'zug', :final wert) when wert.startsWith('haar:') => 0.6,
    Hinweis(art: 'zug') => 1.8,
    Hinweis(art: 'entlastet') => 0.4,
    _ => 0,
  };

  static bool _istBlass(Hinweis h) => h.art == 'kein' || h.art == 'entlastet';

  /// Dazu gibt es einen Satz.
  bool _erzaehlbar(String zug) => stadt.falltexte.fassungen('zug', zug).isNotEmpty;

  /// Wie viele Züge zwei Leute teilen. Seltene zählen mehr.
  double _aehnlich(String a, String b) {
    final x = stadt.steckbriefe[a]!.zuege, y = stadt.steckbriefe[b]!.zuege;
    return x.intersection(y).fold(0, (n, z) => n + (z.startsWith('umgang:') || z.startsWith('farbe:') ? 1.6 : 1));
  }

  late final _reihenfolge = stadt.leute.keys.toList();
  int _reihe(String w) => _reihenfolge.indexOf(w);

  bool _passt(Hinweis h, String wer, Map<String, String> alibis) => h.passt(wer, stadt.steckbriefe[wer]!, alibis[wer]);

  /// Alle Hinweise, die auf [taeter] passen, mindestens eine andere Person
  /// ausschließen und über die man nicht streiten kann.
  List<Hinweis> _moegliche(String taeter, List<String> leute, Map<String, String> alibis, int stufe, String? gelogen, math.Random r) {
    final s = stadt.steckbriefe[taeter]!;
    bool klar(String zug) => leute.every((w) => !stadt.steckbriefe[w]!.unklar.contains(zug));
    final aus = <Hinweis>[];
    void dazu(Hinweis h) {
      final passen = leute.where((w) => _passt(h, w, alibis)).length;
      if (passen < leute.length && _passt(h, taeter, alibis)) aus.add(h);
    }

    int fassung() => r.nextInt(1 << 16);
    final zuege = {for (final w in leute) ...stadt.steckbriefe[w]!.zuege};
    for (final z in zuege) {
      if (!klar(z)) continue;
      final spur = z.startsWith('farbe:') || z.startsWith('umgang:') || z.startsWith('haar:') || z == 'kind';
      if (s.zuege.contains(z)) {
        if (_erzaehlbar(z)) dazu(Hinweis(quelle: Quelle.zeuge, art: 'zug', wert: z, fassung: fassung()));
        if (spur && stufe >= 2 && stadt.falltexte.hatSpur(z)) dazu(Hinweis(quelle: Quelle.spur, art: 'zug', wert: z, fassung: fassung()));
        if (_koepfe.contains(z) && stufe >= 3) dazu(Hinweis(quelle: Quelle.schatten, art: 'zug', wert: z, fassung: fassung()));
      } else if (const {'brille', 'bart', 'schal', 'hut', 'muetze', 'kind', 'gross'}.contains(z)) {
        dazu(Hinweis(quelle: Quelle.zeuge, art: 'kein', wert: z, fassung: fassung()));
      }
    }
    if (gelogen != null) {
      // Höchstens eine von denen, die wirklich dort waren, wird genannt. Sonst
      // wäre damit schon alles klar.
      final da = [for (final w in leute) if (w != taeter && alibis[w] == gelogen) w]..shuffle(r);
      dazu(Hinweis(quelle: Quelle.zeuge, art: 'gelogen', wert: gelogen, leute: da.take(da.length > 2 ? 1 : 0).toList(), fassung: fassung()));
    } else if (alibis[taeter]!.isNotEmpty && stufe >= 2) {
      dazu(Hinweis(quelle: Quelle.zeuge, art: 'ort', wert: alibis[taeter]!, fassung: fassung()));
    }
    final andere = [for (final w in leute) if (w != taeter) w]..shuffle(r);
    if (andere.length >= 2) dazu(Hinweis(quelle: Quelle.zeuge, art: 'entlastet', leute: andere.take(2).toList(), fassung: fassung()));
    return aus;
  }

  /// Eine bunte Auswahl: höchstens eine Spur, ein Schatten, ein `entlastet`,
  /// kein Zug doppelt, und nur [blass] Mal etwas, das jemand nicht war.
  List<Hinweis>? _ziehe(List<Hinweis> alle, int anzahl, int stufe, String? gelogen, int blass, math.Random r) {
    final wahl = <Hinweis>[], zuege = <String>{};
    if (gelogen != null) {
      final h = alle.where((h) => h.art == 'gelogen').firstOrNull;
      if (h == null) return null;
      wahl.add(h);
    }
    final rest = [...alle]..shuffle(r);
    if (stufe >= 2) {
      // Eine Spur vor Ort soll es fast immer geben, am liebsten eine, bei der
      // man die Leute kennen muss.
      final spuren = [for (final h in rest) if (h.quelle == Quelle.spur) h]..sort((a, b) => _reiz(b).compareTo(_reiz(a)));
      if (spuren.isNotEmpty) {
        final h = spuren[r.nextInt(3) == 0 ? r.nextInt(spuren.length) : 0];
        rest
          ..remove(h)
          ..insert(0, h);
      }
    }
    for (final h in rest) {
      if (wahl.length == anzahl) break;
      final zug = _koepfe.contains(h.wert) ? 'kopf' : (h.wert.isEmpty ? h.art : h.wert);
      if (h.art == 'gelogen' || h.quelle != Quelle.zeuge && wahl.any((x) => x.quelle == h.quelle)) continue;
      if (_istBlass(h) && wahl.where(_istBlass).length >= blass || !zuege.add(zug)) continue;
      wahl.add(h);
    }
    return wahl.length == anzahl ? wahl : null;
  }

  /// Eine Aussage, die auf die gesuchte Person gerade nicht passt.
  Hinweis? _irrtum(String taeter, List<String> leute, Map<String, String> alibis, List<Hinweis> wahl, math.Random r) {
    final s = stadt.steckbriefe[taeter]!, benutzt = {for (final h in wahl) h.wert};
    final zuege = [
      for (final z in {for (final w in leute) ...stadt.steckbriefe[w]!.zuege})
        if (_erzaehlbar(z) && !s.zuege.contains(z) && !benutzt.contains(z) && leute.every((w) => !stadt.steckbriefe[w]!.unklar.contains(z))) z,
    ]..sort();
    if (zuege.isEmpty) return null;
    return Hinweis(quelle: Quelle.zeuge, art: 'zug', wert: zuege[r.nextInt(zuege.length)], fassung: r.nextInt(1 << 16));
  }

  bool _eindeutig(List<Hinweis> h, String taeter, List<String> leute, Map<String, String> alibis, {required bool irrt, required int ueberzaehlig}) {
    if (!eindeutig(h, taeter, leute, alibis, irrt: irrt)) return false;
    // Ein Hinweis, ohne den es genauso klar wäre, ist überzählig.
    return irrt || [for (var i = 0; i < h.length; i++) if (eindeutig([...h]..removeAt(i), taeter, leute, alibis)) i].length <= ueberzaehlig;
  }

  /// Passt alles auf [taeter] und auf niemanden sonst? Mit [irrt] stimmt genau
  /// eine Aussage nicht.
  bool eindeutig(List<Hinweis> h, String taeter, List<String> leute, Map<String, String> alibis, {bool irrt = false}) {
    int daneben(String w) => h.where((x) => !_passt(x, w, alibis)).length;
    return leute.every((w) => (daneben(w) == (irrt ? 1 : 0)) == (w == taeter));
  }
}

/// Die kleinen Fälle im Alltag der Altstadt: wer mit einem wartet, was Zeugen und
/// Verdächtige sagen, und wie er ausgeht.
class Fallbuch {
  Fallbuch(this.leben) : _werk = Fallwerk(leben.stadt);
  final Stadtleben leben;
  final Fallwerk _werk;

  /// So viele Gefallen muss man getan haben, bevor jemand mit einem Fall kommt.
  static const abGefallen = 2;

  Stadt get _stadt => leben.stadt;
  Falltexte get texte => _stadt.falltexte;
  KleinerFall? get fall => leben.stand.fall;
  Vorfall get vorfall => _stadt.vorfaelle[fall!.vorfall]!;
  int get geloest => leben.stand.geloest.length;
  int get sterne => leben.stand.geloest.fold(0, (n, g) => n + g.sterne);

  // --- Ein neuer Fall ---------------------------------------------------------------

  /// Wartet in der Detektei jemand? Nach jedem Fall ist Ruhe, bis sich das Licht ändert.
  bool get wartetJemand => fall == null && leben.stand.erledigt.length >= abGefallen && leben.stand.fallZeit != leben.jetzt;

  /// Wer in den nächsten Tagen auch auf der Straße ist. Sonst sucht man ewig.
  List<String> get _erreichbar {
    final alle = [for (final w in _stadt.steckbriefe.keys) if (leben.kennt(w)) (w, leben.naechstesMal(w)?.tage ?? 99)];
    final bald = [for (final (w, t) in alle) if (t <= 2) w];
    return bald.length >= 9 ? bald : [for (final (w, _) in alle) w];
  }

  KleinerFall? _angebot;

  /// Der Fall, mit dem gerade jemand wartet.
  KleinerFall get angebot {
    final nr = geloest;
    if (_angebot case final a? when a.nr == nr && a.tag == leben.stand.tag) return a;
    return _angebot = _werk.baue(
      nr,
      stufe: Fallwerk.stufeNach(nr),
      tag: leben.stand.tag,
      bekannt: _erreichbar,
      warWo: (wer, zeitNr) => leben.planVon(wer, tage: -1, zeitNr: zeitNr)?.gegend ?? '',
      zuletzt: leben.stand.geloest.reversed.take(_stadt.vorfaelle.length * 2 ~/ 3).toList(),
    );
  }

  /// Jemand erzählt in der Detektei, was geschehen ist.
  Gespraech hoereAn() {
    final a = angebot, v = _stadt.vorfaelle[a.vorfall]!;
    return Gespraech(
      _fuelle(v.anfang, a),
      antworten: [
        Antwort(leben.sprueche.fallAnnehmen, () => _nimmAn(a)),
        Antwort(leben.sprueche.spaeter, () => null, leise: true),
      ],
    );
  }

  Gespraech _nimmAn(KleinerFall a) {
    final s = leben.stand
      ..fall = a
      ..verfolgt = marke;
    _angebot = null;
    final zeugen = [for (final h in a.hinweise) if (h.von case final w?) _name(w)], rat = <String>[leben.sprueche.fallFangAn(_reihe(zeugen))];
    // Neues erklärt Marlies genau einmal.
    void lehre(String was, bool gilt) {
      if (gilt && s.merker.add('fall_lehre_$was')) rat.addAll(texte.fassungen('lehre', was));
    }

    lehre('anfang', true);
    lehre('spur', a.hinweise.any((h) => h.quelle == Quelle.spur));
    lehre('schatten', a.hinweise.any((h) => h.quelle == Quelle.schatten));
    lehre('alibi', a.hinweise.any((h) => h.art == 'ort' || h.art == 'gelogen'));
    lehre('gelogen', a.hinweise.any((h) => h.art == 'gelogen'));
    lehre('irrt', a.einerIrrt);
    leben.gesichert();
    return Gespraech([for (final r in rat) (wer: 'marlies', text: r, wenn: null)]);
  }

  /// Kennung, unter der ein Fall statt eines Gefallens verfolgt wird.
  static const marke = 'kleiner_fall';
  bool get verfolgt => fall != null && (leben.stand.verfolgt == marke || leben.offene.isEmpty);

  /// Hinweise, die noch fehlen, samt ihrer Nummer.
  Iterable<(int, Hinweis)> get fehlende => [for (final (i, h) in (fall?.hinweise ?? const <Hinweis>[]).indexed) if (!fall!.gehoert.contains(i)) (i, h)];

  /// Womit es am besten weitergeht: was jetzt geht, sonst was als Nächstes geht.
  ({Hinweis hinweis, ({int tage, int zeit})? wann})? get naechster {
    ({Hinweis hinweis, ({int tage, int zeit})? wann})? best;
    int rang(({int tage, int zeit})? w) => w == null ? 999 : w.tage * 3 + w.zeit;
    for (final (_, h) in fehlende) {
      final wann = h.von == null ? (tage: 0, zeit: leben.stand.zeit) : leben.naechstesMal(h.von!);
      if (best == null || rang(wann) < rang(best.wann)) best = (hinweis: h, wann: wann);
    }
    return best;
  }

  // --- Fragen -------------------------------------------------------------------------

  (int, Hinweis)? _von(String wer) => fehlende.where((x) => x.$2.von == wer).firstOrNull;

  /// Hat [wer] etwas gesehen, das man noch nicht weiß?
  bool weissEtwas(String wer) => _von(wer) != null;
  bool istVerdaechtig(String wer) => fall?.verdaechtige.contains(wer) ?? false;

  /// Was man [wer] wegen des Falls fragen kann.
  List<Antwort> antworten(String wer) {
    final f = fall, s = leben.sprueche;
    if (f == null) return const [];
    final du = _istKind(wer);
    return [
      if (_von(wer) case (final i, final h)?) Antwort(_text(s.fallGesehen(du), f), () => _sagtAus(i, h)),
      if (istVerdaechtig(wer)) ...[
        if (!f.gefragt.contains(wer)) Antwort(_text(s.fallWoWaren(du), f), () => _alibi(wer)),
        Antwort(s.fallSieWaren(du), () => _beschuldige(wer), leise: true),
      ],
    ];
  }

  bool _istKind(String wer) => _stadt.steckbriefe[wer]?.zuege.contains('kind') ?? false;

  Gespraech _sagtAus(int i, Hinweis h) {
    final f = fall!, b = _stadt.steckbriefe[h.von]!;
    f.gehoert.add(i);
    leben.gesichert();
    return Gespraech(
      [
        (wer: h.von!, text: b.zeuge[(f.nr + i) % b.zeuge.length], wenn: null),
        (wer: h.von!, text: aussage(h), wenn: null),
      ],
      schatten: h.quelle == Quelle.schatten ? h.wert : null,
    );
  }

  /// Der Wortlaut eines Hinweises.
  String aussage(Hinweis h) {
    final alle = switch (h) {
      Hinweis(quelle: Quelle.schatten) => texte.fassungen('schatten'),
      Hinweis(art: 'zug') => texte.fassungen('zug', h.wert),
      Hinweis(art: 'kein') => texte.fassungen('kein', h.wert),
      Hinweis(art: 'gelogen') when h.leute.isNotEmpty => texte.fassungen('gelogen_ausser'),
      _ => texte.fassungen(h.art),
    };
    return _text(alle[h.fassung % alle.length], fall!, h: h);
  }

  /// Der Hinweis in einem Satz, für das Notizbuch.
  String notiz(Hinweis h) => _text(
    texte.notiz(switch (h) {
      Hinweis(art: 'zug') => h.wert,
      Hinweis(art: 'kein') => 'kein:${h.wert}',
      Hinweis(art: 'gelogen') when h.leute.isNotEmpty => 'gelogen_ausser',
      _ => h.art,
    }),
    fall!,
    h: h,
  );

  Gespraech _alibi(String wer) {
    fall!.gefragt.add(wer);
    leben.gesichert();
    return Gespraech([(wer: wer, text: alibi(wer), wenn: null)], antworten: leben.uebliches(wer));
  }

  /// Was [wer] sagt, wo sie oder er war.
  String alibi(String wer) {
    final f = fall!, wo = f.alibis[wer]!, alle = texte.fassungen(wo.isEmpty ? 'zuhause' : 'alibi');
    return _text(alle[(f.nr + f.verdaechtige.indexOf(wer)) % alle.length], f, wo: wo);
  }

  /// Wo [wer] gewesen sein will, in zwei Worten. `null`: noch nicht gefragt.
  String? alibiKurz(String wer) {
    if (!fall!.gefragt.contains(wer)) return null;
    final wo = fall!.alibis[wer]!;
    return wo.isEmpty ? leben.sprueche.fallZuHause : texte.wo(wo);
  }

  // --- Spur am Ort ---------------------------------------------------------------------

  (int, Hinweis)? get spur => fehlende.where((x) => x.$2.quelle == Quelle.spur).firstOrNull;

  /// Die Stelle zum Absuchen, als Handgriff (`docs/HANDGRIFFE.md`).
  Felder spurSzene() {
    final f = fall!, v = vorfall, s = texte.spur(spur!.$2.wert), r = math.Random(f.nr * 31 + 7);
    // Fünf Felder: In einem liegt die Spur unter etwas Breitem, in den anderen
    // liegt Kleinkram, und auch davon ist manches breit genug.
    final plaetze = [(22, 28), (74, 26), (50, 52), (24, 74), (76, 72)]..shuffle(r);
    (int, int) neben((int, int) p) => (p.$1 + r.nextInt(9) - 4, p.$2 + r.nextInt(9) - 4);
    final kram = (_kram[v.grund] ?? _kram['pflaster']!).toList()..shuffle(r), decken = kram.where(_breit.contains).toList();
    final (x, y) = neben(plaetze.first);
    final winzig = const {'faden', 'haar', 'kruemel'}.contains(s['was']);
    return {
      'handgriff': 'nahaufnahme',
      'titel': v.ortsname,
      'auftrag': leben.sprueche.fallSpurAuftrag,
      'grund': v.grund,
      'funde': [
        {'id': 'spur', 'x': x, 'y': y, 'dreh': r.nextInt(360), 'sicht': winzig ? 'lupe' : 'offen', ...s},
      ],
      'dinge': [
        for (final (i, p) in plaetze.skip(1).indexed)
          () {
            final (x, y) = neben(p);
            return {'was': kram[i % kram.length], 'x': x, 'y': y, 'dreh': r.nextInt(360), 'gross': 1.2, 'lose': true};
          }(),
        // Etwas liegt immer halb darüber.
        {'was': decken.last, 'x': x + 2, 'y': y - 2, 'gross': decken.last == 'ahornblatt' ? 1.6 : 1.2, 'dreh': r.nextInt(360), 'lose': true, 'ueber': 'spur'},
      ],
      'streu': _streu[v.grund] ?? const ['kiesel', 'samen'],
      'menge': 8,
    };
  }

  static const _kram = {
    'pflaster': ['ahornblatt', 'kiesel', 'feder', 'zweig', 'laub'],
    'parkett': ['papiere', 'seidenpapier', 'fahrkarte', 'zeitung', 'taschentuch'],
    'dielen': ['ahornblatt', 'zweig', 'fahrkarte', 'feder', 'laub'],
  };
  static const _breit = {'ahornblatt', 'laub', 'papiere', 'zeitung', 'taschentuch'}, _streu = {'parkett': ['samen'], 'gras': ['samen', 'kiesel']};

  Gespraech? spurGefunden() {
    if (spur case (final i, _)?) fall!.gehoert.add(i);
    leben.gesichert();
    return null;
  }

  // --- Streichen, helfen lassen, sich festlegen -------------------------------------------

  void streiche(String wer) {
    final g = fall!.gestrichen;
    if (!g.remove(wer)) g.add(wer);
    leben.gesichert();
  }

  /// Marlies streicht zwei, die es nicht waren. Das kostet einen Stern.
  bool get kannHelfen => fall != null && fall!.hilfen < 2 && _unschuldige.length >= 2;
  List<String> get _unschuldige => [for (final w in fall!.verdaechtige) if (w != fall!.taeter && !fall!.gestrichen.contains(w)) w];

  void hilf() {
    if (!kannHelfen) return;
    final f = fall!;
    f
      ..hilfen += 1
      ..gestrichen.addAll((_unschuldige..shuffle(math.Random(f.nr * 13 + f.hilfen))).take(2))
      ..gestrichen.remove(f.taeter);
    leben.gesichert();
  }

  Gespraech _beschuldige(String wer) {
    final f = fall!, s = leben.sprueche, b = _stadt.steckbriefe[wer]!;
    String fassung(List<String> alle) => alle[(f.nr + f.falsch) % alle.length];
    return Gespraech(
      [(wer: '', text: s.fallSicher(f.allesGehoert), wenn: null)],
      antworten: [
        Antwort(s.fallJa(_istKind(wer)), () {
          if (wer != f.taeter) {
            f
              ..falsch += 1
              ..gestrichen.add(wer);
            leben.gesichert();
            return Gespraech([(wer: wer, text: fassung(b.nein), wenn: null)]);
          }
          return Gespraech([(wer: wer, text: fassung(b.ja), wenn: null), ..._fuelle(vorfall.gruende[f.grund], f)], danach: _ausgang);
        }),
        Antwort(s.fallNochNicht, () => null, leise: true),
      ],
    );
  }

  Gespraech _ausgang() {
    final f = fall!, v = vorfall;
    return Gespraech(
      [(wer: '', text: _text(v.frage, f), wenn: null)],
      antworten: [
        for (final w in v.wahl) Antwort(_text(w.text, f), () => Gespraech(_fuelle(w.folge, f), danach: () => _schliesse(f, v))),
      ],
    );
  }

  Gespraech? _schliesse(KleinerFall f, Vorfall v) {
    if (leben.stand.fall != f) return null;
    final vorher = texte.ruf(geloest).name;
    leben.stand
      ..fall = null
      ..fallZeit = leben.jetzt
      ..geloest.add((vorfall: v.id, taeter: f.taeter, sterne: f.sterne));
    if (leben.stand.verfolgt == marke) leben.stand.verfolgt = null;
    leben.neuigkeiten.add((art: NeuigkeitArt.fall, titel: v.titel, text: ''));
    final ruf = texte.ruf(geloest);
    if (ruf.name != vorher) leben.neuigkeiten.add((art: NeuigkeitArt.ruf, titel: ruf.name, text: ''));
    if (ruf.kleid case final k?) leben.schenkeKleid(k);
    leben.gesichert();
    return null;
  }

  // --- Wörter einsetzen ------------------------------------------------------------------

  String _name(String wer) => _stadt.leute[wer]!.name;

  /// „Frag Herrn Wieland“: der Name, wo er nicht im ersten Fall steht.
  static String gebeugt(String name) => name.startsWith('Herr ') ? 'Herrn${name.substring(4)}' : name;

  String _reihe(List<String> namen) => namen.length < 2 ? namen.join() : '${namen.take(namen.length - 1).join(', ')} ${leben.sprueche.und} ${namen.last}';

  List<Zeile> _fuelle(List<Zeile> zeilen, KleinerFall f) => [
    for (final z in zeilen) (wer: switch (z.wer) { 'klient' => f.klient, 'taeter' => f.taeter, final w => w }, text: _text(z.text, f), wenn: null),
  ];

  /// Nach dem ersten Tag heißt es nicht mehr „gestern“.
  String _wann(KleinerFall f) => texte.fassungen(leben.stand.tag == f.tag ? 'zeit' : 'zeit_neulich')[f.zeitNr];

  String _text(String t, KleinerFall f, {Hinweis? h, String? wo}) => t.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) {
    final wort = switch (m[1]!) {
      'zeit' => _wann(f),
      'wo' => texte.wo(wo ?? h!.wert),
      'namen' => _reihe([for (final w in h!.leute) _name(w)]),
      'taeter' => _name(f.taeter),
      'klient' => _name(f.klient),
      'taeter_n' => gebeugt(_name(f.taeter)),
      'klient_n' => gebeugt(_name(f.klient)),
      final x => throw FormatException('Platzhalter $x'),
    };
    // Am Anfang eines Satzes groß.
    final davor = t.substring(0, m.start).trimRight();
    return davor.isEmpty || RegExp(r'[.!?“”„]$').hasMatch(davor) ? wort[0].toUpperCase() + wort.substring(1) : wort;
  });
}
