import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Rechending { gelegt, gestellt, zahn, gedreht, klemmt, geschoben, leer, voll, stimmt, fehlt, ganz, fertig }

/// Ein Preis und wie oft er gezählt wird. Weniger als null heißt: abziehen, also rückwärts kurbeln.
class Rechenschritt {
  const Rechenschritt(this.setz, this.mal);

  final int setz, mal;
}

/// Ein Zettel, der nachgerechnet wird: eine Rechnung oder ein Vorrat, von dem jeden Tag etwas weggeht.
class Rechenzettel {
  Rechenzettel(Map<String, Object?> d)
    : titel = d.text('titel'),
      ware = d.text('ware'),
      stueck = d.ganz('stueck', 1),
      preis = d.ganz('preis', 1),
      voll = d.ganz('voll'),
      bezahlt = d.ganz('bezahlt', d.ganz('stueck', 1) * d.ganz('preis', 1));

  final String titel, ware;
  final int stueck, preis;

  /// So viel war einmal darin. Null: Es ist eine Rechnung.
  final int voll;
  final int bezahlt;

  int get summe => stueck * preis;
  bool get vorrat => voll > 0;

  /// Bei dieser stimmt etwas nicht.
  bool get falsch => vorrat || bezahlt != summe;

  late final List<Rechenschritt> schritte = [
    if (vorrat) ...[Rechenschritt(voll, 1), Rechenschritt(preis, -stueck)] else ...[Rechenschritt(preis, stueck), if (bezahlt != summe) Rechenschritt(bezahlt, -1)],
  ];

  /// Was nach Schritt [n] im Fenster steht.
  int ziel(int n) => [for (final s in schritte.take(n + 1)) s.setz * s.mal].fold(0, (a, b) => a + b);
}

/// Eine Rechenmaschine mit Kurbel. Oben stellt man eine Zahl ein, jede Umdrehung zählt sie unten dazu, rückwärts zieht sie ab, und der Schlitten macht aus eins
/// zehn. Gerechnet wird, bis man den Zettel findet, auf dem etwas fehlt.
class RechenSpiel extends ChangeNotifier {
  RechenSpiel(this.szene) {
    zettel = [for (final d in szene.liste('zettel')) Rechenzettel(d)];
    stand = List.filled(zettel.length, 0);
    komma = szene.ganz('komma');
    if (zettel.length == 1) liegt = 0;
  }

  final Map<String, Object?> szene;
  late final List<Rechenzettel> zettel;

  /// Wie viele Schritte auf jedem Zettel schon gerechnet sind.
  late final List<int> stand;

  /// So viele Stellen hinter dem Komma.
  late final int komma;

  static const stellen = 5, fenster = 7, schlittenMax = 2;
  static final int _voll = math.pow(10, fenster).toInt();

  /// Die Schieber von hinten nach vorn: Einer, Zehner, Hunderter.
  final stell = List.filled(stellen, 0);
  int schlitten = 0, werk = 0, zaehler = 0;
  int? liegt;

  /// Wo die Kurbel steht: 0 ist unten, 1 eine ganze Umdrehung vor, -1 eine zurück.
  double kurbel = 0;
  int _zahn = 0;
  bool _klemmt = false;

  /// Wohin sie von selbst weiterläuft, wenn niemand sie hält, und wie oft danach noch.
  int? laeuft;
  int nochmal = 0;

  int tipps = 0;
  double seit = 0;
  bool geschafft = false;
  bool get fertig => geschafft && seit > 2;

  bool get ruht => kurbel == 0 && laeuft == null;
  int get wert => [for (var i = stellen - 1; i >= 0; i--) stell[i]].fold(0, (a, b) => a * 10 + b);
  int get schub => math.pow(10, schlitten).toInt();
  Rechenzettel? get blatt => liegt == null ? null : zettel[liegt!];
  bool fertigGerechnet(int i) => stand[i] >= zettel[i].schritte.length;
  int get gerechnet => [for (var i = 0; i < zettel.length; i++) i].where(fertigGerechnet).length;

  /// Was man auf dem Zettel, der vorn liegt, als Nächstes rechnet.
  Rechenschritt? get jetzt => switch (blatt) {
    final b? when !fertigGerechnet(liegt!) => b.schritte[stand[liegt!]],
    _ => null,
  };

  /// Hat man den mit dem Fehler schon in der Hand, bleibt er liegen.
  bool darfLegen(int i) => !geschafft && ruht && i != liegt && !fertigGerechnet(i) && (liegt == null || fertigGerechnet(liegt!) || stand[liegt!] == 0);

  Rechending? lege(int i) {
    if (!darfLegen(i)) return null;
    liegt = i;
    werk = zaehler = 0;
    notifyListeners();
    return Rechending.gelegt;
  }

  Rechending? stelle(int stelle_, int ziffer) {
    if (geschafft || !ruht || stelle_ < 0 || stelle_ >= stellen || stell[stelle_] == ziffer.clamp(0, 9)) return null;
    stell[stelle_] = ziffer.clamp(0, 9);
    notifyListeners();
    return Rechending.gestellt;
  }

  Rechending? stelleAlle(int zahl) {
    if (geschafft || !ruht || zahl == wert) return null;
    for (var i = 0; i < stellen; i++) {
      stell[i] = zahl % 10;
      zahl ~/= 10;
    }
    notifyListeners();
    return Rechending.gestellt;
  }

