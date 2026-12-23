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

  factory Stadtstand.ausJson(Map<String, Object?> j) {
    final s = Stadtstand()
      ..tag = j['tag'] as int? ?? 0
      ..zeit = (j['zeit'] as int? ?? 0).clamp(0, 2)
      ..kleid = j['kleid'] as String?
      ..verfolgt = j['verfolgt'] as String?
      ..bittenTag = j['bittenTag'] as int? ?? -1
      ..bitten = j['bitten'] as int? ?? 0;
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
  };
}
