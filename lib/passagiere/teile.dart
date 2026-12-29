import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../bunterabend/ansagerin.dart' show Zeile;
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import '../unruh/bild/holz.dart';
import 'abend.dart';
import 'reise.dart';
import 'stimme.dart';
import 'tafel.dart';
import 'tisch.dart';
import 'vorrat.dart';
import 'zeichen.dart';

// Was an Deck, am Tisch und im Hafen gleich aussieht.

/// Schrift auf hellem Papier.
TextStyle papierschrift(BuildContext context, {double plus = 0}) => MDruckSchrift.text.copyWith(fontSize: (MRahmen.doppelseite(context) ? 20 : 16.5) + plus, height: 1.34, color: Saal.tinte);

/// Die Geduld der Kapitänin, als Anker.
class Geduldsanker extends StatelessWidget {
  const Geduldsanker(this.zahl, {super.key, this.groesse = 22, this.von = 0});
  final int zahl, von;
  final double groesse;

  @override
  Widget build(BuildContext context) => Semantics(
    label: L.of(context).pass_geduld(zahl),
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < math.max(zahl, von); i++) Icon(Icons.anchor_rounded, size: groesse, color: i < zahl ? const Color(0xFFFF8E6B) : const Color(0x55FFFFFF)),
      ],
    ),
  );
}

/// Trinkgeld: ein Messingknopf mit vier Löchern und die Zahl.
class Knopfgeld extends StatelessWidget {
  const Knopfgeld(this.zahl, {super.key, this.groesse = 22, this.farbe});
  final int zahl;
  final double groesse;
  final Color? farbe;

  @override
  Widget build(BuildContext context) => Semantics(
    label: L.of(context).pass_knoepfe(zahl),
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(size: Size.square(groesse), painter: const _Knopf()),
        SizedBox(width: groesse * 0.24),
        Text('$zahl', style: MRohSchrift.titel.copyWith(fontSize: groesse, height: 1.05, color: farbe ?? MFarben.von(context).papier)),
      ],
    ),
  );
}

class _Knopf extends CustomPainter {
  const _Knopf();
  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero), r = s.width / 2, loch = Paint()..color = const Color(0xFF4A3510);
    c
      ..drawCircle(m, r, messing(Offset.zero & s))
      ..drawCircle(m, r * 0.72, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.1..color = const Color(0x774A3510));
    for (final o in const [Offset(-1, -1), Offset(1, -1), Offset(-1, 1), Offset(1, 1)]) {
      c.drawCircle(m + o * r * 0.24, r * 0.12, loch);
    }
  }

  @override
  bool shouldRepaint(_Knopf alt) => false;
}

/// Ein Blatt Papier, auf dem etwas steht.
class Blatt extends StatelessWidget {
  const Blatt({super.key, required this.child, this.farbe = const Color(0xFFFBF4E2), this.rand, this.innen});
  final Widget child;
  final Color farbe;
  final Color? rand;
  final EdgeInsets? innen;

  @override
  Widget build(BuildContext context) => Container(
    padding: innen ?? (MRahmen.doppelseite(context) ? const EdgeInsets.fromLTRB(20, 14, 20, 16) : const EdgeInsets.fromLTRB(14, 10, 14, 12)),
    decoration: BoxDecoration(
      color: farbe,
      borderRadius: BorderRadius.circular(5),
      border: Border(left: BorderSide(color: rand ?? Saal.gold, width: 5)),
      boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 6, offset: Offset(0, 3))],
    ),
    child: child,
  );
}

/// Kapitänin Mewes und was sie sagt, auch zum Hören. Was weiter unten auf der Seite noch von ihr steht, kommt in [danach].
/// Mit [einmal] sagt sie einen Satz nur beim ersten Mal, etwa Hinweise, die am Tisch immer wieder dastehen.
class Kapitaenswort extends StatefulWidget {
  const Kapitaenswort(this.text, {super.key, this.streng = false, this.einmal = false, this.davor = const [], this.danach = const [], this.unten});
  final String text;
  final bool streng, einmal;

  /// Was jemand anderes gesagt hat, bevor sie das Wort nimmt.
  final List<Zeile> davor;
  final List<String> danach;
  final Widget? unten;

  @override
  State<Kapitaenswort> createState() => _KapitaenswortState();
}

class _KapitaenswortState extends State<Kapitaenswort> {
  KapitaensstimmeState? _stimme;

  @override
  void initState() {
    super.initState();
    _stimme = Kapitaensstimme.von(context);
    _sag();
  }

