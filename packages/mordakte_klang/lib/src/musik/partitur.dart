import 'dart:math' as math;

import '../zufall.dart';
import 'grund.dart';
import 'instrumente.dart';
import 'pult.dart';

const Map<String, int> _stufen = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11};

/// Liest einen Notennamen (englische Schreibweise: `C#4`, `Bb3`) als MIDI-Zahl.
int note(String s) {
  final m = RegExp(r'^([A-G])(#|b)?(-?\d)$').firstMatch(s);
  if (m == null) throw FormatException('Unbekannte Note: $s');
  final v = m[2] == '#' ? 1 : (m[2] == 'b' ? -1 : 0);
  return 12 * (int.parse(m[3]!) + 1) + _stufen[m[1]]! + v;
}

/// Ein notierter Ton: Schlag ab Beginn, Dauer in Schlägen.
class Note {
  const Note(this.schlag, this.dauer, this.midi, this.v);
  final double schlag, dauer;
  final int midi;
  final double v;
}

/// Eine Stimme der Partitur: ein Instrument mit Platz im Raum und Zielpegel.
/// Jede Stimme wird für sich auf [pegel] (LUFS) gebracht; die Mischung steht
/// damit in Zahlen und klingt nach jeder Änderung an den Instrumenten gleich.
class Stimme {
  Stimme._(this._p, this.name, this.instrument, this.art,
      {required this.pegel, required this.hall, required this.lage, required this.streuung, required this.stamm, required this.kette, required this.nach, required this.locker});

  final Partitur _p;
  final String name;
  final Instrument? instrument;
  final LinienArt? art;
  final double pegel, hall, lage, streuung;

  /// Zeitliche Unschärfe des Spielers in Sekunden.
  final double locker;
  final String stamm;
  final List<Filter Function()> kette;
  final void Function(Bus)? nach;
  final List<Note> noten = [];

  /// Schreibt Noten ab Takt [takt] (ab 1). Schreibweise je Zeichen:
  /// `C#5:1.5` Ton mit Dauer in Schlägen, `@.6` Anschlag, `D3+F3+A3:4` Akkord,
  /// `r:2` Pause, `|` Taktstrich (wird geprüft).
  void spiele(String text, {int takt = 1, double v = 0.7, int um = 0, double laenge = 1}) {
    final start = (takt - 1) * _p.zaehler.toDouble();
    var t = start;
    for (final w in text.trim().split(RegExp(r'\s+'))) {
      if (w == '|') {
        final rest = (t / _p.zaehler - (t / _p.zaehler).round()).abs();
        if (rest > 1e-6) throw FormatException('$name: Taktstrich bei Schlag ${t - start} ab Takt $takt passt nicht: $text');
        continue;
      }
      final m = RegExp(r'^([^:@]+):([\d./]+)(?:@([\d.]+))?$').firstMatch(w);
      if (m == null) throw FormatException('$name: „$w“ ist keine Note');
      final teile = m[2]!.split('/');
      final d = teile.length == 2 ? double.parse(teile[0]) / double.parse(teile[1]) : double.parse(m[2]!);
      if (m[1] != 'r') {
        for (final n in m[1]!.split('+')) {
          noten.add(Note(t, d * laenge, note(n) + um, m[3] == null ? v : double.parse(m[3]!)));
        }
      }
      t += d;
    }
    final takte = (t - start) / _p.zaehler;
    if ((takte - takte.round()).abs() > 1e-6) throw FormatException('$name: kein ganzer Takt (${takte.toStringAsFixed(3)}) ab Takt $takt: $text');
    if (t > _p.takte * _p.zaehler + 1e-6) throw FormatException('$name: läuft über das Ende hinaus (Takt $takt)');
  }

