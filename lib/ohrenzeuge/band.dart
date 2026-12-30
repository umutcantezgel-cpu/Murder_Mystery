import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:mordakte_klang/mordakte_klang.dart' show tastenMitte;

import '../klang/huellen.dart';
import '../l10n/sprache.dart';
import 'figur.dart' show Gestalt;

/// Ein Text in beiden Sprachen des Spiels.
class Satz {
  const Satz(this.de, this.en);
  final String de, en;
  String get text => sprache.value == 'en' ? en : de;

  /// Mehrere Zeilen derselben Art stehen als Absätze untereinander.
  static List<String> absaetze(String text) => text.split('\n\n');

  /// Wer einen Absatz sagt: Vor Idas Worten steht `@ida`, alles andere sagt Poldi.
  static (String wer, String text) stimme(String absatz) => absatz.startsWith('@ida ') ? ('ida', absatz.substring(5)) : ('poldi', absatz);

  static const leer = Satz('', '');

  /// `Ladentür | Shop door`
  static Satz lies(String s) {
    final i = s.indexOf(' | ');
    return i < 0 ? Satz(s.trim(), s.trim()) : Satz(s.substring(0, i).trim(), s.substring(i + 3).trim());
  }
}

/// Eine Tür, ein Ding oder ein Platz im Raum. [x] reicht von -1 (links) bis 1
/// (rechts), [y] von 0 (am Mikrofon) bis 1 (hinten an der Wand).
class Ort {
  const Ort(this.id, this.name, this.x, this.y, {this.klang, this.laut = 1, this.tuer = false, this.bild, this.h = 0});
  final String id;
  final Satz name;
  final double x, y;

  /// Was man hört, wenn die Tür geht oder das Ding benutzt wird.
  final String? klang;
  final double laut;
  final bool tuer;

  /// Wie es aussieht (`dingBilder` in `kulisse.dart`).
  final String? bild;

  /// Wie hoch es liegt: 0 am Boden, 1 unter dem Dach.
  final double h;
}

/// Eine Fläche, auf der jeder Schritt anders klingt: Kies, Blech, eine Pfütze. Mit [hall]
/// kommt jeder Klang von dort nach so vielen Millisekunden noch einmal zurück.
class Boden {
  const Boden(this.id, this.name, this.art, this.x0, this.y0, this.x1, this.y1, {this.hall = 0, this.hallLaut = 0.4});
  final String id;
  final Satz name;

  /// `kies` nimmt die Klänge `boden_kies1` …; `null` ist der gewöhnliche Boden.
  final String? art;
  final double x0, y0, x1, y1, hallLaut;
  final int hall;

  bool hat(double x, double y) => x >= x0 && x <= x1 && y >= y0 && y <= y1;

  /// Wie viel vom Schuh übrig bleibt.
  double get schuh => switch (art) { 'teppich' => 0.34, 'schnee' => 0.4, 'laub' => 0.7, 'kies' => 0.75, 'nass' => 0.8, _ => 1 };
}

/// Etwas, das von selbst klingt und von Hand zu Hand geht: ein Wecker, ein Schirm im Regen.
class Sache {
  const Sache(this.id, this.name, this.klang, this.alle, {this.laut = 1, this.bild});
  final String id, klang;
  final Satz name;

  /// Sekunden von einem Klang zum nächsten.
  final double alle;
  final double laut;
  final String? bild;
}

/// Was jemand an den Füßen trägt (`gang_…`) und wie es auf dem Regal aussieht.
class Schuhwerk {
  const Schuhwerk(this.klang, this.farbe, {this.zweiter});
  final String klang;
  final Color farbe;

  /// Jeder zweite Schritt klingt so: ein Stock oder ein anderer Schuh.
  final String? zweiter;
}

/// Jemand, den man am Gang erkennt. Die Schuhe kann man tauschen, das Tempo nicht.
class Person {
  const Person({required this.id, required this.name, required this.was, required this.schuh, required this.takt, this.hinkt = 0, this.laut = 1, this.hoehe = 1, this.eigen, this.gestalt = Gestalt.mann});
  final String id;
  final Satz name, was;
  final Schuhwerk schuh;

  /// Millisekunden je Schritt.
  final int takt;

  /// Wie ungleich die Schritte sind: 0 gleichmäßig, 0.4 deutlich lang und kurz.
  final double hinkt;
  final double laut, hoehe;

  /// Was diese Person tut, ohne es zu merken (`eigen_…`).
  final String? eigen;
  final Gestalt gestalt;
}

enum Frageart { wahl, zahl, reihe, stelle, ort, wort }

/// Eine Frage auf dem Zettel. [richtig] ist die Nummer der Antwort, die Zahl
/// oder die Millisekunde; bei [Frageart.reihe] steht [antworten] schon richtig.
class Frage {
  const Frage({required this.art, required this.text, this.antworten = const [], this.richtig = 0, this.spiel = 1200, this.pruefung, this.ziel = (0, 0), this.nah = 0.3});
  final Frageart art;
  final Satz text;

  /// Sätze oder Personen (Kennung in [Antwort.person]).
  final List<Antwort> antworten;
  final int richtig;