  Rechending? schiebe(int wohin) {
    final n = wohin.clamp(0, schlittenMax);
    if (geschafft || !ruht || n == schlitten) return null;
    schlitten = n;
    notifyListeners();
    return Rechending.geschoben;
  }

  /// Alles unten auf null. Auch der Zettel fängt dann von vorn an.
  Rechending? loesche() {
    if (geschafft || !ruht || (werk == 0 && zaehler == 0)) return null;
    werk = zaehler = 0;
    if (liegt case final i? when !fertigGerechnet(i)) stand[i] = 0;
    notifyListeners();
    return Rechending.leer;
  }

  /// Weniger als nichts kann sie nicht, und mehr als sieben Stellen auch nicht.
  bool geht(int richtung) {
    final neu = werk + richtung * wert * schub;
    return neu >= 0 && neu < _voll;
  }

  /// Dreht ein Stück weiter, höchstens eine halbe Umdrehung auf einmal.
  void drehe(double d, void Function(Rechending) hoere) {
    if (geschafft) return;
    laeuft = null;
    nochmal = 0;
    _weiter(kurbel + d.clamp(-0.5, 0.5), hoere);
    notifyListeners();
  }

  void _weiter(double neu, void Function(Rechending) hoere) {
    final r = neu > 0 ? 1 : -1;
    if (neu != 0 && !geht(r)) {
      kurbel = neu.clamp(-0.09, 0.09);
      if (!_klemmt && neu.abs() > 0.09) {
        _klemmt = true;
        hoere(Rechending.klemmt);
      }
      return;
    }
    kurbel = neu;
    final z = (kurbel * 10).truncate();
    if (z != _zahn) {
      _zahn = z;
      if (kurbel.abs() < 1) hoere(Rechending.zahn);
    }
    if (kurbel.abs() >= 1) {
      kurbel -= r;
      _zahn = 0;
      werk += r * wert * schub;
      zaehler += r * schub;
      hoere(Rechending.gedreht);
      _pruefe(hoere);
    }
  }

  /// Losgelassen: Über die Hälfte läuft sie von selbst herum, sonst fällt sie zurück.
  void lasse() {
    _klemmt = false;
    if (kurbel == 0) return;
    laeuft = kurbel.abs() > 0.45 ? kurbel.sign.toInt() : 0;
    notifyListeners();
  }

  /// Einmal ganz herum, von selbst.
  Rechending? kurble(int richtung) {
    // Wer schneller tippt, als sie sich dreht, wird nicht vergessen.
    if (!geschafft && laeuft == richtung && nochmal < 9) nochmal++;
    if (geschafft || !ruht) return null;
    if (!geht(richtung)) return Rechending.klemmt;
    laeuft = richtung;
    notifyListeners();
    return Rechending.zahn;
  }

  void _pruefe(void Function(Rechending) hoere) {
    final i = liegt;
    if (i == null || fertigGerechnet(i) || werk != zettel[i].ziel(stand[i])) return;
    stand[i]++;
    zaehler = nochmal = 0;
    laeuft = null;
    kurbel = 0;
    if (!fertigGerechnet(i)) {
      hoere(zettel[i].vorrat ? Rechending.voll : Rechending.fehlt);
    } else if (zettel[i].falsch || gerechnet == zettel.length) {
      geschafft = true;
      seit = 0;
      hoere(Rechending.ganz);
    } else {
      hoere(Rechending.stimmt);
    }
  }

  void schritt(double dt, void Function(Rechending) hoere) {
    if (geschafft) {
      final war = fertig;
      seit += dt;
      if (fertig && !war) {
        hoere(Rechending.fertig);
        notifyListeners();
      }
      return;
    }
    final l = laeuft;
    if (l == null) return;
    if (l == 0) {
      kurbel = kurbel > 0 ? math.max(0, kurbel - dt * 1.6) : math.min(0, kurbel + dt * 1.6);
      _zahn = 0;
      if (kurbel == 0) laeuft = null;
    } else {
      final blieb = kurbel;
      _weiter(kurbel + l * dt * 1.5, hoere);
      // Einmal herum: Dann rastet sie unten ein.
      if (kurbel.abs() < blieb.abs() || laeuft == null) {
        kurbel = 0;
        if (nochmal > 0 && laeuft != null && geht(l)) {
          nochmal--;
        } else {
          laeuft = null;
          nochmal = 0;
        }
      }
    }
    notifyListeners();
  }

  /// Welcher Zettel es ist, dann einstellen, schieben, kurbeln: Jeder Tipp tut den nächsten Handgriff.
  Rechending? tipp() {
    if (geschafft || !ruht) return null;
    tipps++;
    notifyListeners();
    final wer = math.max(0, zettel.indexWhere((z) => z.falsch));
    if (liegt != wer && darfLegen(wer)) return lege(wer);
    final s = jetzt!, rest = blatt!.ziel(stand[liegt!]) - werk;
    if (rest % s.setz != 0 || rest.sign != s.mal.sign) return loesche();
    if (wert != s.setz) return stelleAlle(s.setz);
    final m = rest.abs() ~/ s.setz, n = math.min(schlittenMax, '$m'.length - 1);
    return schiebe(n) ?? kurble(rest.sign);
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (tipps > 1 ? 1 : 0) - (tipps > 6 ? 1 : 0)));
}