  /// Begleitung: je Takt ein Akkord aus [akkorde] (durch Leerzeichen getrennt,
  /// `/` teilt den Takt), gespielt im [rhythmus] `Beginn:Dauer@Anschlag`.
  void begleite(String akkorde, List<String> rhythmus, {int takt = 1, double v = 0.6, int um = 0}) {
    final liste = akkorde.trim().split(RegExp(r'\s+')).where((a) => a != '|').toList();
    for (var i = 0; i < liste.length; i++) {
      if (liste[i] == 'r') continue;
      final teile = liste[i].split('/');
      final r = rhythmus[i % rhythmus.length];
      for (final w in r.trim().split(RegExp(r'\s+'))) {
        if (w.isEmpty) continue;
        final m = RegExp(r'^([\d.]+):([\d.]+)(?:@([\d.]+))?$').firstMatch(w)!;
        final ab = double.parse(m[1]!);
        final teil = teile[(ab / _p.zaehler * teile.length).floor().clamp(0, teile.length - 1)];
        for (final n in teil.split('+')) {
          noten.add(Note((takt - 1 + i) * _p.zaehler + ab, double.parse(m[2]!), note(n) + um, m[3] == null ? v : double.parse(m[3]!)));
        }
      }
    }
  }

  /// Zerlegt je Takt einen Akkord (Töne von tief nach hoch) nach der [figur]:
  /// Ziffern sind Akkordtöne ab 0, `.` ist Pause. Die Figur füllt den Takt.
  void zerlege(String akkorde, String figur, {int takt = 1, double v = 0.55, int um = 0, double halten = 1}) {
    final liste = akkorde.trim().split(RegExp(r'\s+')).where((a) => a != '|').toList();
    final schritt = _p.zaehler / figur.length;
    for (var i = 0; i < liste.length; i++) {
      if (liste[i] == 'r') continue;
      final toene = liste[i].split('+');
      for (var k = 0; k < figur.length; k++) {
        if (figur[k] == '.') continue;
        final z = int.parse(figur[k]);
        final okt = z ~/ toene.length;
        final betont = k == 0 ? 0.12 : (k * 2 == figur.length ? 0.05 : 0.0);
        noten.add(Note((takt - 1 + i) * _p.zaehler + k * schritt, schritt * halten, note(toene[z % toene.length]) + 12 * okt + um, v + betont));
      }
    }
  }

  /// Schlagzeugmuster: je Zeichen ein gleicher Teil des Takts, `.` Pause,
  /// `1`–`9` Anschlag. Wiederholt sich über [anzahl] Takte.
  void muster(String text, {int takt = 1, int anzahl = 1, String ton = 'A4', double dauer = 0.5, int takteJeMuster = 1}) {
    final m = text.replaceAll(' ', '').replaceAll('|', '');
    final schritt = _p.zaehler * takteJeMuster / m.length;
    for (var t = 0; t < anzahl; t += takteJeMuster) {
      for (var k = 0; k < m.length; k++) {
        if (m[k] == '.') continue;
        noten.add(Note((takt - 1 + t) * _p.zaehler + k * schritt, dauer, note(ton), int.parse(m[k]) / 9));
      }
    }
  }

  Bus _rendern() {
    final b = Bus(_p.proben, ring: _p.ring);
    final z = KlangZufall(_p.samen * 97 + name.hashCodeStabil);
    final sorten = [...noten]..sort((a, b) => a.schlag != b.schlag ? a.schlag.compareTo(b.schlag) : a.midi.compareTo(b.midi));
    if (art != null) {
      final toene = <LinienTon>[];
      for (final n in sorten) {
        final ab = _p.zeit(n.schlag) + z.rauschen() * locker, bis = _p.zeit(n.schlag + n.dauer);
        toene.add(LinienTon(math.max(0, ab), math.max(0.05, bis - ab), frequenz(n.midi), klemme(n.v + z.rauschen() * streuung, 0.05, 1)));
      }
      b.mische(linie(toene, art!, z), 0, lage: lage);
    } else {
      double? letzter;
      var gemeinsam = 0.0;
      for (final n in sorten) {
        // Akkordtöne fallen fast zusammen, leicht gebrochen von unten.
        if (letzter == null || (n.schlag - letzter).abs() > 1e-6) {
          gemeinsam = z.rauschen() * locker;
          letzter = n.schlag;
        } else {
          gemeinsam += locker * 0.35 * z.naechste();
        }
        final ab = _p.zeit(n.schlag) + gemeinsam, bis = _p.zeit(n.schlag + n.dauer);
        final v = klemme(n.v + z.rauschen() * streuung, 0.05, 1);
        b.mische(instrument!(frequenz(n.midi), math.max(0.03, bis - _p.zeit(n.schlag)), v, z), (ab * musikRate).round(), lage: lage);
      }
    }
    if (kette.isNotEmpty) b.filtere(kette);
    nach?.call(b);
    final laut = b.lautheit();
    b.staerke(math.pow(10, (pegel - laut) / 20).toDouble());
    return b;
  }
}

