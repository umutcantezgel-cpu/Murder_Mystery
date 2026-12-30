import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../stil/schonung.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'bande.dart';
import 'netz.dart';
import 'stadtbild.dart';
import 'vorrat.dart';
import 'zeichenbild.dart';

// Was im Dienstzimmer, am Bahnhof und im Zug gleich aussieht.

/// Die Farben der Eisenbahn.
abstract final class Bahn {
  static const tinte = Color(0xFF1C2340), nacht = Color(0xFF0D1534), blau = Color(0xFF1F3F7D), gold = Color(0xFFE2B13C), rot = Color(0xFFC8402E), papier = Color(0xFFFBF4E2), klappe = Color(0xFF14161F), klappenschrift = Color(0xFFF7EBC9), gruen = Color(0xFF3E8C5F);
}

/// Adele Weichsel, Leiterin der Fahrdienststelle für unerklärliche Verluste.
const weichsel = LookDef(coat: '#22335E', skin: '#E8C2A4', hair: '#B9B6B4', hat: 'bun', gender: 'w', outfit: 'dress', clothing: 'Uniform', feature: 'nach hinten gebunden, runde Brille, Stift hinter dem Ohr, Brosche');

String tagname(L l, int zeit) => [l.els_so, l.els_mo, l.els_di, l.els_mi, l.els_do, l.els_fr, l.els_sa][Uhr.tagNr(zeit) % 7];
String zugname(L l, Zugart z) => [l.els_bummelzug, l.els_eilzug, l.els_nachtzug, l.els_schiff][z.index];
String dauer(L l, int minuten) => minuten % 60 == 0 ? l.els_stunden(minuten ~/ 60) : (minuten < 60 ? l.els_minuten(minuten) : l.els_stunden_minuten(minuten ~/ 60, minuten % 60));

IconData ortsicon(Ortsart a) => switch (a) {
  Ortsart.cafe => Icons.local_cafe_rounded,
  Ortsart.markt => Icons.storefront_rounded,
  Ortsart.museum => Icons.museum_rounded,
  Ortsart.hafen => Icons.anchor_rounded,
  Ortsart.laden => Icons.shopping_bag_rounded,
  Ortsart.theater => Icons.theater_comedy_rounded,
  Ortsart.park => Icons.park_rounded,
  Ortsart.turm => Icons.stairs_rounded,
  Ortsart.amt => Icons.account_balance_rounded,
  Ortsart.bahnhof => Icons.luggage_rounded,
};

IconData zugicon(Zugart z) => switch (z) { Zugart.schiff => Icons.directions_boat_filled_rounded, Zugart.nachtzug => Icons.nightlight_round, _ => Icons.train_rounded };

/// Lässt die Zeit laufen: Geht es weiter, dreht sich alles, was daran hängt, sichtbar bis zur neuen Stunde.
class Zeitlauf extends StatefulWidget {
  const Zeitlauf({super.key, required this.zeit, this.von, required this.builder});
  final int zeit;

  /// Damit fängt es beim ersten Bild an, sonst steht die Uhr.
  final int? von;
  final Widget Function(BuildContext context, int zeit) builder;

  @override
  State<Zeitlauf> createState() => _ZeitlaufState();
}

class _ZeitlaufState extends State<Zeitlauf> with SingleTickerProviderStateMixin {
  late final _lauf = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late int _von = widget.von ?? widget.zeit;

  int get _jetzt => (_von + (widget.zeit - _von) * Curves.easeInOutCubic.transform(_lauf.value)).round();

  @override
  void initState() {
    super.initState();
    if (_von != widget.zeit) _lauf.forward();
  }

  @override
  void didUpdateWidget(Zeitlauf alt) {
    super.didUpdateWidget(alt);
    if (alt.zeit == widget.zeit) return;
    _von = (_von + (alt.zeit - _von) * (_lauf.isAnimating ? Curves.easeInOutCubic.transform(_lauf.value) : 1)).round();
    _lauf.forward(from: 0);
  }

  @override
  void dispose() {
    _lauf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: _lauf, builder: (context, _) => widget.builder(context, _lauf.isAnimating ? _jetzt : widget.zeit));
}

/// Die Bahnhofsuhr.
class Bahnhofsuhr extends StatelessWidget {
  const Bahnhofsuhr(this.zeit, {super.key, this.groesse = 92});
  final int zeit;
  final double groesse;

  @override
  Widget build(BuildContext context) => Semantics(label: Uhr.schreibe(zeit), excludeSemantics: true, child: CustomPaint(size: Size.square(groesse), painter: _Uhrbild(zeit)));
}

