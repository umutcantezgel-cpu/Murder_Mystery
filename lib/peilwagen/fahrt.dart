import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'nacht.dart';
import 'stadt.dart';

/// Ein Strich auf dem Plan: von hier aus lag er in dieser Richtung.
class Strich {
  const Strich(this.von, this.winkel, this.minute, this.abend, {this.sicher = true, this.wer});
  final Offset von;
  final double winkel;
  final int minute, abend;

  /// Am Gaswerk geht die Nadel nie ganz hinunter; so ein Strich zählt nicht.
  final bool sicher;

  /// Wer ihn gezogen hat, wenn es nicht der Wagen war.
  final String? wer;
}

/// Was beim Läuten herauskam.
enum Klingel { gefunden, falsch, steg, erst }

/// Eine Nacht am Drehrahmen: wo der Wagen steht, wie der Rahmen steht, was man davon hört und
/// welche Striche schon auf dem Plan sind. Zeit vergeht nur, wenn man etwas tut.
class Fahrt extends ChangeNotifier {
  Fahrt(this.stadt, this.nacht)
    : ecke = stadt.ecken[nacht.start]!,
      welle = nacht.suchen == null ? null : _skala.$1 + 40.0,
      aufSendung = nacht.abende == 1 && nacht.freunde.isEmpty;

  final Stadt stadt;
  final Nacht nacht;

  /// Ein Strich kostet zwei Minuten, Läuten drei.
  static const strichDauer = 2, laeutDauer = 3;

  static const _skala = (900.0, 1500.0);
  static double get skalaVon => _skala.$1;
  static double get skalaBis => _skala.$2;

  Ecke ecke;

  /// Dorthin schaut der Rahmen, wenn er nichts hört: 0 bis unter 180 Grad.
  double winkel = 45;

  /// Die eingestellte Welle, wenn man sie erst suchen muss.
  double? welle;
  int minute = 0, abend = 0, falsche = 0, tipps = 0;
  bool aufSendung;
  final List<Strich> striche = [];
  final Set<String> gefunden = {};
  bool erstGehoert = false;

  /// Wer von den Freunden gerade ansagt.
  int freundNr = 0;
  Freund? get freund => freundNr < nacht.freunde.length ? nacht.freunde[freundNr] : null;

  /// Von hier geht der nächste Strich aus.
  Offset get standort => freund == null ? ecke.ort : stadt.haeuser[freund!.haus]!.ort;

  int get uhr => (nacht.uhr + minute) % (24 * 60);
  int get rest => math.max(0, nacht.minuten - minute);
  bool get fertig => nacht.gesucht.every((s) => gefunden.contains(s.id));

  Offset ortVon(Sender s) => stadt.haeuser[s.hausBei(minute)]!.ort;
  double _weit(Sender s) => (ortVon(s) - ecke.ort).distance;

  /// Der Wagen ist zu nahe, und der Sender schweigt.
  bool get verscheucht => nacht.scheu > 0 && nacht.sender.any((s) => _weit(s) < nacht.scheu);
  bool get zuNah => nacht.uebersteuert > 0 && nacht.sender.any((s) => _weit(s) < nacht.uebersteuert);

  double get _blech => math.max(0, 1 - (stadt.stoert - ecke.ort).distance / stadt.stoerweite);
  bool get gestoert => _blech > 0;

  /// Wie genau die Welle getroffen ist, 0 bis 1.
  double get abstimmung => welle == null ? 1 : math.exp(-math.pow((welle! - nacht.suchen!) / 7, 2)).toDouble();

  /// Der Pfeifton neben der Welle: 0 genau darauf und weit davon weg.
  double get pfiff {
    if (welle == null) return 0;
    final d = (welle! - nacht.suchen!).abs();
    return d < 2 || d > 34 ? 0 : math.sin(math.pi * (d - 2) / 32);
  }

  double get pfiffhoehe => welle == null ? 1 : 0.2 + (welle! - nacht.suchen!).abs() / 20;

  /// In welche Richtung dieser Sender hier still wird. Neben dem Gaswerk zieht das Blech daran.
  double richtungVon(Sender s) {
    final echt = richtung(ecke.ort, ortVon(s));
    if (!gestoert) return echt;
    final zum = richtung(ecke.ort, stadt.stoert);
    return (echt + drehung(echt, zum) * (0.25 + 0.5 * _blech) + 180) % 180;
  }

  /// Wie laut dieser Sender gerade ist, 0 bis 1.
  double pegel(Sender s) {
    if (!aufSendung || verscheucht || gefunden.contains(s.id) && s.id != nacht.erst) return 0;
    final weit = _weit(s);
    if (weit < nacht.uebersteuert) return 1;
    final kraft = (1.12 - weit / 170).clamp(0.45, 1.0) * (s.id == nacht.erst ? 0.55 : 1);
    final ab = math.sin(abstand(winkel, richtungVon(s)) * math.pi / 180);
    return math.max(ab, 0.3 * _blech + (gestoert ? 0.2 : 0)) * kraft * abstimmung;
  }

  /// Was die Nadel zeigt: alle Sender zusammen über dem Rauschen.
  double get nadel {
    var summe = 0.0;
    for (final s in nacht.sender) {
      summe += math.pow(pegel(s), 2);
    }
    return math.max(math.sqrt(summe).clamp(0.0, 1.0), 0.04 + 0.34 * nacht.rauschen);
  }

  void dreh(double grad) {
    winkel = ((winkel + grad) % 180 + 180) % 180;
    notifyListeners();
  }

  void stelle(double grad) {
    winkel = (grad % 180 + 180) % 180;
    notifyListeners();
  }

