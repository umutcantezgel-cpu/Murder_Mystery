import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart' show ValueNotifier;

import '../klang/klang.dart';
import 'aufgabe.dart';
import 'klaenge.dart';
import 'werk.dart';
import 'zeichen.dart';

/// Brett: Es klingelt. Befehl: Die Bühne steht schon da, das Wort ist noch groß. Dann wird gespielt, und danach ist kurz Zeit für Freude oder Scherben.
enum Akt { brett, befehl, spiel, danach, ende }

/// Ein Bild des Klingelbretts und wie lange es steht. Mit [wartet] bleibt es, bis jemand tippt.
typedef Zwischenspiel = ({Brettstand brett, double dauer, bool wartet});

/// Was kommt und was daraus wird: ein Dienst, eine Runde reihum oder ein Duell.
abstract class Ablauf {
  /// Wie viele zugleich spielen, eins oder zwei.
  int get plaetze => 1;
  List<Zwischenspiel> zwischen();
  ({String id, Los los, double tempo, String befehl}) aufgabe();

  /// Für jeden Platz: geschafft oder nicht, und nach wie vielen Sekunden.
  void merke(List<({bool gut, double zeit})> aus);
  bool get fertig;

  /// Darf ein Druck das Klingelbrett überblättern? Beim großen Empfang fangen alle zugleich an.
  bool get blaettert => true;
}

/// Eine Bühne mit Hand und Aufgabe.
class Platz {
  Aufgabe? a;
  final h = Hand();
  double? entschieden;
  final gehalten = <Seite>{};

  void _pfeile() {
    h.x = gehalten.fold(0, (s, g) => s + g.x);
    h.y = gehalten.fold(0, (s, g) => s + g.y);
  }
}

/// Der Motor: klingeln, rufen, spielen, weiter. Kennt keine Widgets und rechnet in Sekunden.
class Spielwerk {
  Spielwerk(this.ablauf, {this.gemaechlich = false, this.zuschauer = false}) : plaetze = [for (var i = 0; i < ablauf.plaetze; i++) Platz()] {
    _zumBrett();
  }

  final Ablauf ablauf;
  final bool gemaechlich;

  /// Hier spielt niemand, siehe `Butlerblick`: Die Uhr läuft, aber nichts geht daneben, und am Ende bleibt das Bild stehen.
  final bool zuschauer;
  final List<Platz> plaetze;

  /// Was dazu spielt. Wechselt schon am Brett, damit „Schneller!“ auch zu hören ist.
  final musik = ValueNotifier<Dienstmusik>(dienstmusik(1));

  /// Eine Stimme im Haus: Madame Contenance ruft den Befehl, oder jemand redet hinter einer Tür. Ohne Text wird es still.
  void Function(String wer, String? text)? onStimme;

  Akt akt = Akt.brett;

  /// Sekunden im laufenden Akt, und seit das Befehlswort auftauchte.
  double t = 0, seitBefehl = 0;

  /// Läuft immer weiter, für alles, was nur wippt.
  double uhr = 0;
  String befehl = '';
  double tempo = 1;
  List<Zwischenspiel> _bretter = const [];
  Zwischenspiel? get brett => _bretter.firstOrNull;
  double _tickt = 9;

  static const stehtStill = 0.6;

  void _zumBrett() {
    if (ablauf.fertig) {
      akt = Akt.ende;
      return;
    }
    akt = Akt.brett;
    t = 0;
    _bretter = [...ablauf.zwischen()];
    _stimmeEin();
    _brettklang();
  }

  /// Ein Hauptgang bremst die Musik nicht, auch wenn er selbst gemächlicher ist.
  void _stimmeEin() {
    final a = ablauf.aufgabe();
    if (const {'polonaise', 'menue'}.contains(a.id)) {
      musik.value = dienststille;
    } else if (!hauptgaenge.containsKey(a.id) || musik.value == dienststille) {
      musik.value = dienstmusik(a.tempo * (gemaechlich ? 0.68 : 1));
    }
  }

  void _ton(String name, double laut) {
    final n = butlerklang(name);
    Klang.instanz.spiele(n, laut: laut, streuung: gestimmt(n) ? 0 : 0.04);
  }

  void _brettklang() {
    final b = brett!.brett;
    if (b.schneller) {
      _ton('brett_schneller', 0.7);
    } else if (b.klingelt == -1) {
      _ton('brett_gong', 0.7);
    } else if (b.klingelt case final zimmer?) {
      _ton(zimmerklingel(zimmer), 0.6);
    }
  }

  void _beginne() {
    final a = ablauf.aufgabe();
    akt = Akt.befehl;
    t = seitBefehl = 0;
    befehl = a.befehl;
    tempo = a.tempo * (gemaechlich ? 0.68 : 1);
    _tickt = 9;
    for (final p in plaetze) {
      // Beide bekommen genau dieselbe Aufgabe, darum für jeden ein eigener Zufall mit derselben Saat.
      p
        ..a = (baue(a.id, (schwer: a.los.schwer, z: math.Random(_saat(a.los.z, p)), worte: a.los.worte))..onKlang = (n, laut) => zuschauer ? null : _ton(n, laut))
        ..entschieden = null
        ..h.unten = false;
    }
    plaetze.first.a!.onHorch = (satz) => onStimme?.call('tuer', satz);
    _ton('befehl', 0.4);
    onStimme?.call('contenance', befehl);
  }