  /// So weit darf man danebenliegen, in Millisekunden.
  final int spiel;

  /// Bei [Frageart.ort]: die Stelle im Raum, und wie weit daneben noch gilt.
  final (double x, double y) ziel;
  final double nah;

  /// Bei [Frageart.wort]: das gesuchte Wort, in Großbuchstaben.
  String get wort => antworten.first.text.text;

  /// Womit der Test nachrechnet (`drin ende`, `zaehl tuer_glocke`, `kommt`, `geht`, `allein <marke>`, `hinter <tuer>`).
  final String? pruefung;
}

class Antwort {
  const Antwort(this.text, {this.person, this.boden});
  final Satz text;
  final String? person, boden;
}

/// Ein Band: was darauf ist, was Poldi dazu schreibt und was er wissen will.
class Band {
  const Band({required this.id, required this.titel, required this.vor, required this.zeilen, required this.fragen, this.tipp = Satz.leer, this.nach = Satz.leer, this.tempo = 1, this.pendel = 0, this.spuren = true, this.verkehrt = false, this.ohneRinge = false});
  final String id;
  final Satz titel, vor, tipp, nach;
  final List<String> zeilen;
  final List<Frage> fragen;

  /// So schnell läuft das Band, wenn man es einlegt; 1 ist richtig.
  final double tempo;

  /// Sekunden je Pendelschlag einer Wanduhr, 0 ohne Uhr.
  final double pendel;

  /// Ob man jeder Spur ihre Schuhe zuordnen soll.
  final bool spuren;

  /// Falsch herum aufgewickelt: Das Ende kommt zuerst, und jeder Klang läuft rückwärts.
  final bool verkehrt;

  /// Beginnt ohne Ringe: Hier soll man hören wie jemand, der nichts sieht.
  final bool ohneRinge;
}

/// Eine Kiste: ein Raum, die Leute darin und ihre Bänder.
class Kiste {
  const Kiste({required this.id, required this.nr, required this.name, required this.unter, required this.jahr, required this.atmo, required this.atmoLaut, required this.orte, required this.leute, required this.baender, this.vor = Satz.leer, this.nach = Satz.leer, this.brief = Satz.leer, this.boeden = const {}, this.sachen = const {}});
  final String id, jahr, atmo;
  final int nr;
  final double atmoLaut;
  final Satz name, unter, vor, nach;
  final Map<String, Ort> orte;
  final Map<String, Person> leute;
  final List<Band> baender;

  /// Was jemand auf Band geschickt hat, bevor Poldi etwas sagt (`Ein Koffer voll Wien`).
  final Satz brief;
  final Map<String, Boden> boeden;
  final Map<String, Sache> sachen;

  String kennung(int i) => '$id.${i + 1}';
}

/// Wovon ein Klang kommt; danach richten sich Farbe und Form der Ringe.
enum Schallart { schritt, boden, tuer, eigen, ding, sache, echo }

/// Ein einzelner Klang auf dem Band.
class Schall {
  const Schall({required this.ms, required this.datei, required this.art, required this.x, required this.y, this.h = 0, this.laut = 1, this.hoehe = 1, this.spur, this.wovon, required this.dauer});
  final int ms, dauer;
  final String datei;
  final Schallart art;
  final double x, y, h, laut, hoehe;

  /// Nummer der Spur (ab 0), zu der er gehört.
  final int? spur;

  /// Kennung der Fläche oder der Sache, die da klingt.
  final String? wovon;

  /// Läuft rückwärts: Der Klang schwillt an und bricht ab.
  bool get verkehrt => datei.startsWith('um_');

  /// Wann man ihn als Ring sieht: beim Anschlag, auch wenn der am Ende kommt.
  int get schlag => verkehrt ? ms + (dauer * 0.9).round() : ms;
}

/// Ein Weg durch den Raum, vom ersten bis zum letzten Schritt.
class Spur {
  Spur(this.person, this.von);
  final String person;
  final int von;
  int bis = 0;
  final List<(int ms, double x, double y)> punkte = [];
}

/// Der Raum: acht Meter breit, fünf Meter tief.
const double raumBreite = 8, raumTiefe = 5, _schrittlaenge = 0.72, _stufe = 0.042;

/// Ein Stock schlägt zusätzlich zum Schuh auf, statt ihn zu ersetzen.
bool istStock(String? zweiter) => zweiter == 'stock' || zweiter == 'taststock';

/// Das Klopfalphabet: fünf Reihen zu fünf Buchstaben, I und J teilen sich ein Feld.
/// Erst klopft man die Reihe, dann den Platz darin.
abstract final class Klopfalphabet {
  static const reihen = ['ABCDE', 'FGHIK', 'LMNOP', 'QRSTU', 'VWXYZ'];

  static (int reihe, int platz) stelle(String b) {
    final z = b == 'J' ? 'I' : b, i = reihen.join().indexOf(z);
    if (i < 0) throw FormatException('Klopfalphabet: $b');
    return (i ~/ 5 + 1, i % 5 + 1);
  }
}

