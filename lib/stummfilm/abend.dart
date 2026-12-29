import 'dart:math' as math;

import '../ohrenzeuge/band.dart' show Satz;
import 'film.dart';
import 'noten.dart' show satz;
import 'orte.dart';

/// Eine Zeile im Gespräch: wer spricht (leer: der Erzähler), was und wo.
typedef Rede = ({String wer, Satz text, Ort ort});

/// Ein Stück Film: Bilder der Szene [szene] ab dem Schlag [ab], [weite] Schläge auseinander.
typedef Streifen = ({int szene, double ab, double weite, int zahl, bool verkehrt});

/// Der Leuchttisch: Aus einem Streifen ist etwas herausgeschnitten.
class Leuchttisch {
  Leuchttisch(this.streifen, this.schnitt, this.fehlt);

  /// Der Streifen, wie er einmal war.
  final Streifen streifen;

  /// Vor welchem Bild geschnitten wurde und wie viele Bilder fehlen.
  final int schnitt, fehlt;

  /// Stücke aus der Dose, die nicht passen.
  final List<Streifen> falsche = [];

  /// Der Schlag des Bilds [i] im ganzen Streifen.
  static double schlag(Streifen s, int i) => s.ab + i * s.weite;

  Streifen get richtig => (szene: streifen.szene, ab: schlag(streifen, schnitt), weite: streifen.weite, zahl: fehlt, verkehrt: false);
}

/// Ein Abend im Kino: Gespräch davor, der Film, Gespräch danach.
class Abend {
  Abend(this.nr);
  final int nr;
  Satz titel = Satz.leer, folge = Satz.leer;

  /// Der letzte Zwischentitel, wenn dort nicht „Fortsetzung folgt“ steht.
  Satz? ende;
  final List<Rede> davor = [], danach = [], schluss = [];
  final List<Szene> film = [];

  /// Der Buchstabe auf dem fehlenden Bild.
  String zeichen = '';
  Leuchttisch? tisch;

  /// Szene (ab 0) und Schlag, die auf dem Plakat zu sehen sind.
  (int, double) plakat = (0, 8);

  /// Wo sich ein Bild eingeschlichen hat, das niemand gedreht hat: Streifen, Blatt, welches Bild, Platz und Größe des Vogels darauf.
  ({Streifen streifen, String blatt, int nr, double x, double y, double g})? zuviel;

  /// „Wer war es?“: wen man fragen kann und was dagegen spricht. Nur bei [taeter] stimmt es.
  final List<(String, Satz)> verdacht = [];
  String taeter = '';

  /// Beim Dreh ([dreh]) steht in jeder Szene ein Drehbuch mit Klappen.
  static Abend lies(int nr, String text, {bool dreh = false}) {
    final a = Abend(nr);
    List<Rede>? rede;
    var ort = Ort.saal;
    Streifen stueck(List<String> t, int zahl, double weite) {
      final [_, sz, ab, ...] = t;
      return (szene: int.parse(sz) - 1, ab: double.parse(ab), weite: weite, zahl: zahl, verkehrt: t.length > 3 && t[3] == 'verkehrt');
    }

    Szenenleser? leser;
    var fragt = false;
    for (final roh in text.split('\n')) {
      final z = roh.trim();
      if (z.isEmpty || z.startsWith('//')) continue;
      if (z.startsWith('== ')) {
        final t = z.substring(3).split(' ');
        rede = null;
        leser = null;
        fragt = false;
        switch (t.first) {
          case 'davor':
            rede = a.davor;
          case 'danach':
            rede = a.danach;
          case 'schluss':
            rede = a.schluss;
          case 'wer':
            a.taeter = t[1];
            fragt = true;
          case 'szene':
            final s = Szene(t[1], t[2]);
            a.film.add(s);
            leser = Szenenleser(s);
          default:
            throw FormatException('Abend $nr: $z');
        }
        continue;
      }
      if (leser != null) {
        dreh ? leser.merke(z) : leser.lies(z);
        continue;
      }
      if (fragt) {
        final i = z.indexOf(' ');
        a.verdacht.add((z.substring(0, i), satz(z.substring(i + 1))));
        continue;
      }
      if (rede != null) {
        if (z.startsWith('ort ')) {
          ort = Ort.values.byName(z.substring(4));
          continue;
        }
        final i = z.indexOf(': ');
        if (i < 0) throw FormatException('Abend $nr: $z');
        final wer = z.substring(0, i);
        rede.add((wer: wer == 'erzaehler' ? '' : wer, text: satz(z.substring(i + 2)), ort: ort));
        continue;
      }
      final i = z.indexOf(' '), rest = z.substring(i + 1);
      switch (z.substring(0, i)) {
        case 'titel':
          a.titel = satz(rest);
        case 'folge':
          a.folge = satz(rest);
        case 'ende':
          a.ende = satz(rest);
        case 'plakat':
          final t = rest.split(' ');
          a.plakat = (int.parse(t[0]) - 1, double.parse(t[1]));
        case 'zeichen':
          a.zeichen = rest;
        case 'leuchttisch':
          // leuchttisch <Szene> <ab> <weite> <Bilder> <Schnitt vor Bild> <fehlt>
          final t = z.split(' ');
          a.tisch = Leuchttisch(stueck(t, int.parse(t[4]), double.parse(t[3])), int.parse(t[5]), int.parse(t[6]));
        case 'zuviel':
          // zuviel <Szene> <Blatt> <ab> <weite> <Bilder> <welches> <x> <y> <Größe>
          final t = rest.split(' ');
          a.zuviel = (
            streifen: (szene: int.parse(t[0]) - 1, ab: double.parse(t[2]), weite: double.parse(t[3]), zahl: int.parse(t[4]), verkehrt: false),
            blatt: t[1],
            nr: int.parse(t[5]) - 1,
            x: double.parse(t[6]),
            y: double.parse(t[7]),
            g: double.parse(t[8]),
          );
        case 'falsch':
          // falsch <Szene> <ab> [verkehrt]
          final t = z.split(' '), l = a.tisch!;
          l.falsche.add(stueck(t, l.fehlt, l.streifen.weite));
        default:
          throw FormatException('Abend $nr: $z');
      }
    }
    // In der Datei steht das Blatt, das am besten passt, zuerst. Auf dem Pult soll man es suchen.
    if (!dreh) {
      for (final (i, s) in a.film.indexed) {
        s.pult = [...s.pult]..shuffle(math.Random(nr * 31 + i * 7));
      }
    }
    return a;
  }
}
