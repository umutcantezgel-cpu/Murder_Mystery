import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../alibi/vorrat.dart';
import '../kabinett/siegerehrung.dart' show Brustbild;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'vorrat.dart';

/// Handy oder Tablet: Das kommt an die Stirn. Vor einem Rechner setzt sich jemand mit dem Rücken zum Bildschirm.
bool get anDieStirn => defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

/// So heißen die Banden, jede mit einem Gesicht vom Spieltisch.
abstract final class Bande {
  static const alle = 8;
  static const _farben = [Color(0xFFE08A2B), Color(0xFF3F8F7F), Color(0xFFC94F3D), Color(0xFF4F74B8)];

  static String name(L l, int nr) => [l.gesucht_bande_0, l.gesucht_bande_1, l.gesucht_bande_2, l.gesucht_bande_3, l.gesucht_bande_4, l.gesucht_bande_5, l.gesucht_bande_6, l.gesucht_bande_7][nr % alle];
  static LookDef look(Alibivorrat leute, int nr) => leute.leute.values.elementAt(nr % leute.leute.length).look;
  static Color farbe(int platz) => _farben[platz % _farben.length];
}

/// Farbe und Zeichen einer Schublade.
({Color farbe, IconData bild}) fachbild(String id) => switch (id) {
  'tatort' => (farbe: const Color(0xFF8C2F2B), bild: Icons.search_rounded),
  'leute' => (farbe: const Color(0xFF6A4A8F), bild: Icons.groups_rounded),
  'tiere' => (farbe: const Color(0xFF4E7A35), bild: Icons.pets_rounded),
  'orte' => (farbe: const Color(0xFF2B6A8C), bild: Icons.map_rounded),
  'vormachen' => (farbe: const Color(0xFFB2541C), bild: Icons.sign_language_rounded),
  'geraeusche' => (farbe: const Color(0xFF1F7A6C), bild: Icons.graphic_eq_rounded),
  'mienen' => (farbe: const Color(0xFFB0397A), bild: Icons.sentiment_very_satisfied_rounded),
  'sagen' => (farbe: const Color(0xFF7A5A1E), bild: Icons.auto_stories_rounded),
  'kueche' => (farbe: const Color(0xFFA8432F), bild: Icons.soup_kitchen_rounded),
  'klein' => (farbe: const Color(0xFF3F7FB5), bild: Icons.toys_rounded),
  'gruselig' => (farbe: const Color(0xFF353A63), bild: Icons.nights_stay_rounded),
  'hut' => (farbe: const Color(0xFF5A3473), bild: Icons.auto_awesome_rounded),
  'eigene' => (farbe: const Color(0xFF8A6A1C), bild: Icons.draw_rounded),
  _ => (farbe: const Color(0xFF55606B), bild: Icons.format_quote_rounded),
};

String artname(L l, Fachart a) => switch (a) {
  Fachart.erklaeren => l.gesucht_art_erklaeren,
  Fachart.vormachen => l.gesucht_art_vormachen,
  Fachart.geraeusche => l.gesucht_art_geraeusche,
  Fachart.mienen => l.gesucht_art_mienen,
  Fachart.einwort => l.hut_art_einwort,
};

/// Die Front einer Schublade mit Messinggriff. Gewählt steht sie offen: Dann sieht man die Karteikarten.
class Schublade extends StatelessWidget {
  const Schublade(this.fach, {super.key, required this.offen, required this.onTap, required this.stand, this.gross = false});
  final Fach fach;
  final bool offen, gross;
  final VoidCallback onTap;

