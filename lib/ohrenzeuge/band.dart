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
  const Ort(this.id, this.name, this.x, this.y, {this.klang, this.laut = 1, this.tuer = false, this.bild});
  final String id;
  final Satz name;
  final double x, y;

  /// Was man hört, wenn die Tür geht oder das Ding benutzt wird.
  final String? klang;
  final double laut;
  final bool tuer;

  /// Wie es aussieht (`dingBilder` in `kulisse.dart`).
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

enum Frageart { wahl, zahl, reihe, stelle }

/// Eine Frage auf dem Zettel. [richtig] ist die Nummer der Antwort, die Zahl
/// oder die Millisekunde; bei [Frageart.reihe] steht [antworten] schon richtig.
class Frage {
  const Frage({required this.art, required this.text, this.antworten = const [], this.richtig = 0, this.spiel = 1200, this.pruefung});
  final Frageart art;
  final Satz text;

  /// Sätze oder Personen (Kennung in [Antwort.person]).
  final List<Antwort> antworten;
  final int richtig;

  /// So weit darf man danebenliegen, in Millisekunden.
  final int spiel;

  /// Womit der Test nachrechnet (`drin ende`, `zaehl tuer_glocke`, `kommt`, `geht`, `allein <marke>`, `hinter <tuer>`).
  final String? pruefung;
}

class Antwort {
  const Antwort(this.text, {this.person});
  final Satz text;
  final String? person;
}

/// Ein Band: was darauf ist, was Poldi dazu schreibt und was er wissen will.
class Band {
  const Band({required this.id, required this.titel, required this.vor, required this.zeilen, required this.fragen, this.tipp = Satz.leer, this.nach = Satz.leer, this.tempo = 1, this.pendel = 0, this.spuren = true});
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
}

/// Eine Kiste: ein Raum, die Leute darin und ihre Bänder.
class Kiste {
  const Kiste({required this.id, required this.nr, required this.name, required this.unter, required this.jahr, required this.atmo, required this.atmoLaut, required this.orte, required this.leute, required this.baender, this.vor = Satz.leer, this.nach = Satz.leer});
  final String id, jahr, atmo;
  final int nr;
  final double atmoLaut;
  final Satz name, unter, vor, nach;
  final Map<String, Ort> orte;
  final Map<String, Person> leute;
  final List<Band> baender;

  String kennung(int i) => '$id.${i + 1}';
}

/// Wovon ein Klang kommt; danach richten sich Farbe und Form der Ringe.
enum Schallart { schritt, tuer, eigen, ding }

/// Ein einzelner Klang auf dem Band.
class Schall {
  const Schall({required this.ms, required this.datei, required this.art, required this.x, required this.y, this.laut = 1, this.hoehe = 1, this.spur, required this.dauer});
  final int ms, dauer;
  final String datei;
  final Schallart art;
  final double x, y, laut, hoehe;

  /// Nummer der Spur (ab 0), zu der er gehört.
  final int? spur;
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
const double raumBreite = 8, raumTiefe = 5, _schrittlaenge = 0.72;

/// Das fertige Band: jeder Klang mit Zeit und Ort. Aus denselben Zeilen wird
/// immer dasselbe Band.
class Tonband {
  Tonband._(this.kiste, this.schall, this.spuren, this.marken, this.schnitte, this.dauer, this._drin, this.folgeKommt, this.folgeGeht, this.wege, this._tueren);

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
  final Map<String, List<({int ms, double x, double y, bool da})>> wege;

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