/// Das fertige Band: jeder Klang mit Zeit und Ort. Aus denselben Zeilen wird
/// immer dasselbe Band.
class Tonband {
  Tonband._(this.kiste, this.schall, this.spuren, this.marken, this.schnitte, this.dauer, this._drin, this.folgeKommt, this.folgeGeht, this.wege, this._tueren, this.lagen, this._ueber, this._runden, this._stufen, this._halte, this.geklopft, {this.richtig});

  final Kiste kiste;
  final List<Schall> schall;
  final List<Spur> spuren;
  final Map<String, int> marken;
  final List<int> schnitte;

  /// Länge in Millisekunden.
  final int dauer;
  final List<(int ms, Set<String> leute)> _drin;

  /// Wer durch welche Tür ging, der Reihe nach.
  final List<({String wer, String tuer, bool hinaus})> _tueren;
  final List<String> folgeKommt, folgeGeht;

  /// Wo jeder wann steht, mit jedem Schritt; `da` ist falsch, sobald er draußen ist.
  final Map<String, List<({int ms, double x, double y, double h, bool da})>> wege;

  /// Wer oder welcher Platz jede [Sache] wann hat, und ob sie gerade klingt.
  final Map<String, List<({int ms, String? wer, (double, double)? ort, bool an})>> lagen;

  /// Über welche Flächen jemand der Reihe nach ging, wie oft im Kreis, wie viele Stufen, wann die Bahn hielt.
  final Map<String, List<String>> _ueber;
  final Map<String, int> _runden, _stufen;
  final List<int> _halte;

  /// Was zuletzt geklopft wurde.
  final String geklopft;

  /// Bei einem falsch aufgewickelten Band: wie es sich richtig anhört.
  final Tonband? richtig;

  /// Wo [wer] bei [ms] ist, auch mitten im Schritt; `null`, wenn er nicht im Raum ist.
  static (double x, double y, double h)? _wo(List<({int ms, double x, double y, double h, bool da})>? weg, int ms) {
    if (weg == null) return null;
    final i = weg.lastIndexWhere((w) => w.ms <= ms);
    if (i < 0 || !weg[i].da) return null;
    final a = weg[i], b = i + 1 < weg.length ? weg[i + 1] : a;
    final u = b.da && b.ms > a.ms && b.ms - a.ms < 1800 ? (ms - a.ms) / (b.ms - a.ms) : 0.0;
    return (a.x + (b.x - a.x) * u, a.y + (b.y - a.y) * u, a.h + (b.h - a.h) * u);
  }

  /// Wer die Sache bei [ms] trägt, oder `null`.
  String? traeger(String sache, int ms) => lagen[sache]?.lastWhere((l) => l.ms <= ms, orElse: () => (ms: 0, wer: null, ort: null, an: false)).wer;

  /// Wo die Sache bei [ms] ist, wenn sie im Raum ist.
  (double x, double y, double h)? wo(String was, int ms) {
    if (lagen[was] == null) return _wo(wege[was], ms);
    final l = lagen[was]!.where((l) => l.ms <= ms).lastOrNull;
    if (l == null) return null;
    return l.ort == null ? _wo(wege[l.wer], ms) : (l.ort!.$1, l.ort!.$2, 0);
  }

  /// Wer bei [ms] im Raum ist.
  Set<String> drin(int ms) => _drin.lastWhere((d) => d.$1 <= ms, orElse: () => (0, const {})).$2;

  static final _anzahl = RegExp(r'\d+$');

  /// Wie viele Fassungen es von [name] gibt: `tau1`, `tau2` … oder nur `tau`.
  static int fassungen(String name) {
    if (huellen.containsKey(name) || name.startsWith('taste_')) return 1;
    var n = 0;
    while (huellen.containsKey('$name${n + 1}')) {
      n++;
    }
    return n;
  }

  static int laenge(String datei) => datei.startsWith('taste_') ? 1400 : huellen[datei]?.$1 ?? huellen[datei.replaceFirst(_anzahl, '')]?.$1 ?? 600;

