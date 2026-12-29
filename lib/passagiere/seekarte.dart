import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'reise.dart';
import 'tafel.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'zeichen.dart';

/// Die Seekarte einer Überfahrt: unten legt man ab, oben liegt der letzte Hafen. An jedem Tag steuert man eine Stelle an.
class Seekarte extends StatelessWidget {
  const Seekarte({super.key, required this.reise, required this.vorrat, required this.wahl, required this.onWahl});
  final Reise reise;
  final Passagiervorrat vorrat;

  /// Die Stelle, die man gerade ansieht.
  final int? wahl;
  final ValueChanged<int> onWahl;

  static const reihe = 104.0, rand = 58.0;

  double get hoehe => reihe * reise.route.abende + rand * 2;

  /// Wo die Stelle [i] des Tages [t] auf der Karte liegt.
  static Offset ort(Reise r, double breite, int t, int i) {
    final n = r.karte[t].length, z = math.Random(r.saat + t * 31 + i), hoch = reihe * r.route.abende + rand * 2;
    final x = breite * (0.13 + 0.62 * (n == 1 ? 0.5 : i / (n - 1))) + (z.nextDouble() - 0.5) * breite * 0.06;
    return Offset(x, hoch - rand - reihe * (t + 0.5) + (z.nextDouble() - 0.5) * 20);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), r = reise, haefen = vorrat.haefen[r.route]!, frei = r.phase == Phase.karte ? r.moeglich : const <int>[];
    return LayoutBuilder(
      builder: (context, box) {
        final b = box.maxWidth;
        return SizedBox(
          height: hoehe,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: AlsBild(child: CustomPaint(painter: _Kartenblatt(r, r.tag, [...r.weg])))),
              for (var t = 0; t <= r.route.abende; t++)
                Positioned(
                  right: 14,
                  top: hoehe - rand - reihe * t - 12,
                  child: Text(haefen[t], style: MDruckSchrift.text.copyWith(fontSize: 16.5, height: 1.1, fontWeight: FontWeight.w800, color: const Color(0xFF6A3A1E))),
                ),
              for (var t = 0; t < r.route.abende; t++)
                for (final (i, h) in r.karte[t].indexed)
                  () {
                    final p = ort(r, b, t, i), dran = t == r.tag && frei.contains(i), war = t < r.weg.length && r.weg[t] == i, name = vorrat.stationen[h.art]!.name;
                    final g = dran ? 62.0 : 48.0;
                    final knopf = Container(
                      width: g,
                      height: g,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: war ? const Color(0xFF2C7F8C) : (dran ? const Color(0xFFFFF6DC) : const Color(0xFFE7D3A2)),
                        border: Border.all(color: dran ? (wahl == i ? Saal.ohne : const Color(0xFF14343E)) : const Color(0x8814343E), width: dran ? (wahl == i ? 5 : 3) : 1.6),
                        boxShadow: [if (dran) const BoxShadow(color: Color(0x66000000), blurRadius: 5, offset: Offset(0, 3))],
                      ),
                      child: Icon(stationsbild(h.art), size: g * 0.5, color: war ? const Color(0xFFFFF6DC) : Color.lerp(const Color(0xFF14343E), const Color(0xFFE7D3A2), dran ? 0 : 0.35)),
                    );
                    final mitWetter = Stack(
                      clipBehavior: Clip.none,
                      children: [
                        knopf,
                        if (h.wetter != Wetter.klar)
                          Positioned(right: -9, top: -7, child: Container(width: 28, height: 28, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF35606B), border: Border.all(color: const Color(0xFFFFF6DC), width: 1.6)), child: Icon(wetterbild(h.wetter), size: 17, color: const Color(0xFFFFF6DC)))),
                      ],
                    );
                    return Positioned(
                      left: p.dx - g / 2,
                      top: p.dy - g / 2,
                      child: dran
                          ? Semantics(
                              button: true,
                              selected: wahl == i,
                              label: '$name. ${l.pass_wetter_abends(vorrat.wetter[h.wetter]!.name)}',
                              excludeSemantics: true,
                              onTap: () => onWahl(i),
                              child: MTipp(key: ValueKey('pass-stelle-$i'), onTap: () => onWahl(i), child: mitWetter),
                            )
                          : ExcludeSemantics(child: mitWetter),
                    );
                  }(),
            ],
          ),
        );
      },
    );
  }
}

