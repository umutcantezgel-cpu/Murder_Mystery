import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../app/theme.dart' show hexColor;
import '../../butler/bilder.dart' show Butlerbild, maleEmpfang;
import '../../l10n/lookup.dart';
import '../applaus.dart';
import '../buehne.dart';
import '../nummer.dart';
import '../torte.dart';
import '../zwischen.dart';
import 'applaus.dart';
import 'butler.dart' show sturmwort;
import 'fehlt.dart';
import 'glas.dart';
import 'monokel.dart';
import 'tat.dart';
import 'teilen.dart';
import 'zwoelf.dart';

/// Was jemand in einer kurzen Nummer abgegeben hat.
typedef Abgabe = ({LookDef look, Color farbe, int saat, int antwort});

/// Überschrift und Anleitung einer kurzen Nummer. Beim Glas kommt die Frage erst, wenn es weg ist.
(String titel, String text) spielfrage(L l, Nummernart art, {required int saat, bool glasWeg = false}) => switch (art) {
  Nummernart.glas => glasWeg ? (l.bunt_glas, l.bunt_glas_frage(glasinhalt(l, Glas(saat).inhalt))) : (l.bunt_glas_schau, l.bunt_glas_schau_text),
  Nummernart.zwoelf => (l.bunt_zwoelf, l.bunt_zwoelf_text),
  Nummernart.butler => (l.but_titel, l.bunt_butler_bereit),
  Nummernart.teilen => (l.bunt_teilen, l.bunt_teilen_text),
  Nummernart.fehlt => (l.bunt_fehlt, l.bunt_fehlt_text),
  Nummernart.monokel => (l.bunt_monokel, l.bunt_monokel_text),
  Nummernart.applaus => (l.bunt_applaus, l.bunt_applaus_text),
  _ => (l.bunt_tat, l.bunt_tat_text),
};

/// Die Seite einer kurzen Nummer, die ohne andere Leute auskommt. Der Butler braucht die ganze Bühne, siehe `Butlernummer`.
Widget spielfeld(Nummernart art, {Key? key, required int saat, required int stufe, required LookDef look, required bool fertig, required ValueChanged<int> onAntwort, VoidCallback? onWeg}) => switch (art) {
  Nummernart.glas => Glasfrage(key: key, glas: Glas(saat), fertig: fertig, onWeg: onWeg ?? () {}, onAntwort: onAntwort),
  Nummernart.zwoelf => Zwoelfuhr(key: key, umlauf: Umlauf(saat), fertig: fertig, onAntwort: onAntwort),
  Nummernart.teilen => Tortenschnitt(key: key, torte: Torte(saat), fertig: fertig, onAntwort: onAntwort),
  Nummernart.fehlt => Requisitenspiel(key: key, tisch: Requisitentisch(saat, stufe: stufe), fertig: fertig, onAntwort: onAntwort),
  Nummernart.monokel => Monokelspiel(key: key, saat: saat, fertig: fertig, onAntwort: onAntwort),
  Nummernart.applaus => Applausspiel(key: key, takt: Klatschtakt(saat, stufe: stufe), fertig: fertig, onAntwort: onAntwort, haut: hexColor(look.skin), aermel: hexColor(look.coat)),
  _ => Tatorthaus(key: key, tatort: Tatort(saat), fertig: fertig, onAntwort: onAntwort),
};

/// Was abgegeben wurde, in Worten: „48,2 zu 51,8“, „0,4 s zu früh“.
String abgabewort(L l, Nummernart art, int x) => switch (art) {
  Nummernart.glas => '$x',
  Nummernart.zwoelf => abweichung(l, x),
  Nummernart.butler => sturmwort(l, x),
  Nummernart.teilen => teilung(l, x),
  Nummernart.monokel => rundwort(l, x),
  Nummernart.applaus => taktwort(l, x),
  _ => l.bunt_sekunden(sekundenwort(l, x)),
};

/// Die Auflösung: Überschrift, Satz und Bild. [reihe] ist geordnet, die Besten zuerst.
({String titel, String text, Widget bild}) loesung(L l, Nummernart art, List<Abgabe> reihe, {required int saat, required int stufe, required bool einGeraet, required bool breit}) {
  final glas = Glas(saat);
  return switch (art) {
    Nummernart.glas => (titel: l.bunt_glas_loesung(glas.zahl, glasinhalt(l, glas.inhalt)), text: l.bunt_glas_loesung_text, bild: SizedBox(height: breit ? 330 : 230, width: breit ? 290 : 200, child: Glasbild(glas, schild: '${glas.zahl}'))),
    Nummernart.zwoelf => (titel: l.bunt_zwoelf_loesung, text: l.bunt_naechste_text, bild: SizedBox(height: breit ? 300 : 220, child: Zeigerblatt(umlauf: Umlauf(saat), zeiger: [for (final p in reihe.reversed) (p.farbe, p.antwort)]))),
    Nummernart.butler => (titel: l.bunt_butler_loesung, text: l.bunt_butler_loesung_text, bild: SizedBox(width: breit ? 480 : 330, child: Butlerbild(malt: maleEmpfang, beschreibung: l.but_titel))),
    Nummernart.teilen => (
      titel: l.bunt_teilen_loesung,
      text: l.bunt_teilen_loesung_text,
      bild: einGeraet
          // Jede Person hatte ihre eigene Torte.
          ? Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [for (final p in reihe) SizedBox.square(dimension: breit ? 170 : 104, child: Schnittbild(torte: Torte(p.saat), schnitte: [(p.farbe, p.antwort)]))])
          : SizedBox(height: breit ? 330 : 240, child: Schnittbild(torte: Torte(saat), schnitte: [for (final p in reihe.reversed) (p.farbe, p.antwort)])),
    ),
    Nummernart.fehlt => (titel: l.bunt_fehlt_loesung, text: l.bunt_naechste_text, bild: Fehltbild(tisch: einGeraet ? null : Requisitentisch(saat, stufe: stufe), breite: breit ? 460 : 320)),
    Nummernart.monokel => (
      titel: l.bunt_monokel_loesung,
      text: l.bunt_monokel_loesung_text,
      bild: Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [for (final p in reihe) Monokelkopf(look: p.look, antwort: p.antwort, groesse: breit ? 190 : (reihe.length > 4 ? 100 : 138), farbe: p.farbe)]),
    ),
    Nummernart.applaus => (
      titel: l.bunt_applaus_loesung,
      text: l.bunt_naechste_text,
      bild: SizedBox(width: breit ? 420 : 300, height: breit ? 270 : 200, child: Stack(children: [Positioned.fill(child: Buehne(hoehe: breit ? 270 : 200, leer: true)), const Positioned.fill(bottom: 24, child: Klatschbild())])),
    ),
    _ => (titel: l.bunt_tat_loesung, text: l.bunt_naechste_text, bild: Tatortbild(breite: breit ? 290 : 200)),
  };
}