class _Uhrbild extends CustomPainter {
  const _Uhrbild(this.zeit);
  final int zeit;

  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..scale(s.width / 100);
    const m = Offset(50, 50);
    final nacht = Uhr.licht(zeit) < 0.5;
    c
      ..drawCircle(m.translate(0, 2), 49, Paint()..color = const Color(0x55000000))
      ..drawCircle(m, 49, Paint()..color = const Color(0xFF1A1D2B))
      ..drawCircle(m, 44, Paint()..color = nacht ? const Color(0xFFFFF0C4) : const Color(0xFFFCFAF3));
    final strich = Paint()..color = const Color(0xFF171924)..strokeCap = StrokeCap.butt;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6, r = Offset(math.sin(a), -math.cos(a));
      c.drawLine(m + r * 41, m + r * (i % 3 == 0 ? 30 : 34), strich..strokeWidth = i % 3 == 0 ? 5 : 3);
    }
    void zeiger(double anteil, double lang, double breit, Color f) {
      final a = anteil * math.pi * 2, r = Offset(math.sin(a), -math.cos(a));
      c.drawLine(m - r * 8, m + r * lang, Paint()..color = f..strokeWidth = breit);
    }

    zeiger(Uhr.amTag(zeit) / 720, 24, 6, const Color(0xFF171924));
    zeiger((zeit % 60) / 60, 37, 4.4, const Color(0xFF171924));
    // Der rote Zeiger mit der Kelle steht still. Die Zeit vergeht hier nur, wenn man etwas tut.
    c
      ..drawLine(m, m + const Offset(20, -20), Paint()..color = Bahn.rot..strokeWidth = 2)
      ..drawCircle(m + const Offset(20, -20), 4.4, Paint()..color = Bahn.rot)
      ..drawCircle(m, 3.6, Paint()..color = Bahn.rot)
      ..restore();
  }

  @override
  bool shouldRepaint(_Uhrbild alt) => alt.zeit != zeit;
}

/// Eine Zeile Fallblätter wie auf der Abfahrtstafel. Ändert sich der Text, blättert er sich zurecht.
class Klappen extends StatefulWidget {
  const Klappen(this.text, {super.key, this.stellen, this.hoehe = 30, this.farbe = Bahn.klappenschrift, this.warte = 0, this.rechts = false, this.von});
  final String text;

  /// So viele Klappen, auch wenn der Text kürzer ist. Ist er länger, wird er abgeschnitten.
  final int? stellen;
  final double hoehe;
  final Color farbe;

  /// So viele Klappen später fängt diese Zeile an.
  final int warte;
  final bool rechts;

  /// Was beim ersten Bild dasteht. Ohne Angabe steht der Text sofort da.
  final String? von;

  static double breite(double hoehe, int stellen) => stellen * hoehe * 0.66;

  static final _seit = Stopwatch();
  static int _ruhe = 0;

  /// Was man von den Klappen hört. Springen mehrere zugleich um, klingt es einmal; die [ganze] Tafel übertönt sie alle.
  static void rattert({bool ganze = false}) {
    if (!ganze && _seit.isRunning && _seit.elapsedMilliseconds < _ruhe) return;
    _seit
      ..reset()
      ..start();
    _ruhe = ganze ? 2600 : 520;
    ganze ? Klang.instanz.spiele('els_tafel', varianten: 2, laut: 0.75) : Klang.instanz.spiele('els_klappe', varianten: 3, laut: 0.32, streuung: 0.05, spuerbar: false);
  }

  @override
  State<Klappen> createState() => _KlappenState();
}

class _KlappenState extends State<Klappen> with SingleTickerProviderStateMixin {
  AnimationController? _dreh;
  late String _alt = widget.von ?? widget.text;

  String _setze(String t) {
    final n = widget.stellen ?? widget.text.length, gross = t.toUpperCase().replaceAll('ß', 'ẞ');
    final kurz = gross.length > n ? gross.substring(0, n) : gross;
    return widget.rechts ? kurz.padLeft(n) : kurz.padRight(n);
  }

  static const _jeBlatt = 55;
  int get _dauer => (_setze(widget.text).length * 0.6 + 7 + widget.warte).ceil() * _jeBlatt;

  void _los() {
    Klappen.rattert();
    _dreh ??= AnimationController(vsync: this);
    _dreh!
      ..duration = Duration(milliseconds: _dauer)
      ..forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    if (widget.von != null && widget.von != widget.text) _los();
  }

  @override
  void didUpdateWidget(Klappen alt) {
    super.didUpdateWidget(alt);
    if (alt.text == widget.text) return;
    _alt = alt.text;
    _los();
  }

  @override
  void dispose() {
    _dreh?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neu = _setze(widget.text), alt = _setze(_alt);
    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: CustomPaint(
        size: Size(Klappen.breite(widget.hoehe, neu.length), widget.hoehe),
        painter: _Klappenmaler(alt, neu, _dreh, widget.farbe, widget.warte, _KlappenState._jeBlatt / _dauer),
      ),
    );
  }
}

