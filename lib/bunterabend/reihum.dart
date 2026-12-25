import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/auftritt.dart';
import '../alibi/gemeinsam/tisch.dart';
import '../alibi/spiel.dart';
import '../alibi/teile.dart';
import '../alibi/zeichen.dart';
import '../augenzeuge/gemeinsam/tisch.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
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
      _ => null,
    },
    _ => null,
  };
}

/// Diese Züge macht eine Person für alle: Weiterblättern unter dem, was alle zusammen lesen, und das gemeinsame Bild.
bool fuerAlle(Buntertisch t, List<Object?> was) => switch (was) {
  ['bereit', ...] => true,
  ['n', _, 'fertig', ...] => switch (t.nummer) { final Alibitisch a => a.spiel!.phase == Alibiphase.stand, _ => true },
  ['n', _, 'bild', ...] => true,
  _ => false,
};

/// Eine Seite für alle, bevor es geheim wird: wie das Spiel geht, oder worüber jetzt geredet wird.
enum Vorseite { regeln, beraten }

Vorseite? vorseite(Buntertisch t) => switch (t.nummer) {
  _ when t.phase != Buntphase.nummer => null,
  Alibitisch(spiel: Alibispiel(phase: Alibiphase.karten)) => Vorseite.regeln,
  Alibitisch(spiel: Alibispiel(phase: Alibiphase.beraten)) => Vorseite.beraten,
  Zeugentisch(phase: Zeugenphase.zug, runde: 0) => Vorseite.regeln,
  _ => null,
};

class VorseiteBild extends StatelessWidget {
  const VorseiteBild(this.seite, this.tisch, {super.key});
  final Vorseite seite;
  final Buntertisch tisch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), spiel = switch (tisch.nummer) { Alibitisch(:final spiel?) => spiel, _ => null };
    if (spiel == null) return Schritte([l.reihum_zeuge_1, l.reihum_zeuge_2, l.reihum_zeuge_3]);
    if (seite == Vorseite.regeln) return Rundenansage(spiel.r.art);
    if (spiel.r.art == Rundenart.skizze) return LayoutBuilder(builder: (context, box) => Center(child: Skizzenansicht(spiel, breite: math.min(box.maxWidth, breit ? 620 : 420))));
    return Tafelrunde(leute: spiel.plaetze, mitte: Bedenkzeit(sekunden: 120, groesse: breit ? 210 : 124));
  }
}

/// Alle um den Tisch, in der Mitte das Gerät, das zur nächsten Person rutscht.
class Weiterreichen extends StatelessWidget {
  const Weiterreichen({super.key, required this.leute, required this.zu, required this.ausser});
  final List<Platz> leute;

  /// Wer es bekommt; mit [ausser] stattdessen alle anderen, dann bleibt es in der Mitte.
  final int zu;
  final int? ausser;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.0, end: 1.0),
    duration: const Duration(milliseconds: 1100),
    curve: Curves.easeInOutCubic,
    builder: (context, t, _) => Tafelrunde(leute: leute, maler: (orte, kopf) => _Wegmaler(t, orte, kopf, ausser == null ? {zu} : {for (var i = 0; i < orte.length; i++) if (i != ausser) i}, ausser == null)),
  );
}

class _Wegmaler extends CustomPainter {
  const _Wegmaler(this.t, this.orte, this.kopf, this.wer, this.rutscht);
  final double t, kopf;
  final List<Offset> orte;
  final Set<int> wer;
  final bool rutscht;

  @override
  void paint(Canvas c, Size s) {
    final mitte = orte.reduce((a, b) => a + b) / orte.length.toDouble();
    for (final i in wer) {
      c.drawCircle(
        orte[i],
        kopf / 2 + 5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = const Color(0xFFFFD36E).withValues(alpha: t),
      );
    }
    var wo = mitte, dreh = 0.0;
    if (rutscht) {
      final hin = orte[wer.single] - mitte, lang = hin.distance, frei = math.max(0.0, lang - kopf * 0.5 - 46), e = hin / lang;
      dreh = hin.direction + math.pi / 2;
      wo = mitte + e * frei * t;
      // Die Spur auf der Tischplatte.
      for (var d = 0.0; d < frei * t - 30; d += 16) {
        c.drawCircle(mitte + e * d, 3, Paint()..color = const Color(0x99FFF1D2));
      }
    }
    c
      ..save()
      ..translate(wo.dx, wo.dy)
      ..rotate(dreh * t);
    final huelle = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 40, height: 66), const Radius.circular(8));
    c
      ..drawRRect(huelle.shift(const Offset(0, 4)), Paint()..color = const Color(0x66000000))
      ..drawRRect(huelle, Paint()..color = const Color(0xFF241A2C))
      ..drawRRect(huelle.deflate(4), Paint()..color = const Color(0xFFF3E6C8))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-9, -18, 9, -14), const Radius.circular(2)), Paint()..color = const Color(0xFFDB4A2B))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-11, -8, 11, 14), const Radius.circular(3)), Paint()..color = const Color(0x33241A2C))
      ..restore();
  }

  @override
  bool shouldRepaint(_Wegmaler alt) => alt.t != t || alt.wer != wer;
}

/// Wie der Tisch nach einem Gesicht aussieht, bevor jemand „Das bin ich“ sagt.
String uebergabetext(L l, Buntertisch t, Dran d, String name) => switch (d.art) {
  Dranart.bauen => l.reihum_bauen_text(name),
  Dranart.hinten => l.reihum_hinten_text(name),
  Dranart.vorfuehren => l.reihum_zeigen_text(name),
  _ => l.alibi_weg(name),
};

/// Die Farbe des Platzes, für Rahmen und Stift.
Color platzfarbe(int platz) => stiftfarben[platz % stiftfarben.length];
