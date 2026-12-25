import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../am_schrank/maus.dart' show maleNagel;
import '../am_schrank/schloss.dart' show Hebelgriff, hebeltext;
import '../am_schrank/spielzeug.dart' show spieluhrhoehe;
import '../bild/holz.dart';
import '../bild/kleinteile.dart';
import '../werk.dart';
import '../werke/hebel.dart';
import '../werke/maus.dart';
import '../werke/mosaik.dart';
import '../werke/rohrpost.dart';
import '../werke/wetterhaus.dart';
import 'teile.dart';

/// Sechs Pläne. Antippen macht einen groß.
class Mauseseite extends Buchbild {
  const Mauseseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Mauseseite> createState() => _MauseseiteState();
}

class _MauseseiteState extends State<Mauseseite> {
  int? _gross;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), gaenge = widget.buch.maus.gaenge;
    String ort(int feld) => l.unruh_feld(feld ~/ Labyrinth.groesse + 1, feld % Labyrinth.groesse + 1);
    Widget plan(int i, {required bool gross}) => Merkfeld(
      key: ValueKey('plan-$i'),
      name: l.unruh_plan(i + 1, ort(gaenge[i].naegel[0]), ort(gaenge[i].naegel[1])),
      an: gross,
      onTap: () => setState(() => _gross = gross ? null : i),
      innen: EdgeInsets.all(gross ? 12 : 8),
      child: AspectRatio(aspectRatio: 1, child: AlsBild(child: CustomPaint(painter: Mauseplan(gaenge[i])))),
    );
    return Column(
      children: [
        if (_gross case final g?) ...[
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: plan(g, gross: true)),
          const SizedBox(height: 14),
        ],
        Feldergitter(breite: _gross == null ? 150 : 96, hoechstens: _gross == null ? 3 : 6, wenigstens: 2, kinder: [for (var i = 0; i < gaenge.length; i++) if (i != _gross) plan(i, gross: false)]),
      ],
    );
  }
}

/// Der Irrgarten von oben, mit allen Wänden und den beiden Reißnägeln.
class Mauseplan extends CustomPainter {
  const Mauseplan(this.gang);
  final Labyrinth gang;

  @override
  void paint(Canvas c, Size s) {
    const n = Labyrinth.groesse;
    final f = s.width / n, dick = math.max(2.5, f * 0.12), wand = Paint()..color = MDruck.tinte..strokeWidth = dick..strokeCap = StrokeCap.round;
    for (var i = 0; i < n * n; i++) {
      final o = Offset((i % n) * f, (i ~/ n) * f);
      c.drawCircle(o + Offset(f / 2, f / 2), f * 0.06, Paint()..color = const Color(0x662A211B));
      if (i % n < n - 1 && !gang.frei(i, 1)) c.drawLine(o + Offset(f, 0), o + Offset(f, f), wand);
      if (i ~/ n < n - 1 && !gang.frei(i, 2)) c.drawLine(o + Offset(0, f), o + Offset(f, f), wand);
    }
    c.drawRect(Offset.zero & s, Paint()..style = PaintingStyle.stroke..strokeWidth = dick * 1.3..color = MDruck.tinte);
    for (final feld in gang.naegel) {
      maleNagel(c, Offset((feld % n + 0.5) * f, (feld ~/ n + 0.5) * f), f * 0.2);
    }
  }

  @override
  bool shouldRepaint(Mauseplan alt) => alt.gang != gang;
}

/// Die Verwandtschaft in der Reihenfolge, in der sie gegrüßt werden will.
class Ahnenseite extends Buchbild {
  const Ahnenseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Ahnenseite> createState() => _AhnenseiteState();
}