class _Kartenblatt extends CustomPainter {
  const _Kartenblatt(this.reise, this.tag, this.weg);
  final Reise reise;
  final int tag;
  final List<int> weg;

  @override
  void paint(Canvas c, Size s) {
    final r = reise, blatt = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(6)), z = math.Random(r.saat);
    c
      ..drawRRect(blatt.shift(const Offset(0, 4)), Paint()..color = const Color(0x77000000))
      ..drawRRect(blatt, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(s.width, s.height), const [Color(0xFFF3E3B8), Color(0xFFE6CF9A), Color(0xFFD9BB80)], const [0, 0.55, 1]))
      ..save()
      ..clipRRect(blatt);
    final netz = Paint()..color = const Color(0x332C7F8C)..strokeWidth = 1;
    for (var y = 0.0; y < s.height; y += 52) {
      c.drawLine(Offset(0, y), Offset(s.width, y), netz);
    }
    for (var x = 0.0; x < s.width; x += 52) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), netz);
    }
    // Küste am rechten Rand, dort stehen die Häfen.
    final kueste = Path()..moveTo(s.width, 0)..lineTo(s.width * 0.86, 0);
    for (var y = 0.0; y < s.height; y += 30) {
      kueste.quadraticBezierTo(s.width * (0.80 + z.nextDouble() * 0.09), y + 15, s.width * (0.83 + z.nextDouble() * 0.05), y + 30);
    }
    kueste
      ..lineTo(s.width, s.height + 40)
      ..close();
    c
      ..drawPath(kueste, Paint()..color = const Color(0x55B98A45))
      ..drawPath(kueste, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0x99734A22));
    // Wellenzeichen und ein Seeungeheuer
    final welle = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..strokeCap = StrokeCap.round..color = const Color(0x552C7F8C);
    for (var i = 0; i < s.height / 26; i++) {
      final p = Offset(z.nextDouble() * s.width * 0.78, z.nextDouble() * s.height);
      c.drawPath(Path()..moveTo(p.dx, p.dy)..relativeQuadraticBezierTo(5, -5, 10, 0)..relativeQuadraticBezierTo(5, 5, 10, 0), welle);
    }
    _rose(c, Offset(s.width * 0.14, s.height - 42), 26);
    if (s.height > 420) _ungeheuer(c, Offset(s.width * 0.66, s.height * 0.52));

    final faden = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round, start = Offset(s.width * 0.44, s.height - 24);
    void punkte(Offset a, Offset b, Color farbe, {bool voll = false}) {
      final w = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo((a.dx + b.dx) / 2 + (b.dy - a.dy) * 0.08, (a.dy + b.dy) / 2, b.dx, b.dy);
      for (final m in w.computeMetrics()) {
        if (voll) {
          c.drawPath(w, faden..color = farbe..strokeWidth = 4);
        } else {
          for (var d = 0.0; d < m.length; d += 9) {
            c.drawPath(m.extractPath(d, d + 4), faden..color = farbe..strokeWidth = 2.2);
          }
        }
      }
    }

    for (var i = 0; i < r.karte.first.length; i++) {
      punkte(start, Seekarte.ort(r, s.width, 0, i), const Color(0x99734A22));
    }
    for (var t = 0; t + 1 < r.route.abende; t++) {
      for (var i = 0; i < r.karte[t].length; i++) {
        for (final j in r.naechste(t, i)) {
          punkte(Seekarte.ort(r, s.width, t, i), Seekarte.ort(r, s.width, t + 1, j), const Color(0x77734A22));
        }
      }
    }
    var hier = start;
    for (final (t, i) in weg.indexed) {
      final hin = Seekarte.ort(r, s.width, t, i);
      punkte(hier, hin, const Color(0xFFB8402B), voll: true);
      hier = hin;
    }
    // Unter der letzten Stelle, beim Ablegen am Anfang des Weges, sonst läge es unter dem Kartenrand.
    _boot(c, weg.isEmpty ? hier : hier + const Offset(0, 30));
    c
      ..drawRect((Offset.zero & s).deflate(9), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = const Color(0x88734A22))
      ..restore();
  }

  void _boot(Canvas c, Offset p) {
    final dunkel = Paint()..color = const Color(0xFF14343E);
    c
      ..drawPath(Path()..addPolygon([p + const Offset(-17, 0), p + const Offset(18, 0), p + const Offset(12, 9), p + const Offset(-13, 9)], true), dunkel)
      ..drawRect(Rect.fromLTWH(p.dx - 10, p.dy - 6, 20, 6), Paint()..color = const Color(0xFFFFFBEF))
      ..drawRect(Rect.fromLTWH(p.dx - 6, p.dy - 13, 4, 7), Paint()..color = Saal.ohne)
      ..drawRect(Rect.fromLTWH(p.dx + 2, p.dy - 13, 4, 7), Paint()..color = Saal.ohne);
  }

  void _rose(Canvas c, Offset m, double r) {
    final a = Paint()..color = const Color(0xAA734A22), b = Paint()..color = const Color(0x66B8402B);
    for (var i = 0; i < 8; i++) {
      final w = i * math.pi / 4, lang = i.isEven ? r : r * 0.6;
      c.drawPath(Path()..addPolygon([m + Offset(math.sin(w), -math.cos(w)) * lang, m + Offset(math.sin(w + 0.4), -math.cos(w + 0.4)) * r * 0.22, m, m + Offset(math.sin(w - 0.4), -math.cos(w - 0.4)) * r * 0.22], true), i.isEven ? a : b);
    }
    c.drawCircle(m, r * 0.78, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0x88734A22));
  }

  void _ungeheuer(Canvas c, Offset p) {
    final s = Paint()..style = PaintingStyle.stroke..strokeWidth = 3.4..strokeCap = StrokeCap.round..color = const Color(0x55734A22);
    for (var i = 0; i < 3; i++) {
      c.drawArc(Rect.fromCenter(center: p + Offset(i * 19.0, 0), width: 16, height: 22 - i * 3), math.pi, math.pi, false, s);
    }
    c
      ..drawPath(Path()..moveTo(p.dx - 14, p.dy)..quadraticBezierTo(p.dx - 22, p.dy - 24, p.dx - 32, p.dy - 20), s)
      ..drawCircle(p + const Offset(-29, -23), 1.3, Paint()..color = const Color(0xAA734A22));
  }

  @override
  bool shouldRepaint(_Kartenblatt alt) => alt.reise != reise || alt.tag != tag || alt.weg.length != weg.length;
}

