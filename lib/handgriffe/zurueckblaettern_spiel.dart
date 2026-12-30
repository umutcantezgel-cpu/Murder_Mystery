import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Etwas in einem Nachtbild, das man damals angesehen hat, oder nicht.
class Damalsding {
  Damalsding(Map<String, Object?> j) : id = '${j['id']}', text = '${j['text'] ?? ''}', richtig = j['richtig'] == true;

  final String id;

  /// Was einem dazu einfällt, wenn es das nicht war.
  final String text;

  /// Hierhin hat man damals gesehen, statt zu fragen.
  final bool richtig;
  bool gesehen = false;
}

/// Eine Seite im Notizblock: ein Augenblick der Nacht.
class Damalsblatt {
  Damalsblatt(Map<String, Object?> j, this.nr)
    : bild = '${j['bild']}',
      titel = '${j['titel'] ?? ''}',
      sagt = '${j['sagt'] ?? ''}',
      notiz = '${j['notiz'] ?? ''}',
      dort = '${j['dort'] ?? ''}',
      ruft = [for (final r in j['ruft'] as List? ?? const []) '$r'],
      dinge = [for (final d in j['dinge'] as List? ?? const []) Damalsding((d as Map).cast<String, Object?>())];

  final int nr;

  /// Welches Bild dazu gehört (`theke`, `becken`, `boe`, `vordach`), und wie die Seite heißt.
  final String bild, titel;

  /// Was der andere gesagt hat, was man dazu aufgeschrieben hat, und was man nicht gesehen hat.
  final String sagt, notiz, dort;

  /// So oft zieht es den Blick wieder zurück, jedes Mal mit einem Satz.
  final List<String> ruft;
  final List<Damalsding> dinge;

  Damalsding get richtig => dinge.firstWhere((d) => d.richtig);

  /// Wie weit die Notizen geschrieben sind, 0 bis 1.
  double notizDa = 0, dortDa = 0;
}

/// `zu`: Es liegt eine Seite obenauf, und man kann zurückblättern. `sucht`: Wohin hat man gesehen? `zieht`: Jetzt zu ihm,
/// auch wenn der Kopf nicht will. `offen`: Man hat hingesehen.
enum Damalsphase { zu, blaettert, sucht, zieht, offen, geschafft }

enum Damalssagt { blaettert, da, ansehen, dochNicht, richtig, dreht, ruft, offen, tipp, geschafft }

/// Im eigenen Notizblock zurückblättern: In jedem Augenblick erst dorthin sehen, wo man damals hingesehen hat, und dann
/// dorthin, wo jemand gestanden und gewartet hat.
class DamalsSpiel extends ChangeNotifier {
  DamalsSpiel(this.szene) : blaetter = [for (final (i, b) in szene.liste('blaetter').indexed) Damalsblatt(b, i)];

  final Map<String, Object?> szene;
  final List<Damalsblatt> blaetter;

  /// Wer da wartet. Er ist in jedem Bild dabei.
  late final wer = szene.text('wer');

  int nr = -1, fehler = 0, tipps = 0;
  Damalsphase phase = Damalsphase.zu;

  /// Wie weit die nächste Seite schon herumgeschlagen ist, und Sekunden in dieser [phase].
  double roll = 0, seit = 0;

  /// Wohin man gerade sieht: ein Ding, [wer], oder nirgends hin.
  String? blick;

  /// Wie oft es den Blick schon zurückgezogen hat, und wie lange er jetzt schon auf ihm liegt.
  int rufe = 0;
  double haelt = 0;
  String? glimmt;
  Damalsding? zuletzt;

  static const blaettern = 0.95, wartet = 1.7, amEnde = 3.6;

  Damalsblatt? get blatt => nr < 0 ? null : blaetter[nr];
  bool get geschafft => phase == Damalsphase.geschafft;
  bool get letztes => nr == blaetter.length - 1;
  bool get darfBlaettern => phase == Damalsphase.zu || phase == Damalsphase.offen && !letztes;
  bool get beiIhm => blick == wer;
  int get erledigt => math.max(0, nr) + (phase == Damalsphase.offen || geschafft ? 1 : 0);

