import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../app/einmal.dart';
import '../ohrenzeuge/band.dart' show Satz;
import '../ohrenzeuge/wuerfel.dart' show Glueck;
import '../puppenhaus/tage.dart';
import 'kurzplan.dart';
import 'stueck.dart';
import 'tisch.dart' show Dinge;

/// Woran man jemanden erkennt: wie er geht, was er bei sich hat, womit er kommt, wie er klopft.
enum Merkmal { gang, mit, fort, rein }

class Verdaechtiger {
  Verdaechtiger(this.id, this.stimme, this.name, this.gaenge);
  final String id, stimme;
  final Satz name;
  final List<String> gaenge;
  final List<Rede> ist = [], nein = [], ja = [];

  /// Was er über [Merkmal.mit], [Merkmal.fort] und [Merkmal.rein] erzählt.
  final Map<Merkmal, Map<String, Rede>> erzaehlt = {for (final m in Merkmal.values.skip(1)) m: {}};

  List<String> werte(Merkmal m) => m == Merkmal.gang ? gaenge : erzaehlt[m]!.keys.toList();
}

class Tat {
  Tat(this.id, this.titel, this.einsatz);
  final String id;
  final Satz titel;
  final Einsatzzeile einsatz;
  late final Rede ansage, ort, fund;
}

typedef _Merkmale = Map<Merkmal, String>;

/// „Nebel in drei Minuten“: Aus `content/auf_sendung/kurz.txt` wird zu jeder Nummer eine eigene kurze Folge. Nachts hört
/// man jemanden kommen und etwas mitnehmen, danach erzählen drei Verdächtige, wie sie klingen. Genau einer passt.
class Kurzbuch {
  Kurzbuch._(this.leute, this.taten, this.wetter, this._rot, this._becken);
  final List<Verdaechtiger> leute;
  final List<Tat> taten;
  final List<(Einsatzzeile, Einsatzzeile)> wetter;
  final Map<String, List<Einsatzzeile>> _rot;

  /// Sätze, die in jeden Fall passen, nach ihrer Art (`nacht`, `herein`, `grund stock`, `vor 3` …).
  final Map<String, List<Rede>> _becken;

  static final _alles = Einmal<Kurzbuch>();
  static Future<Kurzbuch> laden([AssetBundle? b]) => _alles.hole(() => (b ?? rootBundle).loadString('content/auf_sendung/kurz.txt').then(lies));

  /// Nummern ab hier gehören den kurzen Folgen; darunter liegen die zehn großen.
  static const _tage = 1000000, _lose = 2000000;
  static bool istKurz(int nr) => nr >= _tage;

  /// Ein Fall, den sich jemand ausgedacht hat ([Kurzplan]).
  static bool istEigen(int nr) => nr >= Kurzplan.ab;

  /// Die Sendung von heute, für alle dieselbe: montags leicht, am Wochenende schwer.
  static int desTages(DateTime tag) => _tage + DateTime.utc(tag.year, tag.month, tag.day).difference(DateTime.utc(2026, 1, 5)).inDays;
  static int lose(int saat) => _lose + saat % 900000;

  /// Unter diesem Namen liegen die Sterne eines Tages im Spielstand; lose Folgen haben keinen.
  static String? tag(int nr) => nr < _lose ? Nachtkalender.kennung(DateTime(2026, 1, 5 + nr - _tage)) : null;

  /// 1: Gang und Mitgebrachtes. 2: dazu, womit er kam. 3: dazu, wie er klopft, und jeder andere weicht nur in einem ab.
  static int stufe(int nr) => nr < _lose ? const [1, 1, 2, 2, 2, 3, 3][(nr - _tage) % 7] : 1 + nr % 3;

