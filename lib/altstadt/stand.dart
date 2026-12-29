import 'faelle.dart';
import 'boule.dart';
import 'kanal.dart';
import 'schach.dart';

/// Was in der Altstadt schon geschehen ist: der Tag, wen man kennt, welche
/// Gefallen offen sind, was in der Tasche steckt und welche Bilder es gibt.
class Stadtstand {
  Stadtstand();

  /// Tage seit dem ersten Besuch, und die Zeit: 0 Tag, 1 Dämmerung, 2 Abend.
  int tag = 0, zeit = 0;

  final Set<String> merker = {};

  /// Gehörte Geschichten (Kennung des Plauschs).
  final Set<String> gehoert = {};

  /// Offene Gefallen: Kennung → Nummer des Schritts.
  final Map<String, int> offen = {};
  final Set<String> erledigt = {};

  /// Fundsachen, Sachen für andere.
  final List<String> tasche = [];
  final Set<String> zurueck = {};
  final Set<String> motive = {};
  final Set<String> kleider = {};
  String? kleid;

  /// Der Gefallen, der oben im Bild steht.
  String? verfolgt;

  /// Um wie viele Gefallen man am Tag [bittenTag] schon gebeten wurde.
  int bittenTag = -1, bitten = 0;

  /// Wer wann zuletzt etwas Neues erzählt hat: Person → Tag mal drei plus Zeit.
  final Map<String, int> erzaehlt = {};

  /// Beim Suchen schon nachgesehen: `<gefallen>:<schritt>:<ort>`.
  final Set<String> nachgesehen = {};

  /// Der kleine Fall, der gerade auf dem Tisch liegt, und alle gelösten, die ältesten zuerst.
  KleinerFall? fall;
  final List<GeloesterFall> geloest = [];

  /// Tag mal drei plus Zeit, zu der zuletzt ein Fall zu Ende ging; bis dahin gemeldete Fälle.
  int fallZeit = -1, fallGemeldet = -1;

  /// Das Schachspiel mit den Leuten und Bertas Rätselheft.
  Schachstand schach = Schachstand();

  /// Boule im Stadtpark.
  Boulestand boule = Boulestand();

  /// Magnetangeln am Kanal.
  Kanalstand kanal = Kanalstand();

  factory Stadtstand.ausJson(Map<String, Object?> j) {
    final s = Stadtstand()
      ..tag = j['tag'] as int? ?? 0
      ..zeit = (j['zeit'] as int? ?? 0).clamp(0, 2)
      ..kleid = j['kleid'] as String?
      ..verfolgt = j['verfolgt'] as String?
      ..bittenTag = j['bittenTag'] as int? ?? -1
      ..bitten = j['bitten'] as int? ?? 0
      ..fallZeit = j['fallZeit'] as int? ?? -1
      ..fallGemeldet = j['fallGemeldet'] as int? ?? -1
      ..schach = switch (j['schach']) { final Map m => Schachstand.ausJson(m.cast()), _ => Schachstand() }
      ..boule = switch (j['boule']) { final Map m => Boulestand.ausJson(m.cast()), _ => Boulestand() }
      ..kanal = switch (j['kanal']) { final Map m => Kanalstand.ausJson(m.cast()), _ => Kanalstand() }
      ..fall = switch (j['fall']) { final Map f => KleinerFall.ausJson(f.cast()), _ => null };
    void lies(String feld, dynamic ziel) => ziel.addAll([for (final x in j[feld] as List? ?? const []) x as String]);
    lies('merker', s.merker);
    lies('gehoert', s.gehoert);
    lies('erledigt', s.erledigt);
    lies('tasche', s.tasche);
    lies('zurueck', s.zurueck);
    lies('motive', s.motive);
    lies('kleider', s.kleider);
    lies('nachgesehen', s.nachgesehen);
    s.offen.addAll(((j['offen'] as Map?) ?? const {}).cast<String, int>());
    for (final g in (j['geloest'] as List? ?? const []).cast<List>()) {
      s.geloest.add((vorfall: g[0] as String, taeter: g[1] as String, sterne: g[2] as int));
    }
    s.erzaehlt.addAll(((j['erzaehlt'] as Map?) ?? const {}).cast<String, int>());
    return s;
  }

  Map<String, Object?> toJson() => {
    'tag': tag,
    'zeit': zeit,
    'merker': [...merker],
    'gehoert': [...gehoert],
    'offen': offen,
    'bittenTag': bittenTag,
    'bitten': bitten,
    'erzaehlt': erzaehlt,
    'erledigt': [...erledigt],
    'tasche': tasche,
    'zurueck': [...zurueck],
    'motive': [...motive],
    'kleider': [...kleider],
    'nachgesehen': [...nachgesehen],
    'kleid': ?kleid,
    'verfolgt': ?verfolgt,
    'fall': ?fall?.toJson(),
    'schach': schach.toJson(),
    'boule': boule.toJson(),
    'kanal': kanal.toJson(),
    'fallZeit': fallZeit,
    'fallGemeldet': fallGemeldet,
    'geloest': [for (final g in geloest) [g.vorfall, g.taeter, g.sterne]],
  };
}
