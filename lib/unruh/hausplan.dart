import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'bild/holz.dart';
import 'haus.dart';
import 'stand.dart';
import 'vorrat.dart';

/// Alle sechs Zimmer mit ihren Schränken, darunter die frischen und der von heute.
class Hausplan extends StatelessWidget {
  const Hausplan({super.key, required this.vorrat, required this.stand, required this.onWahl});
  final Unruhvorrat vorrat;
  final Unruhstand stand;
  final ValueChanged<Bauplan> onWahl;

  static const _tapeten = [Color(0xFF7A3B32), Color(0xFF3F6B52), Color(0xFF6B4A78), Color(0xFF2F5470), Color(0xFF4E7434), Color(0xFF7A5A30)];

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15);
    final heute = Nachtkalender.schreibe(Nachtkalender.heute), tag = Bauplan.des(heute);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final z in Zimmer.values) Padding(padding: const EdgeInsets.only(bottom: 12), child: _zimmer(context, z, breit)),
        const SizedBox(height: 10),
        Text(l.unruh_frische, style: ueber),
        const SizedBox(height: 4),
        Text(l.unruh_frische_text, style: s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.3)),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final (i, name) in [l.unruh_stufe1, l.unruh_stufe2, l.unruh_stufe3, l.unruh_stufe4].indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _Schranktuer(key: ValueKey('frei-${i + 1}'), titel: name, sterne: stand.sterne('f${i + 1}'), saat: 90 + i, onTap: () => onWahl(Bauplan.freier(i + 1)))),
            ],
          ],
        ),
        const SizedBox(height: 18),
        MKnopf(
          key: const ValueKey('unruh-tag'),
          text: stand.sterne(tag.kennung) == 0 ? l.unruh_tag : l.unruh_tag_offen(stand.sterne(tag.kennung)),
          art: MKnopfArt.zweit,
          icon: Icons.today_rounded,
          onPressed: () => onWahl(tag),
        ),
      ],
    );
  }

  Widget _zimmer(BuildContext context, Zimmer z, bool breit) {
    final l = L.of(context), erster = z.index * Bauplan.jeZimmer, offen = stand.offen(erster);
    return AlsBild(
      child: CustomPaint(
        painter: _Tapete(_tapeten[z.index], z.index, offen: offen),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(vorrat.wort('zimmer', z.index), style: MRohSchrift.titel.copyWith(fontSize: breit ? 27 : 22, height: 1.1, color: offen ? const Color(0xFFFFF3DC) : const Color(0x88FFF3DC))),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = erster; i < erster + Bauplan.jeZimmer; i++) ...[
                    if (i > erster) SizedBox(width: breit ? 18 : 10),
                    Expanded(
                      child: _Schranktuer(
                        key: ValueKey('schrank-${i + 1}'),
                        titel: '${i + 1}',
                        name: stand.offen(i) ? '${vorrat.schrankname(i)}, ${l.unruh_schrank_nr(i + 1)}' : l.unruh_schrank_zu(i + 1),
                        sterne: stand.sterne('h${i + 1}'),
                        saat: i,
                        onTap: stand.offen(i) ? () => onWahl(Bauplan.haus[i]) : null,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Schranktuer extends StatelessWidget {
  const _Schranktuer({super.key, required this.titel, this.name, required this.sterne, required this.saat, required this.onTap});
  final String titel;
  final String? name;
  final int sterne, saat;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: '${name ?? titel}${sterne > 0 ? ', $sterne/3' : ''}',
    excludeSemantics: true,
    onTap: onTap,
    child: MTipp(
      onTap: onTap,
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 0.82,
            child: CustomPaint(painter: Schrankbild(saat, offen: sterne > 0, zu: onTap == null)),
          ),
          const SizedBox(height: 4),
          FittedBox(fit: BoxFit.scaleDown, child: Text(titel, maxLines: 1, style: MRohSchrift.titel.copyWith(fontSize: 18, height: 1.1, color: onTap == null ? const Color(0x77FFF3DC) : const Color(0xFFFFF3DC)))),
          Sterne(sterne, groesse: 16),
        ],
      ),
    ),
  );
}

/// Ein Schrank im Kleinen: verschlossen, angelehnt mit Licht darin, oder noch unter einem Tuch.
class Schrankbild extends CustomPainter {
  const Schrankbild(this.saat, {this.offen = false, this.zu = false});
  final int saat;
  final bool offen, zu;

  @override
  void paint(Canvas c, Size s) {
    final b = s.width, h = s.height, leib = Rect.fromLTRB(b * 0.12, h * 0.2, b * 0.88, h * 0.94);
    c.drawOval(Rect.fromLTRB(b * 0.06, h * 0.9, b * 0.94, h), Paint()..color = const Color(0x55000000));
    if (zu) {
      // Ein weißes Tuch mit Falten.
      final tuch = Path()
        ..moveTo(b * 0.08, h * 0.95)
        ..lineTo(b * 0.12, h * 0.3)
        ..quadraticBezierTo(b * 0.3, h * 0.12, b * 0.5, h * 0.1)
        ..quadraticBezierTo(b * 0.7, h * 0.12, b * 0.88, h * 0.3)
        ..lineTo(b * 0.92, h * 0.95)
        ..close();
      c.drawPath(tuch, Paint()..color = const Color(0x55E9E2D6));
      for (var i = 0; i < 4; i++) {
        final x = b * (0.26 + i * 0.16);
        c.drawLine(Offset(x, h * 0.36), Offset(x + (i - 1.5) * b * 0.03, h * 0.93), Paint()..color = const Color(0x33000000)..strokeWidth = b * 0.02);
      }
      return;
    }
    final giebel = Path()
      ..moveTo(b * 0.08, h * 0.22)
      ..quadraticBezierTo(b * 0.36, h * 0.2, b * 0.5, h * (0.02 + saat % 3 * 0.02))
      ..quadraticBezierTo(b * 0.64, h * 0.2, b * 0.92, h * 0.22)
      ..close();
    c
      ..save()
      ..clipPath(giebel);
    maleHolz(c, giebel.getBounds(), saat: saat + 1, quer: true, von: Holz.glanz, bis: Holz.hell);
    c.restore();
    for (final x in [0.18, 0.76]) {
      c.drawRect(Rect.fromLTWH(b * x, h * 0.92, b * 0.07, h * 0.06), Paint()..color = Holz.dunkel);
    }
    maleHolz(c, leib, radius: 2, saat: saat + 5, von: Holz.hell, bis: Holz.mitte);
    maleKante(c, leib, radius: 2, breite: 1.5);
    if (offen) {
      final innen = leib.deflate(b * 0.05);
      c.drawRect(innen, Paint()..shader = RadialGradient(radius: 0.8, colors: const [Color(0xFFFFE7A3), Color(0xFFD08A35), Color(0xFF4A2A12)]).createShader(innen));
      for (final links in [true, false]) {
        final aussen = links ? leib.left : leib.right, d = links ? -1 : 1;
        final tuer = Path()..addPolygon([Offset(aussen, leib.top), Offset(aussen + d * b * 0.12, leib.top - h * 0.03), Offset(aussen + d * b * 0.12, leib.bottom + h * 0.03), Offset(aussen, leib.bottom)], true);
        c
          ..drawPath(tuer, Paint()..color = Holz.glanz)
          ..drawPath(tuer, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = Holz.dunkel);
      }
      return;
    }
    for (final x in [leib.left + b * 0.035, leib.center.dx + b * 0.015]) {
      maleKante(c, Rect.fromLTWH(x, leib.top + h * 0.04, leib.width / 2 - b * 0.05, leib.height - h * 0.08), radius: 2, breite: 1.4, versenkt: true);
    }
    c.drawLine(Offset(leib.center.dx, leib.top), Offset(leib.center.dx, leib.bottom), Paint()..color = const Color(0xAA1A0F07)..strokeWidth = 1.5);
    final schloss = Rect.fromCenter(center: Offset(leib.center.dx, leib.center.dy), width: b * 0.15, height: b * 0.18);
    c
      ..drawRRect(RRect.fromRectAndRadius(schloss, const Radius.circular(3)), messing(schloss))
      ..drawCircle(schloss.center - Offset(0, b * 0.015), b * 0.024, Paint()..color = const Color(0xFF1A0F07))
      ..drawRect(Rect.fromCenter(center: schloss.center + Offset(0, b * 0.025), width: b * 0.018, height: b * 0.05), Paint()..color = const Color(0xFF1A0F07));
  }

  @override
  bool shouldRepaint(Schrankbild alt) => alt.saat != saat || alt.offen != offen || alt.zu != zu;
}

/// Eine Zimmerwand: Tapete mit Muster, Fußleiste und Dielen.
class _Tapete extends CustomPainter {
  const _Tapete(this.farbe, this.nr, {required this.offen});
  final Color farbe;
  final int nr;
  final bool offen;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s, grund = offen ? farbe : Color.lerp(farbe, const Color(0xFF1A1218), 0.62)!;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)))
      ..drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(grund, Colors.white, 0.08)!, Color.lerp(grund, Colors.black, 0.25)!]).createShader(r));
    final muster = Paint()..color = Color.lerp(grund, Colors.white, 0.18)!.withValues(alpha: 0.5)..style = PaintingStyle.stroke..strokeWidth = 1.4;
    const f = 34.0;
    for (var y = 0; y * f < s.height; y++) {
      for (var x = 0; x * f < s.width + f; x++) {
        final o = Offset(x * f + (y.isOdd ? f / 2 : 0), y * f + 14);
        switch (nr % 4) {
          case 0:
            c.drawLine(Offset(x * f, 0), Offset(x * f, s.height), muster);
          case 1:
            c.drawRect(Rect.fromCenter(center: o, width: f * 0.5, height: f * 0.5), muster);
          case 2:
            c
              ..drawArc(Rect.fromCenter(center: o, width: 12, height: 16), math.pi, math.pi, false, muster)
              ..drawLine(o, o + const Offset(0, 9), muster);
          default:
            c.drawCircle(o, 4, muster);
        }
        if (nr % 4 == 0 && y > 0) break;
      }
      if (nr % 4 == 0) break;
    }
    final boden = Rect.fromLTRB(0, s.height - 26, s.width, s.height);
    c
      ..drawRect(boden, Paint()..color = Color.lerp(Holz.mitte, Colors.black, offen ? 0.15 : 0.6)!)
      ..drawRect(Rect.fromLTRB(0, boden.top - 5, s.width, boden.top), Paint()..color = Color.lerp(Holz.glanz, Colors.black, offen ? 0.05 : 0.6)!)
      ..restore();
  }

  @override
  bool shouldRepaint(_Tapete alt) => alt.offen != offen;
}