  static Kurzbuch lies(String text) {
    final leute = <Verdaechtiger>[], taten = <Tat>[], wetter = <(Einsatzzeile, Einsatzzeile)>[], rot = <String, List<Einsatzzeile>>{}, becken = <String, List<Rede>>{};
    for (final z in Programm.zeilen(text)) {
      final t = z.split(' | '), w = t.first.split(' ');
      switch (w.first) {
        case 'wer':
          leute.add(Verdaechtiger(w[1], w[2], Satz(t[1], t[2]), w.sublist(4)));
        case 'tat':
          taten.add(Tat(w[1], Satz(t[1], t[2]), Programm.einsatz('${w[2]} ${w[3]} | ${t[3]} | ${t[4]}')));
        case 'wetter':
          wetter.add((Programm.einsatz('${w[1]} an | ${t[1]} | ${t[2]}'), Programm.einsatz('${w[1]} aus | ${t[3]} | ${t[4]}')));
        case 'rot':
          // `rot mit wecker an`: Das Ding ist der Wert. `rot rein zwei knoechel 2`: Der Wert steht davor.
          final kurz = w.length < 5;
          final wie = w[1] == 'frei' ? 'frei' : (kurz ? '${w[2]} ${w[3]}' : '${w[3]} ${w[4]}');
          (rot[w[1] == 'frei' ? 'frei' : '${w[1]} ${w[2]}'] ??= []).add(Programm.einsatz('$wie | ${t[1]} | ${t[2]}'));
        default:
          final kopf = z.substring(0, z.indexOf(':')).split(' '), rede = Programm.rede(z.substring(z.indexOf(':') - kopf.last.length)), art = kopf.first;
          final wer = leute.where((v) => v.id == kopf.last).firstOrNull;
          switch (art) {
            case 'ist':
              wer!.ist.add(rede);
            case 'nein':
              wer!.nein.add(rede);
            case 'ja':
              wer!.ja.add(rede);
            case 'mit' || 'fort' || 'rein':
              wer!.erzaehlt[Merkmal.values.byName(art)]![kopf[1]] = rede;
            case 'titel':
              taten.last.ansage = rede;
            case 'ort':
              taten.last.ort = rede;
            case 'fund':
              taten.last.fund = rede;
            default:
              (becken[kopf.sublist(0, kopf.length - 1).join(' ')] ??= []).add(rede);
          }
      }
    }
    return Kurzbuch._(leute, taten, wetter, rot, becken);
  }

  /// Was rot dasteht, wenn jemand so klingt.
  Einsatzzeile rot(Merkmal m, String wert) => _rot['${m.name} $wert']!.first;

  /// Alles, was jemand sagen kann.
  Iterable<Rede> get reden => [
        for (final v in leute) ...[...v.ist, for (final e in v.erzaehlt.values) ...e.values, ...v.nein, ...v.ja],
        for (final t in taten) ...[t.ansage, t.ort, t.fund],
        ..._becken.values.expand((l) => l),
      ];

  /// Wer als Täter in Frage kommt, wenn man nur auf [an] hört.
  static Iterable<int> _passt(List<_Merkmale> alle, _Merkmale t, Iterable<Merkmal> an) => [for (final (i, x) in alle.indexed) if (an.every((m) => x[m] == t[m])) i];

  /// [unter] steht über dem Manuskript, wenn den Fall jemand geschrieben hat.
  Folge folge(int nr, {Satz unter = Satz.leer}) {
    if (Kurzplan.lies(nr, this) case final plan?) return _ausPlan(nr, plan, unter);
    final schwer = stufe(nr), offen = Merkmal.values.take(schwer + 1).toList();
    for (var versuch = 0; ; versuch++) {
      final w = Glueck(nr * 97 + versuch * 1009), drei = w.misch(leute).take(3).toList();
      // Einer allein kann keine drei Leute spielen.
      if ({for (final v in drei) v.stimme}.length < 2) continue;
      final merkmale = [for (final v in drei) {for (final m in Merkmal.values) m: w.eins(v.werte(m))}], t = w.bis(3), taeter = merkmale[t];
      if (_passt(merkmale, taeter, offen).length != 1) continue;
      final weicht = [for (final (i, x) in merkmale.indexed) if (i != t) {for (final m in offen) if (x[m] != taeter[m]) m}];
      // Je schwerer, desto ähnlicher klingen sie; und nie reicht ein einziges Merkmal.
      if (weicht.any((d) => d.length > (schwer < 3 ? 2 : 1)) || weicht.every((d) => d.length > 1)) continue;
      if (schwer > 1 && weicht[0].length == weicht[1].length && weicht[0].containsAll(weicht[1])) continue;
      // Woran man es am Ende festmacht: für jeden der beiden anderen eines, das ihn ausschließt.
      final verrat = {for (final d in weicht) w.eins(d.toList())};
      return _setze(nr, w, w.eins(taten), w.eins(wetter), drei, merkmale, t, offen, [for (final m in offen) if (verrat.contains(m)) m]);
    }
  }

  Folge _ausPlan(int nr, Kurzplan p, Satz unter) {
    // Klein genug, dass auch der Browser beim Würfeln auf den Punkt rechnet.
    final w = Glueck(nr % 1000003), offen = p.offen, verrat = {for (var i = 0; i < 3; i++) if (i != p.taeter) w.eins(p.anders(this, i).toList())};
    final merkmale = [for (var i = 0; i < 3; i++) {for (final m in Merkmal.values) m: p.wert(this, i, m)}];
    return _setze(nr, w, taten[p.tat], wetter[p.wetter], [for (final x in p.leute) leute[x.wer]], merkmale, p.taeter, offen, [for (final m in offen) if (verrat.contains(m)) m], unter: unter);
  }