class _Klappenmaler extends CustomPainter {
  _Klappenmaler(this.alt, this.neu, this.dreh, this.farbe, this.warte, this.schritt) : super(repaint: dreh);
  final String alt, neu;
  final AnimationController? dreh;
  final Color farbe;
  final int warte;

  /// Anteil der ganzen Bewegung, den ein Blatt braucht.
  final double schritt;

  static const _trommel = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  static final _satz = <(String, Color, int), TextPainter>{};

  static TextPainter _zeichen(String z, Color f, double h) {
    if (_satz.length > 600) _satz.clear();
    return _satz.putIfAbsent((z, f, (h * 4).round()), () => TextPainter(text: TextSpan(text: z, style: MRohSchrift.titel.copyWith(fontSize: h * 0.74, height: 1, letterSpacing: 0, color: f)), textDirection: TextDirection.ltr)..layout());
  }

  @override
  void paint(Canvas c, Size s) {
    final h = s.height, b = h * 0.66, blatt = Paint(), t = dreh == null || dreh!.isCompleted ? double.infinity : dreh!.value / schritt;
    for (var i = 0; i < neu.length; i++) {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(i * b + 1, 0, b - 2, h), Radius.circular(h * 0.09)), lauf = t - warte - i * 0.6;
      c.drawRRect(r, blatt..color = Bahn.klappe);
      c.drawRect(Rect.fromLTWH(i * b + 1, h * 0.5, b - 2, h * 0.5), blatt..color = const Color(0x12FFFFFF));
      final String z;
      if (lauf >= 7 || (alt[i] == neu[i] && lauf >= 0) || lauf == double.infinity) {
        z = neu[i];
      } else if (lauf < 0) {
        z = alt[i];
      } else {
        z = _trommel[(neu.codeUnitAt(i) + i * 7 + lauf.floor() * 5) % _trommel.length];
      }
      if (z != ' ') {
        final p = _zeichen(z, farbe, h);
        // Breite Buchstaben passen sich der Klappe an.
        final eng = math.min(1.0, (b - 4) / p.width);
        c
          ..save()
          ..translate(i * b + b / 2, h * 0.52)
          ..scale(eng, 1);
        p.paint(c, Offset(-p.width / 2, -p.height / 2));
        c.restore();
      }
      c.drawRect(Rect.fromLTWH(i * b + 1, h * 0.49, b - 2, math.max(1, h * 0.03)), blatt..color = const Color(0xFF05060B));
    }
  }

  @override
  bool shouldRepaint(_Klappenmaler alt) => alt.neu != neu || alt.alt != this.alt || alt.dreh != dreh || alt.farbe != farbe;
}

/// Oben auf jeder Stadtseite: der Blick aus dem Zug, die Uhr und der Name in Fallblättern.
class Stadtkopf extends StatelessWidget {
  const Stadtkopf({super.key, required this.stadt, required this.zeit, this.von, this.hoehe, this.mitName = true, this.uhr = true, this.vonName});
  final Stadt stadt;
  final int zeit;
  final int? von;
  final double? hoehe;
  final bool mitName, uhr;

  /// Aus diesem Namen blättert sich der neue heraus.
  final String? vonName;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), h = hoehe ?? (breit ? 330.0 : 210.0), l = L.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: h,
        child: Zeitlauf(
          zeit: zeit,
          von: von,
          builder: (context, jetzt) => Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(child: CustomPaint(isComplex: true, painter: Stadtbild(stadt: stadt.id, bild: stadt.bild, zeit: Schonung.an ? zeit : jetzt))),
              if (uhr) Positioned(left: 12, top: 12, child: Bahnhofsuhr(jetzt, groesse: breit ? 104 : 74)),
              if (uhr) Positioned(
                left: breit ? 126 : 94,
                top: breit ? 20 : 15,
                right: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (mitName)
                      LayoutBuilder(
                        builder: (context, box) {
                          final n = stadt.name.length, hoch = math.min(breit ? 44.0 : 32.0, box.maxWidth / n / 0.66);
                          return Klappen(stadt.name, hoehe: hoch, von: vonName);
                        },
                      ),
                    const SizedBox(height: 5),
                    Klappen('${tagname(l, jetzt)} ${Uhr.schreibe(jetzt)}', hoehe: breit ? 28 : 22, farbe: Bahn.gold),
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

/// Was die Chefin sagt, als Telegramm auf gelblichem Streifen.
class Weichselwort extends StatelessWidget {
  const Weichselwort(this.text, {super.key, this.miene = PortraitStimmung.freundlich, this.unten, this.stumm = false});
  final String text;

  /// Spricht sie hier nicht selbst, weil die Seite alles der Reihe nach vorliest?
  final bool stumm;
  final PortraitStimmung miene;
  final Widget? unten;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), g = breit ? 92.0 : 64.0;
    final wort = Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AlsBild(child: Portrait(look: weichsel, size: g, circle: true, stimmung: miene)),
          const SizedBox(width: 12),
          Expanded(
            child: Blatt(
              rand: Bahn.rot,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [Text(text, style: papierschrift(context)), ?unten]),
            ),
          ),
        ],
      ),
    );
    return stumm ? wort : Durchsage(zeilen: [('weichsel', text)], ruhe: elsternruhe, child: wort);
  }
}

