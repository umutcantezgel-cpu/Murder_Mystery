import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:mordakte/butler/gemeinsam/tisch.dart';
import 'package:mordakte/alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import 'package:mordakte/alibi/gemeinsam/tisch.dart';
import 'package:mordakte/alibi/spiel.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/alibi/stand.dart' show packe;
import 'package:mordakte/augenzeuge/gemeinsam/tisch.dart';
import 'package:mordakte/augenzeuge/vorrat.dart';
import 'package:mordakte/bunterabend/monokel.dart';
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/tisch.dart';
import 'package:mordakte/bunterabend/vorhang/staffel.dart';
import 'package:mordakte/bunterabend/torte.dart';
import 'package:mordakte/bunterabend/vorrat.dart';
import 'package:mordakte/bunterabend/zwischen.dart';
import 'package:mordakte/butler/vorrat.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/geruecht/teile.dart' show Geruechtekueche;
import 'package:mordakte/geruecht/tisch.dart';
import 'package:mordakte/geruecht/vorrat.dart';
import 'package:mordakte/gesucht/gemeinsam/tisch.dart';
import 'package:mordakte/gesucht/vorrat.dart';
import 'package:mordakte/hotel/gemeinsam/tisch.dart';
import 'package:mordakte/hotel/vorrat.dart';
import 'package:mordakte/kabinett/gemeinsam/tisch.dart';
import 'package:mordakte/kabinett/werkstatt.dart';
import 'package:mordakte/unruh/hausabend.dart';
import 'package:mordakte/unruh/vorrat.dart';

import '../alibi/tischgast.dart';
import '../unruh/hilfe.dart' show abendgriff;

Bunterabendvorrat vorratVonPlatte(String sprache) {
  Map<String, dynamic> lies(String was, [String datei = 'vorrat']) => jsonDecode(File('content/$was/$datei.json').readAsStringSync()) as Map<String, dynamic>;
  final zeugen = Zeugenvorrat(lies('augenzeuge'), sprache);
  return Bunterabendvorrat(
    lies('bunterabend'),
    alibi: Alibivorrat(lies('alibi'), sprache),
    zeugen: zeugen,
    werkstatt: Werkstatt(lies('kabinett'), sprache),
    unruh: Unruhvorrat(lies('unruh'), zeugen, sprache),
    geruecht: Geruechtvorrat(lies('geruecht'), sprache),
    gesucht: Gesuchtvorrat(lies('gesucht'), sprache),
    hotel: Hotelvorrat(lies('hotel', 'zimmer'), sprache),
    butler: Butlervorrat(lies('butler'), sprache),
    staffel: Staffel(lies('bunterabend', 'staffel'), sprache),
    sprache: sprache,
  );
}

/// Jemand im bunten Abend, ohne Oberfläche.
class Buntgegner extends Tischgast<Buntertisch> {
  Buntgegner(Ermittlungsrunde runde, Buntvorrat vorrat) : super(runde, RundenKapitel.bunterabend, () => Buntertisch(vorrat));

  /// Tut irgendetwas Erlaubtes, falls es gerade etwas zu tun gibt.
  void spiele(math.Random w) {
    if (zugFuer(tisch, id, w) case final was?) folge.bestehe(was);
  }
}