  Folge _setze(int nr, Glueck w, Tat tat, (Einsatzzeile, Einsatzzeile) himmel, List<Verdaechtiger> leute, List<_Merkmale> merkmale, int t, List<Merkmal> offen, List<Merkmal> verrat, {Satz unter = Satz.leer}) {
    final taeter = merkmale[t], teile = <String, List<Zeile>>{};
    final (an, aus) = himmel;
    final gemischt = {for (final e in _becken.entries) e.key: w.misch(e.value)}, dran = <String, int>{};
    // Kein Satz zweimal in derselben Folge.
    Rede satz(String art) => gemischt[art]![(dran[art] = (dran[art] ?? -1) + 1) % gemischt[art]!.length];
    List<Rede> gruppe(String art) => _becken['$art ${1 + w.bis(_becken.keys.where((k) => k.startsWith('$art ')).length)}']!;
    List<Einsatzzeile> rot(Merkmal m) => _rot['${m.name} ${taeter[m]}']!;

    teile['vor'] = gruppe('vor');
    final gehen = rot(Merkmal.gang).single, dabei = rot(Merkmal.mit);
    final sendung = teile['sendung'] = [
      const Einspiel('nebelbruecke', musik: true),
      tat.ansage,
      an,
      tat.ort,
      satz('nacht'),
      if (offen.contains(Merkmal.fort)) ...rot(Merkmal.fort),
      if (offen.contains(Merkmal.rein)) ...rot(Merkmal.rein),
      gehen,
      dabei.first,
      tat.einsatz,
      _rot['weg ${taeter[Merkmal.gang]}']!.single,
      ...dabei.skip(1),
      satz('nachher'),
      aus,
      const Einspiel('nebelbruecke', musik: true),
      tat.fund,
      satz('fips'),
    ];
    final lacht = w.bis(3), reihe = w.misch([0, 1, 2]);
    for (final (n, i) in reihe.indexed) {
      final v = leute[i], x = merkmale[i], kommt = _rot['kommt ${x[Merkmal.gang]}']!.single;
      sendung
        ..add(Einsatzzeile(kommt.art, Satz(kommt.text.de.replaceFirst('{}', v.name.de), kommt.text.en.replaceFirst('{}', v.name.en)), ding: kommt.ding, mal: kommt.mal))
        ..add(satz('herein'))
        ..add(w.eins(v.ist));
      if (n == lacht) sendung.add(const Einspiel('lachen', musik: false));
      for (final m in w.misch(offen.skip(1))) {
        sendung
          ..add(satz('frag${m.name}'))
          ..add(v.erzaehlt[m]![x[m]]!);
      }
      if (n < 2) sendung.add(satz('danke'));
      if (n == 1) sendung.add(Einsatzzeile(Einsatzart.frei, _rot['frei']!.single.text, antworten: {}));
    }
    sendung.add(satz('ende'));

    teile['frage'] = [satz('fragt')];
    // Was die anderen ausschließt, noch einmal zu hören, und dazu, was es heißt.
    final beweis = <Zeile>[
      for (final m in verrat) ...[...rot(m), satz('grund ${taeter[m]}')],
      w.eins(leute[t].ja),
    ];
    final haft = satz('haft');
    final schluesse = {for (final (i, v) in leute.indexed) v.id: i == t ? [haft, ...beweis] : [haft, v.nein.first]};
    teile['falsch'] = [satz('falsch'), ...beweis];
    teile['abspann'] = [satz('aus'), const Einspiel('nebelschluss', musik: true)];
    teile['nach'] = gruppe('nach');

    final gebraucht = {for (final l in [...teile.values, ...schluesse.values]) for (final z in l) if (z is Einsatzzeile && z.ding.isNotEmpty) z.ding};
    // Dazu liegt, was die anderen verraten hätte: Am Tisch sieht man nicht, wer es war.
    final dazu = w.misch({for (final (i, x) in merkmale.indexed) if (i != t) ...[x[Merkmal.mit]!, if (offen.contains(Merkmal.fort)) x[Merkmal.fort]!]}.difference(gebraucht)).take(8 - gebraucht.length);
    final tisch = {...gebraucht, ...dazu};
    return Folge(
      nr: nr,
      datum: const Satz('Nebel in drei Minuten', 'Nebel in Three Minutes'),
      titel: tat.titel,
      unter: unter,
      tisch: [for (final d in Dinge.alle) if (tisch.contains(d)) d],
      rollen: {
        'nebel': const Rolle('nebel', 'wessely', Satz('Kommissar Nebel', 'Inspector Nebel')),
        'fips': const Rolle('fips', 'horn', Satz('Fräulein Fips', 'Miss Fips')),
        'ansage': const Rolle('ansage', 'lamprecht', Satz('Ansage', 'Announcer')),
        for (final v in leute) v.id: Rolle(v.id, v.stimme, v.name),
      },
      teile: teile,
      schluesse: schluesse,
      frage: const Satz('Wer war es?', 'Who did it?'),
      verdacht: [for (final i in reihe) (leute[i].id, leute[i].name)],
      richtig: leute[t].id,
    );
  }
}