  /// Wie weit die Tür neben ihm offen steht.
  double get tuer => switch (phase) {
    Damalsphase.offen || Damalsphase.geschafft => 1,
    Damalsphase.zieht when beiIhm => (rufe + math.min(1, haelt / wartet) * 0.8) / (blatt!.ruft.length + 1),
    _ => 0,
  };

  void blaettere(void Function(Damalssagt) sag, {double ab = 0}) {
    if (!darfBlaettern) return;
    phase = Damalsphase.blaettert;
    roll = ab.clamp(0.0, 0.9);
    seit = 0;
    blick = glimmt = null;
    blatt?.dortDa = 1;
    sag(Damalssagt.blaettert);
    notifyListeners();
  }

  /// Den Kopf dorthin drehen. [zuIhm] mit der Kennung von [wer].
  void sieh(String id, void Function(Damalssagt) sag) {
    final b = blatt;
    if (b == null) return;
    if (phase == Damalsphase.sucht) {
      blick = id;
      glimmt = null;
      if (id == wer) {
        fehler++;
        sag(Damalssagt.dochNicht);
        notifyListeners();
        return;
      }
      final d = b.dinge.where((d) => d.id == id).firstOrNull;
      if (d == null) return;
      zuletzt = d;
      if (!d.richtig) {
        if (!d.gesehen) fehler++;
        d.gesehen = true;
        sag(Damalssagt.ansehen);
      } else {
        d.gesehen = true;
        phase = Damalsphase.zieht;
        rufe = 0;
        haelt = seit = 0;
        sag(Damalssagt.richtig);
      }
      notifyListeners();
    } else if (phase == Damalsphase.zieht) {
      if (id == wer && !beiIhm) {
        blick = wer;
        glimmt = null;
        haelt = 0;
        sag(Damalssagt.dreht);
        notifyListeners();
      }
    }
  }

  void tipp(void Function(Damalssagt) sag) {
    if (darfBlaettern) {
      blaettere(sag);
      return;
    }
    if (phase != Damalsphase.sucht && phase != Damalsphase.zieht || beiIhm && phase == Damalsphase.zieht) return;
    final ziel = phase == Damalsphase.sucht ? blatt!.richtig.id : wer;
    tipps++;
    if (glimmt == ziel) {
      sieh(ziel, sag);
      return;
    }
    glimmt = ziel;
    sag(Damalssagt.tipp);
    notifyListeners();
  }

  void schritt(double dt, void Function(Damalssagt) sag) {
    seit += dt;
    final b = blatt;
    switch (phase) {
      case Damalsphase.blaettert:
        roll += dt / blaettern;
        if (roll >= 1) {
          roll = 0;
          nr++;
          rufe = 0;
          phase = Damalsphase.sucht;
          seit = 0;
          sag(Damalssagt.da);
          notifyListeners();
        }
      case Damalsphase.zieht:
        b!.notizDa = math.min(1, b.notizDa + dt * 0.75);
        if (!beiIhm) break;
        haelt += dt;
        if (haelt < wartet) break;
        haelt = 0;
        if (rufe < b.ruft.length) {
          rufe++;
          blick = b.richtig.id;
          sag(Damalssagt.ruft);
        } else {
          phase = Damalsphase.offen;
          b.notizDa = 1;
          seit = 0;
          sag(Damalssagt.offen);
        }
        notifyListeners();
      case Damalsphase.offen:
        b!.dortDa = math.min(1, b.dortDa + dt * 0.6);
        if (letztes && seit > amEnde) {
          phase = Damalsphase.geschafft;
          seit = 0;
          sag(Damalssagt.geschafft);
          notifyListeners();
        }
      case Damalsphase.zu || Damalsphase.sucht || Damalsphase.geschafft:
        break;
    }
  }

  HandgriffErgebnis get ergebnis {
    final n = fehler + tipps;
    return HandgriffErgebnis(geschafft: true, guete: math.max(1, 3 - (n > 2 ? 1 : 0) - (n > 5 ? 1 : 0)), gefunden: const {});
  }
}