extension on String {
  /// Fester Streuwert (unabhängig von der Dart-Version).
  int get hashCodeStabil {
    var h = 7;
    for (final c in codeUnits) {
      h = (h * 31 + c) & 0xffffff;
    }
    return h;
  }
}

/// Ein Stück: Tempo, Takt, Länge und seine Stimmen. [stamm] trennt Spuren, die
/// im Spiel gemeinsam laufen und getrennt geblendet werden (`basis`, `spannung`).
class Partitur {
  Partitur({
    required this.tempo,
    required this.zaehler,
    required this.takte,
    required this.raum,
    this.swing = 0.5,
    this.ring = true,
    this.nachklang = 0,
    this.samen = 1,
    this.glanz = 0,
  });

  /// Viertel je Minute.
  final double tempo;
  final int zaehler, takte;

  /// Lage des Achtels im Schlag: 0,5 gerade, 0,66 triolisch.
  final double swing;
  final bool ring;

  /// Ausklang nach dem letzten Takt (nur ohne Ring).
  final double nachklang;
  final int samen;

  /// Anhebung der Höhen in dB für dunkle Besetzungen (Filz, tiefe Streicher).
  final double glanz;
  final Raum Function() raum;
  final List<Stimme> stimmen = [];

  int get proben => ((takte * zaehler * 60 / tempo + (ring ? 0 : nachklang)) * musikRate).round();

  double zeit(double schlag) {
    final g = schlag.floorToDouble(), r = schlag - g;
    final s = r <= 0.5 ? r * 2 * swing : swing + (r - 0.5) * 2 * (1 - swing);
    return (g + s) * 60 / tempo;
  }

  Stimme stimme(
    String name, {
    Instrument? klang,
    LinienArt? linie,
    double pegel = -24,
    double hall = 0.2,
    double lage = 0,
    double streuung = 0.05,
    double locker = 0.006,
    String stamm = 'basis',
    List<Filter Function()> kette = const [],
    void Function(Bus)? nach,
  }) {
    assert((klang == null) != (linie == null));
    final s = Stimme._(this, name, klang, linie, pegel: pegel, hall: hall, lage: lage, streuung: streuung, locker: locker, stamm: stamm, kette: kette, nach: nach);
    stimmen.add(s);
    return s;
  }

  /// Mischt je Stamm eine Spur. [ziel] ist die Lautheit der Basis in LUFS, die
  /// übrigen Stämme behalten ihr Verhältnis zur Basis.
  Map<String, Bus> mischen({double ziel = -20, void Function(String zeile)? melde}) {
    final trocken = <String, Bus>{}, senden = <String, Bus>{};
    for (final s in stimmen) {
      if (s.noten.isEmpty) continue;
      final b = s._rendern();
      (trocken[s.stamm] ??= Bus(proben, ring: ring)).addiere(b);
      (senden[s.stamm] ??= Bus(proben, ring: ring)).addiere(b, s.hall);
      melde?.call('  ${s.stamm}/${s.name}: ${s.noten.length} Töne');
    }
    final r = raum();
    final aus = <String, Bus>{};
    for (final e in trocken.entries) {
      final b = e.value..addiere(r.hall(senden[e.key]!));
      b.filtere([() => Filter.hoch(30), () => Filter.glocke(260, -1.5, q: 0.8), () => Filter.hochRegal(2800, glanz + (e.key == 'basis' ? 0 : 2)), () => Filter.hochRegal(9000, 1.5)]);
      b.verdichte(schwelle: 0.16, rate: 1.7, an: 0.03, los: 0.3);
      b.saettige(0.5);
      aus[e.key] = b;
    }
    final basis = aus['basis'] ?? aus.values.first;
    final g = math.pow(10, (ziel - basis.lautheit()) / 20).toDouble();
    for (final b in aus.values) {
      b.staerke(g);
      b.begrenze(0.84);
      if (!ring) b.blende(aus: math.min(1.6, nachklang * 0.6));
    }
    return aus;
  }
}