  /// Bestleistung oder „noch nie geöffnet“.
  final String stand;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), b = fachbild(fach.id), k = gross ? 1.15 : 1.0;
    void tipp() {
      Klang.instanz.spiele('schublade', laut: 0.5);
      onTap();
    }

    return Semantics(
      button: true,
      selected: offen,
      label: '${fach.name}. ${artname(l, fach.art)}. $stand',
      excludeSemantics: true,
      onTap: tipp,
      child: MTipp(
        onTap: tipp,
        child: AnimatedOpacity(
          duration: MBewegung.schnell(context),
          opacity: offen ? 1 : 0.62,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Was oben aus der offenen Schublade schaut.
              SizedBox(
                height: 16 * k,
                child: AnimatedSlide(
                  duration: MBewegung.normal(context),
                  curve: Curves.easeOutBack,
                  offset: Offset(0, offen ? 0 : 1),
                  child: ClipRect(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const SizedBox(width: 14),
                        for (final (i, h) in const [12.0, 16.0, 10.0, 14.0].indexed)
                          Expanded(
                            child: Container(
                              height: h * k,
                              margin: const EdgeInsets.symmetric(horizontal: 1.5),
                              decoration: BoxDecoration(color: Color.lerp(const Color(0xFFF7EFDC), b.farbe, i == 1 ? 0.35 : 0.06), borderRadius: const BorderRadius.vertical(top: Radius.circular(3))),
                            ),
                          ),
                        const SizedBox(width: 14),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                constraints: BoxConstraints(minHeight: 96 * k),
                padding: EdgeInsets.fromLTRB(12 * k, 9 * k, 12 * k, 10 * k),
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(b.farbe, Colors.white, 0.12)!, Color.lerp(b.farbe, Colors.black, 0.2)!]),
                  borderRadius: BorderRadius.circular(MMass.r6),
                  border: Border.all(color: offen ? f.akzent : const Color(0x55000000), width: offen ? 2.5 : 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(b.bild, size: 26 * k, color: const Color(0xFFFFE9B8)),
                        const Spacer(),
                        Container(
                          width: 34 * k,
                          height: 11 * k,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF6D98A), Color(0xFF9A6A22)]),
                            borderRadius: BorderRadius.vertical(top: const Radius.circular(3), bottom: Radius.circular(9 * k)),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6 * k),
                    MGanzeWorte(fach.name, stil: MRohSchrift.ueberschrift.copyWith(fontSize: 19 * k, height: 1.08, letterSpacing: 0, color: const Color(0xFFFFF6E2))),
                    const SizedBox(height: 3),
                    Text(gross ? fach.text : artname(l, fach.art), style: MSchrift.von(context).text.copyWith(fontSize: 14 * k, height: 1.2, color: const Color(0xEEFFF1D6))),
                    const SizedBox(height: 3),
                    Text(stand, style: MSchrift.von(context).text.copyWith(fontSize: 13 * k, height: 1.2, fontWeight: FontWeight.w700, color: const Color(0xFFFFE0A0))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// So viele Schubladen passen nebeneinander, alle einer Reihe gleich hoch.
class Schubladenreihe extends StatelessWidget {
  const Schubladenreihe({super.key, required this.kinder, this.breiteJe = 190, this.mindestens = 2});
  final List<Widget> kinder;

  /// So viele stehen auch auf dem schmalsten Handy nebeneinander.
  final int mindestens;
  final double breiteJe;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = math.max(1, math.min(kinder.length, (box.maxWidth / breiteJe).floor().clamp(mindestens, 4)));
      return Column(
        children: [
          for (var i = 0; i < kinder.length; i += n)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var j = i; j < i + n; j++) ...[
                    if (j > i) const SizedBox(width: 10),
                    Expanded(child: j < kinder.length ? kinder[j] : const SizedBox()),
                  ],
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// Ein Gesicht mit Namensschild, so wie es an der Wand hängt.
class Fahndungsfoto extends StatelessWidget {
  const Fahndungsfoto({super.key, required this.look, required this.name, required this.farbe, required this.breite, this.dazu, this.dreh = 0});
  final LookDef look;
  final String name;
  final String? dazu;
  final Color farbe;
  final double breite, dreh;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: dreh,
    child: Container(
      width: breite,
      padding: EdgeInsets.all(breite * 0.05),
      // Ein Streifen Klebeband in der Farbe der Bande hält es an der Wand.
      foregroundDecoration: _Klebestreifen(farbe),
      decoration: const BoxDecoration(
        color: Color(0xFFF6EBD2),
        boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Brustbild(look, breite: breite * 0.9, hoehe: breite * 0.8),
          SizedBox(height: breite * 0.04),
          MGanzeWorte(name, stil: MDruckSchrift.titel.copyWith(fontSize: breite * 0.135, height: 1.1), minimum: 9, textAlign: TextAlign.center),
          if (dazu case final d?) Text(d, textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: math.max(12, breite * 0.1), height: 1.2)),
        ],
      ),
    ),
  );
}

class _Klebestreifen extends Decoration {
  const _Klebestreifen(this.farbe);
  final Color farbe;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _Klebemaler(farbe);

  @override
  bool operator ==(Object other) => other is _Klebestreifen && other.farbe == farbe;

  @override
  int get hashCode => farbe.hashCode;
}

class _Klebemaler extends BoxPainter {
  _Klebemaler(this.farbe);
  final Color farbe;

  @override
  void paint(Canvas c, Offset o, ImageConfiguration k) {
    final b = k.size!.width;
    c
      ..save()
      ..translate(o.dx + b / 2, o.dy + b * 0.02)
      ..rotate(-0.05)
      ..drawRect(Rect.fromCenter(center: Offset.zero, width: b * 0.46, height: b * 0.13), Paint()..color = farbe.withValues(alpha: 0.88))
      ..drawRect(Rect.fromCenter(center: Offset(0, -b * 0.03), width: b * 0.46, height: b * 0.03), Paint()..color = const Color(0x33FFFFFF))
      ..restore();
  }
}

/// Ein Begriff so groß, wie er auf den Schirm passt, ohne ein Wort zu zerreißen.
class Riesenwort extends StatelessWidget {
  const Riesenwort(this.text, {super.key, this.farbe = const Color(0xFFFFF8E8)});
  final String text;
  final Color farbe;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Jedes Wort auf seiner eigenen Zeile: So zählt das breiteste, nicht das mit den meisten Buchstaben.
      final stil = MRohSchrift.titel.copyWith(height: 1.04, color: farbe), worte = text.replaceAll(' ', '\n');
      TextPainter mal(String t, double g) => TextPainter(text: TextSpan(text: t, style: stil.copyWith(fontSize: g)), textAlign: TextAlign.center, textDirection: TextDirection.ltr);
      var g = math.min(box.maxHeight * 0.8, 300.0);
      while (g > 16) {
        final wort = mal(worte, g)..layout(), ganz = mal(text, g)..layout(maxWidth: box.maxWidth);
        final passt = wort.width <= box.maxWidth && ganz.height <= box.maxHeight;
        wort.dispose();
        ganz.dispose();
        if (passt) break;
        g *= 0.93;
      }
      return Center(child: Text(text, textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: stil.copyWith(fontSize: g)));
    },
  );
}

