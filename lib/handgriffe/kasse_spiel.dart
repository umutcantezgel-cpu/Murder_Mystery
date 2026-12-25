import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was in die acht Rinnen des Zählbretts passt, in Cent, von links nach rechts.
const muenzsorten = [200, 100, 50, 20, 10, 5, 2, 1];

/// So viele Münzen gehen höchstens in eine Rinne.
const rinnePlatz = 8;

/// Eine Münze oder etwas, das keine ist ([fremd] ist dann ein Fundstück).
class Kassenstueck {
  Kassenstueck.muenze(this.rinne) : fremd = '';
  Kassenstueck.fremd(this.fremd) : rinne = -1;

  /// Nummer der Rinne in [muenzsorten], minus eins für Fremdes.
  final int rinne;
  final String fremd;

  /// Schon vom Tuch gewischt.
  bool weg = false;
}

/// Ein Häufchen Geld mit dem Zettel, auf dem steht, was darin sein müsste.
class Haufen {
  Haufen(Map<String, Object?> d, int i)
    : id = d.text('id', 'h$i'),
      name = d.text('name'),
      worin = d.text('worin', const ['korb', 'kasse', 'teller', 'umschlag'][i % 4]),
      soll = _zahlen(d['soll']),
      ist = _zahlen(d['ist'] ?? d['soll']),
      fremd = d.worte('fremd'),
      schein = d.ganz('schein'),
      text = d.text('text'),
      gut = d.text('gut'),
      fund = d.text('fund');

  final String id, name, worin, text, gut, fund;

  /// Wie viele Münzen auf dem Zettel stehen und wie viele wirklich da sind, je Rinne.
  final List<int> soll, ist;
  final List<String> fremd;

  /// Ein Geldschein, der dabeiliegt, in Euro.
  final int schein;

  static List<int> _zahlen(Object? v) {
    final l = v is List ? [for (final x in v) (x as num).toInt()] : const <int>[];
    return [for (var i = 0; i < muenzsorten.length; i++) i < l.length ? l[i].clamp(0, rinnePlatz) : 0];
  }

  /// Die Rinne, die nicht zum Zettel passt, sonst null.
  int? get falsch {
    for (var i = 0; i < soll.length; i++) {
      if (soll[i] != ist[i]) return i;
    }
    return null;
  }

  /// Um wie viele Cent es danebengeht: weniger als null heißt, es fehlt etwas.
  int get abweichung => [for (var i = 0; i < soll.length; i++) (ist[i] - soll[i]) * muenzsorten[i]].fold(0, (a, b) => a + b);

  late final stuecke = () {
    final l = [
      for (final (i, n) in ist.indexed)
        for (var k = 0; k < n; k++) Kassenstueck.muenze(i),
      for (final f in fremd) Kassenstueck.fremd(f),
    ]..shuffle(math.Random(id.codeUnits.fold<int>(ist[3], (a, b) => (a * 31 + b) & 0xFFFFFF)));
    return l;
  }();

  /// Wie viele Münzen schon in der Rinne [i] liegen.
  int liegt(int i) => stuecke.where((s) => s.weg && s.rinne == i).length;
  bool get sortiert => stuecke.every((s) => s.weg);
  bool geprueft = false;
}

/// Jemand, der am Tisch vorbeigeht, und das Geräusch, das er dabei macht.
class Gaenger {
  Gaenger(Map<String, Object?> d)
    : wer = d.text('wer'),
      gang = d.text('gang', 'leder'),
      klang = d.text('klang'),
      wo = d.text('wo', 'links'),
      wort = d.text('wort'),
      klebt = d.text('klebt', 'muenze'),
      sohle = d.text('sohle'),
      text = d.text('text'),
      hat = d.ja('hat');

  final String wer, gang, klang, wort, text, sohle;

  /// Woher das zweite Geräusch kommt: `links`, `rechts`, `beide` (Füße), `guertel`, `hand`.
  final String wo;

  /// Was unter der Sohle klebt.
  final String klebt;

  /// Das ist der Schuh mit der Münze.
  final bool hat;
}

enum Kassenphase { waehlen, zaehlen, gehen, sohle, fertig }

/// Kasse machen: Häufchen auskippen, die Münzen in ihre Rinnen wischen und nachsehen, ob es so viele sind, wie auf dem
/// Zettel stehen. Fehlt am Ende eine, ist sie mit jemandem davongegangen, und man hört es.
class KasseSpiel extends ChangeNotifier {
  KasseSpiel(this.szene) {
    haufen = [for (final (i, d) in szene.liste('haufen').indexed) Haufen(d, i)];
    gaenger = [for (final d in szene.liste('gaenger')) Gaenger(d)];
  }

