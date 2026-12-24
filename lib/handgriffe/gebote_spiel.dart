import 'handgriff.dart';

/// Was jemand im Saal mit den Händen macht. Jede Geste kann ein Gebot sein,
/// `finger` gibt es nur am Rahmen des Bilds.
enum Geste {
  keine,
  karte,
  nase,
  winken,
  faecher,
  buch,
  strecken,
  niesen,
  finger;

  static Geste von(Object? wort) => values.firstWhere((g) => g.name == wort, orElse: () => keine);
}

/// Ein Gebot: Wer es abgibt, womit, und was die anderen dabei tun.
class Gebot {
  Gebot(Map<String, Object?> d)
    : wer = d.text('wer'),
      geste = Geste.von(d['geste']),
      preis = d.ganz('preis'),
      text = d.text('text'),
      schauen = d.worte('schauen').toSet(),
      nebenbei = {for (final n in d.liste('nebenbei')) n.text('wer'): Geste.von(n['geste'])};

  final String wer, text;
  final Geste geste;
  final int preis;

  /// Wer den Hammer nur ansieht.
  final Set<String> schauen;
  final Map<String, Geste> nebenbei;
}

/// Du stehst am Pult und siehst in den Saal. Wer bietet, hebt etwas und schaut
/// dabei den Hammer an. Alle anderen kratzen sich, winken oder fächeln.
class GeboteSpiel {
  GeboteSpiel(Map<String, Object?> szene)
    : start = szene.ganz('start'),
      leute = szene.worte('leute'),
      gebote = [for (final g in szene.liste('gebote')) Gebot(g)],
      proteste = {for (final p in szene.liste('proteste')) p.text('wer'): p.text('text')};

  /// Kennung für den Rahmen des Bilds.
  static const bild = 'bild';

  /// Sekunden von einem Ruf zum nächsten.
  static const ruf = 3.4;

  final int start;
  final List<String> leute;
  final List<Gebot> gebote;
  final Map<String, String> proteste;

  int runde = 0;
  double zeit = 0;

  bool get fertig => runde >= gebote.length;
  Gebot? get jetzt => fertig ? null : gebote[runde];

  /// Was zuletzt geboten war.
  int get preis => runde == 0 ? start : gebote[runde - 1].preis;

  /// Alle, auf die man tippen kann.
  late final List<String> ziele = [...leute, bild];

  Geste geste(String wer) {
    final g = jetzt;
    return g == null ? Geste.keine : (g.wer == wer ? g.geste : g.nebenbei[wer] ?? Geste.keine);
  }

  /// Wie weit die Hand oben ist, 0 bis 1. Jeder hat seinen eigenen Takt.
  double hoch(String wer, {bool ruhig = false}) {
    if (geste(wer) == Geste.keine) return 0;
    if (ruhig) return 1;
    final i = ziele.indexOf(wer), dauer = 3.1 + 0.43 * (i % 4), t = (zeit + i * 1.27 + runde * 0.6) % dauer;
    const auf = 0.32;
    final oben = dauer * 0.56;
    if (t < auf) return _weich(t / auf);
    if (t < oben) return 1;
    return t < oben + auf ? _weich(1 - (t - oben) / auf) : 0;
  }

  static double _weich(double t) => t * t * (3 - 2 * t);

  /// Schaut jemand gerade den Hammer an? Wer bietet, nur solange die Hand oben
  /// ist. Wer etwas anderes tut, höchstens, wenn sie wieder unten ist.
  bool schaut(String wer, {bool ruhig = false}) {
    final g = jetzt;
    if (g == null) return true;
    if (g.schauen.contains(wer)) return true;
    final oben = hoch(wer, ruhig: ruhig) > 0.3;
    if (g.wer == wer) return oben;
    return !ruhig && g.nebenbei.containsKey(wer) && !oben && ziele.indexOf(wer).isEven;
  }

  /// Zeit vergeht. 1 bis 3: „Zum Ersten“ bis „Zum Dritten“, 0: noch einmal von vorn.
  int? schritt(double dt) {
    if (fertig) return null;
    final vorher = (zeit / ruf).floor();
    zeit += dt;
    final n = (zeit / ruf).floor();
    if (n == vorher) return null;
    if (n <= 3) return n;
    zeit = 0;
    return 0;
  }

  bool tippe(String wer) {
    if (jetzt?.wer != wer) {
      zeit = 0;
      return false;
    }
    runde++;
    zeit = 0;
    return true;
  }

  List<int> get stand => [runde];

  void uebernimm(Object? vorher) {
    if (vorher is List && vorher.length == 1 && vorher.first is int) runde = (vorher.first as int).clamp(0, gebote.length);
    zeit = 0;
  }
}