class _AhnenseiteState extends State<Ahnenseite> {
  final Set<int> _an = {};

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, a) in widget.buch.ahnen.leute.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Merkfeld(
            key: ValueKey('ahne-$i'),
            name: '${i + 1}. ${widget.vorrat.name(a)}: ${[for (final (_, teil) in widget.vorrat.merkmale(a)) teil].join(', ')}',
            an: _an.contains(i),
            onTap: () => setState(() => _an.remove(i) || _an.add(i)),
            innen: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                SizedBox(width: 34, child: Text('${i + 1}', style: MDruckSchrift.titel.copyWith(fontSize: 28, height: 1, color: MDruck.rot))),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.vorrat.name(a), style: MDruckSchrift.ueberschrift.copyWith(fontSize: 20, height: 1.15)),
                      Text([for (final (was, teil) in widget.vorrat.merkmale(a)) '$was: $teil'].join('   '), style: MDruckSchrift.text.copyWith(fontSize: 17.5, height: 1.3)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

/// Das Schlüsselbrett mit zwölf Haken und der Klappe zur Rohrpost.
class Brettseite extends Buchbild {
  const Brettseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Brettseite> createState() => _BrettseiteState();
}

class _BrettseiteState extends State<Brettseite> {
  int? _hand;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), brett = widget.buch.brett.haken, f = widget.fach as Rohrpostfach?, frei = widget.onTu != null && !(f?.fertig ?? true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomPaint(
          painter: const Holzflaeche(saat: 31, quer: true),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Feldergitter(
              breite: 74,
              hoechstens: 6,
              wenigstens: 4,
              abstand: 6,
              kinder: [
                for (final (i, s) in brett.indexed)
                  Semantics(
                    button: true,
                    selected: _hand == i,
                    label: l.unruh_schluessel(widget.vorrat.wort('griff', s.griff), '${s.bart[0]}', '${s.bart[1]}', '${s.bart[2]}'),
                    excludeSemantics: true,
                    onTap: () => _nimm(i),
                    child: MTipp(
                      key: ValueKey('schluessel-$i'),
                      onTap: () => _nimm(i),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: _hand == i ? const Color(0x55FFE7A3) : const Color(0x33000000),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _hand == i ? Holz.messingHell : const Color(0x00000000), width: 2),
                        ),
                        child: AspectRatio(
                          aspectRatio: 0.62,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: AlsBild(rand: 3, child: CustomPaint(painter: Kleinbild((c, g) => maleSchluessel(c, Offset.zero & g, s, matt: f?.klemmt == i), (i, f?.klemmt == i)))),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (widget.onTu != null) ...[
          const SizedBox(height: 12),
          if (_hand == null && !f!.fertig)
            SizedBox(height: MMass.tippflaeche, child: Center(child: Text(l.unruh_rohr_waehle, textAlign: TextAlign.center, style: MDruckSchrift.text)))
          else MKnopf(
            key: const ValueKey('rohr-los'),
            text: f!.fertig ? l.unruh_rohr_passt : l.unruh_rohr_los,
            icon: Icons.upload_rounded,
            onPressed: frei && _hand != null
                ? () {
                    Klang.instanz.spiele('hand_zisch', laut: 0.7);
                    widget.onTu!([_hand!]);
                    setState(() => _hand = null);
                  }
                : null,
          ),
          if (f.klemmt != null && !f.fertig) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.unruh_rohr_zurueck, textAlign: TextAlign.center, style: MDruckSchrift.text)),
        ],
      ],
    );
  }

  void _nimm(int i) {
    Klang.instanz.spiele('hand_schellen', laut: 0.5);
    setState(() => _hand = _hand == i ? null : i);
  }
}

/// Sechs Muster mit Namen.
class Musterseite extends Buchbild {
  const Musterseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Musterseite> createState() => _MusterseiteState();
}

class _MusterseiteState extends State<Musterseite> {
  int? _gross;

  @override
  Widget build(BuildContext context) {
    final buch = widget.buch.mosaik;
    Widget muster(int i, {required bool gross}) => Merkfeld(
      key: ValueKey('muster-$i'),
      name: widget.vorrat.wort('muster', buch.name[i]),
      an: gross,
      onTap: () => setState(() => _gross = gross ? null : i),
      innen: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(child: Text(widget.vorrat.wort('muster', buch.name[i]), style: MDruckSchrift.ueberschrift.copyWith(fontSize: gross ? 27 : 19, height: 1.1))),
          const SizedBox(height: 6),
          AspectRatio(
            aspectRatio: 1,
            child: AlsBild(
              child: CustomPaint(
                painter: Kleinbild((c, s) {
                  final k = s.width / 3;
                  for (var n = 0; n < Musterbuch.kacheln; n++) {
                    maleKachel(c, Rect.fromLTWH(n % 3 * k, n ~/ 3 * k, k, k).deflate(k * 0.03), buch.bilder[i].arten[n], buch.bilder[i].drehung[n].toDouble());
                  }
                }, i),
              ),
            ),
          ),
        ],
      ),
    );
    return Column(
      children: [
        if (_gross case final g?) ...[
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 400), child: muster(g, gross: true)),
          const SizedBox(height: 14),
        ],
        Feldergitter(breite: _gross == null ? 150 : 96, hoechstens: _gross == null ? 3 : 6, wenigstens: 2, kinder: [for (var i = 0; i < Musterbuch.anzahl; i++) if (i != _gross) muster(i, gross: false)]),
      ],
    );
  }
}

/// Acht Lampenbilder mit dem Hebel dazu, und der zweite Hebel an der eigenen Wand.
class Hebelseite extends Buchbild {
  const Hebelseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Hebelseite> createState() => _HebelseiteState();
}