  factory Tonband(Kiste k, Band b, {String? inSprache}) {
    final lokal = inSprache ?? sprache.value;
    final schall = <Schall>[], spuren = <Spur>[], marken = <String, int>{}, schnitte = <int>[], drin = <(int, Set<String>)>[(0, <String>{})];
    final kommt = <String>[], geht = <String>[], tueren = <({String wer, String tuer, bool hinaus})>[];
    final dran = <String, int>{};
    final wo = <String, (double, double)>{}, spurVon = <String, int>{}, schuhe = <String, Schuhwerk>{}, eile = <String, double>{}, leise = <String, double>{};
    final wege = <String, List<({int ms, double x, double y, double h, bool da})>>{}, hoch = <String, double>{};
    void steht(String wer, int ms, (double, double) p, [bool da = true]) => (wege[wer] ??= []).add((ms: ms, x: p.$1, y: p.$2, h: hoch[wer] ?? 0, da: da));
    final lagen = <String, List<({int ms, String? wer, (double, double)? ort, bool an})>>{};
    final ueber = <String, List<String>>{}, runden = <String, int>{}, stufen = <String, int>{}, fahrten = <(int, bool)>[];
    var geklopft = '';
    var ende = 900, beginn = 900;

    String fassung(String name) {
      final n = fassungen(name);
      if (n == 0) throw FormatException('Klang fehlt: $name');
      if (n == 1 && !huellen.containsKey('${name}1')) return name;
      final i = dran[name] = ((dran[name] ?? -1) + 1) % n;
      return '$name${i + 1}';
    }

    int ton(int ms, String name, Schallart art, (double, double) p, {double laut = 1, double hoehe = 1, int? spur, double h = 0, String? wovon}) {
      final datei = fassung(name), d = (laenge(datei) / hoehe).round();
      schall.add(Schall(ms: ms, datei: datei, art: art, x: p.$1, y: p.$2, h: h, laut: laut, hoehe: hoehe, spur: spur, wovon: wovon, dauer: d));
      // Unter einem Bogen kommt jeder Klang von der anderen Seite zurück, erst laut, dann noch einmal leise.
      if (h == 0) {
        for (final f in k.boeden.values) {
          if (f.hall == 0 || !f.hat(p.$1, p.$2)) continue;
          for (var i = 1; i < 3; i++) {
            schall.add(Schall(ms: ms + f.hall * i, datei: datei, art: Schallart.echo, x: (i.isOdd ? -0.75 : 0.75) * p.$1, y: 0.9, laut: laut * math.pow(f.hallLaut, i), hoehe: hoehe * 0.985, spur: spur, wovon: f.id, dauer: d));
          }
          break;
        }
      }
      return ms + d;
    }

    /// Ein einzelner Schritt: der Schuh, und was darunter liegt.
    void tritt(int ms, String wer, String klang, (double, double) p, {double laut = 1, double hoehe = 1, int? spur}) {
      final h = hoch[wer] ?? 0, f = h > 0 ? null : k.boeden.values.where((f) => f.hat(p.$1, p.$2)).firstOrNull;
      ton(ms, klang, Schallart.schritt, p, laut: laut * (f?.schuh ?? 1) / (1 + 0.5 * h), hoehe: hoehe, spur: spur, h: h);
      if (f == null) return;
      if (f.art case final a?) ton(ms + 4, 'boden_$a', Schallart.boden, p, laut: laut, hoehe: 1, spur: spur, wovon: f.id);
      final u = ueber[wer] ??= [];
      if (u.lastOrNull != f.id) u.add(f.id);
    }

    /// Der Stock dazu: schwer bei jedem zweiten Schritt, der dünne tastet links und rechts voraus.
    void stock(Schuhwerk s, int i, double t, double takt, String wer, (double, double) p, int nr) {
      final laut = k.leute[wer]!.laut * (leise[wer] ?? 1), h = hoch[wer] ?? 0;
      if (i.isOdd && s.zweiter == 'stock') ton((t + takt * 0.34).round(), 'stock', Schallart.schritt, p, laut: 0.9 * laut, spur: nr, h: h);
      if (s.zweiter == 'taststock') ton((t + takt * 0.5).round(), 'taststock', Schallart.schritt, ((p.$1 + (i.isOdd ? -0.09 : 0.09)).clamp(-1.0, 1.0), p.$2), laut: 0.8 * laut, spur: nr, h: h);
    }

    Spur spur(String wer, int ms) {
      final i = spurVon[wer] ??= () {
        spuren.add(Spur(wer, ms));
        return spuren.length - 1;
      }();
      return spuren[i];
    }

    void anwesend(int ms, String wer, bool ja) {
      final neu = {...drin.last.$2};
      ja ? neu.add(wer) : neu.remove(wer);
      drin.add((ms, neu));
    }

    (double, double) ziel(String s, String wer) {
      if (k.orte[s] case final o?) {
        // Niemand steht in der Tür oder im Schrank, sondern davor.
        final (dx, dy) = o.tuer ? (o.x > 0.5 ? -0.12 : (o.x < -0.5 ? 0.12 : 0.0), o.y > 0.8 ? -0.12 : 0.0) : (0.0, o.y > 0.55 ? -0.13 : 0.13);
        return (o.x + dx, o.y + dy);
      }
      if (s == 'mitte') return (0, 0.45);
      if (wo[s] case final p?) return (p.$1 + (p.$1 > 0.4 ? -0.16 : 0.16), p.$2);
      final m = RegExp(r'^(-?[\d.]+),(-?[\d.]+)$').firstMatch(s);
      if (m == null) throw FormatException('${b.id}: Wohin? $s');
      return (double.parse(m[1]!), double.parse(m[2]!));
    }

    /// Schritte von einem Ort zum anderen; gibt die Zeit des letzten Schritts zurück.
    int laufe(String wer, (double, double) von, (double, double) nach, int ab) {
      final p = k.leute[wer]!, s = schuhe[wer] ?? p.schuh;
      final weit = math.sqrt(math.pow((nach.$1 - von.$1) * raumBreite / 2, 2) + math.pow((nach.$2 - von.$2) * raumTiefe, 2));
      final n = math.max(2, (weit / _schrittlaenge).round()), takt = p.takt / (eile[wer] ?? 1);
      final weg = spur(wer, ab), nr = spurVon[wer]!;
      var t = ab.toDouble(), letzter = ab;
      for (var i = 0; i < n; i++) {
        final u = (i + 0.5) / n, ort = (von.$1 + (nach.$1 - von.$1) * u, von.$2 + (nach.$2 - von.$2) * u);
        final zweiter = i.isOdd && s.zweiter != null && !istStock(s.zweiter);
        letzter = t.round();
        tritt(letzter, wer, zweiter ? s.zweiter! : s.klang, ort, laut: p.laut * (leise[wer] ?? 1), hoehe: p.hoehe, spur: nr);
        stock(s, i, t, takt, wer, ort, nr);
        weg.punkte.add((letzter, ort.$1, ort.$2));
        steht(wer, letzter, ort);
        t += takt * (i.isEven ? 1 + p.hinkt : 1 - p.hinkt);
      }
      weg.bis = t.round();
      wo[wer] = nach;
      steht(wer, t.round(), nach);
      return t.round();
    }

    double zahl(String s) => double.parse(s);

    for (final roh in b.zeilen) {
      var w = roh.trim().split(RegExp(r'\s+'));
      var ab = ende + 380;
      if (w.first.startsWith('+')) {
        ab = beginn + ((w.first.length > 1 ? zahl(w.first.substring(1)) : 0) * 1000).round();
        w = w.sublist(1);
      }
      if (spuren.isEmpty && schall.isEmpty && ende == 900) ab = math.min(ab, 900);
      final wer = w.first, was = w.length > 1 ? w[1] : '';
      var bis = ab;
      if (wer == 'still') {
        ende += (zahl(was) * 1000).round();
        beginn = ende;
        continue;
      } else if (wer == 'marke') {
        marken[was] = math.max(0, ab - 380);
        continue;
      } else if (wer == 'fahrt') {
        fahrten.add((ab, true));
        ton(ab, 'strab_klingel', Schallart.ding, (-0.6, 0.1), laut: 0.8);
        bis = ab + 900;
        ton(ab + 700, 'strab_anfahrt', Schallart.ding, (0, 0.05), laut: 0.7);
      } else if (wer == 'halt') {
        fahrten.add((ab, false));
        marken['halt${fahrten.where((f) => !f.$2).length}'] = ab;
        bis = ton(ab, 'strab_bremse', Schallart.ding, (0, 0.05), laut: 0.8);
      } else if (wer == 'klopf') {
        // `klopf <wo> KOMM COME`: jeder Buchstabe erst Reihe, dann Platz.
        final o = k.orte[was] != null ? (k.orte[was]!.x, k.orte[was]!.y) : ziel(was, ''), wort = lokal == 'en' && w.length > 3 ? w[3] : w[2];
        geklopft = wort;
        marken.putIfAbsent('klopf', () => ab);
        var t = ab.toDouble();
        for (final b in wort.split('')) {
          final (reihe, platz) = Klopfalphabet.stelle(b);
          for (final (n, pause) in [(reihe, 520.0), (platz, 1050.0)]) {
            for (var i = 0; i < n; i++) {
              bis = ton(t.round(), 'ding_poch', Schallart.ding, o);
              t += 330;
            }
            t += pause;
          }
        }
      } else if (k.sachen[wer] case final sache?) {
        final l = lagen[sache.id] ??= [];
        switch (was) {
          case 'da':
            l.add((ms: 0, wer: null, ort: k.orte[w[2]] == null ? ziel(w[2], '') : (k.orte[w[2]]!.x, k.orte[w[2]]!.y), an: true));
          case 'aus' || 'an':
            l.add((ms: ab, wer: l.lastOrNull?.wer, ort: l.lastOrNull?.ort, an: was == 'an'));
            marken['${sache.id}_$was'] = ab;
          default:
            throw FormatException('${b.id}: Sache? $roh');
        }
        continue;
      } else if (wer == 'schnitt') {
        schnitte.add(ab);
        bis = ton(ab, 'ding_schnitt', Schallart.ding, (0, 0), laut: 0.5);
        marken['schnitt'] = ab;
      } else if (wer == 'ding') {
        final o = k.orte[was] ?? (throw FormatException('${b.id}: Ding? $was')), mal = w.length > 2 ? int.parse(w[2]) : 1, alle = w.length > 3 ? zahl(w[3]) : 0.6;
        marken.putIfAbsent(was, () => ab);
        for (var i = 0; i < mal; i++) {
          bis = ton(ab + (i * alle * 1000).round(), o.klang!, Schallart.ding, (o.x, o.y), laut: o.laut);
        }
      } else if (wer == 'melodie') {
        // `melodie <ort> <laut> <sekunden> 60 62 x .`: Töne als MIDI-Nummer, x eine stumme Taste, . eine Pause.
        final o = k.orte[was] ?? (throw FormatException('${b.id}: Wo? $roh')), alle = zahl(w[3]) * 1000;
        for (final (i, n) in w.sublist(4).indexed) {
          if (n == '.') continue;
          final ms = ab + (i * alle).round(), note = int.tryParse(n);
          if (note == null) {
            bis = math.max(bis, ton(ms, 'taste_stumm', Schallart.ding, (o.x, o.y), laut: zahl(w[2])));
            marken.putIfAbsent('stumm', () => ms);
            continue;
          }
          final mitte = tastenMitte.reduce((a, b) => (a - note).abs() <= (b - note).abs() ? a : b);
          bis = math.max(bis, ton(ms, 'taste_klavier_$mitte', Schallart.ding, (o.x, o.y), laut: zahl(w[2]), hoehe: math.pow(2, (note - mitte) / 12).toDouble()));
        }
      } else if (wer == 'klang') {
        final o = w.length > 2 && k.orte[w[2]] != null ? (k.orte[w[2]]!.x, k.orte[w[2]]!.y) : ziel(w.length > 2 ? w[2] : 'mitte', '');
        marken.putIfAbsent(was, () => ab);
        bis = ton(ab, was, Schallart.ding, o, laut: w.length > 3 ? zahl(w[3]) : 1, hoehe: w.length > 4 ? zahl(w[4]) : 1);
      } else {
        if (k.leute[wer] == null) throw FormatException('${b.id}: Wer? $roh');
        final p = k.leute[wer]!;
        switch (was) {
          case 'da':
            wo[wer] = ziel(w[2], wer);
            steht(wer, 0, wo[wer]!);
            anwesend(0, wer, true);
            continue;
          case 'traegt':
            schuhe[wer] = k.leute[w[2]]?.schuh ?? Schuhwerk('gang_${w[2]}', p.schuh.farbe);
            continue;
          case 'tempo':
            eile[wer] = zahl(w[2]);
            continue;
          case 'leise':
            leise[wer] = w.length > 2 ? zahl(w[2]) : 0.5;
            continue;
          case 'hat' || 'nimmt' || 'gibt' || 'stellt':
            final id = k.sachen[w[2]]?.id ?? (throw FormatException('${b.id}: Sache? $roh')), l = lagen[id] ??= [];
            // `hat` gilt schon, bevor er kommt; alles andere geschieht, sobald der Letzte steht.
            final dann = was == 'hat' ? math.max(0, ab - 380) : ab;
            if (was != 'hat' && was != 'nimmt' && l.lastOrNull?.wer != wer) throw FormatException('${b.id}: $wer hat $id nicht: $roh');
            final an = l.lastOrNull?.an ?? true;
            l.add(switch (was) {
              'gibt' => (ms: dann, wer: k.leute[w[3]]!.id, ort: null, an: an),
              'stellt' => (ms: dann, wer: null, ort: w.length > 3 ? (k.orte[w[3]] == null ? ziel(w[3], wer) : (k.orte[w[3]]!.x, k.orte[w[3]]!.y)) : wo[wer]!, an: an),
              _ => (ms: dann, wer: wer, ort: null, an: an),
            });
            if (was == 'hat') continue;
            marken.putIfAbsent(was, () => ab);
            bis = ab + 250;
          case 'steigt':
            // `ida steigt rauf 17`: Stufe für Stufe am selben Fleck, jede ein wenig höher und weiter weg.
            final n = int.parse(w[3]), dir = w[2] == 'rauf' ? 1 : -1, s = schuhe[wer] ?? p.schuh, takt = p.takt * 1.08 / (eile[wer] ?? 1), ort = wo[wer]!;
            final weg = spur(wer, ab), nr = spurVon[wer]!;
            var t = ab.toDouble();
            for (var i = 0; i < n; i++) {
              hoch[wer] = math.max(0, (hoch[wer] ?? 0) + dir * _stufe);
              final zweiter = i.isOdd && s.zweiter != null && !istStock(s.zweiter), h = hoch[wer]!;
              ton(t.round(), zweiter ? s.zweiter! : s.klang, Schallart.schritt, ort, laut: p.laut * (leise[wer] ?? 1) / (1 + 0.5 * h), hoehe: p.hoehe * (1 + 0.16 * h), spur: nr, h: h);
              stock(s, i, t, takt, wer, ort, nr);
              weg.punkte.add((t.round(), ort.$1, ort.$2));
              steht(wer, t.round(), ort);
              t += takt * (i.isEven ? 1 + p.hinkt : 1 - p.hinkt);
            }
            if (hoch[wer]! < 0.01) hoch[wer] = 0;
            stufen[wer] = (stufen[wer] ?? 0) + dir * n;
            bis = weg.bis = t.round();
            steht(wer, bis, ort);
          case 'kreist':
            // `ross kreist 3 4.2`: dreimal im Kreis um die Mitte, 4,2 Sekunden je Runde, und wieder an seinem Platz.
            final n = int.parse(w[2]), dauer = w.length > 3 ? zahl(w[3]) : 5.0, s = schuhe[wer] ?? p.schuh, von = wo[wer]!;
            const rx = 0.72, ry = 0.36;
            final start = math.atan2((von.$2 - 0.5) / ry, von.$1 / rx), jeRunde = math.max(4, (dauer * 1000 / p.takt).round());
            final weg = spur(wer, ab), nr = spurVon[wer]!;
            var t = ab.toDouble();
            for (var i = 0; i < n * jeRunde; i++) {
              final a = start - 2 * math.pi * (i + 1) / jeRunde, ort = (rx * math.cos(a), 0.5 + ry * math.sin(a));
              ton(t.round(), s.klang, Schallart.schritt, ort, laut: p.laut * (leise[wer] ?? 1), hoehe: p.hoehe, spur: nr);
              // Wer quietscht, tut es einmal je Runde, immer an derselben Stelle.
              if (p.eigen != null && i % jeRunde == jeRunde ~/ 2) ton(t.round() + 60, p.eigen!, Schallart.eigen, ort, laut: p.laut, hoehe: p.hoehe, spur: nr);
              weg.punkte.add((t.round(), ort.$1, ort.$2));
              steht(wer, t.round(), ort);
              wo[wer] = ort;
              t += dauer * 1000 / jeRunde;
            }
            runden[wer] = (runden[wer] ?? 0) + n;
            bis = weg.bis = t.round();
            steht(wer, bis, wo[wer]!);
          case 'kommt':
            final t = k.orte[w[2]] ?? (throw FormatException('${b.id}: Tür? $roh'));
            hoch[wer] = t.h;
            if (t.klang case final kl?) ton(ab, kl, Schallart.tuer, (t.x, t.y), laut: t.laut * (leise[wer] ?? 1), h: t.h);
            anwesend(ab, wer, true);
            kommt.add(wer);
            tueren.add((wer: wer, tuer: w[2], hinaus: false));
            final los = ab + (t.klang == null ? 0 : (0.62 * laenge(t.klang!.contains(_anzahl) ? t.klang! : '${t.klang}1')).round().clamp(250, 900));
            bis = laufe(wer, (t.x, t.y), ziel(w.length > 3 ? w[3] : 'mitte', wer), los);
          case 'geht':
            final t = k.orte[w[2]] ?? (throw FormatException('${b.id}: Tür? $roh'));
            final an = laufe(wer, wo[wer] ?? (throw FormatException('${b.id}: $wer ist nicht da: $roh')), (t.x, t.y), ab);
            bis = t.klang == null ? an : ton(an, t.klang!, Schallart.tuer, (t.x, t.y), laut: t.laut * (leise[wer] ?? 1), h: t.h);
            anwesend(an + 200, wer, false);
            steht(wer, an + 200, (t.x, t.y), false);
            geht.add(wer);
            tueren.add((wer: wer, tuer: w[2], hinaus: true));
            spurVon.remove(wer);
            wo.remove(wer);
          case 'zu':
            bis = laufe(wer, wo[wer] ?? (throw FormatException('${b.id}: $wer ist nicht da: $roh')), ziel(w[2], wer), ab);
          case 'eigen':
            bis = ton(ab, p.eigen!, Schallart.eigen, wo[wer]!, laut: p.laut * (w.length > 2 ? zahl(w[2]) : 1), hoehe: p.hoehe, spur: spurVon[wer], h: hoch[wer] ?? 0);
          case 'macht':
            final mal = w.indexWhere((s) => s.startsWith('x')), wie = mal < 0 ? const ['1'] : w.removeAt(mal).substring(1).split('/');
            final name = w[2], o = k.orte[name], alle = wie.length > 1 ? zahl(wie[1]) : 0.5;
            marken.putIfAbsent(name, () => ab);
            for (var i = 0; i < int.parse(wie[0]); i++) {
              bis = ton(ab + (i * alle * 1000).round(), o?.klang ?? name, o != null ? Schallart.ding : (name.startsWith('eigen_') ? Schallart.eigen : Schallart.ding), wo[wer] ?? (throw FormatException('${b.id}: $wer ist nicht da: $roh')), laut: (o?.laut ?? 1) * (w.length > 3 ? zahl(w[3]) : 1), hoehe: w.length > 4 ? zahl(w[4]) : 1, spur: name.startsWith('eigen_') ? spurVon[wer] : null, h: hoch[wer] ?? 0);
            }
          default:
            throw FormatException('${b.id}: Was? $roh');
        }
      }
      beginn = ab;
      ende = math.max(ende, bis);
    }
    final dauer = ende + 1500;
    // Die Schienenstöße: langsam, schneller, und vor dem Halt wieder langsam.
    for (final (i, (ab, faehrt)) in fahrten.indexed) {
      if (!faehrt) continue;
      final an = i + 1 < fahrten.length ? fahrten[i + 1].$1 : dauer;
      var weit = 0.0, stoss = 0.55;
      for (var t = ab + 900; t < an; t += 20) {
        final v = math.min(1.0, math.min((t - ab - 700) / 3600, 0.3 + (an - t) / 2400));
        weit += 0.02 * math.max(0.12, v) / 0.78;
        if (weit < stoss) continue;
        stoss += 1;
        ton(t, 'strab_stoss', Schallart.ding, (0, 0.02), laut: 0.3 + 0.35 * v);
      }
    }
    // Was von selbst klingt, klingt immer im selben Abstand, egal wer es gerade trägt.
    for (final MapEntry(key: id, value: l) in lagen.entries) {
      final sache = k.sachen[id]!;
      l.sort((a, b) => a.ms.compareTo(b.ms));
      for (var t = 240.0; t < dauer - 250; t += sache.alle * 1000) {
        final jetzt = l.where((x) => x.ms <= t).lastOrNull;
        if (jetzt == null || !jetzt.an) continue;
        final p = jetzt.ort != null ? (jetzt.ort!.$1, jetzt.ort!.$2, 0.0) : _wo(wege[jetzt.wer], t.round());
        if (p != null) ton(t.round(), sache.klang, Schallart.sache, (p.$1, p.$2), laut: sache.laut, h: p.$3, wovon: id);
      }
    }
    if (b.pendel > 0) {
      // Die Wanduhr hängt hinten in der Mitte; an einem Schnitt stolpert sie.
      final uhr = k.orte['uhr'];
      var t = 250.0, n = 0;
      final stolpert = [...schnitte];
      while (t < dauer - 300) {
        if (stolpert.isNotEmpty && t >= stolpert.first) {
          stolpert.removeAt(0);
          t += b.pendel * 430;
        }
        schall.add(Schall(ms: t.round(), datei: 'ding_pendel${n % 2 + 1}', art: Schallart.ding, x: uhr?.x ?? 0, y: uhr?.y ?? 0.95, laut: 0.75, dauer: 400));
        n++;
        t += b.pendel * 1000;
      }
    }
    schall.sort((a, b) => a.ms.compareTo(b.ms));
    final fertig = Tonband._(k, schall, spuren, marken, schnitte, dauer, drin..sort((a, b) => a.$1.compareTo(b.$1)), kommt, geht, wege, tueren, lagen, ueber, runden, stufen, [for (final (ms, f) in fahrten) if (!f) ms], geklopft);
    return b.verkehrt ? fertig._umgedreht() : fertig;
  }

