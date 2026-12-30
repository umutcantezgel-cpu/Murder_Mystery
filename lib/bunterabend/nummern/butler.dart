import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../butler/ablaeufe.dart' show neuesBrett, glockeFuer;
import '../../butler/aufgabe.dart';
import '../../butler/buehne.dart';
import '../../butler/klaenge.dart' show Dienstton;
import '../../butler/spielwerk.dart';
import '../../butler/vorrat.dart';
import '../../butler/werk.dart';
import '../../klang/durchsage.dart' show Sprechbaender;
import '../../l10n/lookup.dart';
import '../zwischen.dart';
import 'zwoelf.dart' show sekundenwort;

/// „8 von 8, 24,3 s“
String sturmwort(L l, int antwort) => l.bunt_butler_wert(Klingelsturm.klingeln - Klingelsturm.patzer(antwort), Klingelsturm.klingeln, sekundenwort(l, Klingelsturm.zehntel(antwort) * 100));

/// „Der Butler war’s!“ als kurze Nummer: acht Klingeln, überall dieselben, und jeder Patzer kostet einen weißen Handschuh.
class Sturmlauf extends Ablauf {
  Sturmlauf(this.v, this.l, {required int saat, required this.stufe, required this.kennt}) : _saat = saat, ids = ([...kleine]..shuffle(math.Random(saat))).take(Klingelsturm.klingeln).toList();
  final Butlervorrat v;
  final L l;
  final int _saat, stufe;

  /// Was jemand schon einmal geschafft hat, braucht keine Anleitung mehr.
  final bool Function(String id) kennt;
  final List<String> ids;
  final ergebnis = <(String, bool)>[];
  double sekunden = 0;
  bool _bereit = false;

  static const _tempo = [1.0, 1.0, 1.1, 1.1, 1.22, 1.22, 1.36, 1.5];
  int get nr => ergebnis.length;
  int get patzer => ergebnis.where((e) => !e.$2).length;
  int get antwort => Klingelsturm.packe(patzer, sekunden);

  @override
  bool get fertig => nr >= ids.length;

  Los get _los => (schwer: ((nr >= 4 && stufe > 1 ? 1 : 0) + (stufe > 3 ? 1 : 0)), z: math.Random(_saat + nr * 7919), worte: v.worte);

  @override
  List<Zwischenspiel> zwischen() {
    final id = ids[nr], auftrag = v.auftraege[id]!, erst = !_bereit, neu = !kennt(id), schneller = nr > 0 && nr.isEven, letztes = ergebnis.lastOrNull?.$2;
    _bereit = true;
    neuesStueck() => neuesBrett(v)
      ..handschuhe = Klingelsturm.klingeln
      ..flecken = patzer
      ..frisch = letztes == false
      ..zahl = l.but_zahl(nr + 1, ids.length);
    return [
      if (erst)
        (
          brett: neuesStueck()
            ..ruf = l.bunt_butler_ruf
            ..satz = l.bunt_butler_bereit,
          dauer: 9,
          wartet: true,
        ),
      if (schneller)
        (
          brett: neuesStueck()
            ..schneller = true
            ..schnell = l.but_schneller,
          dauer: 1.1,
          wartet: false,
        ),
      (
        brett: neuesStueck()
          ..frisch = letztes == false && !schneller
          ..klingelt = glockeFuer(v, id)
          ..wie = neu ? auftrag.wie : ''
          ..griff = neu ? baue(id, _los).griff : null,
        dauer: neu ? 2.9 : 1.4,
        wartet: false,
      ),
    ];
  }

  @override
  ({String id, Los los, double tempo, String befehl}) aufgabe() => (id: ids[nr], los: _los, tempo: _tempo[nr], befehl: v.auftraege[ids[nr]]!.befehl);

  @override
  void merke(List<({bool gut, double zeit})> aus) {
    // Wer schnell daneben greift, soll davon nichts haben.
    sekunden += aus.single.gut ? aus.single.zeit : Klingelsturm.verpasst;
    ergebnis.add((ids[nr], aus.single.gut));
  }
}

/// Die ganze Bühne, solange es klingelt. Danach geht es ohne Umweg zurück an den Tisch.
class Butlernummer extends StatefulWidget {
  const Butlernummer({super.key, required this.vorrat, required this.saat, required this.stufe, required this.kennt, required this.gemaechlich, required this.laut, required this.onFertig, required this.onRaus});
  final Butlervorrat vorrat;
  final int saat, stufe;
  final bool Function(String id) kennt;
  final bool gemaechlich;

  /// Madame Contenance ruft die Befehle. Hat jeder sein eigenes Gerät, riefe sie aus jedem etwas anderes.
  final bool laut;
  final ValueChanged<Sturmlauf> onFertig;
  final VoidCallback onRaus;

  @override
  State<Butlernummer> createState() => ButlernummerState();
}

class ButlernummerState extends State<Butlernummer> {
  Sturmlauf? lauf;
  Spielwerk? werk;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (lauf != null) return;
    final neu = lauf = Sturmlauf(widget.vorrat, L.of(context), saat: widget.saat, stufe: widget.stufe, kennt: widget.kennt);
    werk = Spielwerk(neu, gemaechlich: widget.gemaechlich);
  }

  @override
  Widget build(BuildContext context) => Sprechbaender(
    namen: [if (widget.laut) 'butler'],
    child: Dienstton(werk: werk!, child: Butlerbuehne(werk: werk!, onEnde: () => widget.onFertig(lauf!), onRaus: widget.onRaus)),
  );
}