/// Mannschaft und Sachen, die man dabeihat.
class Seesack extends StatelessWidget {
  const Seesack({super.key, required this.reise, required this.vorrat});
  final Reise reise;
  final Passagiervorrat vorrat;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), text = s.text.copyWith(fontSize: breit ? 18 : 16, height: 1.27);
    final leer = reise.kojen - reise.mannschaft.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.pass_mannschaft, style: s.ueberschrift.copyWith(fontSize: breit ? 26 : 21, height: 1.15)),
        const SizedBox(height: 8),
        for (final nr in reise.mannschaft)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Bildzeile(bild: Kopf(vorrat.leute[nr]), titel: '${vorrat.leute[nr].vorname}: ${vorrat.hilfen[vorrat.leute[nr].kann]!.name}', text: vorrat.hilfen[vorrat.leute[nr].kann]!.regel),
          ),
        if (leer > 0) Text(l.pass_kojen_frei(leer), style: text),
        if (reise.sachen.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(l.pass_sachen, style: s.ueberschrift.copyWith(fontSize: breit ? 26 : 21, height: 1.15)),
          const SizedBox(height: 8),
          for (final h in reise.sachen) Padding(padding: const EdgeInsets.only(bottom: 7), child: Bildzeile.icon(hilfebild(h), vorrat.sachen[h]!, vorrat.hilfen[h]!.regel)),
        ],
      ],
    );
  }
}