  void stelleWelle(double w) {
    welle = w.clamp(_skala.$1, _skala.$2);
    notifyListeners();
  }

  List<String> wegVon(String von, String zu) => stadt.weg(von, zu, gesperrt: nacht.gesperrt);
  List<String> wegNach(String zu) => wegVon(ecke.id, zu);
  int minutenNach(String zu) => stadt.minuten(wegNach(zu));

  void fahre(String zu) {
    if (wegNach(zu).isEmpty) return;
    if (aufSendung) minute += minutenNach(zu);
    ecke = stadt.ecken[zu]!;
    notifyListeners();
  }

  /// In den Nächten mit nur einem Strich: Jetzt fängt er an.
  void warte() {
    minute = 0;
    aufSendung = true;
    notifyListeners();
  }

  /// Zieht den Strich. `false`, wenn er nicht durch das geht, was der Freund gesagt hat.
  bool ziehe() {
    if (freund case final f?) {
      final soll = richtung(standort, stadt.zeichen[f.zeichen]!.ort);
      if (abstand(soll, winkel) > 3) return false;
      striche.add(Strich(standort, soll, 0, 0, wer: f.wer, sicher: !f.falsch));
      freundNr++;
      if (freund == null) aufSendung = true;
      notifyListeners();
      return true;
    }
    striche.add(Strich(ecke.ort, winkel, minute, abend, sicher: !gestoert && !zuNah));
    if (nacht.abende > 1) {
      abend++;
      aufSendung = false;
    } else {
      minute += strichDauer;
    }
    notifyListeners();
    return true;
  }

  /// Nimmt einen Strich wieder weg. Die Zeit bekommt man nicht zurück.
  void wische(int i) {
    if (striche[i].wer != null) return;
    striche.removeAt(i);
    notifyListeners();
  }

  /// Wer schneller ist als der, den er sucht, wartet höchstens so lange vor dem Haus auf ihn.
  static const geduld = 10;

  /// Hin zum Haus und läuten.
  Klingel laeute(String haus) {
    if (nacht.erst != null && !erstGehoert) return Klingel.erst;
    final h = stadt.haeuser[haus]!;
    fahre(stadt.eckeBei(h.ort).id);
    if (nacht.freunde.isEmpty) minute += laeutDauer;
    for (final s in nacht.gesucht) {
      final bald = s.spur.where((x) => x.haus == haus && x.ab > minute && x.ab <= minute + geduld).firstOrNull;
      if (bald != null && !gefunden.contains(s.id)) minute = bald.ab;
    }
    final da = nacht.gesucht.where((s) => !gefunden.contains(s.id) && s.hausBei(minute) == haus && (!nacht.nurEnde || haus == s.spur.last.haus)).firstOrNull;
    if (da != null) {
      gefunden.add(da.id);
      zuletzt = da;
    } else {
      falsche++;
    }
    notifyListeners();
    return da != null ? Klingel.gefunden : (h.anleger ? Klingel.steg : Klingel.falsch);
  }

  /// Wen man zuletzt gefunden hat.
  Sender? zuletzt;

  /// In den drei Nächten ohne Tür: Schneiden sich zwei Striche sauber dort, wo er wohnt?
  bool get genug {
    final s = nacht.sender.first, ort = ortVon(s);
    bool gut(Strich x) => daneben(x.von, x.winkel, ort) < 4.5;
    return striche.any((a) => gut(a) && striche.any((b) => gut(b) && abstand(a.winkel, b.winkel) > 22));
  }

  /// Seine Sendezeit ist um. Morgen geht es an derselben Stelle weiter.
  bool get um => nacht.freunde.isEmpty && nacht.abende == 1 && minute >= nacht.minuten;
  void naechsterAbend() {
    abend++;
    minute = 0;
    if (nacht.sender.any((s) => s.wandert)) striche.clear();
    notifyListeners();
  }

  /// Der Störer ist ausgeblendet, der andere zu hören.
  bool get hoertErst {
    if (nacht.erst == null || erstGehoert) return false;
    final laut = nacht.sender.firstWhere((s) => s.id == nacht.erst), stoerer = nacht.gesucht.first;
    return pegel(stoerer) < 0.075 && pegel(laut) > 0.2;
  }

  /// Kreuzen sich zwei gute Striche in der Nähe eines Hauses?
  Offset? get kreuz {
    final gut = [for (final s in striche) if (s.sicher && (!nacht.sender.any((x) => x.wandert) || s.minute > minute - 12)) s];
    if (gut.length < 2) return null;
    for (var i = gut.length - 2; i >= 0; i--) {
      final o = kreuzung(gut[i].von, gut[i].winkel, gut.last.von, gut.last.winkel);
      if (o != null && o.dx > 0 && o.dx < Stadt.breite && o.dy > 0 && o.dy < Stadt.hoehe) return o;
    }
    return null;
  }

  /// Drei für eine schnelle Nacht ohne falsche Tür, vier dazu ohne Hilfe.
  int get sterne {
    if (nacht.freunde.isNotEmpty) return falsche == 0 ? (tipps == 0 ? 4 : 3) : (falsche < 3 ? 2 : 1);
    if (nacht.abende > 1) return tipps == 0 ? 4 : 3;
    final flott = abend == 0 && minute <= nacht.minuten * 0.75;
    final s = 3 - (flott ? 0 : 1) - (falsche > 0 ? 1 : 0) - (tipps > 1 ? 1 : 0) - (abend > 1 ? 1 : 0);
    if (s == 3 && tipps == 0) return 4;
    return s < 1 ? 1 : s;
  }
}
