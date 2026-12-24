import '../ui/widgets/portrait.dart' show PortraitStimmung;
import 'handgriff.dart';

/// Ein Schritt eines Gesprächs.
sealed class Gespraechsschritt {
  const Gespraechsschritt();

  static Gespraechsschritt aus(Map<String, Object?> j) => switch (j['art']) {
    'gesicht' => Gesichtlesen._(j),
    'schweigen' => Schweigen._(j),
    _ => Tontreffen._(j),
  };

  static PortraitStimmung _miene(Map<String, Object?> j, [String feld = 'miene', PortraitStimmung sonst = PortraitStimmung.ruhig]) =>
      PortraitStimmung.values.where((m) => m.name == j[feld]).firstOrNull ?? sonst;
}

/// Eine Antwort, die man geben kann. [gut]: 2 öffnet, 1 hilft wenig, 0 verschließt.
class Tonwahl {
  Tonwahl._(Map<String, Object?> j) : text = j.text('text'), gut = j.zahl('gut').round(), antwort = j.text('antwort'), miene = Gespraechsschritt._miene(j);

  final String text, antwort;
  final int gut;
  final PortraitStimmung miene;
}

/// Die Person sagt etwas; du suchst den Ton, der sie öffnet.
class Tontreffen extends Gespraechsschritt {
  Tontreffen._(Map<String, Object?> j) : text = j.text('text'), miene = Gespraechsschritt._miene(j), antworten = _gemischt(j);

  final String text;
  final PortraitStimmung miene;
  final List<Tonwahl> antworten;

  /// Immer dieselbe Reihenfolge, aber nicht die der Datei: Sonst stünde die beste oben.
  static List<Tonwahl> _gemischt(Map<String, Object?> j) {
    final a = [for (final w in j.liste('antworten')) Tonwahl._(w)];
    int zahl(String s) => s.codeUnits.fold(7, (h, c) => (h * 31 + c) & 0xFFFFFF);
    return a..sort((x, y) => zahl(x.text).compareTo(zahl(y.text)));
  }
}

/// Ein Satz und das Gesicht dazu. Bei [falsch] rutscht es kurz in [verrat].
class Gesichtssatz {
  Gesichtssatz._(Map<String, Object?> j)
    : text = j.text('text'),
      miene = Gespraechsschritt._miene(j),
      falsch = j['verrat'] != null,
      verrat = Gespraechsschritt._miene(j, 'verrat', PortraitStimmung.erschrocken);

  final String text;
  final PortraitStimmung miene, verrat;
  final bool falsch;
}

/// Mehrere Sätze hintereinander; bei einem passt das Gesicht nicht.
class Gesichtlesen extends Gespraechsschritt {
  Gesichtlesen._(Map<String, Object?> j) : saetze = [for (final s in j.liste('saetze')) Gesichtssatz._(s)], antwort = j.text('antwort');

  final List<Gesichtssatz> saetze;

  /// Was die Person sagt, wenn man sie ertappt.
  final String antwort;
}

/// Die Person stockt. Wer jetzt redet, macht es ihr leicht; wer schweigt, hört mehr.
class Schweigen extends Gespraechsschritt {
  Schweigen._(Map<String, Object?> j)
    : text = j.text('text'),
      miene = Gespraechsschritt._miene(j),
      koeder = [for (final z in j['zeilen'] as List? ?? const []) z as String],
      bruch = j.text('antwort'),
      dann = j.text('satz'),
      sekunden = (j['sekunden'] as num?)?.toDouble() ?? 5;

  final String text, bruch, dann;
  final PortraitStimmung miene;

  /// Was sie dazwischenwirft, damit du etwas sagst.
  final List<String> koeder;
  final double sekunden;
}

/// Ein ganzes Gespräch: Schritte, Fehler, Vertrauen.
class Befragung {
  Befragung(Map<String, Object?> szene)
    : person = szene.text('person'),
      schluss = szene.text('satz'),
      schlussmiene = Gespraechsschritt._miene(szene, 'schlussmiene', PortraitStimmung.freundlich),
      schritte = [for (final s in szene.liste('schritte')) Gespraechsschritt.aus(s)];

  final String person;

  /// Womit die Person zu erzählen anfängt.
  final String schluss;
  final PortraitStimmung schlussmiene;
  final List<Gespraechsschritt> schritte;

  int _i = 0;
  double fehler = 0;

  Gespraechsschritt? get jetzt => _i < schritte.length ? schritte[_i] : null;
  bool get fertig => _i >= schritte.length;
  int get stelle => _i;

  void weiter() => _i++;
  void waehle(Tonwahl w) => fehler += switch (w.gut) { >= 2 => 0, 1 => 0.5, _ => 1 };
  void daneben() => fehler += 1;

  /// So weit ist die Person offen, 0 bis 1: Jeder Schritt bringt sie näher, jeder Fehler ein Stück zurück.
  double get vertrauen => schritte.isEmpty ? 1 : ((_i + 0.6 - fehler * 0.6) / (schritte.length + 0.6)).clamp(0.05, 1.0);

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: fehler < 1 ? 3 : (fehler < 2 ? 2 : 1), gefunden: {person});
}