/// Der Kopf der Startseite: Steckbriefe an einer Korkwand, Fäden dazwischen.
class Fahndungswand extends StatelessWidget {
  const Fahndungswand({super.key, required this.leute});
  final Alibivorrat leute;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final n = box.maxWidth > 620 ? 5 : 3, je = box.maxWidth / n, b = math.min(je * 0.8, 150.0), h = b * 1.42;
        return ExcludeSemantics(
          child: AlsBild(
            child: SizedBox(
              height: h,
              child: CustomPaint(
                painter: const Korkmaler(),
                foregroundPainter: _Faeden(n),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var i = 0; i < n; i++)
                      Transform.translate(
                        offset: Offset(0, i.isEven ? 5 : -3),
                        child: Fahndungsfoto(look: Bande.look(leute, i + 1), name: Bande.name(l, i + 1), farbe: Bande.farbe(i), breite: b, dreh: const [-0.05, 0.03, -0.02, 0.05, -0.04][i]),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class Korkmaler extends CustomPainter {
  const Korkmaler();

  @override
  void paint(Canvas c, Size s) {
    final z = math.Random(4), r = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(MMass.r6));
    c
      ..save()
      ..clipRRect(r)
      ..drawRRect(r, Paint()..color = const Color(0xFFA9713B));
    final dunkel = Paint()..color = const Color(0x33502A0E), hell = Paint()..color = const Color(0x33F0C68A);
    for (var i = 0; i < s.width * s.height / 260; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(z.nextDouble() * s.width, z.nextDouble() * s.height), width: 2 + z.nextDouble() * 6, height: 1.5 + z.nextDouble() * 3), i.isEven ? dunkel : hell);
    }
    c
      ..restore()
      ..drawRRect(
        r.deflate(3),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = const Color(0xFF5B3516),
      );
  }

  @override
  bool shouldRepaint(Korkmaler alt) => false;
}

/// Rote Fäden von Nadel zu Nadel.
class _Faeden extends CustomPainter {
  const _Faeden(this.n);
  final int n;

  @override
  void paint(Canvas c, Size s) {
    final nadeln = [for (var i = 0; i < n; i++) Offset(s.width * (i + 0.5) / n, s.height * (i.isEven ? 0.12 : 0.07))];
    final faden = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = const Color(0xFFC2281F);
    for (var i = 1; i < n; i++) {
      final a = nadeln[i - 1], b = nadeln[i], m = Offset.lerp(a, b, 0.5)!;
      c.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(m.dx, m.dy + s.height * 0.07, b.dx, b.dy),
        faden,
      );
    }
    for (final p in nadeln) {
      c
        ..drawCircle(p + const Offset(1.5, 2), 5.5, Paint()..color = const Color(0x55000000))
        ..drawCircle(p, 5.5, Paint()..color = const Color(0xFFD9362B))
        ..drawCircle(p - const Offset(1.7, 1.7), 1.7, Paint()..color = const Color(0xCCFFFFFF));
    }
  }

  @override
  bool shouldRepaint(_Faeden alt) => alt.n != n;
}

/// Eine Reihe Knöpfe, einer davon gilt.
class Reglerreihe extends StatelessWidget {
  const Reglerreihe({super.key, required this.titel, required this.kennung, required this.werte, required this.jetzt, required this.wort, required this.onWahl});
  final String titel, kennung;
  final List<int> werte;
  final int jetzt;
  final String Function(int) wort;
  final ValueChanged<int> onWahl;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(titel, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15)),
      const SizedBox(height: MMass.s8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final n in werte)
            Semantics(
              selected: n == jetzt,
              child: MKnopf(key: ValueKey('gesucht-$kennung-$n'), text: wort(n), art: n == jetzt ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => onWahl(n)),
            ),
        ],
      ),
    ],
  );
}