/// Wer zurückblättert, hört denselben Satz nicht gleich noch einmal.
const elsternruhe = Duration(minutes: 8);

/// Ein Zeichen mit seinem Namen, als Marke.
class Zeichenmarke extends StatelessWidget {
  const Zeichenmarke(this.zeichen, this.wert, {super.key, this.groesse = 40, this.an = true, this.strittig = false});
  final Zeichen zeichen;
  final int wert;
  final double groesse;
  final bool an, strittig;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: an ? Bahn.papier : const Color(0x33FFFFFF), borderRadius: BorderRadius.circular(6), border: Border.all(color: strittig ? Bahn.rot : (an ? Bahn.gold : const Color(0x55FFFFFF)), width: an ? 2 : 1)),
        child: Opacity(opacity: an ? 1 : 0.55, child: Zeichenbild(zeichen, wert, groesse: groesse)),
      ),
    ],
  );
}

String zeichenname(L l, Zeichen z, int wert) => switch (z) {
  Zeichen.haar => [l.els_haar_0, l.els_haar_1, l.els_haar_2, l.els_haar_3],
  Zeichen.kopf => [l.els_kopf_0, l.els_kopf_1, l.els_kopf_2, l.els_kopf_3],
  Zeichen.merkmal => [l.els_merkmal_0, l.els_merkmal_1, l.els_merkmal_2, l.els_merkmal_3],
  Zeichen.gepaeck => [l.els_gepaeck_0, l.els_gepaeck_1, l.els_gepaeck_2, l.els_gepaeck_3],
  Zeichen.marotte => [l.els_marotte_0, l.els_marotte_1, l.els_marotte_2, l.els_marotte_3],
  Zeichen.proviant => [l.els_proviant_0, l.els_proviant_1, l.els_proviant_2, l.els_proviant_3],
}[wert];

String zeichenfrage(L l, Zeichen z) => [l.els_haar, l.els_kopf, l.els_merkmal, l.els_gepaeck, l.els_marotte, l.els_proviant][z.index];

/// Wie jemand aussieht, von dem man Haar, Kopfbedeckung und Merkmal kennt.
LookDef aussehen(List<int> zeichen, {required bool weiblich, required int haut, int kleidung = 0}) {
  const haeute = ['#F0CDB4', '#E8C2A4', '#D8A882', '#B98563', '#8E5E40', '#6E4630'];
  const maentel = ['#3F5E8C', '#6B3B4E', '#3E6B55', '#55555F', '#8A5A2E', '#6B3B78', '#8C6A2A', '#2F5560'];
  const kleider = ['Mantel', 'Strickjacke über Hemd', 'Weste über Hemd', 'Rollkragenpullover'];
  const muetzen = ['none', 'bowler', 'beret', 'cap'];
  final mitHut = zeichen[1] != 0, frisur = weiblich ? const ['lange Haare', 'Locken', 'Zopf'][kleidung % 3] : const ['gescheitelt', 'Locken', 'kurzer Haarschnitt'][kleidung % 3];
  return LookDef(
    skin: haeute[haut],
    hair: const ['#221C22', '#B04A20', '#DDB65C', '#A5A6AC'][zeichen[0]],
    hat: muetzen[zeichen[1]],
    headColor: mitHut ? const ['#000000', '#26242E', '#2F6B63', '#8A6B45'][zeichen[1]] : null,
    coat: maentel[kleidung ~/ 3 % maentel.length],
    gender: weiblich ? 'w' : 'm',
    clothing: [kleider[kleidung ~/ 24 % kleider.length], if (zeichen[2] == 1) 'roter Schal', if (zeichen[2] == 2) 'gelber Schal'].join(', '),
    feature: [frisur, zeichen[2] == 0 ? 'runde Brille' : 'ohne Brille', if (!weiblich) const ['glatt rasiert', 'Schnurrbart'][kleidung ~/ 96 % 2], if (zeichen[2] == 3) 'Pflaster auf der Nase'].join(', '),
  );
}

/// Ein Name am Anfang einer Zeile.
String grossVorn(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
