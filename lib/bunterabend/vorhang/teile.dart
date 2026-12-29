import 'package:flutter/material.dart';

import '../../kabinett/siegerehrung.dart' show Brustbild;
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../ansagerin.dart';
import '../buehne.dart';
import '../stand.dart';
import 'staffel.dart';

/// Wer etwas sagt, mit Gesicht und Karte. Philomena steht links, alle anderen rechts.
class Wortwechsel extends StatelessWidget {
  const Wortwechsel({super.key, required this.zeilen, required this.leute, this.ansagerin});
  final List<({String wer, String text})> zeilen;
  final Map<String, Hausmensch> leute;

  /// Spricht die Zeilen vor.
  final Ansagerin? ansagerin;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), g = breit ? 104.0 : 70.0;
    return Column(
      children: [
        for (final z in zeilen)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: MergeSemantics(
              child: Row(
                textDirection: z.wer == 'philomena' ? TextDirection.ltr : TextDirection.rtl,
                children: [
                  Semantics(label: '${leute[z.wer]!.name}:', excludeSemantics: true, child: Redebild(ansagerin: ansagerin, wer: z.wer, child: Brustbild(leute[z.wer]!.look, breite: g, hoehe: g))),
                  const SizedBox(width: 10),
                  Expanded(child: Ansagekarte(z.text, zipfel: false)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Ein Zettel mit Handschrift, unten ausgerissen.
class Zettel extends StatelessWidget {
  const Zettel(this.text, {super.key, this.klein = false});
  final String text;
  final bool klein;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    return Transform.rotate(
      angle: (text.length % 5 - 2) * 0.008,
      child: AlsBild(
        rand: 8,
        child: CustomPaint(
          painter: _Zettelmaler(text.length),
          child: Padding(
            padding: EdgeInsets.fromLTRB(klein ? 16 : 24, klein ? 14 : 20, klein ? 16 : 24, klein ? 20 : 30),
            child: Text(text, style: MDruckSchrift.hand.copyWith(fontSize: klein ? (breit ? 24 : 21) : (breit ? 31 : 25), height: 1.18)),
          ),
        ),
      ),
    );
  }
}

class _Zettelmaler extends CustomPainter {
  const _Zettelmaler(this.saat);
  final int saat;

  @override
  void paint(Canvas c, Size s) {
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(s.width, 2);
    p.lineTo(s.width, s.height - 6);
    for (var x = s.width, i = 0; x > 0; x -= 11, i++) {
      p.lineTo(x, s.height - const [3.0, 9.0, 5.0, 11.0, 6.0][(i * 3 + saat) % 5]);
    }
    p
      ..lineTo(0, s.height - 7)
      ..close();
    c
      ..drawPath(p.shift(const Offset(0, 3)), Paint()..color = const Color(0x59000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3))
      ..drawPath(p, Paint()..color = const Color(0xFFFFF7DC))
      ..save()
      ..clipPath(p);
    for (var y = 24.0; y < s.height; y += 26) {
      c.drawLine(Offset(0, y), Offset(s.width, y), Paint()..color = const Color(0x333E6AA8)..strokeWidth = 1);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Zettelmaler alt) => alt.saat != saat;
}

/// Zwölf Karten für zwölf Abende, dazu die Zettel, die man schon hat.
class Staffelwahl extends StatelessWidget {
  const Staffelwahl({super.key, required this.staffel, required this.stand, required this.gewaehlt, required this.onWahl});
  final Staffel staffel;
  final Bunterabendstand stand;
  final int gewaehlt;
  final ValueChanged<int> onWahl;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), folge = staffel.folgen[gewaehlt], text = s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3);
    final zettel = [for (final x in staffel.folgen) if (stand.gespielt(x.nr)) x];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.vorhang_text, style: text),
        const SizedBox(height: MMass.s12),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [for (final x in staffel.folgen) _karte(context, l, f, x)],
        ),
        const SizedBox(height: MMass.s12),
        Text(l.vorhang_abend(folge.nr + 1, folge.titel), style: s.ueberschrift.copyWith(fontSize: breit ? 30 : 24, height: 1.1)),
        if (stand.gespielt(folge.nr)) Text(stand.richtig(folge.nr) ? l.vorhang_schon_richtig : l.vorhang_schon_gespielt, style: text.copyWith(color: f.akzentHell)),
        if (zettel.isNotEmpty) ...[
          const SizedBox(height: MMass.s16),
          Text(l.vorhang_zettel_alle, style: s.ueberschrift.copyWith(fontSize: breit ? 26 : 21, height: 1.15)),
          const SizedBox(height: MMass.s8),
          for (final x in zettel.reversed) Padding(padding: const EdgeInsets.only(bottom: 10), child: Zettel(x.zettel, klein: true)),
        ],
        const SizedBox(height: MMass.s12),
      ],
    );
  }

  Widget _karte(BuildContext context, L l, MFarben f, Folge x) {
    final offen = x.nr <= stand.naechsteFolge(staffel.folgen.length), an = x.nr == gewaehlt, war = stand.gespielt(x.nr);
    return Semantics(
      button: true,
      selected: an,
      enabled: offen,
      label: l.vorhang_abend(x.nr + 1, offen ? x.titel : l.vorhang_zu),
      excludeSemantics: true,
      onTap: offen ? () => onWahl(x.nr) : null,
      child: MTipp(
        key: ValueKey('folge-${x.nr + 1}'),
        onTap: offen ? () => onWahl(x.nr) : null,
        child: CustomPaint(
          painter: _Eintrittskarte(offen ? (an ? f.akzent : const Color(0xFFEAD3A0)) : const Color(0xFF6E5A50)),
          child: SizedBox(
            width: 74,
            height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${x.nr + 1}', style: MRohSchrift.titel.copyWith(fontSize: 28, height: 1, color: MDruck.tinte)),
                if (!offen || war) ...[const SizedBox(width: 3), Icon(!offen ? Icons.lock_rounded : (stand.richtig(x.nr) ? Icons.star_rounded : Icons.check_rounded), size: 20, color: offen ? const Color(0xFF7A2859) : MDruck.tinte)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Eintrittskarte extends CustomPainter {
  const _Eintrittskarte(this.farbe);
  final Color farbe;

  @override
  void paint(Canvas c, Size s) {
    // Links und rechts ein Halbkreis herausgestanzt.
    final p = Path()
      ..moveTo(4, 0)
      ..lineTo(s.width - 4, 0)
      ..lineTo(s.width, 4)
      ..lineTo(s.width, s.height / 2 - 6)
      ..arcToPoint(Offset(s.width, s.height / 2 + 6), radius: const Radius.circular(6), clockwise: false)
      ..lineTo(s.width, s.height - 4)
      ..lineTo(s.width - 4, s.height)
      ..lineTo(4, s.height)
      ..lineTo(0, s.height - 4)
      ..lineTo(0, s.height / 2 + 6)
      ..arcToPoint(Offset(0, s.height / 2 - 6), radius: const Radius.circular(6), clockwise: false)
      ..lineTo(0, 4)
      ..close();
    c
      ..drawPath(p.shift(const Offset(0, 2)), Paint()..color = const Color(0x66000000))
      ..drawPath(p, Paint()..color = farbe)
      ..drawRect(
        Rect.fromLTRB(9, 4, s.width - 9, s.height - 4),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0x667A2859),
      );
  }

  @override
  bool shouldRepaint(_Eintrittskarte alt) => alt.farbe != farbe;
}