  int? _dieselbe;
  int _saat(math.Random z, Platz p) => p == plaetze.first ? _dieselbe = z.nextInt(1 << 30) : _dieselbe!;

  void tick(double dt) {
    uhr += dt;
    t += dt;
    switch (akt) {
      case Akt.brett:
        final b = brett!;
        b.brett.t = t;
        if (!b.wartet && t >= b.dauer) _weiter();
      case Akt.befehl:
        seitBefehl += dt;
        if (t >= stehtStill) {
          akt = Akt.spiel;
          t = 0;
          for (final p in plaetze) {
            if (p.h.unten && const {Griff.halten, Griff.schieben, Griff.reiben, Griff.wischen}.contains(p.a!.griff)) p.a!.druck(p.h.zeiger);
          }
        }
      case Akt.spiel:
        seitBefehl += dt;
        if (zuschauer) {
          final a = plaetze.first.a!..vergeht(dt * tempo, plaetze.first.h);
          a.t >= a.dauer ? halte() : _ticke();
          return;
        }
        for (final p in plaetze) {
          final a = p.a!;
          a.vergeht(dt * tempo, p.h);
          if (a.offen && a.t >= a.dauer) a.durchhalten ? a.gut() : a.schlecht();
          if (!a.offen && p.entschieden == null) {
            p.entschieden = t;
            _ton(a.ausgang! ? 'gelungen' : 'daneben', 0.55);
          }
        }
        if (plaetze.every((p) => p.entschieden != null)) {
          akt = Akt.danach;
          t = 0;
          return;
        }
        _ticke();
      case Akt.danach:
        for (final p in plaetze) {
          p.a!.vergeht(dt * tempo, p.h);
        }
        if (t >= (gemaechlich ? 1.3 : 0.95) / math.sqrt(math.max(1, tempo))) {
          final aus = [for (final p in plaetze) (gut: p.a!.ausgang!, zeit: p.entschieden!)];
          ablauf.merke(aus);
          _zumBrett();
        }
      case Akt.ende:
    }
  }

  /// Alle sind fertig, also bleibt auch hier die Zeit stehen.
  void halte() => akt = Akt.ende;

  /// Die letzten zwei Sekunden hört man.
  void _ticke() {
    final r = rest(plaetze.firstWhere((p) => p.entschieden == null)) / tempo;
    if (r > 2.05) return;
    final n = r / 0.5;
    if (n.floor() < _tickt) {
      _tickt = n.floorToDouble();
      _ton('ticken', 0.5);
    }
  }

  /// Sekunden, bis die Kerze herunter ist, im Takt der Aufgabe.
  double rest(Platz p) => math.max(0, p.a!.dauer - p.a!.t);
  double anteil(Platz p) => rest(p) / p.a!.dauer;

  void _weiter() {
    _bretter = _bretter.sublist(1);
    t = 0;
    _bretter.isEmpty ? _beginne() : _brettklang();
  }

  // --- Hände -----------------------------------------------------------------------

  /// Auf dem Brett heißt jeder Druck: weiter. Kurz nach dem Umblättern noch nicht, da war meist die Aufgabe davor gemeint.
  bool _brettdruck() {
    if (akt != Akt.brett) return false;
    if (t > 0.45 && ablauf.blaettert) _weiter();
    return true;
  }

  void druck(int platz, Offset? wo) {
    final p = plaetze[platz], h = p.h;
    if (wo != null) h.zeiger = wo;
    h.tasten = wo == null;
    if (_brettdruck()) return;
    h.unten = true;
    if (akt == Akt.spiel && p.a!.offen) p.a!.druck(wo);
  }

  void los(int platz) {
    final p = plaetze[platz];
    p.h.unten = false;
    if (akt == Akt.spiel || akt == Akt.danach) p.a!.los();
  }

  void zug(int platz, Offset wo, Offset weg) {
    final p = plaetze[platz];
    p.h
      ..zeiger = wo
      ..tasten = false;
    if (akt == Akt.spiel && p.a!.offen && p.h.unten) p.a!.zug(wo, weg);
  }

  /// Die Maus wandert, ohne zu drücken.
  void schwebe(int platz, Offset wo) => plaetze[platz].h
    ..zeiger = wo
    ..tasten = false;

  void pfeil(int platz, Seite s, bool unten) {
    final p = plaetze[platz];
    unten ? p.gehalten.add(s) : p.gehalten.remove(s);
    p._pfeile();
    if (!unten) return;
    p.h.tasten = true;
    if (akt == Akt.spiel && p.a!.offen) p.a!.wisch(s);
  }

  /// Bei einer Pause bleibt nichts gedrückt.
  void lasseAlles() {
    for (final (i, p) in plaetze.indexed) {
      p.gehalten.clear();
      p._pfeile();
      if (p.h.unten) los(i);
    }
  }
}
