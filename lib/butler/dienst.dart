import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../puppenhaus/tage.dart' show Nachtkalender;
import 'aufgabe.dart';
import 'vorrat.dart';
import 'werk.dart';

enum Dienstart { abend, tag, ohneende, uebung }

/// Was an einem Dienst feststeht, bevor es zum ersten Mal klingelt.
class Dienstplan {
  const Dienstplan({required this.art, required this.saat, this.schwer = 0, this.tempo = 1, this.aufgaben, this.haupt, this.abend = 0, this.tag});
  final Dienstart art;
  final int saat, schwer, abend;
  final double tempo;

  /// Ohne Liste hört es nicht auf, ehe die Handschuhe voll sind.
  final List<String>? aufgaben;
  final String? haupt, tag;

  static Dienstplan fuerAbend(Abend a, [int versuch = 0]) => Dienstplan(art: Dienstart.abend, saat: 900 + a.nr * 101 + versuch * 7, schwer: a.schwer, tempo: a.tempo, aufgaben: a.aufgaben, haupt: a.haupt, abend: a.nr);

  /// Der Dienst des Tages: für alle derselbe, zum Wochenende hin schwerer.
  static Dienstplan fuerTag(DateTime tag) {
    final t = Nachtkalender.schreibe(tag), saat = Rng.hashString('butler $t') & 0x3FFFFFFF, z = math.Random(saat);
    return Dienstplan(
      art: Dienstart.tag,
      saat: saat,
      schwer: const [0, 0, 1, 1, 1, 2, 2][tag.weekday - 1],
      tempo: const [1.0, 1.1, 1.0, 1.1, 1.2, 1.1, 1.2][tag.weekday - 1],
      aufgaben: ([...kleine]..shuffle(z)).take(12).toList(),
      haupt: hauptgaenge.keys.elementAt(z.nextInt(hauptgaenge.length)),
      tag: t,
    );
  }

  static Dienstplan ohneEnde(int saat) => Dienstplan(art: Dienstart.ohneende, saat: saat);

  /// Eine einzige Aufgabe, immer wieder.
  static Dienstplan uebung(String id, int saat) => Dienstplan(art: Dienstart.uebung, saat: saat, aufgaben: [id]);
}


/// Ein Dienst von der ersten Klingel bis zum Zeugnis.
class Dienst {
  Dienst(this.plan);
  final Dienstplan plan;

  static const handschuhe = 4;

  final ergebnis = <(String, bool)>[];
  int flecken = 0;

  int get nr => ergebnis.length;
  int get geschafft => ergebnis.where((e) => e.$2).length;
  bool get endlos => plan.art == Dienstart.ohneende || plan.art == Dienstart.uebung;

  /// Alle Klingeln samt Hauptgang.
  int? get laenge => endlos ? null : plan.aufgaben!.length + (plan.haupt == null ? 0 : 1);

  bool _hauptgang = false;
  bool get verloren => flecken >= (plan.art == Dienstart.uebung ? 3 : handschuhe);
  bool get vollbracht => _hauptgang;
  bool get fertig => verloren || vollbracht;

  /// Kleine Aufgaben, die schon hinter einem liegen. Der Hauptgang wird wiederholt, bis er sitzt.
  int get _klein => endlos ? nr : math.min(nr, plan.aufgaben!.length);

  late final _beutel = <String>[];

  /// Die Kennung der Aufgabe, die als [n]te kommt.
  String was(int n) {
    if (plan.art == Dienstart.uebung) return plan.aufgaben!.single;
    if (!endlos) return n < plan.aufgaben!.length ? plan.aufgaben![n] : plan.haupt!;
    if (_alleFuenfzehn(n)) return hauptgaenge.keys.elementAt((plan.saat + n ~/ 15) % hauptgaenge.length);
    // Erst kommt alles einmal, dann mischt sich der Stapel neu.
    while (_beutel.length <= n) {
      final neu = [...kleine]..shuffle(math.Random(plan.saat + _beutel.length * 13));
      if (_beutel.isNotEmpty && neu.take(4).any(_beutel.skip(_beutel.length - 4).contains)) neu.addAll([for (var i = 0; i < 4; i++) neu.removeAt(0)]);
      _beutel.addAll(neu);
    }
    return _beutel[n];
  }

  static bool _alleFuenfzehn(int n) => n % 15 == 14;

  String get jetzt => was(nr);
  bool get haupt => hauptgaenge.containsKey(jetzt);

  double tempo([int? n]) {
    final i = n ?? nr;
    if (hauptgaenge.containsKey(was(i))) return plan.tempo;
    return switch (plan.art) {
      Dienstart.uebung => math.min(1.9, 1 + geschafft ~/ 4 * 0.1),
      Dienstart.ohneende => math.min(2.1, 1 + (i ~/ 5) * 0.08),
      _ => plan.tempo + (i * 3 ~/ math.max(1, plan.aufgaben!.length)).clamp(0, 2) * 0.12,
    };
  }

  int get schwer => switch (plan.art) { Dienstart.uebung => (geschafft ~/ 5).clamp(0, 2), Dienstart.ohneende => nr < 9 ? 0 : (nr < 24 ? 1 : 2), _ => plan.schwer };

  /// Zieht das Tempo mit der nächsten Klingel an?
  bool get schneller => nr > 0 && !haupt && ergebnis.isNotEmpty && !hauptgaenge.containsKey(ergebnis.last.$1) && tempo() > tempo(nr - 1) + 0.01;

  Los los(Butlervorrat v) => (schwer: schwer, z: math.Random(plan.saat * 31 + nr * 7919 + flecken), worte: v.worte);
  Aufgabe neu(Butlervorrat v) => baue(jetzt, los(v));

  /// Meldet, wie es ausging. Gibt `true` zurück, wenn ein Hauptgang ohne Ende einen Handschuh gewaschen hat.
  bool merke(bool gut) {
    final war = jetzt, gross = haupt;
    ergebnis.add((war, gut));
    if (!gut) flecken++;
    if (gross && gut && !endlos) _hauptgang = true;
    if (gross && gut && endlos && flecken > 0) {
      flecken--;
      return true;
    }
    return false;
  }

  /// Null bis drei: drei für eine weiße Weste.
  int get sterne => !vollbracht ? 0 : (flecken == 0 ? 3 : (flecken < 3 ? 2 : 1));

  /// Die Note im Zeugnis. Wer ohne Ende dient, wird an den Klingeln gemessen.
  int get note => endlos ? (geschafft >= 45 ? 3 : (geschafft >= 25 ? 2 : (geschafft >= 10 ? 1 : 0))) : sterne;

  /// Wie weit der Abend ist, null bis eins.
  double get weit => laenge == null ? 0 : _klein / laenge!;
}