  factory Tonband(Kiste k, Band b) {
    final schall = <Schall>[], spuren = <Spur>[], marken = <String, int>{}, schnitte = <int>[], drin = <(int, Set<String>)>[(0, <String>{})];
    final kommt = <String>[], geht = <String>[], tueren = <({String wer, String tuer, bool hinaus})>[];
    final dran = <String, int>{};
    final wo = <String, (double, double)>{}, spurVon = <String, int>{}, schuhe = <String, Schuhwerk>{}, eile = <String, double>{}, leise = <String, double>{};
    final wege = <String, List<({int ms, double x, double y, bool da})>>{};
    void steht(String wer, int ms, (double, double) p, [bool da = true]) => (wege[wer] ??= []).add((ms: ms, x: p.$1, y: p.$2, da: da));
    var ende = 900, beginn = 900;

    String fassung(String name) {
      final n = fassungen(name);
      if (n == 0) throw FormatException('Klang fehlt: $name');
      if (n == 1 && !huellen.containsKey('${name}1')) return name;
      final i = dran[name] = ((dran[name] ?? -1) + 1) % n;
      return '$name${i + 1}';
    }

    int ton(int ms, String name, Schallart art, (double, double) p, {double laut = 1, double hoehe = 1, int? spur}) {
      final datei = fassung(name), d = (laenge(datei) / hoehe).round();
      schall.add(Schall(ms: ms, datei: datei, art: art, x: p.$1, y: p.$2, laut: laut, hoehe: hoehe, spur: spur, dauer: d));
      return ms + d;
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
        final zweiter = i.isOdd && s.zweiter != null && s.zweiter != 'stock';
        letzter = t.round();
        ton(letzter, zweiter ? s.zweiter! : s.klang, Schallart.schritt, ort, laut: p.laut * (leise[wer] ?? 1), hoehe: p.hoehe, spur: nr);
        if (i.isOdd && s.zweiter == 'stock') ton((t + takt * 0.34).round(), 'stock', Schallart.schritt, ort, laut: 0.9 * p.laut * (leise[wer] ?? 1), spur: nr);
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
          case 'kommt':
            final t = k.orte[w[2]] ?? (throw FormatException('${b.id}: Tür? $roh'));
            if (t.klang case final kl?) ton(ab, kl, Schallart.tuer, (t.x, t.y), laut: t.laut * (leise[wer] ?? 1));
            anwesend(ab, wer, true);
            kommt.add(wer);
            tueren.add((wer: wer, tuer: w[2], hinaus: false));
            final los = ab + (t.klang == null ? 0 : (0.62 * laenge(t.klang!.contains(_anzahl) ? t.klang! : '${t.klang}1')).round().clamp(250, 900));
            bis = laufe(wer, (t.x, t.y), ziel(w.length > 3 ? w[3] : 'mitte', wer), los);
          case 'geht':
            final t = k.orte[w[2]] ?? (throw FormatException('${b.id}: Tür? $roh'));
            final an = laufe(wer, wo[wer] ?? (throw FormatException('${b.id}: $wer ist nicht da: $roh')), (t.x, t.y), ab);
            bis = t.klang == null ? an : ton(an, t.klang!, Schallart.tuer, (t.x, t.y), laut: t.laut * (leise[wer] ?? 1));
            anwesend(an + 200, wer, false);
            steht(wer, an + 200, (t.x, t.y), false);
            geht.add(wer);
            tueren.add((wer: wer, tuer: w[2], hinaus: true));
            spurVon.remove(wer);
            wo.remove(wer);
          case 'zu':
            bis = laufe(wer, wo[wer] ?? (throw FormatException('${b.id}: $wer ist nicht da: $roh')), ziel(w[2], wer), ab);
          case 'eigen':
            bis = ton(ab, p.eigen!, Schallart.eigen, wo[wer]!, laut: p.laut * (w.length > 2 ? zahl(w[2]) : 1), hoehe: p.hoehe, spur: spurVon[wer]);
          case 'macht':
            final mal = w.indexWhere((s) => s.startsWith('x')), wie = mal < 0 ? const ['1'] : w.removeAt(mal).substring(1).split('/');
            final name = w[2], o = k.orte[name], alle = wie.length > 1 ? zahl(wie[1]) : 0.5;
            marken.putIfAbsent(name, () => ab);
            for (var i = 0; i < int.parse(wie[0]); i++) {
              bis = ton(ab + (i * alle * 1000).round(), o?.klang ?? name, o != null ? Schallart.ding : (name.startsWith('eigen_') ? Schallart.eigen : Schallart.ding), wo[wer] ?? (throw FormatException('${b.id}: $wer ist nicht da: $roh')), laut: (o?.laut ?? 1) * (w.length > 3 ? zahl(w[3]) : 1), hoehe: w.length > 4 ? zahl(w[4]) : 1, spur: name.startsWith('eigen_') ? spurVon[wer] : null);
            }
          default:
            throw FormatException('${b.id}: Was? $roh');
        }
      }
      beginn = ab;
      ende = math.max(ende, bis);
    }
    final dauer = ende + 1500;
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
    return Tonband._(k, schall, spuren, marken, schnitte, dauer, drin..sort((a, b) => a.$1.compareTo(b.$1)), kommt, geht, wege, tueren);
  }

  /// Rechnet die [Frage.pruefung] nach: die richtigen Kennungen oder die Zahl.
  Object rechne(String p) {
    final w = p.split(' ');
    int wann(String m) => m == 'ende' ? dauer : (marken[m] ?? (throw FormatException('Marke? $m')));
    return switch (w.first) {
      'drin' => drin(wann(w[1])),
      'allein' => drin(wann(w[1])).length == 1 ? drin(wann(w[1])) : throw FormatException('nicht allein: ${drin(wann(w[1]))}'),
      'zaehl' => schall.where((s) => s.datei.replaceFirst(_anzahl, '') == w[1]).length,
      'schritte' => schall.where((s) => s.art == Schallart.schritt && s.spur == int.parse(w[1]) - 1 && !s.datei.startsWith('stock')).length,
      'kommt' => folgeKommt,
      'geht' when w.length > 1 => {folgeGeht[int.parse(w[1]) - 1]},
      'geht' => folgeGeht,
      'hinter' => {for (final t in _tueren) if (t.tuer == w[1] && _tueren.lastWhere((x) => x.wer == t.wer) == t && t.hinaus) t.wer},
      'spuren' => spuren.length,
      'spur' => {spuren[int.parse(w[1]) - 1].person},
      _ => throw FormatException('Prüfung? $p'),
    };
  }
}
