import 'package:flutter/material.dart';

import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../bild/geheimzeichen.dart';
import '../bild/holz.dart';
import '../bild/kleinteile.dart';
import '../werke/glocke.dart';
import '../werke/kommode.dart';
import '../werke/papagei.dart';
import '../werke/schnuere.dart';
import '../werke/zeichen.dart';
import 'teile.dart';

/// Erst die Zahl der Schnüre antippen, dann stehen da nur noch die passenden Regeln.
class Schnurseite extends Buchbild {
  const Schnurseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Schnurseite> createState() => _SchnurseiteState();
}

class _SchnurseiteState extends State<Schnurseite> {
  int _n = Schnurbuch.wenigste;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), regeln = widget.buch.schnuere.regeln[_n]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var n = Schnurbuch.wenigste; n <= Schnurbuch.meiste; n++) ...[
              if (n > Schnurbuch.wenigste) const SizedBox(width: 8),
              Expanded(
                child: Merkfeld(
                  key: ValueKey('anzahl-$n'),
                  name: l.unruh_schnuere(n),
                  an: n == _n,
                  onTap: () => setState(() => _n = n),
                  innen: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      Text('$n', style: MDruckSchrift.titel.copyWith(fontSize: 30, height: 1)),
                      SizedBox(
                        height: 20,
                        width: 54,
                        child: CustomPaint(
                          painter: Kleinbild((c, s) {
                            for (var i = 0; i < n; i++) {
                              final x = s.width * (i + 0.5) / n;
                              c.drawLine(Offset(x, 2), Offset(x, s.height - 3 - (i * 5 % 4)), Paint()..color = MDruck.tinte..strokeWidth = 3..strokeCap = StrokeCap.round);
                            }
                          }, n),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        Zwischentitel(l.unruh_schnuere(_n)),
        for (final (i, r) in regeln.indexed) Regelzeile(nr: i + 1, wenn: widget.vorrat.frage(r.wenn), dann: widget.vorrat.zieh(r)),
      ],
    );
  }
}

/// Fünf Spalten mit Zeichen. Was man antippt, ist überall eingekreist.
class Zeichenseite extends Buchbild {
  const Zeichenseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Zeichenseite> createState() => _ZeichenseiteState();
}

class _ZeichenseiteState extends State<Zeichenseite> {
  final Set<int> _an = {};

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final k = ((box.maxWidth - 4 * 14) / Zeichenbuch.spalten).clamp(40.0, 82.0);
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (s, reihe) in widget.buch.zeichen.reihen.indexed) ...[
            if (s > 0) const SizedBox(width: 14),
            DecoratedBox(
              decoration: BoxDecoration(color: s.isEven ? const Color(0x102A211B) : null, borderRadius: BorderRadius.circular(10)),
              child: Column(
                children: [
                  for (final (i, z) in reihe.indexed)
                    Padding(
                      padding: EdgeInsets.only(top: i > 0 ? 5 : 0),
                      child: SizedBox.square(
                        dimension: k,
                        child: Merkfeld(
                          key: ValueKey('spalte-$s-$i'),
                          name: widget.vorrat.wort('zeichen', z),
                          an: _an.contains(z),
                          onTap: () => setState(() => _an.remove(z) || _an.add(z)),
                          innen: EdgeInsets.all(k * 0.12),
                          child: CustomPaint(painter: Kleinbild((c, s) => maleZeichen(c, Offset.zero & s, z, MDruck.tinte), z)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// Alle Wörter, die der Papagei kennt. Das Bildchen daneben zeigt die Stelle, ein Fingertipp die Reihe.
class Papageienseite extends Buchbild {
  const Papageienseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Papageienseite> createState() => _PapageienseiteState();
}

class _PapageienseiteState extends State<Papageienseite> {
  int? _wort, _schild;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), v = widget.vorrat, buch = widget.buch.papagei, w = widget.papagei, platz = _wort == null ? null : buch.platz[_wort!];
    Widget liste(String kennung, int? an, void Function(int) onTap, Widget Function(int)? davor) => Feldergitter(
      breite: 104,
      abstand: 6,
      kinder: [
        for (var i = 0; i < Papageienbuch.woerter; i++)
          Merkfeld(
            key: ValueKey('$kennung-$i'),
            name: davor == null ? w[i] : '${w[i]}, ${v.wort('platz', buch.platz[i])}',
            an: an == i,
            onTap: () => onTap(i),
            innen: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (davor != null) ...[davor(i), const SizedBox(width: 7)],
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(w[i], style: MDruckSchrift.text.copyWith(fontSize: 19, height: 1.1, fontWeight: FontWeight.w700)))),
              ],
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Zwischentitel(l.unruh_papagei_erst),
        liste('sagt', _wort, (i) => setState(() => _wort = i), (i) => SizedBox(width: 17, height: 24, child: CustomPaint(painter: _Platz(buch.platz[i])))),
        if (platz != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Semantics(
              liveRegion: true,
              child: Text(l.unruh_papagei_platz(w[_wort!], v.wort('platz', platz)), style: MDruckSchrift.hand.copyWith(fontSize: 24, color: MDruck.rot)),
            ),
          ),
        Zwischentitel(l.unruh_papagei_dann),
        liste('schild', _schild, (i) => setState(() => _schild = i), null),
        if (_schild != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: DecoratedBox(
                decoration: BoxDecoration(border: Border.all(color: MDruck.rot, width: 2), borderRadius: BorderRadius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.unruh_papagei_reihe(w[_schild!]), style: MDruckSchrift.leise.copyWith(fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(buch.reihen[_schild!].map((i) => w[i]).join('  ·  '), style: MDruckSchrift.text.copyWith(fontSize: 21, height: 1.45, fontWeight: FontWeight.w700)),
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

/// Sechs Kästchen wie die Schildchen im Käfig, eines davon voll.
class _Platz extends CustomPainter {
  const _Platz(this.wo);
  final int wo;
  @override
  void paint(Canvas c, Size s) {
    final b = s.width / 2, h = s.height / 3;
    for (var i = 0; i < 6; i++) {
      final r = Rect.fromLTWH(i % 2 * b, i ~/ 2 * h, b, h).deflate(0.8);
      c.drawRect(r, i == wo ? (Paint()..color = MDruck.rot) : (Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = const Color(0xAA2A211B)));
    }
  }

  @override
  bool shouldRepaint(_Platz alt) => alt.wo != wo;
}

/// Regeln zum Klingelknopf, und zu jedem Fensterbild eine Ziffer.
class Glockenseite extends Buchbild {
  const Glockenseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Glockenseite> createState() => _GlockenseiteState();
}

class _GlockenseiteState extends State<Glockenseite> {
  int? _an;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), v = widget.vorrat, buch = widget.buch.glocke;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, r) in buch.regeln.indexed) Regelzeile(nr: i + 1, wenn: v.frage(r.wenn), dann: v.glocke(halten: r.halten)),
        Zwischentitel(l.unruh_fenster),
        Row(
          children: [
            for (var i = 0; i < Glockenbuch.bilder; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Merkfeld(
                  key: ValueKey('fenster-$i'),
                  name: '${v.wort('fensterbild', i)}: ${buch.ziffern[i]}',
                  an: _an == i,
                  onTap: () => setState(() => _an = i),
                  innen: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      SizedBox.square(dimension: 44, child: CustomPaint(painter: Kleinbild((c, s) => maleFensterbild(c, Offset.zero & s, i, MDruck.tinteBlau), i))),
                      Text('${buch.ziffern[i]}', style: MDruckSchrift.titel.copyWith(fontSize: 40, height: 1.1, color: MDruck.rot)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Welche Schublade aufgeht.
String ladensatz(L l, Ladenregel r) => switch (r.wahl) {
  Wahl.stelle => l.unruh_lade_platz(r.wert + 1),
  Wahl.nummer => l.unruh_lade_nummer(r.wert + 1),
  Wahl.stelleWie => l.unruh_lade_platz_wie(r.wert + 1),
  Wahl.nummerWie => l.unruh_lade_nummer_wie(r.wert + 1),
};

/// Vier Züge mit je vier Regeln, dazu ein Merkzettel: Platz und Nummer jeder Schublade, die aufging.
class Kommodenseite extends Buchbild {
  const Kommodenseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Kommodenseite> createState() => _KommodenseiteState();
}

class _KommodenseiteState extends State<Kommodenseite> {
  final List<int?> _platz = List.filled(Kommodenbuch.zuege, null), _nummer = List.filled(Kommodenbuch.zuege, null);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), regeln = widget.buch.kommode.regeln;
    Widget merk(String kennung, String titel, List<int?> was, int zug) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titel, style: MDruckSchrift.leise.copyWith(fontSize: 15, height: 1.2)),
        const SizedBox(height: 3),
        Row(
          children: [
            for (var i = 0; i < Kommodenbuch.laden; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Merkfeld(
                    key: ValueKey('$kennung-$zug-$i'),
                    name: '$titel ${i + 1}',
                    an: was[zug] == i,
                    onTap: () => setState(() => was[zug] = was[zug] == i ? null : i),
                    innen: const EdgeInsets.symmetric(vertical: 7),
                    child: Text('${i + 1}', textAlign: TextAlign.center, style: MDruckSchrift.titel.copyWith(fontSize: 22, height: 1)),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var zug = 0; zug < Kommodenbuch.zuege; zug++) ...[
          Zwischentitel(l.unruh_zug(zug + 1)),
          for (final (i, r) in regeln[zug].indexed) Regelzeile(nr: i + 1, wenn: l.unruh_zeigt(i + 1), dann: ladensatz(l, r)),
          if (zug < Kommodenbuch.zuege - 1)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Expanded(child: merk('platz', l.unruh_merk_platz, _platz, zug)),
                  const SizedBox(width: 12),
                  Expanded(child: merk('nummer', l.unruh_merk_nummer, _nummer, zug)),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
