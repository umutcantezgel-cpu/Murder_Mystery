import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/nachgereicht.dart';
import 'krimi.dart';
import 'krimi_seite.dart';
import 'papier.dart';
import 'stand.dart';

/// Die Fälle, die schon in der Zeitung standen, als Hefte im Regal. Hier wartet niemand auf den nächsten Tag.
class Sammelband extends StatelessWidget {
  const Sammelband({super.key, required this.faelle, required this.stand, required this.onFall, required this.onZu});
  final List<Wochenkrimi> faelle;
  final Zeitungsstand stand;
  final void Function(Wochenkrimi) onFall;
  final VoidCallback onZu;

  static Krimistand standVon(Wochenkrimi k, Zeitungsstand s) => s.krimi(s.krimiKennung(fall: k.kennung, woche: k.woche));

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), gross = MediaQuery.textScalerOf(context).scale(10) > 13;
    final spalten = breit ? 4 : (gross ? 1 : 2), luft = breit ? 26.0 : 14.0;
    return Zeitungsrahmen(
      titel: l.zeitung_sammel,
      unter: l.zeitung_sammel_stand(faelle.where((k) => standVon(k, stand).gelesen).length, faelle.length),
      onZu: onZu,
      knoepfe: const [],
      child: RollFlaeche(
        padding: EdgeInsets.fromLTRB(breit ? 8 : 4, 8, breit ? 18 : 4, 34),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: LayoutBuilder(
              builder: (context, g) {
                final breite = (g.maxWidth - luft * (spalten - 1)) / spalten;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.zeitung_sammel_text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17.5, height: 1.4)),
                    SizedBox(height: breit ? 24 : 18),
                    for (var z = 0; z < faelle.length; z += spalten) ...[
                      if (z > 0) SizedBox(height: luft + 4),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = z; i < z + spalten; i++) ...[
                              if (i > z) SizedBox(width: luft),
                              SizedBox(width: breite, child: i < faelle.length ? _Heft(krimi: faelle[i], stand: standVon(faelle[i], stand), bis: stand.aufgeschlagen(faelle[i].kennung), breite: breite, platz: i, onTap: () => onFall(faelle[i])) : null),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein Heft mit buntem Umschlag: Titel, die fünf Fotos und auf dem Streifen unten, wie weit man ist.
class _Heft extends StatelessWidget {
  const _Heft({required this.krimi, required this.stand, required this.bis, required this.breite, required this.platz, required this.onTap});
  final Wochenkrimi krimi;
  final Krimistand stand;
  final int bis, platz;
  final double breite;
  final VoidCallback onTap;

  static const _umschlaege = [Color(0xFF8A2D25), Color(0xFF28564A), Color(0xFF2C4A70), Color(0xFF8A5A17), Color(0xFF5A3560), Color(0xFF3B3935)];
  static const _creme = Color(0xFFFBF3E1);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), nr = krimi.nummer!, gross = breite > 230;
    String tag(int n) => DateFormat.EEEE(sprache.value).format(DateTime(krimi.montag.year, krimi.montag.month, krimi.montag.day + n - 1));
    final sterne = stand.richtig ? Zeitungsstand.krimisterne(stand.tag) : 0;
    final wieWeit = stand.gelesen ? (stand.richtig ? l.zeitung_krimi_richtig : l.zeitung_krimi_falsch) : (bis > 0 ? l.zeitung_sammel_bis(tag(bis)) : l.zeitung_sammel_neu);
    return Semantics(
      button: true,
      label: '${krimi.titel}. ${krimi.frage} $wieWeit${sterne > 0 ? ', ${l.ermittlung_sterne(sterne)}' : ''}',
      excludeSemantics: true,
      child: MTipp(
        key: ValueKey('heft-$nr'),
        onTap: onTap,
        child: AlsBild(
          rand: 10,
          child: CustomPaint(
            painter: _Umschlag(_umschlaege[nr % _umschlaege.length]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(gross ? 18 : 13, gross ? 14 : 11, gross ? 16 : 11, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.zeitung_krimi_reihe, style: MDruckSchrift.leise.copyWith(fontSize: gross ? 16.5 : 14.5, height: 1.15, fontWeight: FontWeight.w600, color: const Color(0xFFF0DFB6))),
                      SizedBox(height: gross ? 7 : 5),
                      Text(krimi.titel, style: MDruckSchrift.text.copyWith(fontSize: gross ? 27 : 20.5, height: 1.1, fontWeight: FontWeight.w700, color: _creme)),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: gross ? 16 : 12),
                  child: SizedBox(height: breite * 0.46, child: Nachgereicht(nach: 2 + platz * 2, child: _Faecher(krimi: krimi, breite: breite, stand: stand))),
                ),
                ColoredBox(
                  color: _creme,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: gross ? 16 : 11, vertical: gross ? 10 : 8),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Text(
                          wieWeit,
                          style: MDruckSchrift.leise.copyWith(fontSize: gross ? 17 : 15, height: 1.2, fontWeight: FontWeight.w700, color: stand.richtig ? const Color(0xFF2A5E36) : (stand.gelesen ? const Color(0xFF9B271F) : MDruck.tinte)),
                        ),
                        if (sterne > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [for (var i = 0; i < 3; i++) Icon(i < sterne ? Icons.star_rounded : Icons.star_outline_rounded, size: gross ? 21 : 18, color: i < sterne ? const Color(0xFFB07A12) : const Color(0x66000000))],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Die fünf Fotos aufgefächert wie auf einem Tisch. Wer es war, verrät die Reihenfolge nicht: Es ist die aus dem Heft.
class _Faecher extends StatelessWidget {
  const _Faecher({required this.krimi, required this.breite, required this.stand});
  final Wochenkrimi krimi;
  final double breite;
  final Krimistand stand;

  @override
  Widget build(BuildContext context) {
    final b = breite * 0.31, hoehe = breite * 0.46, schritt = (breite * 0.9 - b) / 4;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (i, v) in krimi.verdaechtige.indexed)
          Positioned(
            left: breite * 0.05 + schritt * i,
            top: (hoehe - b * Personenfoto.hoehe) * (0.35 + 0.16 * (i - 2) * (i - 2)),
            child: Transform.rotate(
              angle: (i - 2) * 0.09,
              child: DecoratedBox(
                decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x59000000), blurRadius: 4, offset: Offset(1, 2))]),
                child: MarkiertesFoto(look: v.look, breite: b, gestrichen: !stand.gelesen && stand.gestrichen.contains(i), tipp: false, alsBild: false),
              ),
            ),
          ),
      ],
    );
  }
}

class _Umschlag extends CustomPainter {
  const _Umschlag(this.farbe);
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas
      ..drawRect(r.shift(const Offset(3, 5)), Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5))
      // Die Seiten schauen rechts und unten ein wenig heraus.
      ..drawRect(Rect.fromLTRB(4, 3, size.width + 2.5, size.height + 2.5), Paint()..color = const Color(0xFFD9CFB8))
      ..drawRect(r, Paint()..color = farbe);
    maleRaster(canvas, Rect.fromLTRB(0, size.height * 0.4, size.width, size.height), farbe: const Color(0x1FFFFFFF), dicke: 1.7);
    final kante = math.max(5.0, size.width * 0.03);
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, kante, size.height), Paint()..color = const Color(0x38000000))
      ..drawRect(Rect.fromLTWH(kante, 0, 1, size.height), Paint()..color = const Color(0x24FFFFFF));
  }

  @override
  bool shouldRepaint(_Umschlag alt) => alt.farbe != farbe;
}