  /// Dasselbe Band, vom Ende her abgespielt.
  Tonband _umgedreht() {
    // Die Spuren zählt man in der Reihenfolge, in der man sie hört.
    final neu = [for (var i = 0; i < spuren.length; i++) i]..sort((a, b) => spuren[b].bis.compareTo(spuren[a].bis));
    Spur wende(Spur s) => Spur(s.person, dauer - s.bis)
      ..bis = dauer - s.von
      ..punkte.addAll([for (final (ms, x, y) in s.punkte.reversed) (dauer - ms, x, y)]);
    final um = [
      for (final s in schall)
        Schall(ms: math.max(0, dauer - s.ms - s.dauer), datei: 'um_${s.datei}', art: s.art, x: s.x, y: s.y, h: s.h, laut: s.laut, hoehe: s.hoehe, spur: s.spur == null ? null : neu.indexOf(s.spur!), wovon: s.wovon, dauer: s.dauer),
    ]..sort((a, b) => a.ms.compareTo(b.ms));
    return Tonband._(kiste, um, [for (final i in neu) wende(spuren[i])], {for (final MapEntry(:key, :value) in marken.entries) key: dauer - value}, [for (final s in schnitte.reversed) dauer - s], dauer, _drin, folgeKommt, folgeGeht, wege, _tueren, lagen, _ueber, _runden, _stufen, _halte, geklopft, richtig: this);
  }