/// Was gerade hochkam, Zeile für Zeile: Ein Tipp macht aus erraten nicht erraten und umgekehrt.
class Trefferliste extends StatelessWidget {
  const Trefferliste({super.key, required this.zeilen, required this.onTipp});
  final List<({String text, bool richtig})> zeilen;
  final ValueChanged<int> onTipp;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), text = MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.2, color: f.papier);
    return Column(
      children: [
        for (final (i, z) in zeilen.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Semantics(
              checked: z.richtig,
              child: MTipp(
                key: ValueKey('gesucht-treffer-$i'),
                onTap: () {
                  Klang.instanz.spiele('tippen', varianten: 3, laut: 0.5);
                  onTipp(i);
                },
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 9, 14, 10),
                  decoration: BoxDecoration(color: z.richtig ? const Color(0xFF2E7D3C) : const Color(0x33000000), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: z.richtig ? const Color(0xFF9FE08A) : f.linieStark, width: 1.5)),
                  child: Row(
                    children: [
                      Icon(z.richtig ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 26, color: z.richtig ? const Color(0xFFCFF5B8) : f.papier),
                      const SizedBox(width: 12),
                      Expanded(child: Text(z.text, style: text.copyWith(fontWeight: z.richtig ? FontWeight.w700 : FontWeight.w400))),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Der Zwischenstand: jede Bande mit ihren Punkten, die nächste im Rampenlicht. Ohne [amZug] nach Punkten geordnet.
class Bandentafel extends StatelessWidget {
  const Bandentafel({super.key, required this.banden, required this.punkte, required this.leute, required this.breite, this.amZug});
  final List<int> banden, punkte;
  final Alibivorrat leute;
  final double breite;
  final int? amZug;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), reihe = [for (var i = 0; i < banden.length; i++) i];
    if (reihe.length == 1) return MChip(l.gesucht_punkte(punkte.first), icon: Icons.star_rounded, gefuellt: true);
    if (amZug == null) reihe.sort((a, b) => punkte[b] != punkte[a] ? punkte[b] - punkte[a] : a - b);
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min((box.maxWidth - 10 * (reihe.length - 1)) / reihe.length, breite);
        return Row(
          mainAxisAlignment: amZug == null ? MainAxisAlignment.center : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (p, i) in reihe.indexed) ...[
              if (p > 0) const SizedBox(width: 10),
              Opacity(
                opacity: amZug == null || i == amZug ? 1 : 0.6,
                child: Fahndungsfoto(look: Bande.look(leute, banden[i]), name: Bande.name(l, banden[i]), dazu: l.gesucht_punkte(punkte[i]), farbe: Bande.farbe(i), breite: b, dreh: p.isEven ? -0.015 : 0.02),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Ein angehefteter Zettel, den man annehmen kann.
class Zusatzzettel extends StatelessWidget {
  const Zusatzzettel({super.key, this.marke, required this.titel, this.text, required this.an, this.onTap});
  final String? marke, text;
  final String titel;
  final bool an;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final zettel = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
      decoration: BoxDecoration(
        color: an ? const Color(0xFFFFF0C2) : const Color(0xFFE7DAC0),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: an ? const Color(0xFF1C7A68) : Colors.transparent, width: 3),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onTap != null) Padding(padding: const EdgeInsets.only(right: 12), child: Icon(an ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, size: 30, color: an ? const Color(0xFF1C7A68) : MDruck.tinte)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (marke case final m?) Text(m.toUpperCase(), style: MRohSchrift.marke.copyWith(fontSize: 13, letterSpacing: 1.4, color: const Color(0xFFB3261E))),
                Text(titel, style: MDruckSchrift.titel.copyWith(fontSize: 21, height: 1.15)),
                if (text case final t?) Padding(padding: const EdgeInsets.only(top: 3), child: Text(t, style: MDruckSchrift.text.copyWith(fontSize: 16, height: 1.25))),
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return zettel;
    void tipp() {
      Klang.instanz.spiele('zettel', laut: 0.6);
      onTap!();
    }

    return Semantics(checked: an, child: MTipp(onTap: tipp, child: zettel));
  }
}