  final Map<String, Object?> szene;
  late final List<Haufen> haufen;
  late final List<Gaenger> gaenger;

  Kassenphase phase = Kassenphase.waehlen;

  /// Das Häufchen auf dem Tuch und die Person, die gerade geht.
  Haufen? offen;
  Gaenger? geht;

  /// Wessen Geräusche man schon gehört hat.
  final gehoert = <String>{};

  /// Was ein Tipp hervorhebt: eine Rinne, ein Häufchen oder eine Person.
  int? gezeigteRinne, gezeigterHaufen, gezeigterGaenger;
  int fehler = 0, tipps = 0;
  double vorbei = 0;

  bool get geschafft => phase == Kassenphase.fertig;
  bool get fertig => geschafft && vorbei >= 1.1;

  HandgriffErgebnis get ergebnis {
    final last = tipps + fehler;
    return HandgriffErgebnis(geschafft: geschafft, guete: last == 0 ? 3 : last < 3 ? 2 : 1);
  }

  bool oeffne(int i) {
    if (phase != Kassenphase.waehlen || haufen[i].geprueft) return false;
    offen = haufen[i];
    phase = Kassenphase.zaehlen;
    gezeigterHaufen = null;
    notifyListeners();
    return true;
  }

  bool wische(Kassenstueck s) {
    if (phase != Kassenphase.zaehlen || s.weg) return false;
    s.weg = true;
    notifyListeners();
    return true;
  }

  /// „Stimmt“ ([rinne] null) oder „Hier stimmt es nicht“. Wahr, wenn das so ist.
  bool urteile(int? rinne) {
    final h = offen;
    if (phase != Kassenphase.zaehlen || h == null || !h.sortiert) return false;
    if (h.falsch != rinne) {
      fehler++;
      notifyListeners();
      return false;
    }
    h.geprueft = true;
    gezeigteRinne = null;
    notifyListeners();
    return true;
  }

  /// Räumt das Brett. Sind alle Häufchen gezählt, geht es zu den Schuhen, wenn es welche gibt.
  void raeume() {
    if (offen?.geprueft != true || phase != Kassenphase.zaehlen) return;
    offen = null;
    phase = haufen.any((h) => !h.geprueft)
        ? Kassenphase.waehlen
        : gaenger.isEmpty
        ? Kassenphase.fertig
        : Kassenphase.gehen;
    notifyListeners();
  }

  void lassGehen(int i) {
    if (phase != Kassenphase.gehen) return;
    geht = gaenger[i];
    gezeigterGaenger = null;
    gehoert.add(gaenger[i].wer);
    notifyListeners();
  }

  /// Der, der gerade geht, zeigt seine Sohle.
  bool zeigeSohle() {
    if (phase != Kassenphase.gehen || geht == null) return false;
    phase = Kassenphase.sohle;
    if (!geht!.hat) fehler++;
    notifyListeners();
    return geht!.hat;
  }

  void zurueckZumGehen() {
    if (phase != Kassenphase.sohle || geht!.hat) return;
    phase = Kassenphase.gehen;
    geht = null;
    notifyListeners();
  }

  /// Die Münze ist ab.
  void loese() {
    if (phase != Kassenphase.sohle || geht?.hat != true) return;
    phase = Kassenphase.fertig;
    notifyListeners();
  }

  /// `haufen`, `wische`, `vergleiche`, `rinne`, `stimmt`, `hoer`, `person`, `zieh`.
  String tipp() {
    tipps++;
    gezeigteRinne = gezeigterHaufen = gezeigterGaenger = null;
    final aus = switch (phase) {
      Kassenphase.waehlen => () {
        gezeigterHaufen = haufen.indexWhere((h) => !h.geprueft);
        return 'haufen';
      }(),
      Kassenphase.zaehlen when !offen!.sortiert => 'wische',
      Kassenphase.zaehlen when !offen!.geprueft && _verglichen.add(offen!.id) => 'vergleiche',
      Kassenphase.zaehlen => () {
        gezeigteRinne = offen!.falsch;
        return gezeigteRinne == null ? 'stimmt' : 'rinne';
      }(),
      Kassenphase.gehen => () {
        final offene = [for (final (i, g) in gaenger.indexed) if (!gehoert.contains(g.wer)) i];
        gezeigterGaenger = offene.isNotEmpty ? offene.first : gaenger.indexWhere((g) => g.hat);
        return offene.isNotEmpty ? 'hoer' : 'person';
      }(),
      _ => 'zieh',
    };
    notifyListeners();
    return aus;
  }

  final _verglichen = <String>{};

  /// Nach dem ersten Tipp zum Vergleichen steht an jeder Rinne, wie viele es sind.
  bool zaehltMit(Haufen h) => _verglichen.contains(h.id);
}
