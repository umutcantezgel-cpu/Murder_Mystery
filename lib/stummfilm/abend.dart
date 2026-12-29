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

  static Abend lies(int nr, String text) {
    final a = Abend(nr);
    List<Rede>? rede;
    var ort = Ort.saal;
    Streifen stueck(List<String> t, int zahl, double weite) {
      final [_, sz, ab, ...] = t;
      return (szene: int.parse(sz) - 1, ab: double.parse(ab), weite: weite, zahl: zahl, verkehrt: t.length > 3 && t[3] == 'verkehrt');
    }

    Szenenleser? leser;
    for (final roh in text.split('\n')) {
      final z = roh.trim();
      if (z.isEmpty || z.startsWith('//')) continue;
      if (z.startsWith('== ')) {
        final t = z.substring(3).split(' ');
        rede = null;
        leser = null;
        switch (t.first) {
          case 'davor':
            rede = a.davor;
          case 'danach':
            rede = a.danach;
          case 'schluss':
            rede = a.schluss;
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
        leser.lies(z);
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
        case 'falsch':
          // falsch <Szene> <ab> [verkehrt]
          final t = z.split(' '), l = a.tisch!;
          l.falsche.add(stueck(t, l.fehlt, l.streifen.weite));
        default:
          throw FormatException('Abend $nr: $z');
      }
    }
    return a;
  }
}
