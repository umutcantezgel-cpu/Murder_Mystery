import '../ohrenzeuge/wuerfel.dart' show Glueck;
import 'kurzkrimi.dart';

/// Einer der drei Leute in einem selbst geschriebenen Fall: wer, und was er wie macht, als Platz in der Liste seiner Werte.
class Planperson {
  Planperson(this.wer, [Map<Merkmal, int>? wie]) : wie = {for (final m in Merkmal.values) m: wie?[m] ?? 0};
  int wer;
  final Map<Merkmal, int> wie;
}

/// Was an einem selbst geschriebenen Fall noch nicht stimmt.
sealed class Planfehler {
  const Planfehler();
}

/// [wer] klingt in allem, was zählt, genau wie der Täter.
class Doppelgaenger extends Planfehler {
  const Doppelgaenger(this.wer);
  final int wer;
}

/// Alle drei werden von derselben Person im Studio gesprochen.
class NurEineStimme extends Planfehler {
  const NurEineStimme();
}

/// Ein selbst geschriebener Fall. Er passt ganz in eine Zahl, darum lässt er sich als kurzer Code verschicken und läuft
/// überall, wo auch die gewürfelten Fälle laufen.
class Kurzplan {
  Kurzplan({this.tat = 0, this.wetter = 0, this.stufe = 1, this.taeter = 0, this.saat = 0, required this.leute}) : assert(leute.length == 3);

  int tat, wetter;

  /// Wie viel zählt, wie [Kurzbuch.stufe]: 1 Gang und Mitgebrachtes, 2 dazu die Anreise, 3 dazu das Klopfen.
  int stufe;

  /// Wer von den [leute]n es war.
  int taeter;

  /// Welche von den vielen Sätzen dazwischen fallen, und in welcher Reihenfolge die drei hereinkommen.
  int saat;
  final List<Planperson> leute;

  /// Selbst geschriebene Fälle liegen über allen gewürfelten.
  static const ab = 3000000;
  static const saaten = 50;

  /// So viel Platz hat jede Angabe in der Zahl. Es darf also neue Leute und Taten geben, ohne dass alte Codes kaputtgehen.
  static const _taten = 40, _wetter = 4, _leute = 20, _wie = {Merkmal.gang: 2, Merkmal.mit: 4, Merkmal.fort: 4, Merkmal.rein: 3};

  List<Merkmal> get offen => Merkmal.values.take(stufe + 1).toList();

  int get nummer {
    var n = saat;
    void dazu(int wert, int platz) => n = n * platz + wert;
    dazu(tat, _taten);
    dazu(wetter, _wetter);
    dazu(stufe - 1, 3);
    dazu(taeter, 3);
    for (final p in leute) {
      dazu(p.wer, _leute);
      for (final MapEntry(key: m, value: platz) in _wie.entries) {
        dazu(p.wie[m]!, platz);
      }
    }
    return ab + n;
  }

  /// Zurück aus der Zahl; `null`, wenn sie nichts Spielbares ergibt.
  static Kurzplan? lies(int nummer, Kurzbuch buch) {
    if (nummer < ab) return null;
    var n = nummer - ab;
    int weg(int platz) {
      final w = n % platz;
      n = n ~/ platz;
      return w;
    }

    final leute = <Planperson>[];
    for (var i = 0; i < 3; i++) {
      final wie = {for (final MapEntry(key: m, value: platz) in _wie.entries.toList().reversed) m: weg(platz)};
      leute.insert(0, Planperson(weg(_leute), wie));
    }
    final taeter = weg(3), stufe = weg(3) + 1, wetter = weg(_wetter), tat = weg(_taten);
    if (n >= saaten || tat >= buch.taten.length || wetter >= buch.wetter.length) return null;
    if (leute.any((p) => p.wer >= buch.leute.length || p.wie.entries.any((e) => e.value >= buch.leute[p.wer].werte(e.key).length))) return null;
    if ({for (final p in leute) p.wer}.length < 3) return null;
    final plan = Kurzplan(tat: tat, wetter: wetter, stufe: stufe, taeter: taeter, saat: n, leute: leute);
    return plan.fehler(buch).isEmpty ? plan : null;
  }

  /// Ohne I, L, O und U: So verliest sich niemand, der den Code von einem Bildschirm abtippt.
  static const _zeichen = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  /// So steht er im Link und auf dem Bildschirm.
  String get code {
    var n = nummer - ab, s = '';
    do {
      s = _zeichen[n % 32] + s;
      n = n ~/ 32;
    } while (n > 0);
    return s;
  }

  /// Aus einem Code oder einem ganzen Link, wie ihn jemand geschickt hat.
  static Kurzplan? ausText(String text, Kurzbuch buch) {
    final t = text.trim(), roh = RegExp(r'[?&]fall=([0-9A-Za-z]+)').firstMatch(t)?.group(1) ?? t.replaceAll(RegExp(r'[\s.-]'), '');
    final s = roh.toUpperCase().replaceAll('O', '0').replaceAll(RegExp('[IL]'), '1');
    if (s.isEmpty || s.length > 10) return null;
    var n = 0;
    for (final z in s.split('')) {
      final w = _zeichen.indexOf(z);
      if (w < 0) return null;
      n = n * 32 + w;
    }
    return lies(ab + n, buch);
  }

  String wert(Kurzbuch buch, int i, Merkmal m) => buch.leute[leute[i].wer].werte(m)[leute[i].wie[m]!];

  /// Worin sich [i] vom Täter unterscheidet, soweit es zählt.
  Set<Merkmal> anders(Kurzbuch buch, int i) => {for (final m in offen) if (wert(buch, i, m) != wert(buch, taeter, m)) m};

  List<Planfehler> fehler(Kurzbuch buch) => [
        if ({for (final p in leute) buch.leute[p.wer].stimme}.length < 2) const NurEineStimme(),
        for (var i = 0; i < 3; i++)
          if (i != taeter && anders(buch, i).isEmpty) Doppelgaenger(i),
      ];

  /// 1 bis 3: Je weniger die anderen abweichen, desto genauer muss man hinhören.
  int kniff(Kurzbuch buch) {
    final d = [for (var i = 0; i < 3; i++) if (i != taeter) anders(buch, i)], n = d[0].length + d[1].length;
    return n > 3 ? 1 : (n == 2 && (d[0].first != d[1].first) ? 3 : 2);
  }

  /// Ein fertiger Fall zum Umbauen.
  static Kurzplan wuerfle(Kurzbuch buch, int saat) {
    for (var v = 0; ; v++) {
      final w = Glueck(saat * 31 + v * 7), leute = w.misch([for (var i = 0; i < buch.leute.length; i++) i]).take(3);
      final plan = Kurzplan(
        tat: w.bis(buch.taten.length),
        wetter: w.bis(buch.wetter.length),
        stufe: 1 + w.bis(3),
        taeter: w.bis(3),
        saat: w.bis(saaten),
        leute: [for (final i in leute) Planperson(i, {for (final m in Merkmal.values) m: w.bis(buch.leute[i].werte(m).length)})],
      );
      if (plan.fehler(buch).isEmpty) return plan;
    }
  }
}