/// Ein erlaubter Zug für [wer], in welchem Spiel auch immer. `null`, wenn gerade andere dran sind.
List<Object?>? zugFuer(Tischregeln t, String wer, math.Random w) {
  final nr = t.schritt;
  if (t is Buntertisch && t.phase == Buntphase.nummer) {
    final innen = zugFuer(t.nummer!, wer, w);
    return innen == null ? null : ['n', t.nummernlauf, ...innen];
  }
  final was = switch (t) {
    Buntertisch(phase: Buntphase.zwischen) => [
      'antwort',
      nr,
      switch (t.art) { Nummernart.vonuns => w.nextInt(t.leute.length), Nummernart.glas => w.nextInt(Glas.hoechstens), Nummernart.zwoelf => w.nextInt(4000) - 2000, Nummernart.teilen => Torte(t.saat).packe((winkel: w.nextDouble() * 6, stelle: w.nextDouble() * 0.6 - 0.3)), Nummernart.monokel => Monokel.ausgedacht(w.nextInt(300), [for (var i = 0; i < 8; i++) 0.85 + w.nextDouble() * 0.3]), Nummernart.applaus => 20 + w.nextInt(300), Nummernart.fehlt => 3000 + w.nextInt(20000), Nummernart.butler => Klingelsturm.packe(w.nextInt(4), 18 + w.nextDouble() * 15), _ => 1500 + w.nextInt(6000) },
    ],
    Buntertisch(phase: Buntphase.kulisse, ort: null) => ['schau', nr, t.offeneOrte[w.nextInt(t.offeneOrte.length)]],
    Buntertisch(phase: Buntphase.kulisse) => ['zeig', nr, w.nextInt(2)],
    Buntertisch(phase: Buntphase.verdacht) => ['verdacht', nr, w.nextInt(t.fall!.leute)],
    Buntertisch() => ['bereit', nr],
    Alibitisch(:final spiel?) => switch (spiel.phase) {
      Alibiphase.fragen => ['weiter', nr],
      Alibiphase.zeichnen => ['strich', nr, packe([for (var i = 0; i < 20; i++) Offset(w.nextDouble(), w.nextDouble())])],
      Alibiphase.beraten => ['stimme', nr, spiel.leute[w.nextInt(spiel.leute.length)].gast],
      Alibiphase.raten => ['rate', nr, spiel.r.richtig],
      _ => ['fertig', nr],
    },
    Zeugentisch() => switch (t.phase) {
      Zeugenphase.zug => ['gesehen', nr],
      Zeugenphase.bauen => ['bild', nr, t.ziel.fast(w, w.nextInt(6)).kennung],
      _ => ['fertig', nr],
    },
    Geruechttisch() => switch (t.phase) {
      // Manchmal kommt etwas heil an, meistens nicht alles.
      Geruechtphase.zeichnen when t.aufgabe(wer) != null => ['bild', nr, t.aufgabe(wer), Geruechtekueche.bilder[w.nextInt(Geruechtekueche.bilder.length)].alsJson()],
      Geruechtphase.raten when t.aufgabe(wer) != null => ['satz', nr, t.aufgabe(wer), for (final (i, x) in t.zettel[t.aufgabe(wer)!].satzVor(t.station).teile.indexed) w.nextInt(5) < 3 ? x : w.nextInt(t.fassung[i])],
      Geruechtphase.lesen => ['weiter', nr],
      Geruechtphase.wahl when t.bilderFuer(wer).isNotEmpty => () {
        final b = t.bilderFuer(wer)[w.nextInt(t.bilderFuer(wer).length)];
        return ['wahl', nr, b.zettel, b.station];
      }(),
      _ => ['fertig', nr],
    },
    Wetttisch() => switch (t.phase) {
      Wettphase.aussuchen => ['lade', nr, w.nextInt(3)],
      Wettphase.loesen => ['geloest', nr, w.nextInt(4), 1 + w.nextInt(120)],
      _ => ['fertig', nr],
    },
    // Ein paar Wörter, dann ist die Zeit um.
    Fahndungstisch() => switch (t.phase) {
      Fahndungsphase.fach => ['fach', nr, t.angebot[w.nextInt(t.angebot.length)]],
      Fahndungsphase.raten when t.einGeraet => ['stirn', nr, for (final n in t.stapel.take(3 + w.nextInt(6))) [n, w.nextInt(3) > 0 ? 1 : 0]],
      Fahndungsphase.raten when t.treffer.length >= 4 + nr % 5 => ['um', nr],
      Fahndungsphase.raten => ['wort', nr, t.treffer.length, wer != t.leute[t.raet].id && w.nextInt(3) > 0 ? 1 : 0],
      _ => ['stern', nr, t.redner.isEmpty ? -1 : t.redner[w.nextInt(t.redner.length)]],
    },
    Gaestetisch() => switch ((t.phase, t.platz(wer))) {
      (Spaetphase.fragen || Spaetphase.letzte, final p?) when !t.tipps.containsKey(p) && (t.phase == Spaetphase.letzte || t.klingeln.containsKey(p)) => ['tipp', t.runde, w.nextInt(5) < 3 ? 0 : 1 + w.nextInt(3)],
      (Spaetphase.fragen, final p?) when !t.klingeln.containsKey(p) && w.nextInt(9) == 0 => ['klingel', t.runde],
      (Spaetphase.fragen, _) => ['frag', nr, t.angebot[w.nextInt(t.angebot.length)]],
      _ => ['bereit', nr],
    },
    Empfangstisch() => switch (t.phase) {
      Empfangsphase.gang when t.waehler != null => ['zimmer', nr, w.nextInt(t.zurWahl.length)],
      Empfangsphase.klingel => ['fertig', nr, w.nextInt(5) > 0, 700 + w.nextInt(4000)],
      Empfangsphase.streich => ['streich', nr, t.opfer[w.nextInt(t.opfer.length)].id, t.streichwahl[w.nextInt(t.streichwahl.length)].name],
      _ => ['weiter', nr],
    },
    // Ab und zu läuft jemandem die Uhr ab.
    Hausabend(phase: Abendstand.laeuft) => switch (t.mannschaft(wer)) {
      final m? when w.nextInt(60) == 0 && t.tische[m].amSchrank == wer => ['h', t.lauf, m, 'aus', t.tische[m].schritt],
      _ => abendgriff(t, wer, 150) ?? const <Object?>[],
    },
    Hausabend() => ['bereit', nr],
    _ => const <Object?>[],
  };
  return t.darf((von: wer, was: was)) ? was : null;
}