class _HebelseiteState extends State<Hebelseite> {
  int? _an;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = widget.fach as Hebelfach?, gezogen = (f?.gezogen(Seite.buch) ?? false) || (f?.fertig ?? false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Feldergitter(
          breite: 130,
          hoechstens: 4,
          wenigstens: 2,
          kinder: [
            for (var i = 0; i < 8; i++)
              Merkfeld(
                key: ValueKey('lampen-$i'),
                name: '${[for (var k = 0; k < 3; k++) i & (4 >> k) != 0 ? l.unruh_lampe_an(k + 1) : l.unruh_lampe_aus(k + 1)].join(', ')}: ${l.unruh_hebel(widget.buch.hebel.fuer[i] + 1)}',
                an: _an == i,
                onTap: () => setState(() => _an = _an == i ? null : i),
                innen: const EdgeInsets.all(8),
                child: SizedBox(height: 64, child: CustomPaint(painter: _Lampenbild(i, widget.buch.hebel.fuer[i]))),
              ),
          ],
        ),
        if (widget.onTu != null) ...[
          const SizedBox(height: 14),
          CustomPaint(
            painter: const Holzflaeche(saat: 17),
            child: SizedBox(
              height: 268,
              child: Column(
                children: [
                  Expanded(
                    child: Hebelgriff(key: const ValueKey('hebel-buch'), name: l.unruh_zweiter_hebel, unten: gezogen, onTap: gezogen ? null : () => widget.onTu!([0])),
                  ),
                  SizedBox(
                    height: 46,
                    child: Center(child: Text(f == null ? '' : hebeltext(l, f, Seite.buch), textAlign: TextAlign.center, style: MSchrift.von(context).text.copyWith(fontSize: 17, height: 1.2, color: Holz.bein))),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Lampenbild extends CustomPainter {
  const _Lampenbild(this.lampen, this.hebel);
  final int lampen, hebel;

  @override
  void paint(Canvas c, Size s) {
    final f = math.min(s.width / 3, 40.0), x = s.width / 2 - f;
    for (var i = 0; i < 3; i++) {
      final o = Offset(x + i * f, s.height * 0.26), an = lampen & (4 >> i) != 0;
      c.drawCircle(o, 10, an ? (Paint()..color = const Color(0xFFE9A93B)) : (Paint()..color = const Color(0x222A211B)));
      if (an) {
        for (var w = 0; w < 8; w++) {
          c.drawLine(o + Offset.fromDirection(w * math.pi / 4, 12), o + Offset.fromDirection(w * math.pi / 4, 16), Paint()..color = const Color(0xFFC9821B)..strokeWidth = 2);
        }
      }
      c.drawCircle(o, 10, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = MDruck.tinte);
      final h = Offset(o.dx, s.height * 0.78);
      if (i == hebel) {
        c
          ..drawLine(h - const Offset(0, 13), h + const Offset(0, 4), Paint()..color = MDruck.tinte..strokeWidth = 5..strokeCap = StrokeCap.round)
          ..drawCircle(h + const Offset(0, 6), 8.5, Paint()..color = MDruck.rot);
      } else {
        c
          ..drawLine(h - const Offset(0, 5), h + const Offset(0, 8), Paint()..color = const Color(0x662A211B)..strokeWidth = 3..strokeCap = StrokeCap.round)
          ..drawCircle(h - const Offset(0, 8), 5, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0x882A211B));
      }
    }
  }

  @override
  bool shouldRepaint(_Lampenbild alt) => alt.lampen != lampen || alt.hebel != hebel;
}

/// Acht Lieder, als Punkte auf vier Linien. Antippen spielt sie leise vor.
class Liederseite extends Buchbild {
  const Liederseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Liederseite> createState() => _LiederseiteState();
}

class _LiederseiteState extends State<Liederseite> {
  Timer? _takt;
  int? _an;

  @override
  void dispose() {
    _takt?.cancel();
    super.dispose();
  }

  void _spiel(int i) {
    _takt?.cancel();
    setState(() => _an = i);
    final lied = widget.buch.lieder.lieder[i];
    var n = 0;
    void ton() => Klang.instanz.spiele('taste_spieluhr_75', laut: 0.8, tonhoehe: spieluhrhoehe[lied[n++]]);
    ton();
    _takt = Timer.periodic(const Duration(milliseconds: 420), (t) => n >= lied.length ? t.cancel() : ton());
  }

  @override
  Widget build(BuildContext context) {
    final buch = widget.buch.lieder, l = L.of(context);
    return Feldergitter(
      breite: 150,
      hoechstens: 4,
      wenigstens: 2,
      kinder: [
        for (final (i, lied) in buch.lieder.indexed)
          Merkfeld(
            key: ValueKey('lied-$i'),
            name: '${widget.vorrat.wort('tier', buch.tiere[i])}: ${l.unruh_lied([for (final h in lied) '${h + 1}'].join(', '))}',
            an: _an == i,
            onTap: () => _spiel(i),
            innen: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            child: Column(
              children: [
                SizedBox(height: 62, width: double.infinity, child: CustomPaint(painter: Kleinbild((c, s) => maleLied(c, Offset.zero & s, lied, linie: const Color(0x552A211B), punkt: MDruck.tinte), i))),
                const SizedBox(height: 4),
                FittedBox(child: Text(widget.vorrat.wort('tier', buch.tiere[i]), style: MDruckSchrift.ueberschrift.copyWith(fontSize: 21, height: 1.1, color: MDruck.rot))),
              ],
            ),
          ),
      ],
    );
  }
}

/// Wie falsch die Uhr an einem Tag geht.
String uhrversatz(L l, int h) => switch (h) { 0 => l.unruh_uhr_stimmt, > 0 => l.unruh_uhr_dazu(h), _ => l.unruh_uhr_weg(-h) };

/// Die Tafel mit Mond und Figur, darunter die Wochentage, an denen die Uhr falsch geht.
class Wetterseite extends Buchbild {
  const Wetterseite({super.key, required super.buch, required super.vorrat, required super.papagei, super.fach, super.letzte, super.onTu});
  @override
  State<Wetterseite> createState() => _WetterseiteState();
}

class _WetterseiteState extends State<Wetterseite> {
  (int, int)? _feld;
  int? _tag;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), v = widget.vorrat, buch = widget.buch.wetter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Table(
          columnWidths: const {0: FlexColumnWidth(1.1)},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                const SizedBox(),
                for (var f = 0; f < Wetterbuch.figuren; f++)
                  Semantics(
                    label: v.wort('figur', f),
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        SizedBox(height: 74, width: 60, child: CustomPaint(painter: Kleinbild((c, s) => maleWetterfigur(c, Offset.zero & s, f), f))),
                        SizedBox(height: 38, child: Center(child: Text(v.wort('figur', f), textAlign: TextAlign.center, maxLines: 2, style: MDruckSchrift.leise.copyWith(fontSize: 14, height: 1.15)))),
                      ],
                    ),
                  ),
              ],
            ),
            for (var m = 0; m < Wetterbuch.monde; m++)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: LayoutBuilder(
                      builder: (context, box) {
                        // Am Handy steht der Name unter dem Mond, sonst daneben.
                        final schmal = box.maxWidth < 130;
                        return Flex(
                          direction: schmal ? Axis.vertical : Axis.horizontal,
                          children: [
                            DecoratedBox(
                              decoration: const BoxDecoration(color: Color(0xFF14233F), shape: BoxShape.circle),
                              child: SizedBox.square(dimension: 38, child: Padding(padding: const EdgeInsets.all(6), child: CustomPaint(painter: Kleinbild((c, s) => maleMond(c, Offset.zero & s, m, const Color(0xFFFFE9AE)), m)))),
                            ),
                            SizedBox(width: 6, height: schmal ? 2 : 0),
                            Flexible(
                              flex: schmal ? 0 : 1,
                              child: Text(v.wort('mond', m), textAlign: schmal ? TextAlign.center : TextAlign.start, style: MDruckSchrift.leise.copyWith(fontSize: 14, height: 1.1)),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  for (var f = 0; f < Wetterbuch.figuren; f++)
                    Padding(
                      padding: const EdgeInsets.all(3),
                      child: Merkfeld(
                        key: ValueKey('wetter-$m-$f'),
                        name: '${v.wort('mond', m)}, ${v.wort('figur', f)}: ${buch.tafel[m][f]}',
                        an: _feld == (m, f),
                        onTap: () => setState(() => _feld = _feld == (m, f) ? null : (m, f)),
                        innen: const EdgeInsets.symmetric(vertical: 8),
                        child: Text('${buch.tafel[m][f]}', textAlign: TextAlign.center, style: MDruckSchrift.titel.copyWith(fontSize: 28, height: 1.05)),
                      ),
                    ),
                ],
              ),
          ],
        ),
        Zwischentitel(l.unruh_tage),
        Feldergitter(
          breite: 148,
          abstand: 6,
          kinder: [
            for (var t = 0; t < 7; t++)
              Merkfeld(
                key: ValueKey('tag-$t'),
                name: '${v.wort('wochentag', t)}: ${uhrversatz(l, buch.versatz[t])}',
                an: _tag == t,
                onTap: () => setState(() => _tag = _tag == t ? null : t),
                innen: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(v.wort('wochentag', t), style: MDruckSchrift.ueberschrift.copyWith(fontSize: 18, height: 1.15)),
                    Text(uhrversatz(l, buch.versatz[t]), style: MDruckSchrift.text.copyWith(fontSize: 17, height: 1.25, color: buch.versatz[t] == 0 ? MDruck.tinteLeise : MDruck.rot)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

}
