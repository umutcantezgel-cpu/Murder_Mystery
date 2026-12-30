import 'package:flutter/material.dart';

import '../klang/szenenstimmen.dart';
import '../klang/vorleser.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'vorrat.dart';

/// „Dienstag, 29. Dezember 2026“
String langerTag(BuildContext context, String tag) => MaterialLocalizations.of(context).formatFullDate(DateTime.parse(tag));

/// Das Protokollbuch: ein Blatt je Abend, das neueste oben.
class Buchseiten extends StatefulWidget {
  const Buchseiten({super.key, required this.buch, this.stimmen});
  final Protokollbuch buch;
  final Szenenstimmen? stimmen;

  @override
  State<Buchseiten> createState() => _BuchseitenState();
}

class _BuchseitenState extends State<Buchseiten> {
  static const _je = 8;
  int _zeigt = _je;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), seiten = widget.buch.seiten.reversed.toList();
    if (seiten.isEmpty) return Text(l.stamm_buch_leer, style: MSchrift.von(context).text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in seiten.take(_zeigt)) Padding(padding: const EdgeInsets.only(bottom: 22), child: Buchblatt(s, buch: widget.buch, stimmen: widget.stimmen)),
        if (seiten.length > _zeigt) Center(child: MKnopf(key: const ValueKey('stamm-aelter'), text: l.stamm_buch_aelter, art: MKnopfArt.zweit, icon: Icons.menu_book_rounded, onPressed: () => setState(() => _zeigt += _je))),
      ],
    );
  }
}

/// Ein Blatt aus dem Buch: Datum, wer da war, und je Spiel ein Absatz. Randnotizen stehen in Blau daneben.
class Buchblatt extends StatelessWidget {
  const Buchblatt(this.seite, {super.key, required this.buch, this.stimmen});
  final Protokollseite seite;
  final Protokollbuch buch;
  final Szenenstimmen? stimmen;

  @override
  Widget build(BuildContext context) {
    final breit = MediaQuery.sizeOf(context).width >= 700, text = MDruckSchrift.text.copyWith(fontSize: breit ? 19 : 17, height: 1.42);
    return AlsBild(
      rand: 10,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFFFAF1DC),
          borderRadius: BorderRadius.all(Radius.circular(3)),
          boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 9, offset: Offset(0, 4))],
        ),
        child: CustomPaint(
          painter: const _Linien(),
          child: Padding(
            padding: EdgeInsets.fromLTRB(breit ? 62 : 40, 18, breit ? 30 : 18, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(langerTag(context, seite.tag), style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.1)),
                const SizedBox(height: 8),
                Text(seite.auftakt, style: text),
                for (final e in seite.eintraege) ...[
                  const SizedBox(height: 14),
                  Text(buch.titel(e.spiel), style: MDruckSchrift.maschine.copyWith(fontSize: breit ? 17 : 15.5, fontWeight: FontWeight.w700, color: const Color(0xFF9B2F1E))),
                  const SizedBox(height: 2),
                  Text(e.saetze.join(' '), style: text),
                  if (e.notiz case final n?) Randnotiz(n, breit: breit, stimmen: stimmen),
                ],
                const SizedBox(height: 14),
                Text(seite.schluss, style: text),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Was Zwirn mit dem Füller an den Rand schreibt. Mit [stimmen] liest er es auch vor.
class Randnotiz extends StatelessWidget {
  const Randnotiz(this.text, {super.key, this.breit = false, this.stimmen});
  final String text;
  final Szenenstimmen? stimmen;
  final bool breit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 4),
    child: Container(
      padding: const EdgeInsets.only(left: 12),
      decoration: const BoxDecoration(border: Border(left: BorderSide(color: Color(0x885A7FB0), width: 2.5))),
      child: Row(
        children: [
          Expanded(child: Text(text, style: MDruckSchrift.hand.copyWith(fontSize: breit ? 23 : 20.5, height: 1.22))),
          if (stimmen case final s?) Hoerknopf(stimmen: s, zeilen: [('zwirn', text)], farbe: const Color(0xFF3F5F92), farbeAn: const Color(0xFF9B2F1E)),
        ],
      ),
    ),
  );
}

class _Linien extends CustomPainter {
  const _Linien();

  @override
  bool shouldRepaint(_Linien alt) => false;

  @override
  void paint(Canvas c, Size s) {
    final blau = Paint()
      ..color = const Color(0x1F4A6E9A)
      ..strokeWidth = 1;
    for (var y = 58.0; y < s.height - 8; y += 27) {
      c.drawLine(Offset(8, y), Offset(s.width - 8, y), blau);
    }
    final x = s.width >= 560 ? 48.0 : 29.0;
    c.drawLine(Offset(x, 0), Offset(x, s.height), Paint()..color = const Color(0x55C2422E)..strokeWidth = 1.4);
    for (final y in [s.height * 0.22, s.height * 0.78]) {
      c.drawCircle(Offset(x / 2, y), 5.5, Paint()..color = const Color(0xFF17100C).withValues(alpha: 0.75));
    }
  }
}
