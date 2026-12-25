import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../../ui/widgets/portrait.dart';
import '../bild/geheimzeichen.dart';
import '../bild/holz.dart';
import '../hausstimmen.dart';
import '../werke/ahnen.dart';
import '../werke/kommode.dart';
import '../werke/papagei.dart';
import '../werke/zeichen.dart';
import 'papageibild.dart';
import 'teile.dart';

/// Vier Tasten mit Geheimzeichen.
class Zeichenbild extends Werkbild<Zeichenfach> {
  const Zeichenbild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});
  @override
  State<Zeichenbild> createState() => _ZeichenbildState();
}

class _ZeichenbildState extends State<Zeichenbild> {
  @override
  Widget build(BuildContext context) {
    final f = widget.fach;
    return LayoutBuilder(
      builder: (context, box) {
        final g = math.min(math.min(box.maxWidth, 440.0), box.maxHeight), k = (g - 16) / 2;
        return Center(
          child: SizedBox.square(
            dimension: g,
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final (i, z) in f.tasten.indexed)
                  SizedBox.square(
                    dimension: k,
                    child: Beinknopf(
                      key: ValueKey('zeichen-$i'),
                      name: widget.vorrat.wort('zeichen', z),
                      unten: f.sitzt(i),
                      lampe: f.sitzt(i),
                      onTap: f.fertig || f.sitzt(i) ? null : () => widget.onTu([i]),
                      child: CustomPaint(size: Size.square(k * 0.62), painter: Kleinbild((c, s) => maleZeichen(c, Offset.zero & s, z, Holz.tinte), z)),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Vier Bilder aus der Verwandtschaft.
class Ahnenbild extends Werkbild<Ahnenfach> {
  const Ahnenbild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});
  @override
  State<Ahnenbild> createState() => _AhnenbildState();
}

class _AhnenbildState extends State<Ahnenbild> {
  @override
  Widget build(BuildContext context) {
    final f = widget.fach;
    return LayoutBuilder(
      builder: (context, box) {
        final g = math.min(math.min(box.maxWidth, 480.0), box.maxHeight), k = (g - 12) / 2;
        return Center(
          child: SizedBox.square(
            dimension: g,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (i, bild) in f.bilder.indexed)
                  Semantics(
                    button: true,
                    enabled: !f.fertig && !f.nickt(i),
                    checked: f.nickt(i),
                    label: widget.vorrat.zeugen.beschreibe(bild),
                    excludeSemantics: true,
                    onTap: f.fertig || f.nickt(i) ? null : () => widget.onTu([i]),
                    child: MTipp(
                      key: ValueKey('ahne-$i'),
                      onTap: f.fertig || f.nickt(i) ? null : () => widget.onTu([i]),
                      child: AlsBild(
                        rand: 3,
                        child: SizedBox.square(
                          dimension: k,
                          child: CustomPaint(
                            painter: _Goldrahmen(i, f.nickt(i)),
                            foregroundPainter: f.nickt(i) ? Kleinbild((c, s) => maleLampe(c, Offset(s.width - 16, 16), 7, Holz.lampeAn), i) : null,
                            child: Center(child: Portrait(look: bild.look, size: k * 0.8, background: false)),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Goldrahmen extends CustomPainter {
  const _Goldrahmen(this.nr, this.hell);
  final int nr;
  final bool hell;
  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s, innen = r.deflate(s.width * 0.07);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(7)), messing(r));
    maleKante(c, r, radius: 7, breite: 2.5);
    maleKante(c, innen.inflate(2.5), radius: 4, breite: 2.5, versenkt: true);
    const toene = [Color(0xFF5E7A70), Color(0xFF7A5E68), Color(0xFF5C6A86), Color(0xFF7D6F4E)];
    c.drawRect(innen, Paint()..shader = RadialGradient(center: const Alignment(-0.2, -0.3), radius: 1, colors: [Color.lerp(toene[nr % 4], Colors.white, hell ? 0.55 : 0.3)!, toene[nr % 4], Color.lerp(toene[nr % 4], Colors.black, 0.45)!]).createShader(innen));
  }

  @override
  bool shouldRepaint(_Goldrahmen alt) => alt.hell != hell || alt.nr != nr;
}

/// Eine große Zahl und vier Schubladen, deren Nummern sich nach jedem Zug ändern.
class Kommodenbild extends Werkbild<Kommodenfach> {
  const Kommodenbild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});
  @override
  State<Kommodenbild> createState() => _KommodenbildState();
}

class _KommodenbildState extends State<Kommodenbild> {
  @override
  Widget build(BuildContext context) {
    final f = widget.fach, l = L.of(context), jetzt = f.jetzt;
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min(box.maxWidth, 560.0), hoch = math.min(box.maxHeight - 40, 380.0), zahl = hoch * 0.42;
        return Center(
          child: SizedBox(
            width: b,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  label: '${jetzt.anzeige + 1}',
                  excludeSemantics: true,
                  child: SizedBox(
                    width: zahl * 1.15,
                    height: zahl,
                    child: AlsBild(
                      rand: 3,
                      child: CustomPaint(
                        painter: const Knopfgrund(farbe: Color(0xFFF7F3EA)),
                        child: Center(child: Text(f.fertig ? '·' : '${jetzt.anzeige + 1}', style: MDruckSchrift.titel.copyWith(fontSize: zahl * 0.72, height: 1, color: const Color(0xFFA3242F)))),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Lampenreihe(an: f.stand, von: f.schritte),
                const SizedBox(height: 8),
                SizedBox(
                  height: hoch * 0.46,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, n) in jetzt.nummern.indexed)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Semantics(
                              button: true,
                              enabled: !f.fertig,
                              label: l.unruh_schublade(i + 1, n + 1),
                              excludeSemantics: true,
                              onTap: f.fertig ? null : () => widget.onTu([i]),
                              child: MTipp(key: ValueKey('lade-$i'), onTap: f.fertig ? null : () => widget.onTu([i]), child: _Lade('${n + 1}', i, f.fertig)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Lade extends StatelessWidget {
  const _Lade(this.nummer, this.nr, this.offen);
  final String nummer;
  final int nr;
  final bool offen;

  @override
  Widget build(BuildContext context) => AlsBild(
    child: CustomPaint(
      painter: Kleinbild((c, s) {
        final r = Offset.zero & s;
        maleHolz(c, r, radius: 5, saat: 40 + nr, quer: true, von: Holz.hell, bis: Holz.mitte);
        maleKante(c, r, radius: 5, breite: 2.5);
        maleKante(c, r.deflate(6), radius: 3, breite: 1.5, versenkt: true);
        final knauf = Offset(s.width / 2, s.height * 0.76), g = math.min(s.width, s.height) * 0.11;
        c.drawCircle(knauf + const Offset(1, 3), g, Paint()..color = const Color(0x88000000));
        maleSchraube(c, knauf, g);
      }, offen),
      child: Align(
        alignment: const Alignment(0, -0.45),
        child: FractionallySizedBox(
          widthFactor: 0.62,
          heightFactor: 0.4,
          child: CustomPaint(
            painter: Kleinbild((c, s) => maleMessingschild(c, Offset.zero & s, schrauben: false), 1),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: DecoratedBox(
                decoration: BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.circular(2)),
                child: FittedBox(child: Text(nummer, style: MDruckSchrift.titel.copyWith(fontSize: 40, height: 1.1))),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Der Käfig: oben der Papagei, darunter sechs Schildchen.
class Kaefigbild extends Werkbild<Papageienfach> {
  const Kaefigbild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});
  @override
  State<Kaefigbild> createState() => _KaefigbildState();
}

class _KaefigbildState extends State<Kaefigbild> {
  late int _stand;

  String get _wort => widget.papagei[widget.fach.jetzt.wort];

  @override
  void initState() {
    super.initState();
    _stand = widget.fach.stand;
    if (!widget.fach.fertig) _kraechze();
  }

  @override
  void didUpdateWidget(Kaefigbild alt) {
    super.didUpdateWidget(alt);
    if (widget.fach.stand == _stand) return;
    _stand = widget.fach.stand;
    if (!widget.fach.fertig) _kraechze(nach: 500);
  }

  @override
  void dispose() {
    Hausstimmen.instanz.still();
    super.dispose();
  }

  /// Erst kommt der Papagei in Gang, dann sagt er sein Wort. Wie man es schreibt, steht nur in der Blase.
  void _kraechze({int nach = 0, bool aufziehen = false}) {
    if (aufziehen) Klang.instanz.spiele('unruh_aufziehen', laut: 0.7);
    final los = nach + (aufziehen ? 900 : 0);
    Klang.instanz.spiele('unruh_kraechz', laut: 0.6, nach: Duration(milliseconds: los));
    Hausstimmen.instanz.sag([(Hausstimmen.papagei, _wort)], warte: Duration(milliseconds: los + 850));
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.fach, w = widget.papagei, jetzt = f.jetzt, l = L.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min(box.maxWidth, 520.0), h = math.min(box.maxHeight, 460.0), knopf = ((h * 0.56 - 16) / 3).clamp(44.0, 74.0), oben = math.max(90.0, h - knopf * 3 - 16 - 38);
        return Center(
          child: SizedBox(
            width: b,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: oben,
                  child: MTipp(
                    key: const ValueKey('papagei'),
                    onTap: f.fertig ? null : () => _kraechze(aufziehen: true),
                    child: Row(
                      children: [
                        SizedBox(width: oben * 0.92, child: const Papageibild()),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Semantics(
                            liveRegion: true,
                            label: l.unruh_papagei_sagt(w[jetzt.wort]),
                            excludeSemantics: true,
                            child: AlsBild(
                              rand: 4,
                              child: CustomPaint(
                                painter: const Sprechblase(),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(26, 10, 14, 10),
                                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(f.fertig ? '…' : w[jetzt.wort], style: MDruckSchrift.titel.copyWith(fontSize: 44, height: 1.1))),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Lampenreihe(an: f.stand, von: f.schritte)),
                for (var reihe = 0; reihe < 3; reihe++)
                  Padding(
                    padding: EdgeInsets.only(bottom: reihe < 2 ? 8 : 0),
                    child: Row(
                      children: [
                        for (var i = reihe * 2; i < reihe * 2 + 2; i++) ...[
                          if (i.isOdd) const SizedBox(width: 10),
                          Expanded(child: SizedBox(height: knopf, child: Beinknopf(key: ValueKey('schild-$i'), name: w[jetzt.schilder[i]], groesse: 25, onTap: f.fertig ? null : () => widget.onTu([i])))),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