  @override
  void didUpdateWidget(Kapitaenswort alt) {
    super.didUpdateWidget(alt);
    if (alt.text != widget.text) _sag();
  }

  @override
  void dispose() {
    _stimme?.fertig(this);
    super.dispose();
  }

  // Wer streng schaut, räuspert sich erst: Das Signalhorn soll vorbei sein.
  void _sag() {
    final warte = Duration(milliseconds: widget.streng ? 900 : 350), saetze = [widget.text, ...widget.danach];
    if (widget.davor.isEmpty || _stimme?.hat(widget.davor) != true) return _stimme?.sag(this, saetze, einmal: widget.einmal, warte: warte);
    _stimme?.reden(this, [...widget.davor, for (final s in saetze) (wer: 'kapitaenin', text: s)], warte: warte);
  }

  @override
  Widget build(BuildContext context) {
    final Kapitaenswort(:streng, :text, :unten) = widget;
    final breit = MRahmen.doppelseite(context), g = breit ? 92.0 : 64.0;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AlsBild(child: Portrait(look: kapitaenin, size: g, circle: true, stimmung: streng ? PortraitStimmung.misstrauisch : PortraitStimmung.freundlich)),
          const SizedBox(width: 12),
          Expanded(
            child: Blatt(
              rand: const Color(0xFF1F2E4A),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [Text(text, style: papierschrift(context)), ?unten]),
            ),
          ),
        ],
      ),
    );
  }
}

/// Eine Zeile mit rundem Bild links, Titel und Erklärung.
class Bildzeile extends StatelessWidget {
  const Bildzeile({super.key, required this.bild, required this.titel, required this.text, this.farbe, this.hinten, this.onTap, this.leise = false, this.gewaehlt = false});
  final Widget bild;
  final String titel, text;
  final Color? farbe;
  final Widget? hinten;
  final VoidCallback? onTap;
  final bool leise, gewaehlt;

  factory Bildzeile.icon(IconData icon, String titel, String text, {Key? key, Color? farbe, Widget? hinten, VoidCallback? onTap, bool leise = false, bool gewaehlt = false}) => Bildzeile(
    key: key,
    bild: _Iconkreis(icon, farbe ?? Saal.gold),
    titel: titel,
    text: text,
    hinten: hinten,
    onTap: onTap,
    leise: leise,
    gewaehlt: gewaehlt,
  );

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), s = MSchrift.von(context).text.copyWith(fontSize: breit ? 18.5 : 16, height: 1.25);
    final inhalt = Opacity(
      opacity: leise ? 0.55 : 1,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        decoration: BoxDecoration(color: gewaehlt ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: gewaehlt ? f.akzent : f.linieStark, width: gewaehlt ? 2 : 1.1)),
        child: Row(
          children: [
            bild,
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(titel, style: s.copyWith(fontSize: s.fontSize! + 2.5, fontWeight: FontWeight.w800)), if (text.isNotEmpty) Text(text, style: s)],
              ),
            ),
            if (hinten case final w?) ...[const SizedBox(width: 10), w],
          ],
        ),
      ),
    );
    if (onTap == null) return inhalt;
    return Semantics(button: true, selected: gewaehlt, label: '$titel. $text', excludeSemantics: true, onTap: onTap, child: MTipp(onTap: onTap, child: inhalt));
  }
}

class _Iconkreis extends StatelessWidget {
  const _Iconkreis(this.icon, this.farbe);
  final IconData icon;
  final Color farbe;
  @override
  Widget build(BuildContext context) => Container(width: 46, height: 46, decoration: BoxDecoration(color: farbe, shape: BoxShape.circle), child: Icon(icon, size: 26, color: farbe.computeLuminance() > 0.35 ? Saal.tinte : const Color(0xFFFFF7E2)));
}

/// Wer heute ohne Karte am Tisch sitzt, soweit man es weiß: „zwei Schwindler, ein Nachahmer“.
List<({Trick trick, int zahl, bool vielleicht})> gezaehlt(Vorgabe v) {
  final alle = <({Trick trick, int zahl, bool vielleicht})>[], letzter = v.vielleicht ? v.tricks.last : null, sicher = v.vielleicht ? v.tricks.take(v.tricks.length - 1) : v.tricks;
  for (final t in Trick.values) {
    final z = sicher.where((x) => x == t).length;
    if (z > 0) alle.add((trick: t, zahl: z, vielleicht: false));
  }
  if (letzter != null) alle.add((trick: letzter, zahl: 1, vielleicht: true));
  return alle;
}