  /// Rechnet die [Frage.pruefung] nach: die richtigen Kennungen oder die Zahl.
  Object rechne(String p) {
    final w = p.split(' ');
    if (richtig case final r? when w.first != 'spur') return r.rechne(p);
    int wann(String m) => m == 'ende' ? dauer : (marken[m] ?? (throw FormatException('Marke? $m')));
    return switch (w.first) {
      'drin' => drin(wann(w[1])),
      'allein' => drin(wann(w[1])).length == 1 ? drin(wann(w[1])) : throw FormatException('nicht allein: ${drin(wann(w[1]))}'),
      'zaehl' => schall.where((s) => s.art != Schallart.echo && s.datei.replaceFirst(_anzahl, '') == w[1]).length,
      'schritte' => schall.where((s) => s.art == Schallart.schritt && s.spur == int.parse(w[1]) - 1 && !s.datei.contains('stock')).length,
      'kommt' => folgeKommt,
      'geht' when w.length > 1 => {folgeGeht[int.parse(w[1]) - 1]},
      'geht' => folgeGeht,
      'hinter' => {for (final t in _tueren) if (t.tuer == w[1] && _tueren.lastWhere((x) => x.wer == t.wer) == t && t.hinaus) t.wer},
      'spuren' => spuren.length,
      'ueber' => _ueber[w[1]] ?? const <String>[],
      'tritte' => schall.where((s) => s.art == Schallart.boden && s.wovon == w[1]).length,
      'runden' => _runden[w[1]] ?? 0,
      'stufen' => (_stufen[w[1]] ?? 0).abs(),
      'halte' => _halte.length,
      // Bei welchem Halt jemand hinausgeht oder hereinkommt.
      'halt' => _halte.where((h) => h <= _drin.lastWhere((d) => d.$1 > 0 && d.$2.contains(w[1]) != _drin[math.max(0, _drin.indexOf(d) - 1)].$2.contains(w[1])).$1).length,
      'hat' => {?traeger(w[1], wann(w[2]))},
      'klopft' => geklopft,
      'spur' => {spuren[int.parse(w[1]) - 1].person},
      _ => throw FormatException('Prüfung? $p'),
    };
  }
}
