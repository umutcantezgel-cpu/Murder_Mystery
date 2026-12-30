import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/auftritt.dart';
import '../alibi/gemeinsam/tisch.dart';
import '../alibi/spiel.dart';
import '../alibi/teile.dart';
import '../augenzeuge/gemeinsam/tisch.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../geruecht/tisch.dart';
import '../gesucht/gemeinsam/tisch.dart';
import '../hotel/gemeinsam/tisch.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'nummer.dart';
import 'tisch.dart';

/// Warum das Gerät wandert.
enum Dranart {
  /// Etwas, das nur diese Person sehen darf.
  geheim,

  /// Sie ist an der Reihe, zusehen dürfen alle.
  offen,

  /// Zusehen verdirbt nichts, aber die Person muss erst bereit sein.
  vorfuehren,

  /// Alle außer der Person, die beschreibt, bauen zusammen.
  bauen,

  /// Wer gewonnen hat, sieht sich im Theater um.
  hinten,
}

typedef Dran = ({String wer, Dranart art});

/// Wer das Gerät jetzt braucht. `null`, wenn alle zusammen darauf schauen. [jetzt] hat es gerade in der Hand: Von dort aus
/// geht es im Kreis, damit es so selten wie möglich quer über den Tisch muss.
Dran? dran(Buntertisch t, String jetzt) {
  String naechste(List<int> fehlen, String Function(int) id) {
    final ab = t.platz(jetzt) ?? 0, n = t.leute.length;
    return id(fehlen.reduce((a, b) => (b - ab) % n < (a - ab) % n ? b : a));
  }

  String bunt(int i) => t.leute[i].id;
  return switch (t.phase) {
    Buntphase.kulisse => (wer: t.hinten!, art: Dranart.hinten),
    Buntphase.zwischen => (wer: naechste(t.fehlen, bunt), art: t.art == Nummernart.vonuns || t.art == Nummernart.glas ? Dranart.geheim : Dranart.vorfuehren),
    Buntphase.verdacht => (wer: naechste(t.fehlen, bunt), art: Dranart.geheim),
    Buntphase.nummer => switch (t.nummer) {
      final Alibitisch a when a.fehlen.isNotEmpty && a.spiel!.phase != Alibiphase.stand => (
        wer: naechste(a.fehlen, (i) => a.spiel!.leute[i].gast),
        art: a.spiel!.phase == Alibiphase.karten || a.spiel!.phase == Alibiphase.beraten ? Dranart.geheim : Dranart.offen,
      ),
      Zeugentisch(phase: Zeugenphase.zug, :final zeuge) => (wer: zeuge, art: Dranart.geheim),
      final Zeugentisch z when z.phase == Zeugenphase.bauen => (wer: naechste(z.fehlen, (i) => z.leute[i].id), art: Dranart.bauen),
      final Geruechttisch g when g.phase == Geruechtphase.zeichnen || g.phase == Geruechtphase.raten => (wer: naechste(g.fehlen, (i) => g.leute[i].id), art: Dranart.geheim),
      // Vom Aussuchen bis zum Stern bleibt das Gerät bei der Person, die rät.
      final Fahndungstisch f when f.laeuft && !f.ruht => (wer: f.leute[f.raet].id, art: Dranart.offen),
      // Was jemand erklärt, sehen die anderen nicht. Fragen und Antworten sind für alle.
      final Gaestetisch g when g.laeuft && !g.ruht => switch (g.klingeln.keys.where((i) => !g.tipps.containsKey(i) && g.sitzt(g.leute[i].id)).firstOrNull) {
        final i? => (wer: g.leute[i].id, art: Dranart.geheim),
        null when g.phase == Spaetphase.fragen => (wer: g.leute[g.dran].id, art: Dranart.offen),
        null when g.phase == Spaetphase.letzte => (wer: naechste(g.fehlen, (i) => g.leute[i].id), art: Dranart.geheim),
        null => null,
      },
      _ => null,
    },
    _ => null,
  };
}

/// Diese Züge macht eine Person für alle: Weiterblättern unter dem, was alle zusammen lesen, und das gemeinsame Bild.
bool fuerAlle(Buntertisch t, List<Object?> was) => switch (was) {
  ['bereit', ...] => true,
  ['n', _, 'fertig', ...] => switch (t.nummer) { final Alibitisch a => a.spiel!.phase == Alibiphase.stand, _ => true },
  ['n', _, 'bild', ...] => t.nummer is Zeugentisch,
  ['n', _, 'bereit', ...] => t.nummer is Gaestetisch,
  _ => false,
};

/// Eine Seite für alle, bevor es geheim wird: wie das Spiel geht, oder worüber jetzt geredet wird.
enum Vorseite { regeln, beraten }

Vorseite? vorseite(Buntertisch t) => switch (t.nummer) {
  _ when t.phase != Buntphase.nummer => null,
  Alibitisch(spiel: Alibispiel(phase: Alibiphase.karten)) => Vorseite.regeln,
  Alibitisch(spiel: Alibispiel(phase: Alibiphase.beraten)) => Vorseite.beraten,
  Zeugentisch(phase: Zeugenphase.zug, runde: 0) => Vorseite.regeln,
  Geruechttisch(phase: Geruechtphase.zeichnen, station: 0) => Vorseite.regeln,
  Fahndungstisch(phase: Fahndungsphase.fach, zug: 0) => Vorseite.regeln,
  Gaestetisch(phase: Spaetphase.fragen, runde: 0, gefragt: []) => Vorseite.regeln,
  _ => null,
};

class VorseiteBild extends StatelessWidget {
  const VorseiteBild(this.seite, this.tisch, {super.key});
  final Vorseite seite;
  final Buntertisch tisch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), spiel = switch (tisch.nummer) { Alibitisch(:final spiel?) => spiel, _ => null };
    if (tisch.nummer is Geruechttisch) return Schritte([l.geruecht_1, l.geruecht_2, l.geruecht_3]);
    if (tisch.nummer is Fahndungstisch) return Schritte([l.gesucht_1, l.gesucht_2, l.gesucht_3]);
    if (tisch.nummer is Gaestetisch) return Schritte([l.spaet_1, l.spaet_2, l.spaet_3]);
    if (spiel == null) return Schritte([l.reihum_zeuge_1, l.reihum_zeuge_2, l.reihum_zeuge_3]);
    if (seite == Vorseite.regeln) return Rundenansage(spiel.r.art);
    if (spiel.r.art == Rundenart.skizze) return LayoutBuilder(builder: (context, box) => Center(child: Skizzenansicht(spiel, breite: math.min(box.maxWidth, breit ? 620 : 420))));
    return Tafelrunde(leute: spiel.plaetze, mitte: Bedenkzeit(sekunden: 120, groesse: breit ? 210 : 124));
  }
}

/// Wie der Tisch nach einem Gesicht aussieht, bevor jemand „Das bin ich“ sagt.
String uebergabetext(L l, Buntertisch t, Dran d, String name) => switch (d.art) {
  Dranart.bauen => l.reihum_bauen_text(name),
  Dranart.hinten => l.reihum_hinten_text(name),
  Dranart.vorfuehren => l.reihum_zeigen_text(name),
  _ => l.alibi_weg(name),
};