String trickzahl(L l, Passagiervorrat v, ({Trick trick, int zahl, bool vielleicht}) t) {
  final name = t.zahl == 1 ? v.tricks[t.trick]!.name : '${t.zahl} ${v.trickViele[t.trick]}';
  return t.vielleicht ? l.pass_vielleicht(name) : name;
}

/// Was die Mannschaft oder eine Sache herausgefunden hat, als Satz.
String notiztext(L l, Abend a, Notiz x) {
  String alle(List<int> p) => Passagiervorrat.aufgezaehlt([for (final i in p) a.name(i)], l.localeName != 'de');
  return switch (x.hilfe) {
    Hilfe.tasche => x.zahl == 0 ? l.pass_notiz_tasche_mit(a.name(x.plaetze.first)) : l.pass_notiz_tasche_ohne(a.name(x.plaetze.first)),
    Hilfe.gleich => x.zahl == 1 ? l.pass_notiz_gleich(alle(x.plaetze)) : l.pass_notiz_verschieden(alle(x.plaetze)),
    Hilfe.dreier => x.zahl == 1 ? l.pass_notiz_dreier_ja(alle(x.plaetze)) : l.pass_notiz_dreier_nein(alle(x.plaetze)),
    Hilfe.ehrlicher => l.pass_notiz_ehrlicher(a.name(x.plaetze.first)),
    Hilfe.verwirrt => x.plaetze.isEmpty ? l.pass_notiz_verwirrt_keiner : l.pass_notiz_verwirrt(x.plaetze.length, alle(x.plaetze)),
    Hilfe.luegenzahl => l.pass_notiz_falsche(x.zahl),
    _ => '',
  };
}

/// Fragt so lange nach, bis jemand etwas anderes antippt: Bild und Name einer Hilfe als Knopf am Tisch.
class Helferknopf extends StatelessWidget {
  const Helferknopf({super.key, required this.helfer, required this.vorrat, required this.geht, required this.onTap, this.ohneNamen = false});
  final Helfer helfer;

  /// Auf niedrigen Handys zählt jede Zeile.
  final bool ohneNamen;
  final Passagiervorrat vorrat;
  final bool geht;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), h = helfer.kann, an = helfer.bereit && geht, breit = MRahmen.doppelseite(context), g = breit ? 62.0 : (ohneNamen ? 46.0 : 50.0);
    final name = helfer.person == null ? vorrat.sachen[h]! : vorrat.leute[helfer.person!].vorname, wort = vorrat.hilfen[h]!;
    final wer = helfer.person;
    return Opacity(
      opacity: an ? 1 : 0.5,
      child: Semantics(
        button: true,
        enabled: an,
        label: '$name. ${wort.regel}${helfer.bereit ? '' : ' ${l.pass_ruht}'}',
        excludeSemantics: true,
        onTap: onTap,
        child: MTipp(
          onTap: onTap,
          child: SizedBox(
            width: g + 22,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (wer != null)
                      AlsBild(child: Portrait(look: vorrat.leute[wer].look, size: g, circle: true, stimmung: PortraitStimmung.freundlich))
                    else
                      Container(width: g, height: g, decoration: BoxDecoration(color: f.flaecheHoch, shape: BoxShape.circle, border: Border.all(color: f.akzent, width: 1.6)), child: Icon(hilfebild(h), size: g * 0.52, color: f.akzentHell)),
                    if (wer != null)
                      Positioned(
                        right: -8,
                        bottom: -3,
                        child: Container(width: g * 0.5, height: g * 0.5, decoration: BoxDecoration(color: helfer.bereit ? Saal.gold : const Color(0xFF6E7E84), shape: BoxShape.circle, border: Border.all(color: Saal.tinte, width: 1.5)), child: Icon(helfer.bereit ? hilfebild(h) : Icons.bedtime_rounded, size: g * 0.3, color: Saal.tinte)),
                      ),
                  ],
                ),
                SizedBox(height: ohneNamen ? 2 : 3),
                if (!ohneNamen) FittedBox(fit: BoxFit.scaleDown, child: Text(name, maxLines: 1, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 15.5 : 14, height: 1.15))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein rundes Bild für Zeilen und Listen.
class Kopf extends StatelessWidget {
  const Kopf(this.person, {super.key, this.groesse = 50});
  final Person person;
  final double groesse;
  @override
  Widget build(BuildContext context) => AlsBild(child: Portrait(look: person.look, size: groesse, circle: true, stimmung: PortraitStimmung.freundlich));
}
